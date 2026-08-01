# Servio Admin Web

Servio için ayrı deploy edilen Next.js admin dashboard uygulaması.

## Komutlar

```bash
npm install
npm run dev
npm run lint
npm run typecheck
```

## Ortam Değişkenleri

`.env.local.example` dosyasını referans al:

```bash
NEXT_PUBLIC_SUPABASE_URL=
NEXT_PUBLIC_SUPABASE_ANON_KEY=
NEXT_PUBLIC_APP_ENV=local
```

## İlk Kapsam

- admin login
- `/admin` dashboard özeti
- `/admin/providers` review queue
- `/admin/providers/[id]` detail ekranı
- Supabase SSR tabanlı auth iskeleti

## Dokümantasyon

- [Admin Panel Kullanım Kılavuzu](../docs/37-admin-panel-user-guide.md) — müşteri ve operasyon ekibi için panel kullanım rehberi

## Doğrulama

1. Her değişiklikten sonra `npm run lint`, `npm run typecheck` ve `npm run build` çalıştır.
2. Supabase/RPC değişikliği varsa migration ve smoke test adımlarını doğrula.
