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

### Sonraki Geliştiriciler İçin

Projeyi devralan geliştiricilerin aşağıdaki belgeleri tabloda verilen sırayla
incelemesi önerilir. Gerçek anahtarları içeren `.env.local` ve benzeri dosyalar
Git'e eklenmemelidir.

| Sıra | Dosya | Amaç |
|---:|---|---|
| 1 | [AGENTS.md](AGENTS.md) | Kodlama, mimari, test, Git ve güvenlik kuralları |
| 2 | [docs/04-setup-guide.md](docs/04-setup-guide.md) | Lokal geliştirme, servis ve ortam kurulumu |
| 3 | [.env.example](.env.example) | Gizli bilgi içermeyen ortam değişkeni şablonu |
| 4 | [docs/03-project-structure.md](docs/03-project-structure.md) | Flutter mimarisi ve proje dizin yapısı |
| 5 | [docs/01-database-schema.md](docs/01-database-schema.md) | PostgreSQL veritabanı şeması |
| 6 | [docs/02-rls-policies.md](docs/02-rls-policies.md) | Supabase Row Level Security politikaları |
| 7 | [docs/07-edge-functions.md](docs/07-edge-functions.md) | Supabase Edge Functions mimarisi ve kullanımı |
| 8 | [docs/08-api-specifications.md](docs/08-api-specifications.md) | Repository ve API sözleşmeleri |
| 9 | [docs/18-app-improvements-manual-test-scenarios.md](docs/18-app-improvements-manual-test-scenarios.md) | Mobil uygulama manuel regresyon senaryoları |
| 10 | [admin-web/README.md](admin-web/README.md) | Admin web kurulumu, geliştirme ve doğrulama komutları |

### Müşteri ve Operasyon Ekibi İçin

Bu belgeler ürün kapsamının doğrulanması, admin panelinin kullanılması ve
Android sürümlerinin yönetilmesi için hazırlanmıştır.

| Dosya | İçerik |
|---|---|
| [docs/37-admin-panel-user-guide.md](docs/37-admin-panel-user-guide.md) | Admin paneli kullanım ve operasyon kılavuzu |
| [docs/36-shorebird-release-patch-guide.md](docs/36-shorebird-release-patch-guide.md) | Android release, Shorebird patch ve rollback kılavuzu |
| [docs/06-mvp-requirements.md](docs/06-mvp-requirements.md) | MVP kapsamı, roller ve kabul kriterleri |
| [docs/00-prd-alignment.md](docs/00-prd-alignment.md) | Müşteri gereksinimleri ile proje kapsamının uyumu |
| [docs/prd.pdf](docs/prd.pdf) | Müşteri tarafından sağlanan ürün gereksinimleri |
| [docs/Servio Puan Sistemi SRV.docx](<docs/Servio Puan Sistemi SRV.docx>) | SRV puan sistemi iş kuralları ve müşteri gereksinimleri |
| [docs/account-deletion.html](docs/account-deletion.html) | Kullanıcı hesabı silme bilgilendirme sayfası |
