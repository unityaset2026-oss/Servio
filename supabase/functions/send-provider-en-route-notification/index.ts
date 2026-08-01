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

interface AppointmentPayload {
  record: {
    id: string;
    job_id: string;
    customer_id: string;
    provider_id: string;
    status: string;
  };
}

serve(async (req: Request) => {
  try {
    const payload: AppointmentPayload = await req.json();
    const appointment = payload.record;

    // Only process provider_en_route status.
    if (appointment.status !== 'provider_en_route') {
      return new Response('Not provider_en_route', { status: 200 });
    }

    // 1. Get the job title.
    const { data: job } = await supabase
      .from('jobs')
      .select('title')
      .eq('id', appointment.job_id)
      .single();

    // 2. Get the provider name.
    const { data: providerProfile } = await supabase
      .from('provider_profiles')
      .select('profile_id, title')
      .eq('id', appointment.provider_id)
      .single();

    if (!providerProfile) {
      return new Response('Provider not found', { status: 404 });
    }

    const { data: provider } = await supabase
      .from('profiles')
      .select('full_name')
      .eq('id', providerProfile.profile_id)
      .single();

    const providerName = provider?.full_name ?? providerProfile.title ?? 'Hizmet veren';

    // 3. Get customer FCM tokens.
    const { data: tokens } = await supabase
      .from('notification_tokens')
      .select('fcm_token, platform')
      .eq('profile_id', appointment.customer_id);

    if (!tokens || tokens.length === 0) {
      return new Response('No FCM tokens', { status: 200 });
    }

    // 4. Insert notification record.
    await supabase.from('notifications').insert({
      profile_id: appointment.customer_id,
      title: 'Hizmet Veren Yolda',
      body: `${providerName}, "${job?.title ?? 'randevunuz'}" için yola çıktı.`,
      data: {
        type: 'provider_en_route',
        appointment_id: appointment.id,
        job_id: appointment.job_id,
      },
    });

    // 5. Send FCM push notification (HTTP v1 only).
    const v1Token = await getV1AccessToken();
    if (!v1Token) {
      console.warn('Failed to obtain FCM v1 access token — push skipped');
      return new Response(
        JSON.stringify({ success: true, customer_notified: false, reason: 'v1_token_failed' }),
        { headers: { 'Content-Type': 'application/json' } },
      );
    }
    const v1Url = `https://fcm.googleapis.com/v1/projects/${fcmProjectId}/messages:send`;
    const fcmData = stringifyFcmData({
      type: 'provider_en_route',
      appointment_id: appointment.id,
      job_id: appointment.job_id,
    });
    let sentCount = 0;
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
                title: 'Hizmet Veren Yolda',
                body: `${providerName}, "${job?.title ?? 'randevunuz'}" için yola çıktı.`,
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
                      title: 'Hizmet Veren Yolda',
                      body: `${providerName}, "${job?.title ?? 'randevunuz'}" için yola çıktı.`,
                    },
                    sound: 'default',
                  },
                },
              },
            },
          }),
        });
        if (fcmResponse.ok) {
          sentCount++;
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

    return new Response(
      JSON.stringify({
        success: true,
        customer_notified: sentCount > 0,
        tokens_sent: sentCount,
        tokens_failed: failedSends.length,
        failures: failedSends.slice(0, 5),
      }),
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
