# Netgsm SMS OTP Integration Plan

## Amaç

Servio'da telefon numarası ile OTP girişinde SMS gönderimini Netgsm üzerinden yapmak. Netgsm kullanıcı adı, şifre, gönderici başlığı ve webhook secret bilgileri yalnızca Supabase Edge Function ortamında tutulur; Flutter client bu bilgilere erişmez.

## Uygulanan Mimari

Uygulanan model: Supabase Auth Send SMS Hook + Netgsm Edge Function.

Akış:

1. Flutter client `SupabaseAuthRepository.requestPhoneOtp` ile Supabase Auth `signInWithOtp(phone: ...)` çağırır.
2. Supabase Auth OTP kodunu üretir ve doğrulama/attempt/rate-limit/session yönetimini kendi içinde yapar.
3. Supabase Auth Send SMS Hook, `send-netgsm-otp` Edge Function'ını çağırır.
4. Edge Function hook imzasını doğrular, telefon numarasını Netgsm formatına normalize eder ve OTP mesajını Netgsm OTP SMS endpoint'ine gönderir.
5. Kullanıcı OTP ekranında kodu girer.
6. Flutter client `verifyOTP` ile Supabase Auth doğrulamasını yapar.
7. Doğrulama başarılıysa Supabase session oluşur ve uygulama `AuthRedirector.goAfterAuth` ile doğru ekrana yönlenir.

Bu model özellikle seçildi çünkü mevcut RLS ve router yapısı Supabase Auth session'a bağlı. Custom OTP ve manuel JWT/session üretimi mevcut `auth.uid()` bağımlılıklarını riske atar.

## Netgsm Ön Koşulları

Netgsm tarafında canlı/staging kullanım öncesi şunlar tamamlanmalı:

- API erişimi aktif olmalı.
- SMS/OTP SMS yetkisine sahip API alt kullanıcısı oluşturulmalı.
- OTP SMS hizmet paketi aktif olmalı.
- Gönderici adı tanımlı ve onaylı olmalı.
- Test ve production için ayrı secret seti kullanılmalı.
- IP kısıtlama kullanılacaksa Supabase Edge Function çıkış IP davranışı ayrıca doğrulanmalı.

Kaynaklar:

- Netgsm API dokümanları: https://www.netgsm.com.tr/dokuman/
- Netgsm API hazırlık rehberi: https://bilgibankasi.netgsm.com.tr/entegrasyonlar/api-entegrasyonu-hazirlik-rehberi
- Supabase Send SMS Hook: https://supabase.com/docs/guides/auth/auth-hooks/send-sms-hook

## Backend Kapsamı

### Edge Function

Dosya:

`supabase/functions/send-netgsm-otp/index.ts`

Sorumluluklar:

- `POST` dışındaki methodları reddeder.
- Supabase Auth hook imzasını `SEND_SMS_HOOK_SECRETS` ile doğrular.
- Local test için yalnızca `NETGSM_ALLOW_UNSIGNED_HOOKS=true` olduğunda unsigned hook kabul eder.
- Hook payload içindeki `user.phone` ve `sms.otp` alanlarını validasyonla okur.
- Telefonu Netgsm'in beklediği `90XXXXXXXXXX` formatına normalize eder.
- Netgsm SMS gönderimini `_shared/netgsm.ts` helper'ına bırakır.
- Başarılı/başarısız gönderimleri `sms_delivery_events` tablosuna best-effort loglar.
- Netgsm secret eksikliği, geçersiz payload ve provider hatalarını JSON error response olarak döndürür.

### Netgsm Helper

Dosya:

`supabase/functions/_shared/netgsm.ts`

Sorumluluklar:

- Env okuma:
  - `NETGSM_USERCODE`
  - `NETGSM_PASSWORD`
  - `NETGSM_HEADER`
  - `NETGSM_OTP_ENDPOINT`
- OTP SMS XML payload oluşturma.
- Telefon normalizasyonu.
- Netgsm response parse etme.
- Netgsm hata kodlarını typed sonuçlara map etme.

### Audit Migration

Dosya:

`supabase/migrations/20260701000005_netgsm_sms_otp_hook.sql`

Tablo:

`public.sms_delivery_events`

Alanlar:

- `id`
- `user_id`
- `phone`
- `provider`
- `status`
- `provider_code`
- `provider_job_id`
- `error_message`
- `provider_response`
- `created_at`

Güvenlik:

- RLS açık.
- `anon` ve `authenticated` rollerinden tüm doğrudan erişimler revoke edildi.
- Edge Function service role ile best-effort insert yapar.

Not: Remote `db push`, Netgsm migration'ına gelmeden eski pending migration `20260630000003_campaign_job_linkage_admin.sql` içinde SQL fonksiyon parametre sırası hatasına takıldı. Bu nedenle audit migration remote DB'ye henüz uygulanmadı.

## Supabase Config

`supabase/config.toml` içinde:

- `send-netgsm-otp` function için `verify_jwt = false`.
- Local Send SMS Hook konfigürasyonu eklendi ama `enabled = false`.

Production'da hook Dashboard üzerinden aktif edilmeli:

- Hook type: Send SMS Hook
- Function URL: `https://majyyhgeilcycyodbtqe.supabase.co/functions/v1/send-netgsm-otp`
- Secret: `SEND_SMS_HOOK_SECRETS` ile eşleşmeli.

## Secret Yönetimi

`server-secrets.example` içine eklendi:

```env
NETGSM_USERCODE=your-netgsm-api-usercode
NETGSM_PASSWORD=your-netgsm-api-password
NETGSM_HEADER=your-approved-sender-name
NETGSM_OTP_ENDPOINT=https://api.netgsm.com.tr/sms/send/otp
SEND_SMS_HOOK_SECRETS=v1,whsec_generate-a-base64-secret
```

API bilgileri alındığında set edilecek komutlar:

```bash
supabase secrets set NETGSM_USERCODE=...
supabase secrets set NETGSM_PASSWORD=...
supabase secrets set NETGSM_HEADER=...
supabase secrets set NETGSM_OTP_ENDPOINT=https://api.netgsm.com.tr/sms/send/otp
supabase secrets set SEND_SMS_HOOK_SECRETS=...
```

`.env`, `.env.local` ve production secret dosyaları commit edilmez.

## Flutter Kapsamı

### Login UI

Dosya:

`lib/features/auth/presentation/screens/login_screen.dart`

Yapılanlar:

- Mevcut `AuthMethodToggle` kullanılarak `Telefon` / `E-posta` modu eklendi.
- E-posta modu mevcut e-posta/şifre akışını korur.
- Telefon modunda telefon input, `PhoneFormatter` ve `Validators.phone` kullanılır.
- Telefon submit başarılıysa kullanıcı `RoutePaths.otp` ekranına telefon extra değeriyle yönlendirilir.
- UI string'leri Türkçe tutuldu.

### OTP Redirect

Dosya:

`lib/features/auth/presentation/screens/otp_verification_screen.dart`

Yapılanlar:

- Başarılı OTP doğrulaması sonrası doğrudan home'a gitmek yerine `AuthRedirector.goAfterAuth` çağrılır.
- Böylece profile completion/provider status guard'ları korunur.

### Hata Mapping

Dosya:

`lib/features/auth/domain/auth_failure.dart`

Eklenen hata türleri:

- `rateLimited`
- `phoneNotRegistered`
- `smsProviderUnavailable`

Supabase/Auth provider mesajları bu kullanıcı dostu Türkçe mesajlara map edilir.

## Test ve Doğrulama

Çalıştırılan komutlar:

```bash
flutter analyze
flutter test
```

Sonuç:

- `flutter analyze` geçti.
- `flutter test` geçti.

Eklenen/güncellenen testler:

- `test/features/auth/domain/auth_failure_test.dart`
- `test/features/auth/presentation/screens/login_screen_test.dart`
- `test/widget_test.dart`

Çalıştırılamayan doğrulama:

- `deno check supabase/functions/send-netgsm-otp/index.ts`

Sebep: Bu ortamda `deno` yüklü değil.

## Deploy Durumu

Deploy edilen function:

`send-netgsm-otp`

Project ref:

`majyyhgeilcycyodbtqe`

Function URL:

`https://majyyhgeilcycyodbtqe.supabase.co/functions/v1/send-netgsm-otp`

Deploy komutu:

```bash
SUPABASE_TELEMETRY_DISABLED=1 supabase functions deploy send-netgsm-otp --project-ref majyyhgeilcycyodbtqe --no-verify-jwt
```

Remote function durumu:

- `ACTIVE`
- `VERSION 1`

Henüz yapılmayan production adımları:

- Netgsm secrets set edilmedi.
- Supabase Auth Send SMS Hook Dashboard'da aktif edilmedi.
- Gerçek Netgsm staging/canlı SMS testi yapılmadı.
- Audit migration remote DB'ye uygulanmadı.

## Kalan İşler

1. Netgsm API bilgileri alınınca Supabase secrets set edilecek.
2. `SEND_SMS_HOOK_SECRETS` Supabase Auth Hook secret'ı ile eşleştirilecek.
3. Supabase Dashboard'da Send SMS Hook aktif edilecek.
4. Eski pending DB migration hatası düzeltilip `sms_delivery_events` migration'ı remote DB'ye push edilecek.
5. Staging'de gerçek SMS gönderim testi yapılacak.
6. Netgsm hata kodları canlı response gözlemlerine göre gerekirse genişletilecek.
7. Deno yüklü ortamda Edge Function type check yapılacak.

## Kabul Kriterleri

Tamamlanan:

- Flutter client içinde Netgsm secret yok.
- Netgsm gönderimi Edge Function tarafında.
- OTP doğrulama ve session üretimi Supabase Auth içinde.
- Login ekranında telefon OTP modu var.
- Başarılı OTP sonrası auth redirect guard'ları korunuyor.
- `flutter analyze` geçiyor.
- `flutter test` geçiyor.
- Function remote Supabase projesine deploy edildi.

Bekleyen:

- Netgsm secrets set edilecek.
- Supabase Auth Send SMS Hook aktif edilecek.
- Audit migration remote DB'ye uygulanacak.
- Gerçek Netgsm SMS testi yapılacak.
- Edge Function Deno check yapılacak.
