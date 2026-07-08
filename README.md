# Servio

Servio, hizmet arayan müşteriler ile teknik servis/hizmet veren profesyonelleri buluşturan Flutter tabanlı pazaryeri uygulamasıdır.

## Teknoloji Stack'i

| Katman | Teknoloji |
|---|---|
| Mobile | Flutter |
| Admin Web | Next.js |
| Backend | Supabase Auth, PostgreSQL, Realtime, Edge Functions |
| Medya Storage | Cloudflare R2 |
| Push Notification | Firebase Cloud Messaging |
| Ödeme | İyzico Marketplace |
| Harita/Konum | Google Maps, Geolocator |
| State Management | Riverpod |
| Routing | go_router |

## Proje Yapısı

```txt
lib/
├── core/       # config, router, services, theme, errors
├── features/   # auth, jobs, offers, chat, payments, admin vb.
└── shared/     # ortak layout ve widget'lar
```

## Geliştirme

```bash
flutter pub get
flutter analyze
flutter test
./scripts/flutter_run_dev.sh
```

VS Code üzerinden çalıştırmak için Run and Debug panelinden `Servio (dev)`
konfigürasyonunu seçin. Bu konfigürasyon `.env.local` dosyasını
`--dart-define-from-file` ile Flutter'a geçirir.

Kapalı test veya mağaza release build'i alırken `dart-define` değerlerini
manuel vermeyin. Windows için:

```powershell
./scripts/flutter_build_release.ps1
```

Bu script `.env.local` dosyasını okuyup `SUPABASE_URL`,
`SUPABASE_ANON_KEY`, `R2_PUBLIC_URL` ve `GOOGLE_MAPS_API_KEY` değerlerini
release AAB build'ine geçirir. `GOOGLE_MAPS_ANDROID_API_KEY` verilirse
Android release build'inde bunu öncelikli kullanır; verilmezse Android
`google-services.json` içindeki package-bound API key'e fallback eder.
`SERVIO_ENV_FILE` ortam değişkeni verilirse farklı bir env dosyası da
kullanılabilir.

## Dokümantasyon

| Dosya | İçerik |
|---|---|
| [docs/README.md](docs/README.md) | Ürün ve teknik genel bakış |
| [docs/01-database-schema.md](docs/01-database-schema.md) | PostgreSQL veritabanı şeması |
| [docs/02-rls-policies.md](docs/02-rls-policies.md) | Supabase RLS politikaları |
| [docs/03-project-structure.md](docs/03-project-structure.md) | Flutter mimari ve klasör yapısı |
| [docs/04-setup-guide.md](docs/04-setup-guide.md) | Kurulum ve yapılandırma |
| [docs/05-development-plan.md](docs/05-development-plan.md) | Geliştirme planı |
| [docs/06-mvp-requirements.md](docs/06-mvp-requirements.md) | MVP kapsamı |
| [docs/07-edge-functions.md](docs/07-edge-functions.md) | Supabase Edge Functions |
| [docs/08-api-specifications.md](docs/08-api-specifications.md) | Repository/API sözleşmeleri |
| [docs/09-iyzico-payment.md](docs/09-iyzico-payment.md) | İyzico ödeme entegrasyonu |
| [admin-web/docs/admin-panel-action-plan.md](admin-web/docs/admin-panel-action-plan.md) | Admin panel production hazırlık planı |
| [docs/manual-test-mvp.md](docs/manual-test-mvp.md) | MVP manuel uçtan uca test planı |
| [docs/manual-test-maps.md](docs/manual-test-maps.md) | Harita ve canlı konum manuel testleri |
