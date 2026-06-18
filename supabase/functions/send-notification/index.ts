import { createClient } from 'https://esm.sh/@supabase/supabase-js@2';
import { serve } from 'https://deno.land/std@0.168.0/http/server.ts';

const supabaseUrl = Deno.env.get('SUPABASE_URL')!;
const supabaseServiceKey = Deno.env.get('SUPABASE_SERVICE_ROLE_KEY')!;
const fcmServerKey = Deno.env.get('FCM_SERVER_KEY')!;

const supabase = createClient(supabaseUrl, supabaseServiceKey);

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
    const payload: NotificationRequest = await req.json();

    // Validate required fields
    if (!payload.recipient_profile_id || !payload.title || !payload.body) {
      return new Response(
        JSON.stringify({ error: 'recipient_profile_id, title, and body are required' }),
        { status: 400, headers: { 'Content-Type': 'application/json' } },
      );
    }

    // 1. Insert in-app notification record
    const { error: insertError } = await supabase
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
    const { data: tokens } = await supabase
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
        console.warn(`FCM send error: ${e.message}`);
      }
    }

    return new Response(
      JSON.stringify({ success: true, push_sent: sentCount > 0, tokens_sent: sentCount }),
      { headers: { 'Content-Type': 'application/json' } },
    );
  } catch (error) {
    return new Response(
      JSON.stringify({ error: error.message }),
      { status: 500, headers: { 'Content-Type': 'application/json' } },
    );
  }
});
