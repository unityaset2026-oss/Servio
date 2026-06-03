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
