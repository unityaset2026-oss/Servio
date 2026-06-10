# AGENTS.md

Servio projesinde çalışan AI agent'lar için kurallar ve yönergeler.

---

## Yasaklı İşlemler (Do NOT)

Bu kurallar AI agent'lar ve tüm contributor'lar için **kesinlikle** ihlal edilmemesi gereken
kısıtlamalardır:

- `.env` ve türevleri (`.env.production`, `.env.local`, `.env.staging`) **asla commit edilmez**
- `main` branch'ine **direkt push yapılmaz**, her zaman PR + merge commit üzerinden
- Branch'ler arası merge (`develop` → `main`, `feature/*` → `develop`) **sadece PR üzerinden** yapılır, lokal `git merge` kullanılmaz
- `git push --force`, `git reset --hard`, `git branch -D` gibi destructive komutlar
  **açıkça istenmedikçe** çalıştırılmaz
- `--no-verify` veya `--no-gpg-sign` ile hook'lar **bypass edilmez**
- Yeni dosya yaratırken önce mevcut dosyaları kontrol et — aynı işi yapan dosya/kütüphane var mı?
- Çalışmayan kod commit edilmez — her commit öncesi `flutter analyze` ve `flutter test` geçilmeli
- Supabase `service_role` key'i **asla** client-side koda yazılmaz
- Kullanılmayan import, değişken, dosya bırakılmaz
- Kod tekrarı yapılmaz — aynı mantık 3+ yerde geçiyorsa shared widget/utility'e çıkar
- Over-engineering yapılmaz — sadece istenen iş yapılır, "ileride lazım olur" diye ek kod yazılmaz

---

## Dil Kuralları

- Commit mesajları, kod yorumları ve teknik semboller **İngilizce** yazılır
- Proje dokümantasyonu ve agent yönergeleri Türkçe olabilir
- Kullanıcıya gösterilen metinler (UI string'leri) Türkçedir
- Değişken, fonksiyon, class isimleri İngilizce olur
- Dosya isimleri İngilizce olur (Türkçe kelime içermez)
- Branch ve PR isimleri İngilizce olur

---

## Git Branch Yapısı

```
main        → Production-ready kod. Sadece develop'tan merge + version tag ile
develop     → Geliştirme branch'i. Tüm feature/fix branch'leri buradan açılır
feature/*   → Yeni özellik geliştirmeleri (örn: feature/job-creation)
fix/*       → Bug fix'leri (örn: fix/auth-redirect)
hotfix/*    → Production acil fix'i. Doğrudan main'den açılır, develop'a da merge edilir
```

- Branch isimleri **kebab-case** ve İngilizce olur
- `develop`'tan branch açmadan önce `git pull` yapılır
- Merge stratejisi: **Merge Commit** (feature branch'in commit geçmişi korunur)
- Merge işlemi **PR açılıp onaylandıktan sonra** GitHub üzerinden yapılır
- feature branch'i develop'a merge edildikten sonra silinir.

---

## Commit Formatı

Conventional Commits standardı uygulanır:

```
<type>: <description>

[optional body]
```

**Tipler:**

- `feat:` — yeni özellik
- `fix:` — bug fix
- `refactor:` — kod düzenleme (davranış değişmez)
- `docs:` — dokümantasyon
- `test:` — test ekleme/güncelleme
- `chore:` — yapılandırma, bağımlılık güncelleme, build
- `style:` — format, boşluk, noktalı virgül (davranış değişmez)
- `perf:` — performans iyileştirmesi

**Kurallar:**

- Başlık İngilizce, max 72 karakter
- Emir kipi kullan: "add" değil "adds" veya "added"
- Co-Authored-By satırı **eklenmez**
- Gereksiz nokta/büyük harf kullanılmaz
- Yapılan işler mantıklı commit'lere bölünür; birden fazla bağımsız iş varsa
  tek commit'e sıkıştırılmaz, her iş için ayrı commit atılır

**Örnekler:**

```
feat: add job creation screen with image picker
fix: resolve auth redirect loop on token expiry
refactor: extract location picker to shared widget
```

---

## PR Süreci

- **Tüm merge'ler PR üzerinden yapılır.** Lokal `git merge` kullanılmaz.
- `develop`'a merge için PR zorunlu
- `main`'e merge sadece `develop`'tan, release sonrası, PR ile
- PR başlığı ve açıklaması **İngilizce** yazılır.
- PR açıklamasında kısa özet, ana değişiklikler ve doğrulama adımları yer alır.
- PR açmadan önce branch remote'a push edilir ve hedef branch'in doğru olduğu
  kontrol edilir.

---

## Proje Mimarisi

### Feature-First + Clean Architecture

Her feature modülü şu katmanlardan oluşur:

```
lib/features/<feature_name>/
├── data/                    # Repository (Supabase/Edge Function çağrıları)
│   └── <feature>_repository.dart
├── domain/                  # Domain modelleri (freezed + json_serializable)
│   ├── model.dart
│   ├── model.freezed.dart   # (generated)
│   └── model.g.dart         # (generated)
└── presentation/            # UI ve state yönetimi
    ├── controllers/         # Riverpod provider'lar
    │   └── <feature>_providers.dart
    ├── screens/             # Tam ekran widget'lar
    │   └── <screen_name>_screen.dart
    └── widgets/             # Feature'a özel küçük widget'lar
        └── <widget_name>.dart
```

### Katman Kuralları

- **data katmanı** repository'leri içerir. Supabase çağrıları sadece repository
  katmanında yapılır; `SupabaseClient` repository'lere Riverpod provider üzerinden
  enjekte edilir
- **domain katmanı** sadece `freezed` modelleri ve enum'ları içerir.
  Hiçbir UI veya Supabase bağımlılığı olmaz
- **presentation katmanı** UI widget'ları ve Riverpod provider'ları içerir.
  Repository'lere provider üzerinden erişir
- `lib/shared/widgets/` sadece **birden fazla feature** tarafından kullanılan
  ortak widget'lar için kullanılır
- `lib/core/` cross-cutting altyapıyı içerir: router, tema, config, sabitler,
  servisler, hata yönetimi

### Yeni Feature Eklerken

1. `lib/features/<isim>/domain/` → model(ler) freezed ile oluşturulur
2. `lib/features/<isim>/data/` → repository oluşturulur
3. `lib/features/<isim>/presentation/controllers/` → Riverpod provider'lar
4. `lib/features/<isim>/presentation/screens/` → ekran widget'ları
5. `lib/core/router/app_router.dart` → route tanımı eklenir
6. `build_runner` çalıştırılarak `.freezed.dart` ve `.g.dart` dosyaları üretilir

---

## Önemli Dosyalar (Key File Index)

AI agent'ların sıkça başvuracağı dosyalar:

| Dosya                                      | Açıklama                                      |
| ------------------------------------------ | --------------------------------------------- |
| `lib/core/router/app_router.dart`          | Tüm route tanımları ve yönlendirme mantığı    |
| `lib/core/constants/route_paths.dart`      | Route path sabitleri                          |
| `lib/core/constants/app_constants.dart`    | Uygulama geneli sabitler                      |
| `lib/core/theme/app_colors.dart`           | Tema renk sabitleri                           |
| `lib/core/theme/app_theme.dart`            | Tema, renk paleti, typography                 |
| `lib/core/config/app_config.dart`          | Uygulama konfigürasyonu (dart-define okuma)   |
| `lib/core/config/supabase_config.dart`     | Supabase başlatma                             |
| `lib/core/config/firebase_config.dart`     | Firebase/FCM yapılandırma bayrakları          |
| `lib/core/config/r2_config.dart`           | Cloudflare R2 public URL yapılandırması       |
| `lib/core/services/supabase_provider.dart` | Supabase client Riverpod provider'ı           |
| `lib/core/services/fcm_service.dart`       | FCM push notification servisi                 |
| `lib/core/services/r2_upload_service.dart` | Signed URL ile R2 upload servisi              |
| `lib/core/errors/app_exception.dart`       | Hata tipleri ve ErrorMapper                   |
| `lib/core/router/route_guards.dart`        | RouteAccess enum ve guard mantığı             |
| `lib/core/validators/validators.dart`      | Form ve domain input validator'ları           |
| `pubspec.yaml`                             | Bağımlılıklar ve proje meta bilgisi           |
| `analysis_options.yaml`                    | Lint kuralları                                |
| `.env.example`                             | Gereken ortam değişkenlerinin şablonu         |
| `docs/00-prd-alignment.md`                 | Müşteri PRD'si ile dokümantasyon uyum notları |
| `docs/01-database-schema.md`               | Veritabanı şeması (tam DDL)                   |
| `docs/02-rls-policies.md`                  | Supabase RLS politikaları                     |
| `docs/03-project-structure.md`             | Detaylı mimari dokümantasyonu                 |
| `docs/06-mvp-requirements.md`              | MVP kapsamı ve çıkış kriterleri               |
| `docs/08-api-specifications.md`            | Repository/API sözleşmeleri                   |
| `docs/09-iyzico-payment.md`                | Iyzico ödeme entegrasyon planı                |
| `docs/prd.pdf`                             | Müşteri tarafından gönderilen şartname        |
| `docs/design/`                             | PRD vizyonunu destekleyen tasarım görselleri  |
| `supabase/migrations/`                     | Veritabanı migration dosyaları                |

---

## Sık Yapılan İşlemler (Common Tasks)

### Yeni Feature Ekleme

1. `lib/features/<isim>/domain/` → model(ler) `freezed` ile oluştur
2. `lib/features/<isim>/data/` → repository oluştur (`SupabaseClient` provider'dan al)
3. `lib/features/<isim>/presentation/controllers/` → Riverpod provider'ları yaz
4. `lib/features/<isim>/presentation/screens/` → ekran widget'larını yaz
5. `lib/features/<isim>/presentation/widgets/` → feature'a özel küçük widget'lar
6. `lib/core/router/app_router.dart` → yeni route'u mevcut `GoRoute` pattern'i ile tanımla
7. `lib/core/constants/route_paths.dart` → route path sabitini ekle
8. `dart run build_runner build --delete-conflicting-outputs` → code generation
9. `flutter analyze` → lint kontrolü
10. `flutter test` → testleri çalıştır

### Mevcut Feature'a Ekran Ekleme

1. `lib/features/<feature>/presentation/screens/` → yeni screen widget'ı
2. `lib/features/<feature>/presentation/widgets/` → gerekli alt widget'lar
3. `lib/features/<feature>/presentation/controllers/` → gerekli yeni provider'lar
4. `lib/core/router/app_router.dart` → route tanımı ekle
5. `flutter analyze && flutter test`

### Yeni Domain Model Ekleme

1. `lib/features/<feature>/domain/<model_name>.dart` → `@freezed` class + `@JsonKey` eşlemeleri
2. `dart run build_runner build --delete-conflicting-outputs`
3. Repository'e gerekli metotları ekle
4. Test yaz

### Veritabanı Migration Ekleme

1. `supabase/migrations/<YYYYMMDDHHMMSS>_description.sql` dosyası oluştur
2. SQL'i yaz (DDL, RLS, index, trigger)
3. `supabase db push` ile local'e uygula
4. `docs/01-database-schema.md` dokümantasyonunu güncelle

### Bağımlılık Güncelleme

1. Mevcut bağımlılıkları kontrol et: `flutter pub outdated`
2. Aynı işi yapan paket var mı kontrol et — varsa ekleme
3. `flutter pub add <package>` veya `pubspec.yaml`'ı elle güncelle
4. `flutter pub get`
5. `flutter analyze && flutter test`
6. Güncellemeyi **ayrı bir PR** olarak aç

---

## Değişiklik Sonrası Kontrol (Post-Change Verification)

Her kod değişikliğinden sonra şu adımlar **sırasıyla** çalıştırılmalıdır:

```bash
# 1. Code generation (model veya provider değiştiyse)
dart run build_runner build --delete-conflicting-outputs

# 2. Lint kontrolü — hata olmamalı
flutter analyze

# 3. Test — hepsi geçmeli
flutter test

# 4. Coverage kontrolü (opsiyonel, PR öncesi önerilir)
flutter test --coverage
```

**Kontrol kriterleri:**

- `flutter analyze` → 0 hata, 0 warning (mevcut `invalid_annotation_target` hariç)
- `flutter test` → tüm testler yeşil
- Coverage %50'nin altına düşmemeli
- Yeni eklenen kod için test yazılmış olmalı

---

## State Management (Riverpod)

- Tüm state yönetimi **Riverpod** (`flutter_riverpod`) ile yapılır
- Provider tipleri:
  - `Provider<T>` — Dependency injection (repository, servis)
  - `FutureProvider<T>` — Async veri çekme
  - `StateProvider<T>` — Basit mutable state
- UI widget'ları `ConsumerWidget` veya `ConsumerStatefulWidget` extend eder
- Widget içinde `ref.watch(provider)` reactive okuma için
- Event handler'larda `ref.read(provider.notifier)` imperative yazma için
- Riverpod code generation (`riverpod_generator`) kullanılabilir

---

## Routing (go_router)

- Tüm route'lar `lib/core/router/app_router.dart` içinde tanımlanır
- Route path sabitleri `lib/core/constants/route_paths.dart` içinde
- Route guard'lar `RouteAccess` enum ile belirtilir: `public`, `authenticated`, `admin`
- Navigasyon için `context.go()`, `context.push()` kullanılır
- Yeni route eklerken mevcut `GoRoute` pattern'i takip edilir
- Typed route standardına geçiş yapılacaksa ayrı bir refactor olarak ele alınır

---

## Domain Modelleri (freezed)

```dart
// Model tanımı örneği:
@freezed
class Job with _$Job {
  const factory Job({
    required String id,
    required String title,
    required JobStatus status,
    @JsonKey(name: 'created_at') required DateTime createdAt,
  }) = _Job;

  factory Job.fromJson(Map<String, dynamic> json) => _$JobFromJson(json);
}
```

- Tüm modeller `@freezed` ile immutable oluşturulur
- JSON key'leri **snake_case** (Supabase ile uyumlu), `@JsonKey(name: '...')` ile eşlenir
- Enum'lar basit string enum olarak tanımlanır (freezed'e sarılmaz)
- Generated model dosyaları (`*.freezed.dart`, `*.g.dart`) elle değiştirilmez,
  build_runner ile üretilir

---

## Kod Stili

### İsimlendirme

| Tür            | Format                                | Örnek                                      |
| -------------- | ------------------------------------- | ------------------------------------------ |
| Dosya          | snake_case                            | `job_repository.dart`, `login_screen.dart` |
| Class          | PascalCase                            | `JobRepository`, `LoginScreen`             |
| Değişken/metod | camelCase                             | `getJobs()`, `userId`                      |
| Sabit          | camelCase (class içinde static const) | `AppConstants.supabaseUrl`                 |
| Enum değerleri | camelCase                             | `JobStatus.inProgress`                     |

### Widget Kuralları

- Her widget dosyası **max 350 satır**
- `const` constructor kullan (mümkün olan her yerde)
- Widget metodlara extract etme — ayrı widget class'ı oluştur
- `build()` metodu 50 satırı geçmemeli
- Stateless widget tercih et, state gerekiyorsa `ConsumerStatefulWidget` kullan

### Genel Stil

- Null safety (sound null safety)
- `analysis_options.yaml` → `flutter_lints` + `invalid_annotation_target: ignore`
- Export'ları barrel file ile yönet (feature başına `barrel.dart`)
- `build_runner` çıktıları (`*.freezed.dart`, `*.g.dart`) commit edilir
- Trailing comma kullan (formatlamaya yardımcı olur)
- `// ignore:` yorumlarından kaçın, mümkünse kuralı çözecek şekilde düzelt

---

## Supabase / Backend

- Direkt Supabase sorgusu **sadece repository katmanında** yapılır
- UI katmanı asla Supabase client'a direkt erişmez
- RLS (Row Level Security) policylerine güvenilir, client-side ek filtreleme yapılmaz
- Migration dosyaları: `<timestamp>_description.sql` formatında, `/supabase/migrations/` altında
- Yerel geliştirme: `supabase start` ile local Supabase kullanılır
- Edge function'lar Deno ile yazılır, `supabase/functions/` altında
- Tip güvenliği için Supabase'ten gelen veriler hemen domain modele dönüştürülür
- `.env` dosyası ASLA commit edilmez. Supabase URL/key'leri `--dart-define` üzerinden gelir

---

## Cloudflare R2 / Media

- Medya dosyaları Cloudflare R2 üzerinde tutulur
- Client tarafında R2 secret/access key bulunmaz
- Upload işlemleri signed URL üzerinden yapılır
- Signed URL üretimi gibi hassas işlemler Supabase Edge Function üzerinden yapılır
- Public medya URL'leri `R2Config.publicBaseUrl` üzerinden oluşturulur

---

## Firebase / FCM

- Firebase **sadece push notification** (FCM) için kullanılır
- `FcmService` (`lib/core/services/fcm_service.dart`) tüm FCM işlemlerini yönetir
- Bildirim izni için kullanıcıdan onay alınır
- FCM token'ları Supabase'de `notification_tokens` tablosunda saklanır
- `firebase_messaging` arka plan mesaj handler'ı `@pragma('vm:entry-point')` ile işaretlenir

---

## Test Kuralları

- Test framework: `flutter_test` + `mocktail`
- Coverage hedefi: **minimum %50**
- Coverage ile çalıştır: `flutter test --coverage`
- **Zorunlu testler:**
  - Yeni eklenen veya değiştirilen repository metodları
  - Auth state yönetimi
  - İş akışı (job creation, offer, appointment)
  - Ödeme işlemleri
- **Opsiyonel testler:**
  - Basit UI widget smoke test'leri
  - Shared widget'lar
- Mock'lar `mocktail` ile oluşturulur, test dosyasıyla aynı dizinde veya `test/helpers/` altında

---

## Bağımlılık Yönetimi

- Paket eklemeden önce mevcut bağımlılıkları kontrol et
- Aynı işi yapan ikinci bir paket eklenmez
- Paket güncellemeleri ayrı bir PR'da yapılır
- `pubspec.lock` commit edilir (uygulama projesi olduğu için)
- Versiyon kısıtlamalarında caret (`^`) kullanılır

---

## Güvenlik

- `.env` ve türevleri (`.env.production`, `.env.local`) **asla commit edilmez**
- API anahtarları, secret'lar **sadece** `--dart-define` veya CI secret'ları ile geçilir
- Supabase anon key'i client'ta olabilir, service_role key asla client'a gelmez
- Kullanıcı yetkilendirmesi her zaman Supabase RLS ile sunucu tarafında yapılır
- Hassas işlemler (ödeme, iade) sadece Edge Function üzerinden yapılır

---

## Çalıştırma Komutları

```bash
# Bağımlılıkları yükleme
flutter pub get

# Code generation
dart run build_runner build --delete-conflicting-outputs

# Watch mode (geliştirme sırasında)
dart run build_runner watch --delete-conflicting-outputs

# Lint kontrolü
flutter analyze

# Test
flutter test

# Test + coverage
flutter test --coverage

# Çalıştırma (development)
flutter run --dart-define=SUPABASE_URL=<url> --dart-define=SUPABASE_ANON_KEY=<key>

# Supabase local
supabase start
supabase stop

# Migration
supabase db push
```

---

## Detaylı Dokümantasyon (Context & Referans)

AGENTS.md kısa ve öz kalmalıdır. Aşağıdaki konularda detaylı bilgi için ilgili
dokümana başvur:

| Konu                                                  | Referans Dosya                  |
| ----------------------------------------------------- | ------------------------------- |
| Müşteri PRD kapsamı ve dokümantasyon uyumu            | `docs/00-prd-alignment.md`      |
| Veritabanı şeması (tüm tablolar, kolonlar, index'ler) | `docs/01-database-schema.md`    |
| Supabase RLS politikaları (kim, hangi veriye erişir)  | `docs/02-rls-policies.md`       |
| Detaylı mimari, code örnekleri, best practice         | `docs/03-project-structure.md`  |
| Proje setup'ı (Supabase, R2, Firebase, CI/CD)         | `docs/04-setup-guide.md`        |
| Faz faz geliştirme planı (95 gün, 7 faz)              | `docs/05-development-plan.md`   |
| MVP kapsamı ve çıkış kriterleri                       | `docs/06-mvp-requirements.md`   |
| Supabase Edge Function planı                          | `docs/07-edge-functions.md`     |
| Repository/API sözleşmeleri                           | `docs/08-api-specifications.md` |
| Iyzico marketplace ödeme entegrasyonu                 | `docs/09-iyzico-payment.md`     |

---

## Faydalı Referanslar

- [Conventional Commits](https://www.conventionalcommits.org/)
- [Riverpod Dokümantasyonu](https://riverpod.dev/)
- [go_router Dokümantasyonu](https://pub.dev/packages/go_router)
- [freezed Dokümantasyonu](https://pub.dev/packages/freezed)
- [Supabase Flutter SDK](https://pub.dev/packages/supabase_flutter)
- [mocktail Dokümantasyonu](https://pub.dev/packages/mocktail)
