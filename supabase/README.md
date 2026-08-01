# Supabase

Bu klasör Servio'nun Supabase migration ve Edge Function altyapısını içerir.

## Kurulum

```bash
npm install -g supabase
supabase login
supabase link --project-ref PROJECT_REF
```

## Migration Uygulama

```bash
supabase db push
```

## Secret Yönetimi

- Flutter client build'leri sadece `.env.example` içindeki client-safe değerleri kullanır.
- Supabase `service_role`, R2 secret, FCM server key ve Iyzico secret değerleri
  sadece Supabase Edge Function/CI secret tarafında saklanır.
- Server-side secret şablonu için repo kökündeki `server-secrets.example` dosyasını kullan.

## Lokal Geliştirme

```bash
supabase start
supabase db reset
```

## Migration Sırası

| Dosya | İçerik |
|---|---|
| `20260603195000_initial_schema.sql` | Ana tablo, index ve trigger'lar |
| `20260603195100_seed_categories.sql` | Başlangıç kategorileri |
| `20260603195200_media_files.sql` | Cloudflare R2 medya metadata tablosu |
| `20260603195300_rls_policies.sql` | RLS policy'leri |
| `20260605131000_profile_setup_metadata.sql` | Profil kurulum metadata ve ödeme detayları |
| `20260605133000_registration_profile_consents.sql` | Kayıt profil durumu ve consent kayıtları |
| `20260605143206_supabase_hardening.sql` | RLS, index ve güvenlik sıkılaştırmaları |
