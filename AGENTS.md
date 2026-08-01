# AGENTS.md

Servio — AI agent'lar için kurallar ve yönergeler. Claude Code, Codex, Gemini CLI tarafından okunur.

---

## Yasaklı İşlemler (Do NOT)

- `.env` ve türevleri (`.env.production`, `.env.local`, `.env.staging`) **asla commit edilmez**
- `main` branch'ine **direkt push yapılmaz**, her zaman PR + merge commit üzerinden
- Branch'ler arası merge **sadece PR üzerinden** yapılır, lokal `git merge` kullanılmaz
- `git push --force`, `git reset --hard`, `git branch -D` gibi destructive komutlar **açıkça istenmedikçe** çalıştırılmaz
- `--no-verify` veya `--no-gpg-sign` ile hook'lar **bypass edilmez**
- Yeni dosya yaratırken önce mevcut dosyaları kontrol et — aynı işi yapan şey var mı?
- Çalışmayan kod commit edilmez — her commit öncesi `flutter analyze` geçilmeli
- Supabase `service_role` key'i **asla** client-side koda yazılmaz
- Kullanılmayan import, değişken, dosya bırakılmaz
- Kod tekrarı yapılmaz — aynı mantık 3+ yerde geçiyorsa shared widget/utility'e çıkar
- Over-engineering yapılmaz — sadece istenen iş yapılır, "ileride lazım olur" diye ek kod yazılmaz

---

## Dil Kuralları

- Commit mesajları, kod yorumları, değişken/fonksiyon/class isimleri, dosya isimleri **İngilizce**
- UI string'leri **Türkçe**
- Branch ve PR isimleri **İngilizce kebab-case**
- Proje dokümantasyonu ve agent yönergeleri Türkçe olabilir

---

## Git

```
main        → Production. Sadece develop'tan PR + merge commit ile.
develop     → Geliştirme. Tüm feature/fix branch'leri buradan açılır.
feature/*   → Yeni özellik (örn: feature/job-creation)
fix/*       → Bug fix (örn: fix/auth-redirect)
hotfix/*    → Production acil fix'i. main'den açılır, develop'a da merge edilir.
```

- Merge stratejisi: **Merge Commit** (GitHub PR üzerinden)
- feature branch'i merge sonrası silinir

---

## Commit Formatı (Conventional Commits)

```
<type>: <description>
```

Tipler: `feat`, `fix`, `refactor`, `docs`, `test`, `chore`, `style`, `perf`

- Başlık İngilizce, max 72 karakter, emir kipi ("add" değil "adds")
- Co-Authored-By satırı **eklenmez**
- Bağımsız işler ayrı commit'lere bölünür

Örnek: `feat: add job creation screen with image picker`

---

## PR Süreci

- Tüm merge'ler PR üzerinden, lokal `git merge` kullanılmaz
- `develop`'a merge için PR zorunlu, `main`'e merge sadece `develop`'tan release sonrası
- PR başlığı ve açıklaması İngilizce; kısa özet, ana değişiklikler, doğrulama adımları içerir

---

## Proje Mimarisi

Feature-First + Clean Architecture:

```
lib/features/<feature>/
├── data/            # Repository (Supabase çağrıları sadece burada)
├── domain/          # freezed modeller + enum'lar (UI/Supabase bağımlılığı olmaz)
└── presentation/    # UI widget'lar + Riverpod provider'lar
    ├── controllers/
    ├── screens/
    └── widgets/
```

- `lib/shared/widgets/` → birden fazla feature tarafından kullanılan ortak widget'lar
- `lib/core/` → router, tema, config, servisler, hata yönetimi

Detaylı mimari kuralları: `.claude/rules/architecture.md`

---

## State Management (Riverpod)

`lib/**/presentation/**` dosyalarında:

- Tüm state Riverpod ile yönetilir. UI `ConsumerWidget` / `ConsumerStatefulWidget` extend eder.
- Provider tipleri: `Provider<T>` (DI), `FutureProvider<T>` (async), `StateProvider<T>` (mutable)
- `ref.watch()` reactive okuma, `ref.read()` imperative yazma için

Detay: `.claude/rules/state-management.md`

---

## Routing (go_router)

`lib/core/router/**` dosyalarında:

- Route'lar `app_router.dart` içinde `GoRoute` pattern'i ile tanımlanır
- Route path sabitleri `route_paths.dart` içinde
- Guard'lar `RouteAccess` enum ile: `public`, `authenticated`, `admin`
- Navigasyon: `context.go()`, `context.push()`

Detay: `.claude/rules/routing.md`

---

## Domain Modelleri (freezed)

`lib/**/domain/**` dosyalarında:

- Tüm modeller `@freezed` ile immutable, JSON key'leri `snake_case` (Supabase uyumlu)
- `@JsonKey(name: '...')` ile eşleme yapılır
- Enum'lar basit string enum, freezed'e sarılmaz
- Generated dosyalar `build_runner` ile üretilir, commit edilir, elle değiştirilmez

Detay: `.claude/rules/domain-models.md`

---

## Kod Stili

`lib/**` dosyalarında:

- Widget max 350 satır, `build()` max 50 satır
- `const` constructor her mümkün yerde kullan, stateless widget tercih et
- Dosya: snake_case, Class: PascalCase, değişken/metod: camelCase
- Export'ları barrel file ile yönet, trailing comma kullan
- `// ignore:` yorumlarından kaçın

Detay: `.claude/rules/style.md`

---

## Backend (Supabase, R2, Firebase)

- Supabase sorgusu **sadece repository katmanında**, UI asla direkt erişmez
- RLS policylerine güvenilir, client-side ek filtreleme yapılmaz
- Medya Cloudflare R2'de, upload signed URL ile, secret/access key client'ta bulunmaz
- Firebase client-side sadece FCM push notification ve Crashlytics crash/error tracking için; service role/secret client'a yazılmaz
- `.env` asla commit edilmez, key'ler `--dart-define` ile gelir

Detay: `.claude/rules/supabase.md`

---

## Test

`test/**` dosyalarında:

- Framework: `flutter_test` + `mocktail`, coverage minimum %50
- Zorunlu: repository metodları, auth state, iş akışı (job, offer, appointment), ödeme
- Mock'lar `mocktail` ile, test dosyasıyla aynı dizinde veya `test/helpers/` altında

Detay: `.claude/rules/testing.md`

---

## Çalıştırma Komutları

```bash
flutter pub get                                           # Bağımlılıklar
dart run build_runner build --delete-conflicting-outputs   # Code generation
flutter analyze                                           # Lint
flutter test                                              # Test
flutter test --coverage                                   # Test + coverage
flutter run --dart-define=SUPABASE_URL=<url> --dart-define=SUPABASE_ANON_KEY=<key>
supabase start / supabase stop / supabase db push         # Supabase local
```

---

## Değişiklik Sonrası Kontrol

```bash
dart run build_runner build --delete-conflicting-outputs  # Model/provider değiştiyse
flutter analyze                                           # 0 hata, 0 warning
flutter test                                              # Tüm testler yeşil
flutter test --coverage                                   # Coverage %50 altına düşmemeli
```

---

## Önemli Dosyalar (Key File Index)

| Dosya | Açıklama |
|---|---|
| `lib/core/router/app_router.dart` | Tüm route tanımları |
| `lib/core/constants/route_paths.dart` | Route path sabitleri |
| `lib/core/constants/app_constants.dart` | Uygulama sabitleri |
| `lib/core/config/app_config.dart` | dart-define okuma |
| `lib/core/config/supabase_config.dart` | Supabase başlatma |
| `lib/core/services/supabase_provider.dart` | Supabase client provider'ı |
| `lib/core/services/fcm_service.dart` | FCM push notification |
| `lib/core/services/fcm_initializer.dart` | FCM ve local notification init |
| `lib/core/services/crash_reporting_service.dart` | Crashlytics raporlama servisi |
| `lib/core/services/r2_upload_service.dart` | Signed URL ile R2 upload |
| `lib/core/errors/app_exception.dart` | Hata tipleri |
| `lib/core/validators/validators.dart` | Input validator'ları |
| `pubspec.yaml` | Bağımlılıklar |
| `analysis_options.yaml` | Lint kuralları |
| `.env.example` | Ortam değişkeni şablonu |

---

## Detaylı Dokümantasyon

| Konu | Referans |
|---|---|
| Veritabanı şeması | `docs/01-database-schema.md` |
| RLS politikaları | `docs/02-rls-policies.md` |
| Detaylı mimari | `docs/03-project-structure.md` |
| Proje setup'ı | `docs/04-setup-guide.md` |
| MVP kapsamı | `docs/06-mvp-requirements.md` |
| Edge Function planı | `docs/07-edge-functions.md` |
| API sözleşmeleri | `docs/08-api-specifications.md` |
| Iyzico ödeme | `docs/09-iyzico-payment.md` |

---

## Faydalı Referanslar

- [Conventional Commits](https://www.conventionalcommits.org/)
- [Riverpod](https://riverpod.dev/) · [go_router](https://pub.dev/packages/go_router) · [freezed](https://pub.dev/packages/freezed)
- [Supabase Flutter SDK](https://pub.dev/packages/supabase_flutter) · [mocktail](https://pub.dev/packages/mocktail)
