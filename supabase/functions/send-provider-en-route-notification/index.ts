import { createClient } from 'https://esm.sh/@supabase/supabase-js@2';
import { serve } from 'https://deno.land/std@0.168.0/http/server.ts';

const supabaseUrl = Deno.env.get('SUPABASE_URL')!;
const supabaseServiceKey = Deno.env.get('SUPABASE_SERVICE_ROLE_KEY')!;
const fcmServerKey = Deno.env.get('FCM_SERVER_KEY');
const fcmProjectId = Deno.env.get('FCM_PROJECT_ID');
const fcmServiceAccountJson = Deno.env.get('FCM_SERVICE_ACCOUNT_JSON');

const supabase = createClient(supabaseUrl, supabaseServiceKey);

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
    };

    // Sign JWT with private key
    const encoder = new TextEncoder();
    const headerB64 = btoa(JSON.stringify(header))
      .replace(/\+/g, '-').replace(/\//g, '_').replace(/=+$/, '');
    const claimB64 = btoa(JSON.stringify(claimSet))
      .replace(/\+/g, '-').replace(/\//g, '_').replace(/=+$/, '');
    const toSign = `${headerB64}.${claimB64}`;
    const keyData = encoder.encode(sa.private_key.replace(/\\n/g, '\n'));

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

    // 5. Send FCM push notification (dual-stack: v1 preferred, legacy fallback).
    const v1Token = await getV1AccessToken();
    if (fcmProjectId && v1Token) {
      const v1Url = `https://fcm.googleapis.com/v1/projects/${fcmProjectId}/messages:send`;
      for (const token of tokens) {
        try {
          await fetch(v1Url, {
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
                data: {
                  type: 'provider_en_route',
                  appointment_id: appointment.id,
                  job_id: appointment.job_id,
                },
              },
            }),
          });
        } catch (e) {
          console.warn(`FCM v1 send error: ${(e as Error).message}`);
        }
      }
    } else if (fcmServerKey) {
      for (const token of tokens) {
        try {
          await fetch('https://fcm.googleapis.com/fcm/send', {
            method: 'POST',
            headers: {
              'Content-Type': 'application/json',
              Authorization: `key=${fcmServerKey}`,
            },
            body: JSON.stringify({
              to: token.fcm_token,
              notification: {
                title: 'Hizmet Veren Yolda',
                body: `${providerName}, "${job?.title ?? 'randevunuz'}" için yola çıktı.`,
              },
              data: {
                type: 'provider_en_route',
                appointment_id: appointment.id,
                job_id: appointment.job_id,
              },
            }),
          });
        } catch (e) {
          console.warn(`FCM legacy send error: ${(e as Error).message}`);
        }
      }
    }

    return new Response(
      JSON.stringify({ success: true, customer_notified: true }),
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
