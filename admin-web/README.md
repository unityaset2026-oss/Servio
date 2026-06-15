# Servio Admin Web

Servio için ayrı deploy edilecek admin dashboard scaffold'ı.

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

## Sonraki Adımlar

1. Admin kullanıcı için gerçek Supabase girişini aç
2. `profiles.role = 'admin'` kontrolünü seed veya panel üzerinden doğrula
3. Provider review query/mutation katmanını gerçek veriye bağla
4. Audit log tablosu ve server-side aksiyonları ekle
