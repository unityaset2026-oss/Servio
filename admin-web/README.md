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

- [Admin Panel Action Plan](docs/admin-panel-action-plan.md) — production öncesi kritik riskler, öncelikler ve kabul kriterleri
- [Analysis Action Plan](docs/analysis-action-plan.md) — eski analiz ve teknik borç notları
- [Phase 3 Plan](docs/phase-3-plan.md) — önceki faz kapsam ve görevleri

## Sonraki Adımlar

1. `docs/admin-panel-action-plan.md` içindeki kalan P1/P2 maddelerini tamamla.
2. Her faz sonunda `npm run lint`, `npm run typecheck` ve `npm run build` çalıştır.
3. Supabase/RPC değişikliği varsa migration ve smoke test adımlarını plana göre doğrula.
