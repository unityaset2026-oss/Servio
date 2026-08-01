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

Tüm teknik ve ürün dokümanlarının genel dizini için
[docs/README.md](docs/README.md) dosyasına bakın.

### Geliştirici Dokümanları

| Dosya | İçerik |
|---|---|
| [AGENTS.md](AGENTS.md) | Kodlama, mimari, test, Git ve güvenlik kuralları |
| [.env.example](.env.example) | Ortam değişkenleri için gizli bilgi içermeyen şablon |
| [docs/03-project-structure.md](docs/03-project-structure.md) | Flutter mimarisi ve proje dizin yapısı |
| [docs/04-setup-guide.md](docs/04-setup-guide.md) | Lokal geliştirme, servis ve ortam yapılandırması |
| [docs/01-database-schema.md](docs/01-database-schema.md) | PostgreSQL veritabanı şeması |
| [docs/02-rls-policies.md](docs/02-rls-policies.md) | Supabase Row Level Security politikaları |
| [docs/07-edge-functions.md](docs/07-edge-functions.md) | Supabase Edge Functions mimarisi ve kullanımı |
| [docs/08-api-specifications.md](docs/08-api-specifications.md) | Repository ve API sözleşmeleri |
| [docs/09-iyzico-payment.md](docs/09-iyzico-payment.md) | İyzico Marketplace ödeme entegrasyonu |
| [docs/34-closed-test-manual-checklist.md](docs/34-closed-test-manual-checklist.md) | Kapalı test ve production öncesi manuel kontrol listesi |
| [admin-web/README.md](admin-web/README.md) | Admin web uygulaması kurulum ve geliştirme notları |

### Müşteri ve Operasyon Dokümanları

| Dosya | İçerik |
|---|---|
| [docs/06-mvp-requirements.md](docs/06-mvp-requirements.md) | MVP kapsamı, roller ve kabul kriterleri |
| [docs/00-prd-alignment.md](docs/00-prd-alignment.md) | Müşteri gereksinimleri ile proje kapsamının uyumu |
| [docs/36-shorebird-release-patch-guide.md](docs/36-shorebird-release-patch-guide.md) | Android release, Shorebird patch, rollback ve kontrol adımları |
| [docs/37-admin-panel-user-guide.md](docs/37-admin-panel-user-guide.md) | Admin paneli kullanım ve operasyon kılavuzu |
| [docs/34-closed-test-manual-checklist.md](docs/34-closed-test-manual-checklist.md) | Kapalı test ve production kabul kontrol listesi |
| [docs/prd.pdf](docs/prd.pdf) | Müşteri tarafından sağlanan ürün gereksinimleri |
