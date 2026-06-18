import { createClient } from 'https://esm.sh/@supabase/supabase-js@2';
import { serve } from 'https://deno.land/std@0.168.0/http/server.ts';

const supabaseUrl = Deno.env.get('SUPABASE_URL')!;
const supabaseServiceKey = Deno.env.get('SUPABASE_SERVICE_ROLE_KEY')!;
const fcmServerKey = Deno.env.get('FCM_SERVER_KEY')!;

const supabase = createClient(supabaseUrl, supabaseServiceKey);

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

      if (!profile) continue;

      // Tier 1: City pre-filter.
      if (
        job.city &&
        profile.city &&
        job.city.toLowerCase() !== profile.city.toLowerCase()
      ) {
        continue;
      }

      // Tier 2: Precise Haversine distance check.
      if (job.latitude != null && job.longitude != null &&
          profile.latitude != null && profile.longitude != null) {
        const distance = haversineKm(
          job.latitude, job.longitude,
          profile.latitude, profile.longitude,
        );
        const maxRadius = provider.emergency_radius_km ?? 10;
        if (distance > maxRadius) {
          // Provider is outside the acceptable radius — skip.
          continue;
        }
      } else if (!profile.city) {
        // No coordinate data and no city match — cannot verify proximity.
        continue;
      }

      // Get FCM tokens for the provider.
      const { data: tokens } = await supabase
        .from('notification_tokens')
        .select('fcm_token, platform')
        .eq('profile_id', provider.profile_id);

      if (!tokens || tokens.length === 0) continue;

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

      // Send FCM push notification to each token.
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
              title: 'Acil Çağrı',
              body: `${customerName} acil servis çağrısı yaptı: ${job.title}`,
            },
            data: {
              type: 'emergency_call',
              job_id: job.id,
              category_id: job.category_id,
            },
          }),
        });
      }

      notifiedCount++;
    }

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
