# Supabase Edge Functions

Supabase Edge Functions, Deno runtime üzerinde çalışan serverless fonksiyonlardır. Bildirim gönderimi, webhook işleme, ödeme entegrasyonu, acil servis dispatch, canlı konum güvenliği ve Cloudflare R2 signed URL üretimi gibi işlemler için kullanılır.

---

## 1. Yeni Mesajda Push Notification Gönderme

```typescript
// supabase/functions/send-message-notification/index.ts
import { createClient } from 'https://esm.sh/@supabase/supabase-js@2';
import { serve } from 'https://deno.land/std@0.168.0/http/server.ts';

const supabaseUrl = Deno.env.get('SUPABASE_URL')!;
const supabaseServiceKey = Deno.env.get('SUPABASE_SERVICE_ROLE_KEY')!;

const supabase = createClient(supabaseUrl, supabaseServiceKey);

interface MessagePayload {
  record: {
    id: string;
    conversation_id: string;
    sender_id: string;
    text: string;
    image_url: string | null;
    created_at: string;
  };
}

serve(async (req: Request) => {
  try {
    const payload: MessagePayload = await req.json();
    const { conversation_id, sender_id, text } = payload.record;

    // 1. Konuşma detaylarını al (alıcıyı bulmak için)
    const { data: conversation } = await supabase
      .from('conversations')
      .select('customer_id, provider_id, job_id')
      .eq('id', conversation_id)
      .single();

    if (!conversation) {
      return new Response('Conversation not found', { status: 404 });
    }

    // 2. Alıcıyı belirle (gönderenin kimliğine göre)
    const recipientId = conversation.customer_id === sender_id
      ? (await supabase
          .from('provider_profiles')
          .select('profile_id')
          .eq('id', conversation.provider_id)
          .single()
        ).data?.profile_id
      : conversation.customer_id;

    if (!recipientId) {
      return new Response('Recipient not found', { status: 404 });
    }

    // 3. Gönderenin adını al
    const { data: sender } = await supabase
      .from('profiles')
      .select('full_name')
      .eq('id', sender_id)
      .single();

    const senderName = sender?.full_name ?? 'Yeni mesaj';

    // 4. Bildirimi notifications tablosuna kaydet
    const notificationBody = text
      ? text.substring(0, 100)
      : 'Görsel gönderdi';

    await supabase.from('notifications').insert({
      profile_id: recipientId,
      title: senderName,
      body: notificationBody,
      data: {
        type: 'new_message',
        conversation_id: conversation_id,
        sender_id: sender_id,
      },
    });

    // 5. Alıcının FCM token'larını al
    const { data: tokens } = await supabase
      .from('notification_tokens')
      .select('fcm_token, platform')
      .eq('profile_id', recipientId);

    if (!tokens || tokens.length === 0) {
      return new Response('No FCM tokens found', { status: 200 });
    }

    // 6. FCM ile push notification gönder
    const fcmServerKey = Deno.env.get('FCM_SERVER_KEY')!;

    for (const token of tokens) {
      const message = {
        to: token.fcm_token,
        notification: {
          title: senderName,
          body: notificationBody,
        },
        data: {
          type: 'new_message',
          conversation_id: conversation_id,
          sender_id: sender_id,
        },
      };

      await fetch('https://fcm.googleapis.com/fcm/send', {
        method: 'POST',
        headers: {
          'Content-Type': 'application/json',
          'Authorization': `key=${fcmServerKey}`,
        },
        body: JSON.stringify(message),
      });
    }

    return new Response(JSON.stringify({ success: true }), {
      headers: { 'Content-Type': 'application/json' },
    });
  } catch (error) {
    console.error('Error:', error);
    return new Response(JSON.stringify({ error: error.message }), {
      status: 500,
      headers: { 'Content-Type': 'application/json' },
    });
  }
});
```

## 2. Yeni Teklifte Bildirim

```typescript
// supabase/functions/send-offer-notification/index.ts
import { createClient } from 'https://esm.sh/@supabase/supabase-js@2';
import { serve } from 'https://deno.land/std@0.168.0/http/server.ts';

const supabaseUrl = Deno.env.get('SUPABASE_URL')!;
const supabaseServiceKey = Deno.env.get('SUPABASE_SERVICE_ROLE_KEY')!;

const supabase = createClient(supabaseUrl, supabaseServiceKey);
const fcmServerKey = Deno.env.get('FCM_SERVER_KEY')!;

interface OfferPayload {
  record: {
    id: string;
    job_id: string;
    provider_id: string;
    price: number;
    description: string;
  };
}

serve(async (req: Request) => {
  try {
    const payload: OfferPayload = await req.json();

    // 1. Talebi ve müşteriyi bul
    const { data: job } = await supabase
      .from('jobs')
      .select('id, title, customer_id')
      .eq('id', payload.record.job_id)
      .single();

    if (!job) {
      return new Response('Job not found', { status: 404 });
    }

    // 2. Hizmet verenin adını al
    const { data: provider } = await supabase
      .from('provider_profiles')
      .select('title, profile_id')
      .eq('id', payload.record.provider_id)
      .single();

    const { data: profile } = await supabase
      .from('profiles')
      .select('full_name')
      .eq('id', provider?.profile_id)
      .single();

    const providerName = profile?.full_name ?? 'Bir hizmet veren';

    // 3. Bildirimi kaydet
    await supabase.from('notifications').insert({
      profile_id: job.customer_id,
      title: 'Yeni Teklif',
      body: `${providerName}, "${job.title}" talebine ${payload.record.price} TL teklif verdi.`,
      data: {
        type: 'new_offer',
        job_id: job.id,
        offer_id: payload.record.id,
      },
    });

    // 4. Müşteri FCM token'larını al
    const { data: tokens } = await supabase
      .from('notification_tokens')
      .select('fcm_token')
      .eq('profile_id', job.customer_id);

    // 5. Push bildirim gönder
    for (const token of tokens ?? []) {
      await fetch('https://fcm.googleapis.com/fcm/send', {
        method: 'POST',
        headers: {
          'Content-Type': 'application/json',
          'Authorization': `key=${fcmServerKey}`,
        },
        body: JSON.stringify({
          to: token.fcm_token,
          notification: {
            title: 'Yeni Teklif',
            body: `${providerName}, "${job.title}" talebine ${payload.record.price} TL teklif verdi.`,
          },
          data: {
            type: 'new_offer',
            job_id: job.id,
            offer_id: payload.record.id,
          },
        }),
      });
    }

    // 6. Talep durumunu "offered" olarak güncelle
    await supabase
      .from('jobs')
      .update({ status: 'offered' })
      .eq('id', job.id)
      .eq('status', 'pending');

    return new Response(JSON.stringify({ success: true }), {
      headers: { 'Content-Type': 'application/json' },
    });
  } catch (error) {
    console.error('Error:', error);
    return new Response(JSON.stringify({ error: error.message }), {
      status: 500,
      headers: { 'Content-Type': 'application/json' },
    });
  }
});
```

## 3. Teklif Onaylandığında Bildirim

```typescript
// supabase/functions/send-offer-accepted-notification/index.ts
import { createClient } from 'https://esm.sh/@supabase/supabase-js@2';
import { serve } from 'https://deno.land/std@0.168.0/http/server.ts';

const supabaseUrl = Deno.env.get('SUPABASE_URL')!;
const supabaseServiceKey = Deno.env.get('SUPABASE_SERVICE_ROLE_KEY')!;

const supabase = createClient(supabaseUrl, supabaseServiceKey);
const fcmServerKey = Deno.env.get('FCM_SERVER_KEY')!;

interface OfferPayload {
  record: {
    id: string;
    job_id: string;
    provider_id: string;
    status: string;
  };
  old_record: {
    status: string;
  };
}

serve(async (req: Request) => {
  try {
    const payload: OfferPayload = await req.json();

    // Sadece pending → accepted geçişinde tetikle
    if (payload.old_record.status !== 'pending' || payload.record.status !== 'accepted') {
      return new Response('No notification needed', { status: 200 });
    }

    // 1. Hizmet verenin profil bilgisi
    const { data: providerProfile } = await supabase
      .from('provider_profiles')
      .select('profile_id')
      .eq('id', payload.record.provider_id)
      .single();

    if (!providerProfile) {
      return new Response('Provider not found', { status: 404 });
    }

    // 2. Talep bilgisi
    const { data: job } = await supabase
      .from('jobs')
      .select('title')
      .eq('id', payload.record.job_id)
      .single();

    // 3. Bildirimi kaydet
    await supabase.from('notifications').insert({
      profile_id: providerProfile.profile_id,
      title: 'Teklifiniz Onaylandı',
      body: `"${job?.title}" talebine verdiğiniz teklif kabul edildi.`,
      data: {
        type: 'offer_accepted',
        job_id: payload.record.job_id,
        offer_id: payload.record.id,
      },
    });

    // 4. Push bildirim gönder
    const { data: tokens } = await supabase
      .from('notification_tokens')
      .select('fcm_token')
      .eq('profile_id', providerProfile.profile_id);

    for (const token of tokens ?? []) {
      await fetch('https://fcm.googleapis.com/fcm/send', {
        method: 'POST',
        headers: {
          'Content-Type': 'application/json',
          'Authorization': `key=${fcmServerKey}`,
        },
        body: JSON.stringify({
          to: token.fcm_token,
          notification: {
            title: 'Teklifiniz Onaylandı',
            body: `"${job?.title}" talebine verdiğiniz teklif kabul edildi.`,
          },
          data: {
            type: 'offer_accepted',
            job_id: payload.record.job_id,
            offer_id: payload.record.id,
          },
        }),
      });
    }

    return new Response(JSON.stringify({ success: true }), {
      headers: { 'Content-Type': 'application/json' },
    });
  } catch (error) {
    console.error('Error:', error);
    return new Response(JSON.stringify({ error: error.message }), {
      status: 500,
      headers: { 'Content-Type': 'application/json' },
    });
  }
});
```

## 4. Randevu Hatırlatması (Cron Job)

```typescript
// supabase/functions/send-appointment-reminder/index.ts
import { createClient } from 'https://esm.sh/@supabase/supabase-js@2';
import { serve } from 'https://deno.land/std@0.168.0/http/server.ts';

const supabaseUrl = Deno.env.get('SUPABASE_URL')!;
const supabaseServiceKey = Deno.env.get('SUPABASE_SERVICE_ROLE_KEY')!;

const supabase = createClient(supabaseUrl, supabaseServiceKey);
const fcmServerKey = Deno.env.get('FCM_SERVER_KEY')!;

serve(async (_req: Request) => {
  try {
    // 1 saat sonraki randevuları bul
    const now = new Date();
    const oneHourLater = new Date(now.getTime() + 60 * 60 * 1000);

    const { data: appointments } = await supabase
      .from('appointments')
      .select(`
        id,
        scheduled_at,
        job_id,
        customer_id,
        provider_id,
        jobs!inner(title)
      `)
      .eq('status', 'scheduled')
      .gte('scheduled_at', now.toISOString())
      .lte('scheduled_at', oneHourLater.toISOString());

    if (!appointments || appointments.length === 0) {
      return new Response('No upcoming appointments', { status: 200 });
    }

    for (const apt of appointments) {
      // Hizmet verenin profile_id'sini bul
      const { data: pp } = await supabase
        .from('provider_profiles')
        .select('profile_id')
        .eq('id', apt.provider_id)
        .single();

      const recipientIds = [apt.customer_id, pp?.profile_id].filter(Boolean);

      for (const profileId of recipientIds) {
        // Bildirim kaydet
        await supabase.from('notifications').insert({
          profile_id: profileId,
          title: 'Randevu Hatırlatması',
          body: `"${(apt as any).jobs?.title}" randevunuz 1 saat sonra.`,
          data: {
            type: 'appointment_reminder',
            appointment_id: apt.id,
            job_id: apt.job_id,
          },
        });

        // FCM push gönder
        const { data: tokens } = await supabase
          .from('notification_tokens')
          .select('fcm_token')
          .eq('profile_id', profileId);

        for (const token of tokens ?? []) {
          await fetch('https://fcm.googleapis.com/fcm/send', {
            method: 'POST',
            headers: {
              'Content-Type': 'application/json',
              'Authorization': `key=${fcmServerKey}`,
            },
            body: JSON.stringify({
              to: token.fcm_token,
              notification: {
                title: 'Randevu Hatırlatması',
                body: `"${(apt as any).jobs?.title}" randevunuz 1 saat sonra.`,
              },
              data: {
                type: 'appointment_reminder',
                appointment_id: apt.id,
                job_id: apt.job_id,
              },
            }),
          });
        }
      }
    }

    return new Response(JSON.stringify({
      success: true,
      count: appointments.length,
    }), {
      headers: { 'Content-Type': 'application/json' },
    });
  } catch (error) {
    console.error('Error:', error);
    return new Response(JSON.stringify({ error: error.message }), {
      status: 500,
      headers: { 'Content-Type': 'application/json' },
    });
  }
});
```

---

## Edge Function Dağıtımı

```bash
# Supabase CLI kurulumu (bir kere)
npm install -g supabase

# Giriş
supabase login

# Projeyi linkle
supabase link --project-ref PROJECT_REF

# Fonksiyonları dağıt
supabase functions deploy send-message-notification
supabase functions deploy send-offer-notification
supabase functions deploy send-offer-accepted-notification
supabase functions deploy send-emergency-call-notification
supabase functions deploy send-provider-en-route-notification
supabase functions deploy send-appointment-reminder
supabase functions deploy create-r2-upload-url
supabase functions deploy delete-r2-object
supabase functions deploy r2-public-object --no-verify-jwt
supabase functions deploy resolve-dispute
supabase functions deploy calculate-commission

# Environment variable'ları ayarla
supabase secrets set FCM_SERVER_KEY=AAAA...
supabase secrets set R2_ACCOUNT_ID=...
supabase secrets set R2_ACCESS_KEY_ID=...
supabase secrets set R2_SECRET_ACCESS_KEY=...
supabase secrets set R2_BUCKET_NAME=teknik-servis-media
supabase secrets set R2_PUBLIC_URL=https://media.example.com
```

`R2_PUBLIC_URL` icin `pub-*.r2.dev` yerine Cloudflare custom domain kullanin.
Custom domain verilmezse veya `r2.dev` verilirse, upload fonksiyonu public URL
olarak `r2-public-object` proxy Edge Function adresini dondurur.

---

## Database Webhook Tetikleyicileri

Supabase Dashboard → Database → Webhooks'tan aşağıdaki tetikleyicileri oluştur:

| Tablo | Olay | Edge Function |
|---|---|---|
| messages | INSERT | send-message-notification |
| offers | INSERT | send-offer-notification |
| offers | UPDATE | send-offer-accepted-notification |
| jobs | INSERT (`is_urgent = true`) | send-emergency-call-notification |
| appointments/jobs | UPDATE (`in_progress` veya `provider_en_route`) | send-provider-en-route-notification |
| disputes | UPDATE | resolve-dispute |

## PRD Kaynaklı Ek Fonksiyonlar

| Function | Amaç |
|---|---|
| `send-emergency-call-notification` | Acil servis çağrısında kategori, müsaitlik ve radius bilgisine göre yakındaki hizmet verenleri bulur, bildirim gönderir |
| `send-provider-en-route-notification` | Hizmet veren yola çıktığında müşteriye push notification gönderir |
| `calculate-commission` | Kategori/kullanıcı bazlı aktif komisyon kuralını bulur ve transaction'a snapshot olarak yazar |
| `resolve-dispute` | Admin dispute kararını uygular; gerekiyorsa iade/ödeme aktarımı fonksiyonlarını tetikler |

> Acil servis dispatch ve komisyon hesaplama client tarafında güvenilir kabul edilmez. Bu işlemler service role ile Edge Function/RPC katmanında yapılmalıdır.

Randevu hatırlatması için pg_cron kullanılır:

```sql
-- Her 30 dakikada bir randevu hatırlatması kontrolü
SELECT cron.schedule(
  'appointment-reminder',
  '*/30 * * * *',
  $$
  SELECT net.http_post(
    url := 'https://PROJECT_REF.supabase.co/functions/v1/send-appointment-reminder',
    headers := '{"Content-Type": "application/json", "Authorization": "Bearer SUPABASE_ANON_KEY"}'::jsonb,
    body := '{}'::jsonb
  );
  $$
);
```
