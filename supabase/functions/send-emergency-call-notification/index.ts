import { createClient } from 'https://esm.sh/@supabase/supabase-js@2';
import { serve } from 'https://deno.land/std@0.168.0/http/server.ts';

const supabaseUrl = Deno.env.get('SUPABASE_URL')!;
const supabaseServiceKey = Deno.env.get('SUPABASE_SERVICE_ROLE_KEY')!;
const fcmProjectId = Deno.env.get('FCM_PROJECT_ID');
const fcmServiceAccountJson = Deno.env.get('FCM_SERVICE_ACCOUNT_JSON');

const supabase = createClient(supabaseUrl, supabaseServiceKey);

function stringifyFcmData(
  data: Record<string, unknown> | undefined,
): Record<string, string> {
  if (!data) return {};

  const result: Record<string, string> = {};
  for (const [key, value] of Object.entries(data)) {
    if (value === null || value === undefined) continue;
    result[key] = typeof value === 'string' ? value : JSON.stringify(value);
  }
  return result;
}

// ---- FCM v1 OAuth token generation ----

let cachedAccessToken: string | null = null;
let tokenExpiry = 0;

async function getV1AccessToken(): Promise<string | null> {
  if (!fcmServiceAccountJson || !fcmProjectId) return null;

  // Return cached token if still valid (60s buffer)
  if (cachedAccessToken && Date.now() < tokenExpiry - 60000) {
    return cachedAccessToken;
  }

  try {
    const sa = JSON.parse(fcmServiceAccountJson);
    const now = Math.floor(Date.now() / 1000);

    // Create JWT header and payload
    const header = {
      alg: 'RS256',
      typ: 'JWT',
      kid: sa.private_key_id,
    };
    const claimSet = {
      iss: sa.client_email,
      scope: 'https://www.googleapis.com/auth/firebase.messaging',
      aud: sa.token_uri,
      exp: now + 3600,
      iat: now,
    };

    // Sign JWT with private key
    const encoder = new TextEncoder();
    const headerB64 = btoa(JSON.stringify(header))
      .replace(/\+/g, '-').replace(/\//g, '_').replace(/=+$/, '');
    const claimB64 = btoa(JSON.stringify(claimSet))
      .replace(/\+/g, '-').replace(/\//g, '_').replace(/=+$/, '');
    const toSign = `${headerB64}.${claimB64}`;

    // Convert PEM private key to DER ArrayBuffer for WebCrypto
    const pemBody = sa.private_key
      .replace(/\\n/g, '')
      .replace('-----BEGIN PRIVATE KEY-----', '')
      .replace('-----END PRIVATE KEY-----', '')
      .replace(/\s/g, '');
    const binaryDer = Uint8Array.from(atob(pemBody), (c) => c.charCodeAt(0));
    const keyData = binaryDer.buffer;

    const cryptoKey = await crypto.subtle.importKey(
      'pkcs8',
      keyData,
      { name: 'RSASSA-PKCS1-v1_5', hash: 'SHA-256' },
      false,
      ['sign'],
    );
    const signature = await crypto.subtle.sign(
      'RSASSA-PKCS1-v1_5',
      cryptoKey,
      encoder.encode(toSign),
    );
    const sigB64 = btoa(String.fromCharCode(...new Uint8Array(signature)))
      .replace(/\+/g, '-').replace(/\//g, '_').replace(/=+$/, '');
    const jwt = `${toSign}.${sigB64}`;

    // Exchange JWT for access token
    const tokenResponse = await fetch(sa.token_uri, {
      method: 'POST',
      headers: { 'Content-Type': 'application/x-www-form-urlencoded' },
      body: `grant_type=urn:ietf:params:oauth:grant-type:jwt-bearer&assertion=${jwt}`,
    });

    if (!tokenResponse.ok) {
      console.error('FCM v1 token exchange failed:', tokenResponse.status);
      return null;
    }

    const tokenData = await tokenResponse.json();
    cachedAccessToken = tokenData.access_token;
    tokenExpiry = Date.now() + (tokenData.expires_in * 1000);
    return cachedAccessToken;
  } catch (e) {
    console.error('FCM v1 token generation error:', (e as Error).message);
    return null;
  }
}

// Earth radius in km
const EARTH_RADIUS_KM = 6371.0;

function toRad(deg: number): number {
  return deg * Math.PI / 180.0;
}

function haversineKm(
  lat1: number, lon1: number,
  lat2: number, lon2: number,
): number {
  const dLat = toRad(lat2 - lat1);
  const dLon = toRad(lon2 - lon1);
  const a = Math.sin(dLat / 2) * Math.sin(dLat / 2) +
    Math.cos(toRad(lat1)) * Math.cos(toRad(lat2)) *
    Math.sin(dLon / 2) * Math.sin(dLon / 2);
  const c = 2 * Math.atan2(Math.sqrt(a), Math.sqrt(1 - a));
  return EARTH_RADIUS_KM * c;
}

interface JobPayload {
  record: {
    id: string;
    customer_id: string;
    category_id: string;
    title: string;
    description: string | null;
    city: string | null;
    district: string | null;
    latitude: number;
    longitude: number;
    emergency_radius_km: number;
    is_urgent: boolean;
  };
}

serve(async (req: Request) => {
  try {
    const payload: JobPayload = await req.json();
    const job = payload.record;

    // Only process urgent jobs.
    if (!job.is_urgent) {
      return new Response('Not an urgent job', { status: 200 });
    }

    // 1. Fetch the customer name for notification.
    const { data: customer } = await supabase
      .from('profiles')
      .select('full_name')
      .eq('id', job.customer_id)
      .single();

    const customerName = customer?.full_name ?? 'Bir müşteri';

    // 2. Find approved providers in the same category who are available
    //    and have emergency service enabled.
    const { data: providers } = await supabase
      .from('provider_profiles')
      .select('id, profile_id, title, category_id, emergency_radius_km')
      .eq('category_id', job.category_id)
      .eq('is_available', true)
      .eq('emergency_service', true)
      .eq('verification_status', 'approved');

    if (!providers || providers.length === 0) {
      return new Response('No matching providers', { status: 200 });
    }

    let notifiedCount = 0;
    let skippedCategory = 0;
    let skippedCity = 0;
    let skippedNoCoords = 0;
    let skippedRadius = 0;
    let skippedNoToken = 0;

    // 3. For each provider, apply tiered filtering:
    //    - Tier 1: city match (fast pre-filter)
    //    - Tier 2: precise Haversine distance check
    for (const provider of providers) {
      // Get the provider's profile for coordinates and city.
      const { data: profile } = await supabase
        .from('profiles')
        .select('city, district, latitude, longitude')
        .eq('id', provider.profile_id)
        .single();

      if (!profile) {
        console.log(
          `[emergency] provider=${provider.id} skipped: profile not found`,
        );
        continue;
      }

      // Tier 1: City soft pre-filter — log difference but defer to coords.
      const cityMatch = !job.city || !profile.city ||
        job.city.toLowerCase() === profile.city.toLowerCase();

      if (!cityMatch) {
        console.log(
          `[emergency] provider=${provider.id} city differs ` +
          `(job=${job.city}, provider=${profile.city}) — deferring to coords`,
        );
        skippedCity++;
      }

      // Tier 2: Precise Haversine distance check.
      const hasCoords = job.latitude != null && job.longitude != null &&
        profile.latitude != null && profile.longitude != null;

      if (hasCoords) {
        const distance = haversineKm(
          job.latitude, job.longitude,
          profile.latitude, profile.longitude,
        );
        const maxRadius = provider.emergency_radius_km ?? 5;
        if (distance > maxRadius) {
          console.log(
            `[emergency] provider=${provider.id} skipped: outside radius ` +
            `(${distance.toFixed(2)} km > ${maxRadius} km)`,
          );
          skippedRadius++;
          continue;
        }
      } else {
        // No coordinates — city match is the only proximity check.
        if (!cityMatch) {
          console.log(
            `[emergency] provider=${provider.id} skipped: no coordinates ` +
            `and city mismatch`,
          );
          skippedNoCoords++;
          continue;
        }
        if (!profile.city) {
          console.log(
            `[emergency] provider=${provider.id} skipped: no coordinates ` +
            `and no city — cannot verify proximity`,
          );
          skippedNoCoords++;
          continue;
        }
      }

      // Get FCM tokens for the provider.
      const { data: tokens } = await supabase
        .from('notification_tokens')
        .select('fcm_token, platform')
        .eq('profile_id', provider.profile_id);

      if (!tokens || tokens.length === 0) {
        console.log(
          `[emergency] provider=${provider.id} skipped: no FCM token`,
        );
        skippedNoToken++;
        continue;
      }

      // Insert a notification record.
      await supabase.from('notifications').insert({
        profile_id: provider.profile_id,
        title: 'Acil Çağrı',
        body: `${customerName} acil servis çağrısı yaptı: ${job.title}`,
        data: {
          type: 'emergency_call',
          job_id: job.id,
        },
      });

      // Send FCM push notification to each token (HTTP v1 only).
      const v1Token = await getV1AccessToken();
      if (!v1Token) {
        console.warn('Failed to obtain FCM v1 access token — push skipped for provider');
        continue;
      }
      const v1Url = `https://fcm.googleapis.com/v1/projects/${fcmProjectId}/messages:send`;
      const fcmData = stringifyFcmData({
        type: 'emergency_call',
        job_id: job.id,
        category_id: job.category_id,
      });
      let providerSent = false;
      const failedSends: Array<{ token: string; status: number; error: string }> = [];
      for (const token of tokens) {
        try {
          const fcmResponse = await fetch(v1Url, {
            method: 'POST',
            headers: {
              'Content-Type': 'application/json',
              Authorization: `Bearer ${v1Token}`,
            },
            body: JSON.stringify({
              message: {
                token: token.fcm_token,
                notification: {
                  title: 'Acil Çağrı',
                  body: `${customerName} acil servis çağrısı yaptı: ${job.title}`,
                },
                data: fcmData,
                android: {
                  priority: 'HIGH',
                  notification: {
                    channel_id: 'servio_general',
                    sound: 'default',
                  },
                },
                apns: {
                  headers: {
                    'apns-priority': '10',
                    'apns-push-type': 'alert',
                  },
                  payload: {
                    aps: {
                      alert: {
                        title: 'Acil Çağrı',
                        body: `${customerName} acil servis çağrısı yaptı: ${job.title}`,
                      },
                      sound: 'default',
                    },
                  },
                },
              },
            }),
          });
          if (fcmResponse.ok) {
            providerSent = true;
          } else {
            const errorBody = await fcmResponse.text();
            if (errorBody.includes('"errorCode": "UNREGISTERED"')) {
              await supabase
                .from('notification_tokens')
                .delete()
                .eq('fcm_token', token.fcm_token);
            }
            failedSends.push({
              token: `${token.fcm_token.substring(0, 8)}...`,
              status: fcmResponse.status,
              error: errorBody,
            });
            console.warn(
              `FCM v1 send failed for token ${token.fcm_token.substring(0, 8)}...: ${fcmResponse.status} ${errorBody}`,
            );
          }
        } catch (e) {
          failedSends.push({
            token: `${token.fcm_token.substring(0, 8)}...`,
            status: 0,
            error: (e as Error).message,
          });
          console.warn(`FCM v1 send error: ${(e as Error).message}`);
        }
      }

      if (failedSends.length > 0) {
        console.warn(
          `[emergency] provider=${provider.id} FCM failures: ${JSON.stringify(failedSends.slice(0, 5))}`,
        );
      }

      if (providerSent) notifiedCount++;
    }

    console.log(
      `[emergency] job=${job.id} summary: total_providers=${providers.length}, ` +
      `notified=${notifiedCount}, ` +
      `skipped_city_diff=${skippedCity}, skipped_radius=${skippedRadius}, ` +
      `skipped_no_coords=${skippedNoCoords}, skipped_no_token=${skippedNoToken}`,
    );

    return new Response(
      JSON.stringify({ success: true, providers_notified: notifiedCount }),
      { headers: { 'Content-Type': 'application/json' } },
    );
  } catch (error) {
    return new Response(
      JSON.stringify({ error: error.message }),
      {
        status: 500,
        headers: { 'Content-Type': 'application/json' },
      },
    );
  }
});
