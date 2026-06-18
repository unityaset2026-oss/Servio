import { createClient } from 'https://esm.sh/@supabase/supabase-js@2';
import { serve } from 'https://deno.land/std@0.168.0/http/server.ts';

const supabaseUrl = Deno.env.get('SUPABASE_URL')!;
const supabaseServiceKey = Deno.env.get('SUPABASE_SERVICE_ROLE_KEY')!;
const fcmServerKey = Deno.env.get('FCM_SERVER_KEY')!;

const supabase = createClient(supabaseUrl, supabaseServiceKey);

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

    // 5. Send FCM push notification.
    for (const token of tokens) {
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
