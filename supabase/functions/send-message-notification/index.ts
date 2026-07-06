import { createClient } from 'https://esm.sh/@supabase/supabase-js@2';
import { serve } from 'https://deno.land/std@0.168.0/http/server.ts';

// =============================================================================
// send-message-notification Edge Function
// =============================================================================
// Triggered by INSERT on public.messages table (Database Webhook).
// Sends push notification to the OTHER conversation participant.
//
// Webhook payload:
// {
//   "type": "INSERT",
//   "table": "messages",
//   "record": {
//     "id": "message-uuid",
//     "conversation_id": "conv-uuid",
//     "sender_id": "profile-uuid",
//     "text": "...",
//     "image_url": "...",
//     "created_at": "..."
//   }
// }
// =============================================================================

const supabaseUrl = Deno.env.get('SUPABASE_URL')!;
const supabaseServiceKey = Deno.env.get('SUPABASE_SERVICE_ROLE_KEY')!;
const fcmProjectId = Deno.env.get('FCM_PROJECT_ID');
const fcmServiceAccountJson = Deno.env.get('FCM_SERVICE_ACCOUNT_JSON');

const serviceClient = createClient(supabaseUrl, supabaseServiceKey);

type AppLanguage = 'tr' | 'en';

function normalizeLanguage(value: unknown): AppLanguage {
  return value === 'en' ? 'en' : 'tr';
}

function copy(language: AppLanguage, tr: string, en: string): string {
  return language === 'en' ? en : tr;
}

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

// ---- Route Handler ----

serve(async (req: Request) => {
  try {
    const payload = await req.json();

    // Handle both direct invocation and webhook format
    const record = payload.record;
    if (!record) {
      return new Response(
        JSON.stringify({ error: 'Missing record in payload' }),
        { status: 400, headers: { 'Content-Type': 'application/json' } },
      );
    }

    const messageId = record.id;
    const conversationId = record.conversation_id;
    const senderId = record.sender_id;
    const messageText = record.text;

    if (!messageId || !conversationId || !senderId) {
      return new Response(
        JSON.stringify({ error: 'Missing id, conversation_id, or sender_id in record' }),
        { status: 400, headers: { 'Content-Type': 'application/json' } },
      );
    }

    // ---- Resolve conversation participants ----
    const { data: conversation, error: convError } = await serviceClient
      .from('conversations')
      .select('customer_id, provider_id')
      .eq('id', conversationId)
      .single();

    if (convError || !conversation) {
      console.error(`Conversation ${conversationId} not found: ${convError?.message}`);
      return new Response(
        JSON.stringify({ error: 'Conversation not found' }),
        { status: 404, headers: { 'Content-Type': 'application/json' } },
      );
    }

    const conversationCustomerId = conversation.customer_id;
    const conversationProviderId = conversation.provider_id; // provider_profiles.id

    // Resolve provider_profiles.id -> profiles.id
    const { data: providerProfile } = await serviceClient
      .from('provider_profiles')
      .select('profile_id')
      .eq('id', conversationProviderId)
      .single();

    const providerProfileId = providerProfile?.profile_id;

    // ---- Determine recipient ----
    // Sender is customer → recipient is provider (profile_id)
    // Sender is provider (profile_id → auth.id) → recipient is customer (profile_id = auth.id)
    let recipientProfileId: string | null = null;
    let senderName = 'Bir kullanıcı';

    const { data: senderProfile } = await serviceClient
      .from('profiles')
      .select('full_name')
      .eq('id', senderId)
      .single();
    senderName = senderProfile?.full_name?.trim() || senderName;

    if (senderId === conversationCustomerId) {
      // Customer sent → notify provider
      recipientProfileId = providerProfileId;
    } else if (senderId === providerProfileId) {
      // Provider sent → notify customer
      recipientProfileId = conversationCustomerId;
    } else {
      console.warn(`Sender ${senderId} not found as conversation participant in ${conversationId}`);
      return new Response(
        JSON.stringify({ error: 'Sender is not a conversation participant' }),
        { status: 403, headers: { 'Content-Type': 'application/json' } },
      );
    }

    if (!recipientProfileId) {
      console.error(`Could not resolve recipient for conversation ${conversationId}`);
      return new Response(
        JSON.stringify({ error: 'Could not resolve recipient' }),
        { status: 500, headers: { 'Content-Type': 'application/json' } },
      );
    }

    // Don't notify self (shouldn't happen, but guard against it)
    if (recipientProfileId === senderId) {
      return new Response(
        JSON.stringify({ success: true, push_sent: false, reason: 'self_message' }),
        { headers: { 'Content-Type': 'application/json' } },
      );
    }

    const { data: recipientProfile } = await serviceClient
      .from('profiles')
      .select('preferred_language')
      .eq('id', recipientProfileId)
      .maybeSingle();
    const recipientLanguage = normalizeLanguage(recipientProfile?.preferred_language);

    if (senderName === 'Bir kullanıcı') {
      senderName = copy(recipientLanguage, 'Bir kullanıcı', 'A user');
    }

    const notificationTitle = copy(
      recipientLanguage,
      'Yeni Mesaj',
      'New Message',
    );
    const notificationBody = messageText?.trim()
      ? `${senderName}: ${messageText.trim()}`
      : copy(
        recipientLanguage,
        `${senderName} size bir görsel gönderdi`,
        `${senderName} sent you an image`,
      );

    // ---- 1. Insert in-app notification record ----
    const { error: insertError } = await serviceClient
      .from('notifications')
      .insert({
        profile_id: recipientProfileId,
        title: notificationTitle,
        body: notificationBody,
        data: {
          type: 'message',
          conversation_id: conversationId,
          message_id: messageId,
        },
      });

    if (insertError) {
      console.error(`Failed to insert in-app notification: ${insertError.message}`);
      // Non-fatal: continue to push if possible
    }

    // ---- 2. Fetch recipient FCM tokens ----
    const { data: tokens } = await serviceClient
      .from('notification_tokens')
      .select('fcm_token, platform')
      .eq('profile_id', recipientProfileId);

    if (!tokens || tokens.length === 0) {
      return new Response(
        JSON.stringify({ success: true, push_sent: false, reason: 'no_tokens' }),
        { headers: { 'Content-Type': 'application/json' } },
      );
    }

    // ---- 3. FCM Push Delivery (HTTP v1) ----
    if (!fcmProjectId) {
      console.warn('FCM_PROJECT_ID not configured — push skipped');
      return new Response(
        JSON.stringify({ success: true, push_sent: false, reason: 'no_fcm_credentials' }),
        { headers: { 'Content-Type': 'application/json' } },
      );
    }

    const v1Token = await getV1AccessToken();
    if (!v1Token) {
      console.warn('Failed to obtain FCM v1 access token — push skipped');
      return new Response(
        JSON.stringify({ success: true, push_sent: false, reason: 'v1_token_failed' }),
        { headers: { 'Content-Type': 'application/json' } },
      );
    }

    const v1Url = `https://fcm.googleapis.com/v1/projects/${fcmProjectId}/messages:send`;
    let sentCount = 0;
    const fcmData = stringifyFcmData({
      type: 'message',
      conversation_id: conversationId,
      message_id: messageId,
    });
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
                title: notificationTitle,
                body: notificationBody,
              },
              data: fcmData,
              android: {
                priority: 'HIGH',
                notification: {
                  channel_id: 'servio_messages',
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
                      title: notificationTitle,
                      body: notificationBody,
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
            await serviceClient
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
        push_sent: sentCount > 0,
        tokens_sent: sentCount,
        tokens_failed: failedSends.length,
        failures: failedSends.slice(0, 5),
      }),
      { headers: { 'Content-Type': 'application/json' } },
    );
  } catch (error) {
    console.error(`send-message-notification error: ${(error as Error).message}`);
    // Never block the message insert flow — return success even on error
    return new Response(
      JSON.stringify({ success: false, error: (error as Error).message }),
      { status: 200, headers: { 'Content-Type': 'application/json' } },
    );
  }
});
