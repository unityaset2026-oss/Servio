import { createClient } from 'https://esm.sh/@supabase/supabase-js@2';
import { serve } from 'https://deno.land/std@0.168.0/http/server.ts';

const supabaseUrl = Deno.env.get('SUPABASE_URL')!;
const supabaseServiceKey = Deno.env.get('SUPABASE_SERVICE_ROLE_KEY')!;
const supabaseAnonKey = Deno.env.get('SUPABASE_ANON_KEY')!;
const fcmServerKey = Deno.env.get('FCM_SERVER_KEY')!;

const serviceClient = createClient(supabaseUrl, supabaseServiceKey);

interface NotificationRequest {
  recipient_profile_id: string;
  title: string;
  body: string;
  data?: {
    type: string;
    conversation_id?: string;
    job_id?: string;
    offer_id?: string;
    appointment_id?: string;
  };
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

    const userSupabase = createClient(supabaseUrl, supabaseAnonKey, {
      global: { headers: { Authorization: authHeader } },
    });
    const { data: { user } } = await userSupabase.auth.getUser();
    if (!user) {
      return new Response(
        JSON.stringify({ error: 'Invalid authentication' }),
        { status: 401, headers: { 'Content-Type': 'application/json' } },
      );
    }

    const callerId = user.id;
    const payload: NotificationRequest = await req.json();

    // Validate required fields
    if (!payload.recipient_profile_id || !payload.title || !payload.body) {
      return new Response(
        JSON.stringify({ error: 'recipient_profile_id, title, and body are required' }),
        { status: 400, headers: { 'Content-Type': 'application/json' } },
      );
    }

    // ---- Event-based authorization ----
    const eventType = payload.data?.type;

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
        break;
      }
      case 'offer_created': {
        // Caller is the provider creating the offer — must not be the job owner
        if (!payload.data?.job_id) break;
        const { data: job } = await userSupabase
          .from('jobs')
          .select('customer_id')
          .eq('id', payload.data!.job_id)
          .single();
        if (job && callerId === job.customer_id) {
          return new Response(
            JSON.stringify({ error: 'Cannot notify yourself for your own job' }),
            { status: 403, headers: { 'Content-Type': 'application/json' } },
          );
        }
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
          .select('job:jobs!offers_job_id_fkey(customer_id)')
          .eq('id', payload.data!.offer_id)
          .single();
        const jobCustomerId = offer?.job?.customer_id;
        if (callerId !== jobCustomerId) {
          return new Response(
            JSON.stringify({ error: 'Not authorized — only the job owner can accept offers' }),
            { status: 403, headers: { 'Content-Type': 'application/json' } },
          );
        }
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
        break;
      }
      default:
        // Unknown event types — deny
        return new Response(
          JSON.stringify({ error: `Unknown notification type: ${eventType}` }),
          { status: 400, headers: { 'Content-Type': 'application/json' } },
        );
    }

    // ---- Authorized — proceed with service_role client ----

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

    // 3. Send FCM push (Firebase Cloud Messaging HTTP v1 / legacy)
    if (!fcmServerKey) {
      console.warn('FCM_SERVER_KEY not configured — push skipped');
      return new Response(
        JSON.stringify({ success: true, push_sent: false, reason: 'no_fcm_key' }),
        { headers: { 'Content-Type': 'application/json' } },
      );
    }

    let sentCount = 0;
    for (const token of tokens) {
      try {
        const fcmResponse = await fetch(
          'https://fcm.googleapis.com/fcm/send',
          {
            method: 'POST',
            headers: {
              'Content-Type': 'application/json',
              Authorization: `key=${fcmServerKey}`,
            },
            body: JSON.stringify({
              to: token.fcm_token,
              notification: {
                title: payload.title,
                body: payload.body,
              },
              data: payload.data ?? {},
            }),
          },
        );

        if (fcmResponse.ok) {
          sentCount++;
        } else {
          console.warn(
            `FCM send failed for token ${token.fcm_token.substring(0, 8)}...: ${fcmResponse.status}`,
          );
        }
      } catch (e) {
        console.warn(`FCM send error: ${(e as Error).message}`);
      }
    }

    return new Response(
      JSON.stringify({ success: true, push_sent: sentCount > 0, tokens_sent: sentCount }),
      { headers: { 'Content-Type': 'application/json' } },
    );
  } catch (error) {
    return new Response(
      JSON.stringify({ error: (error as Error).message }),
      { status: 500, headers: { 'Content-Type': 'application/json' } },
    );
  }
});
