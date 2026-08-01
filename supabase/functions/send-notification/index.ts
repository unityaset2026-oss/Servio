import { createClient } from 'https://esm.sh/@supabase/supabase-js@2';
import { serve } from 'https://deno.land/std@0.168.0/http/server.ts';

const supabaseUrl = Deno.env.get('SUPABASE_URL')!;
const supabaseServiceKey = Deno.env.get('SUPABASE_SERVICE_ROLE_KEY')!;
const supabaseAnonKey = Deno.env.get('SUPABASE_ANON_KEY')!;
const fcmProjectId = Deno.env.get('FCM_PROJECT_ID');
const fcmServiceAccountJson = Deno.env.get('FCM_SERVICE_ACCOUNT_JSON');

const serviceClient = createClient(supabaseUrl, supabaseServiceKey);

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

interface NotificationRequest {
  recipient_profile_id: string;
  title: string;
  body: string;
  data?: {
    type: string;
    conversation_id?: string;
    message_id?: string;
    job_id?: string;
    offer_id?: string;
    appointment_id?: string;
    [key: string]: unknown;
  };
}

type AppLanguage = 'tr' | 'en';

function normalizeLanguage(value: unknown): AppLanguage {
  return value === 'en' ? 'en' : 'tr';
}

async function getRecipientLanguage(profileId: string): Promise<AppLanguage> {
  const { data } = await serviceClient
    .from('profiles')
    .select('preferred_language')
    .eq('id', profileId)
    .maybeSingle();

  return normalizeLanguage(data?.preferred_language);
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

function copy(
  language: AppLanguage,
  tr: string,
  en: string,
): string {
  return language === 'en' ? en : tr;
}

function statusNotificationLabel(
  status: string,
  language: AppLanguage,
): string {
  const labels: Record<string, { tr: string; en: string }> = {
    scheduled: { tr: 'planlandı', en: 'scheduled' },
    provider_en_route: { tr: 'yola çıktı', en: 'provider is en route' },
    in_progress: { tr: 'devam ediyor', en: 'in progress' },
    completed: { tr: 'tamamlandı', en: 'completed' },
    cancelled: { tr: 'iptal edildi', en: 'cancelled' },
  };
  const label = labels[status];
  if (!label) return status || copy(language, 'güncellendi', 'updated');
  return language === 'en' ? label.en : label.tr;
}

function getJwtRole(authHeader: string): string | null {
  const token = authHeader.replace(/^Bearer\s+/i, '');
  const parts = token.split('.');
  if (parts.length < 2) return null;

  try {
    const payload = JSON.parse(atob(parts[1].replace(/-/g, '+').replace(/_/g, '/')));
    return typeof payload.role === 'string' ? payload.role : null;
  } catch (_) {
    return null;
  }
}

function isServiceRoleRequest(authHeader: string): boolean {
  if (getJwtRole(authHeader) === 'service_role') return true;

  const token = authHeader.replace(/^Bearer\s+/i, '');
  return token === supabaseServiceKey;
}

serve(async (req: Request) => {
  try {
    // ---- Auth check ----
    const authHeader = req.headers.get('Authorization');
    if (!authHeader) {
      return new Response(
        JSON.stringify({ error: 'Missing authorization header' }),
        { status: 401, headers: { 'Content-Type': 'application/json' } },
      );
    }

    const payload: NotificationRequest = await req.json();
    const eventType = payload.data?.type;
    const userSupabase = createClient(supabaseUrl, supabaseAnonKey, {
      global: { headers: { Authorization: authHeader } },
    });

    // Admin/server-side events (provider_approved etc.) use service_role key
    // and are forwarded directly without user auth checks.
    const isAdminEvent = eventType && [
      'provider_approved',
      'provider_rejected',
      'provider_revision_requested',
    ].includes(eventType);

    let callerId: string | null = null;

    if (isAdminEvent) {
      if (!isServiceRoleRequest(authHeader)) {
        return new Response(
          JSON.stringify({ error: 'Invalid admin authentication' }),
          { status: 401, headers: { 'Content-Type': 'application/json' } },
        );
      }
    } else {
      const { data: { user } } = await userSupabase.auth.getUser();
      if (!user) {
        return new Response(
          JSON.stringify({ error: 'Invalid authentication' }),
          { status: 401, headers: { 'Content-Type': 'application/json' } },
        );
      }
      callerId = user.id;
    }

    // Validate required fields
    if (!payload.recipient_profile_id || !payload.title || !payload.body) {
      return new Response(
        JSON.stringify({ error: 'recipient_profile_id, title, and body are required' }),
        { status: 400, headers: { 'Content-Type': 'application/json' } },
      );
    }
    const recipientLanguage = await getRecipientLanguage(payload.recipient_profile_id);

    // ---- Event-based authorization ----

    if (isAdminEvent) {
      // Admin events are already authorized — skip event-specific checks
    } else {

    switch (eventType) {
      case 'message': {
        if (!payload.data?.conversation_id) {
          return new Response(
            JSON.stringify({ error: 'conversation_id required for message notification' }),
            { status: 400, headers: { 'Content-Type': 'application/json' } },
          );
        }
        const { data: conv, error: convErr } = await userSupabase
          .from('conversations')
          .select('customer_id, provider_id')
          .eq('id', payload.data!.conversation_id)
          .single();
        if (convErr || !conv) {
          return new Response(
            JSON.stringify({ error: 'Conversation not found' }),
            { status: 403, headers: { 'Content-Type': 'application/json' } },
          );
        }
        const { data: pp } = await userSupabase
          .from('provider_profiles')
          .select('profile_id')
          .eq('id', conv.provider_id)
          .single();
        const providerProfileId = pp?.profile_id;
        if (callerId !== conv.customer_id && callerId !== providerProfileId) {
          return new Response(
            JSON.stringify({ error: 'Not a conversation participant' }),
            { status: 403, headers: { 'Content-Type': 'application/json' } },
          );
        }
        // Expected recipient is the other participant
        const expectedRecipient = callerId === conv.customer_id
          ? providerProfileId
          : conv.customer_id;
        if (payload.recipient_profile_id !== expectedRecipient) {
          return new Response(
            JSON.stringify({ error: 'recipient_profile_id does not match expected recipient' }),
            { status: 403, headers: { 'Content-Type': 'application/json' } },
          );
        }
        // Verify a real message exists from this caller in this conversation
        if (!payload.data?.message_id) {
          return new Response(
            JSON.stringify({ error: 'message_id required for message notification' }),
            { status: 400, headers: { 'Content-Type': 'application/json' } },
          );
        }
        const { data: msg, error: msgErr } = await userSupabase
          .from('messages')
          .select('sender_id, conversation_id')
          .eq('id', payload.data!.message_id)
          .single();
        if (msgErr || !msg) {
          return new Response(
            JSON.stringify({ error: 'Message not found' }),
            { status: 403, headers: { 'Content-Type': 'application/json' } },
          );
        }
        if (msg.sender_id !== callerId) {
          return new Response(
            JSON.stringify({ error: 'Message was not sent by caller' }),
            { status: 403, headers: { 'Content-Type': 'application/json' } },
          );
        }
        if (msg.conversation_id !== payload.data!.conversation_id) {
          return new Response(
            JSON.stringify({ error: 'Message does not belong to this conversation' }),
            { status: 403, headers: { 'Content-Type': 'application/json' } },
          );
        }

        const { data: senderProfile } = await userSupabase
          .from('profiles')
          .select('full_name')
          .eq('id', callerId)
          .single();
        const senderName = senderProfile?.full_name?.trim() ||
          copy(recipientLanguage, 'Bir kullanıcı', 'A user');

        const notificationBody = msg.sender_id === callerId
          ? (payload.body?.trim()
            ? `${senderName}: ${payload.body.trim()}`
            : copy(
              recipientLanguage,
              `${senderName} size bir görsel gönderdi`,
              `${senderName} sent you an image`,
            ))
          : payload.body;

        payload.title = copy(recipientLanguage, 'Yeni Mesaj', 'New Message');
        payload.body = notificationBody;
        payload.data = {
          ...payload.data,
          sender_name: senderName,
        };
        break;
      }
      case 'offer_created': {
        // Caller is the provider creating the offer — must not be the job owner
        if (!payload.data?.job_id) {
          return new Response(
            JSON.stringify({ error: 'job_id required for offer_created' }),
            { status: 400, headers: { 'Content-Type': 'application/json' } },
          );
        }
        const { data: job } = await userSupabase
          .from('jobs')
          .select('customer_id')
          .eq('id', payload.data!.job_id)
          .single();
        if (!job) {
          return new Response(
            JSON.stringify({ error: 'Job not found' }),
            { status: 403, headers: { 'Content-Type': 'application/json' } },
          );
        }
        if (callerId === job.customer_id) {
          return new Response(
            JSON.stringify({ error: 'Cannot notify yourself for your own job' }),
            { status: 403, headers: { 'Content-Type': 'application/json' } },
          );
        }
        // Expected recipient is the job owner
        if (payload.recipient_profile_id !== job.customer_id) {
          return new Response(
            JSON.stringify({ error: 'recipient_profile_id does not match expected recipient' }),
            { status: 403, headers: { 'Content-Type': 'application/json' } },
          );
        }
        // Verify the offer exists, belongs to this job, and was created by the caller
        if (!payload.data?.offer_id) {
          return new Response(
            JSON.stringify({ error: 'offer_id required for offer_created notification' }),
            { status: 400, headers: { 'Content-Type': 'application/json' } },
          );
        }
        const { data: offerForJob, error: offerErr } = await userSupabase
          .from('offers')
          .select('provider_id, job_id')
          .eq('id', payload.data!.offer_id)
          .single();
        if (offerErr || !offerForJob) {
          return new Response(
            JSON.stringify({ error: 'Offer not found' }),
            { status: 403, headers: { 'Content-Type': 'application/json' } },
          );
        }
        if (offerForJob.job_id !== payload.data!.job_id) {
          return new Response(
            JSON.stringify({ error: 'Offer does not belong to this job' }),
            { status: 403, headers: { 'Content-Type': 'application/json' } },
          );
        }
        const { data: offerCreatorPp } = await userSupabase
          .from('provider_profiles')
          .select('profile_id')
          .eq('id', offerForJob.provider_id)
          .single();
        if (!offerCreatorPp || callerId !== offerCreatorPp.profile_id) {
          return new Response(
            JSON.stringify({ error: 'Caller is not the provider who created this offer' }),
            { status: 403, headers: { 'Content-Type': 'application/json' } },
          );
        }
        payload.title = copy(recipientLanguage, 'Yeni Teklif', 'New Offer');
        payload.body = copy(
          recipientLanguage,
          'Talebiniz için yeni bir teklif aldınız.',
          'You received a new offer for your request.',
        );
        break;
      }
      case 'offer_accepted': {
        // Caller must be the job's customer who accepted the offer
        if (!payload.data?.offer_id) {
          return new Response(
            JSON.stringify({ error: 'offer_id required for offer_accepted' }),
            { status: 400, headers: { 'Content-Type': 'application/json' } },
          );
        }
        const { data: offer } = await userSupabase
          .from('offers')
          .select('provider_id, job:jobs!offers_job_id_fkey(customer_id)')
          .eq('id', payload.data!.offer_id)
          .single();
        if (!offer) {
          return new Response(
            JSON.stringify({ error: 'Offer not found' }),
            { status: 403, headers: { 'Content-Type': 'application/json' } },
          );
        }
        const jobCustomerId = offer?.job?.customer_id;
        if (callerId !== jobCustomerId) {
          return new Response(
            JSON.stringify({ error: 'Not authorized — only the job owner can accept offers' }),
            { status: 403, headers: { 'Content-Type': 'application/json' } },
          );
        }
        // Expected recipient is the offer's provider's profile_id
        const { data: offerPp } = await userSupabase
          .from('provider_profiles')
          .select('profile_id')
          .eq('id', offer.provider_id)
          .single();
        const offerProviderProfileId = offerPp?.profile_id;
        if (payload.recipient_profile_id !== offerProviderProfileId) {
          return new Response(
            JSON.stringify({ error: 'recipient_profile_id does not match expected recipient' }),
            { status: 403, headers: { 'Content-Type': 'application/json' } },
          );
        }
        payload.title = copy(
          recipientLanguage,
          'Teklif Kabul Edildi',
          'Offer Accepted',
        );
        payload.body = copy(
          recipientLanguage,
          'Teklifiniz müşteri tarafından kabul edildi.',
          'Your offer was accepted by the customer.',
        );
        break;
      }
      case 'appointment_created':
      case 'appointment_updated': {
        if (!payload.data?.appointment_id) {
          return new Response(
            JSON.stringify({ error: 'appointment_id required' }),
            { status: 400, headers: { 'Content-Type': 'application/json' } },
          );
        }
        const { data: appt, error: apptErr } = await userSupabase
          .from('appointments')
          .select('customer_id, provider_id')
          .eq('id', payload.data!.appointment_id)
          .single();
        if (apptErr || !appt) {
          return new Response(
            JSON.stringify({ error: 'Appointment not found' }),
            { status: 403, headers: { 'Content-Type': 'application/json' } },
          );
        }
        const { data: apptPp } = await userSupabase
          .from('provider_profiles')
          .select('profile_id')
          .eq('id', appt.provider_id)
          .single();
        const apptProviderProfileId = apptPp?.profile_id;
        if (callerId !== appt.customer_id && callerId !== apptProviderProfileId) {
          return new Response(
            JSON.stringify({ error: 'Not an appointment participant' }),
            { status: 403, headers: { 'Content-Type': 'application/json' } },
          );
        }
        // Validate recipient
        let apptExpectedRecipient: string | undefined;
        if (eventType === 'appointment_created') {
          // When appointment is created, recipient is the provider
          apptExpectedRecipient = apptProviderProfileId;
        } else {
          // When appointment is updated, recipient is the OTHER participant
          apptExpectedRecipient = callerId === appt.customer_id
            ? apptProviderProfileId
            : appt.customer_id;
        }
        if (payload.recipient_profile_id !== apptExpectedRecipient) {
          return new Response(
            JSON.stringify({ error: 'recipient_profile_id does not match expected recipient' }),
            { status: 403, headers: { 'Content-Type': 'application/json' } },
          );
        }
        if (eventType === 'appointment_created') {
          payload.title = copy(recipientLanguage, 'Yeni Randevu', 'New Appointment');
          payload.body = copy(
            recipientLanguage,
            'Yeni bir randevu oluşturuldu.',
            'A new appointment has been created.',
          );
        } else {
          const status = typeof payload.data?.status === 'string'
            ? payload.data.status
            : 'güncellendi';
          payload.title = copy(
            recipientLanguage,
            'Randevu Güncellendi',
            'Appointment Updated',
          );
          payload.body = copy(
            recipientLanguage,
            `Randevu durumu "${statusNotificationLabel(status, recipientLanguage)}" olarak güncellendi.`,
            `Your appointment status was updated to "${statusNotificationLabel(status, recipientLanguage)}".`,
          );
        }
        break;
      }
      default:
        // Unknown event types — deny
        return new Response(
          JSON.stringify({ error: `Unknown notification type: ${eventType}` }),
          { status: 400, headers: { 'Content-Type': 'application/json' } },
        );
    }

    } // End of non-admin event switch

    // 1. Insert in-app notification record
    const { error: insertError } = await serviceClient
      .from('notifications')
      .insert({
        profile_id: payload.recipient_profile_id,
        title: payload.title,
        body: payload.body,
        data: payload.data ?? {},
      });

    if (insertError) {
      return new Response(
        JSON.stringify({ error: insertError.message }),
        { status: 500, headers: { 'Content-Type': 'application/json' } },
      );
    }

    // 2. Fetch recipient FCM tokens
    const { data: tokens } = await serviceClient
      .from('notification_tokens')
      .select('fcm_token, platform')
      .eq('profile_id', payload.recipient_profile_id);

    if (!tokens || tokens.length === 0) {
      return new Response(
        JSON.stringify({ success: true, push_sent: false, reason: 'no_tokens' }),
        { headers: { 'Content-Type': 'application/json' } },
      );
    }

    // ---- 3. FCM Push Delivery (HTTP v1 only) ----
    let sentCount = 0;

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
    const fcmData = stringifyFcmData(payload.data);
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
                title: payload.title,
                body: payload.body,
              },
              data: fcmData,
              android: {
                priority: 'HIGH',
                notification: {
                  channel_id: 'servio_general',
                  icon: 'ic_notification',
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
                      title: payload.title,
                      body: payload.body,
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
    return new Response(
      JSON.stringify({ error: (error as Error).message }),
      { status: 500, headers: { 'Content-Type': 'application/json' } },
    );
  }
});
