# Crashlytics Integration Plan

Branch hedefi: `feature/crashlytics-integration`

Bu plan, Servio mobil uygulamasına Firebase Crashlytics eklenmesi için uygulanacak teknik adımları, kapsam dışı bırakılacak işleri ve doğrulama sürecini tanımlar. Amaç release build'lerde cihaz bazlı crash ve kritik non-fatal hataları izlemek; Supabase/Edge Function logları ile mobil istemci hatalarını birbirinden ayırmaktır.

## Karar Özeti

Crashlytics eklemek mantıklı ve öncelikli bir observability iyileştirmesidir.

Nedenler:

- Uygulama müşteri, hizmet veren, chat, acil talep, bildirim ve ödeme benzeri kritik akışlar içeriyor.
- Mevcut hata yakalama çoğunlukla `debugPrint` seviyesinde kalıyor.
- Supabase logları backend/API/Edge Function tarafını gösterir; Flutter uygulama crash'lerini yakalamaz.
- Firebase zaten FCM için kurulu olduğu için Crashlytics entegrasyon maliyeti düşüktür.

## Kapsam

Bu entegrasyonun ilk fazında yapılacaklar:

- `firebase_crashlytics` dependency ekleme.
- Firebase init akışını FCM'den bağımsız hale getirme.
- `CRASHLYTICS_ENABLED` dart-define flag'i ekleme.
- Global Flutter ve Dart error handler kurulumu.
- Android Crashlytics Gradle ayarlarını ekleme/doğrulama.
- iOS dSYM upload ayarlarını doğrulama.
- Kritik FCM init hatalarını seçici non-fatal olarak kaydetme.
- Manuel test için kontrollü test crash mekanizması ekleme veya geçici debug-only doğrulama yöntemi tanımlama.
- Dokümantasyon ve kapalı test checklist güncellemesi.

İlk fazda yapılmayacaklar:

- Supabase Edge Function loglarını Crashlytics'e taşımak.
- Kullanıcı aksiyonlarını geniş kapsamlı breadcrumb/analytics gibi izlemek.
- Her `catch` bloğunu otomatik Crashlytics'e göndermek.
- PII, telefon, e-posta, adres, token veya secret değerlerini crash loglarına eklemek.
- Sentry veya başka bir hata izleme servisi eklemek.

## Mevcut Durum

| Alan | Durum | Not |
|---|---|---|
| Firebase Core | Var | `firebase_core` kullanılıyor. |
| Firebase Messaging | Var | FCM aktif, `FCM_ENABLED` ile kontrol ediliyor. |
| Crashlytics | Yok | Dependency ve native ayarlar yok. |
| Global Flutter error handler | Yok | `FlutterError.onError` tanımlı değil. |
| Global Dart async error handler | Yok | `PlatformDispatcher.instance.onError` tanımlı değil. |
| Firebase init | FCM'e bağlı | `AppConfig.fcmEnabled` false ise Firebase init de çalışmıyor. |
| iOS dSYM upload | Kapalı | `firebase.json` içinde `uploadDebugSymbols: false`. |
| Non-fatal logging | Yok | Kritik servis hataları yalnızca `debugPrint`. |

İlgili dosyalar:

- `lib/main.dart`
- `lib/core/config/app_config.dart`
- `lib/core/services/fcm_initializer.dart`
- `lib/core/services/fcm_service.dart`
- `pubspec.yaml`
- `firebase.json`
- `android/app/build.gradle.kts`
- `ios/Runner.xcodeproj/project.pbxproj`
- `docs/34-closed-test-manual-checklist.md`
- `AGENTS.md`

## Tasarım İlkeleri

- Crashlytics, sadece mobil istemci crash/error tracking için kullanılacak.
- Supabase Logs Explorer, Edge Function/API/DB hataları için ana kaynak olmaya devam edecek.
- Crashlytics flag'i FCM flag'inden bağımsız olacak.
- Debug build'lerde collection varsayılan olarak kapalı tutulacak.
- Release/profile build'lerde `CRASHLYTICS_ENABLED=true` ise collection aktif olacak.
- Kullanıcı kimliği gerekiyorsa sadece internal user id gibi PII olmayan değer kullanılacak.
- Hata loglarına Supabase anon key, service role, FCM token, APNs token, telefon, e-posta, açık adres veya ödeme verisi yazılmayacak.
- Non-fatal kayıtlar seçici olacak; beklenen kullanıcı durumları hata olarak gönderilmeyecek.

## Faz 0 - Ön Hazırlık

### Amaç

Crashlytics eklenmeden önce mevcut build ve Firebase durumunu netleştirmek.

### İşler

- Çalışma branch'i aç:
  - `git switch develop`
  - `git pull --ff-only`
  - `git switch -c feature/crashlytics-integration`
- Mevcut analiz/test durumunu kaydet:
  - `flutter analyze`
  - `flutter test`
- Firebase app kayıtlarını doğrula:
  - Android package: `com.servio.servio`
  - iOS bundle id ve Firebase app eşleşmeleri.
- `firebase.json` içindeki iOS debug/release build configuration ayarlarını gözden geçir.
- Crashlytics dashboard'un Firebase Console'da aktif edileceğini doğrula.

### Doğrulama

- Mevcut test kırıkları varsa entegrasyon öncesi not edilir.
- Firebase config dosyaları commit edilebilir client config düzeyinde kalır; secret eklenmez.

## Faz 1 - Dependency ve FlutterFire Ayarları

### Amaç

Crashlytics paketini ve native entegrasyon dosyalarını doğru şekilde eklemek.

### İşler

- Paket ekle:
  - `flutter pub add firebase_crashlytics`
- FlutterFire konfigürasyonunu güncelle:
  - `flutterfire configure`
  - Mevcut Firebase project id korunmalı: `servio-5f8ae`
  - Android ve iOS app mapping'leri bozulmamalı.
- `pubspec.lock` güncellemesini commit kapsamına dahil et.
- Android Gradle dosyalarında Crashlytics plugin eklendi mi kontrol et:
  - `android/app/build.gradle.kts`
  - Gerekirse `com.google.firebase.crashlytics` plugin eklenir.
- iOS Pod güncellemesini doğrula:
  - `cd ios && pod install`
  - `ios/Podfile.lock` içinde Crashlytics pod'ları oluşmalı.

### Dikkat

- `google-services.json` ve `GoogleService-Info.plist` client config dosyalarıdır; service role veya secret içermez.
- `.env` ve benzeri dosyalar commit edilmeyecek.
- FlutterFire komutu mevcut FCM ayarlarını bozmamalı.

### Doğrulama

- `flutter pub get`
- `flutter analyze`
- Android debug build compile.
- iOS pod install başarılı.

## Faz 2 - AppConfig ve Firebase Bootstrap

### Amaç

Firebase init akışını FCM'e bağımlı olmaktan çıkarmak ve Crashlytics'i kontrollü şekilde açmak.

### İşler

- `lib/core/config/app_config.dart` içine flag ekle:
  - `crashlyticsEnabled = bool.fromEnvironment('CRASHLYTICS_ENABLED', defaultValue: true)`
- `lib/main.dart` içinde Firebase init koşulunu güncelle:
  - Mevcut: `!kIsWeb && AppConfig.fcmEnabled`
  - Hedef: `!kIsWeb && (AppConfig.fcmEnabled || AppConfig.crashlyticsEnabled)`
- Firebase init başarısız olursa hata yine uygulamayı başlatmayı engellememeli, ancak mümkünse debug log kalmalı.
- Crashlytics init, Firebase initialize tamamlandıktan sonra yapılmalı.
- Web desteklenmediği için `kIsWeb` guard korunmalı.

### Önerilen Akış

1. `WidgetsFlutterBinding.ensureInitialized()`
2. Hive init
3. Supabase init
4. Firebase init
5. Crashlytics collection ayarı
6. Global error handlers
7. `runApp`

### Doğrulama

- `FCM_ENABLED=false` ve `CRASHLYTICS_ENABLED=true` ile Firebase init çalışmalı.
- `FCM_ENABLED=false` ve `CRASHLYTICS_ENABLED=false` ile Firebase init atlanmalı.
- `FCM_ENABLED=true` ve `CRASHLYTICS_ENABLED=false` ile FCM mevcut davranışını korumalı.

## Faz 3 - Global Error Handler

### Amaç

Flutter framework hatalarını, Dart async hatalarını ve yakalanmamış fatal hataları Crashlytics'e göndermek.

### İşler

- `lib/main.dart` içine gerekli import'lar ekle:
  - `dart:ui`
  - `package:firebase_crashlytics/firebase_crashlytics.dart`
- Flutter framework hataları için:
  - `FlutterError.onError = FirebaseCrashlytics.instance.recordFlutterFatalError`
- Framework dışı async hatalar için:
  - `PlatformDispatcher.instance.onError = (error, stack) { FirebaseCrashlytics.instance.recordError(error, stack, fatal: true); return true; }`
- Crashlytics devre dışıysa handler'lar Crashlytics'e yazmamalı.
- Debug build'de collection kapalı olacaksa local console görünürlüğü kaybolmamalı.

### Dikkat

- Handler kurulumu Firebase initialize başarısız olursa Crashlytics'e erişmeye çalışmamalı.
- `runZonedGuarded` kullanılacaksa bootstrap karmaşıklaştırmadan uygulanmalı. `PlatformDispatcher.instance.onError` bu proje için ilk fazda yeterli olabilir.
- `FlutterError.presentError` davranışı debug görünürlüğü için korunabilir.

### Doğrulama

- Debug'da hata console'da görülebilmeli.
- Release/profile test build'de test crash Firebase Console'a düşmeli.

## Faz 4 - Non-Fatal Error Logging

### Amaç

Crash olmayan ama operasyonel olarak önemli mobil hataları seçici şekilde görünür yapmak.

### İlk Eklenecek Noktalar

| Dosya | Nokta | Kayıt Tipi | Gerekçe |
|---|---|---|---|
| `lib/main.dart` | Firebase init failure | non-fatal | Firebase bağımlı servisler çalışmayabilir. |
| `lib/core/services/fcm_initializer.dart` | Local notification init failure | non-fatal | Android/iOS bildirim görünürlüğünü etkiler. |
| `lib/core/services/fcm_initializer.dart` | FCM initializer failure | non-fatal | Push token/listener kurulumu bozulur. |
| `lib/core/services/fcm_service.dart` | FCM initialization error | non-fatal | Message listener veya token alma bozulur. |
| `lib/core/services/fcm_service.dart` | Token refresh registration failure | non-fatal | Kullanıcı bildirim alamayabilir. |

### İlk Fazda Eklenmeyecek Noktalar

- Kullanıcının bildirim iznini reddetmesi.
- APNs token'ın kısa süre hazır olmaması.
- Token retry sırasında beklenen geçici hatalar.
- Kullanıcı doğrulaması beklenirken token kaydının ertelenmesi.

### Teknik Yaklaşım

- Küçük bir helper düşünülebilir:
  - `lib/core/services/crash_reporting_service.dart`
- Ancak ilk entegrasyon çok küçük kalacaksa doğrudan `FirebaseCrashlytics.instance.recordError` kullanılabilir.
- Helper eklenirse test edilebilirlik ve PII filtresi daha kolay olur.

### Dikkat

- Error context içine token, e-posta, telefon, adres yazılmayacak.
- `recordError` içinde `reason` kısa ve İngilizce olacak.
- `fatal: false` kullanılacak.

## Faz 5 - User Context ve Custom Keys

### Amaç

Crash raporlarını analiz edilebilir hale getirmek, ancak kişisel veri toplamamak.

### Önerilen Custom Keys

- `app_role`: `customer`, `provider`, `admin` gibi PII olmayan rol bilgisi.
- `auth_state`: `signed_in` / `signed_out`.
- `fcm_enabled`: dart-define flag değeri.
- `crashlytics_enabled`: dart-define flag değeri.

### Kullanıcı ID

- Sadece Supabase user id kullanılabilir.
- E-posta, telefon veya isim kullanılmayacak.
- Logout sonrası `setUserIdentifier('')` ile temizlenmeli.

### Uygulama Noktaları

- Auth state değişimini yöneten provider/controller incelenmeli.
- İlk fazda bu adım opsiyonel bırakılabilir; global crash tracking çalıştıktan sonra eklenmesi daha güvenlidir.

## Faz 6 - Android Release Doğrulaması

### Amaç

Android release build'de Crashlytics raporlarının symbolicated ve actionable gelmesini sağlamak.

### İşler

- Android Crashlytics Gradle plugin'in aktif olduğunu doğrula.
- Release build üret:
  - `flutter build apk --release --dart-define=SUPABASE_URL=... --dart-define=SUPABASE_ANON_KEY=... --dart-define=CRASHLYTICS_ENABLED=true`
- Test crash tetikle.
- Firebase Console Crashlytics dashboard'da raporun göründüğünü doğrula.
- App version/build number doğru görünüyor mu kontrol et.

### Doğrulama

- Crash event Firebase Console'a düşer.
- Stack trace Dart dosya/satır bilgisiyle okunabilir.
- Build number `pubspec.yaml` ile uyumlu görünür.

## Faz 7 - iOS Release Doğrulaması

### Amaç

iOS crash raporlarında dSYM eksikliği olmadan okunabilir stack trace almak.

### İşler

- `firebase.json` içinde iOS Release için dSYM upload ayarını değerlendir.
- FlutterFire Crashlytics script phase gerekliyse Xcode project'e eklenir.
- iOS release/profile build üret.
- Gerçek iOS cihazda test crash tetikle.
- Firebase Console'da dSYM uyarısı var mı kontrol et.

### Doğrulama

- iOS crash event gelir.
- dSYM missing uyarısı yoktur veya nasıl giderileceği dokümante edilmiştir.
- Crash stack trace okunabilir.

## Faz 8 - Test Crash Mekanizması

### Amaç

Crashlytics'in çalıştığını staging/kapalı test build'lerde güvenli şekilde doğrulamak.

### Seçenekler

1. Debug-only gizli test butonu:
   - Sadece `kDebugMode` veya özel `CRASHLYTICS_TEST_ENABLED` flag ile görünür.
   - Production kullanıcılarına asla görünmez.

2. Geçici manuel test kodu:
   - Entegrasyon PR'ında kısa süreli kullanılır.
   - Doğrulama sonrası kaldırılır.

3. Firebase'in önerdiği test crash çağrısı:
   - `FirebaseCrashlytics.instance.crash()`
   - Sadece kontrollü test build'inde kullanılmalı.

### Öneri

İlk PR'da production UI'a test butonu eklenmemeli. Doğrulama için geçici lokal değişiklik veya `CRASHLYTICS_TEST_ENABLED` ile kapalı debug menüsü tercih edilmeli.

## Faz 9 - Dokümantasyon Güncellemesi

### Amaç

Proje kurallarının ve test checklist'in Crashlytics'i doğru yansıtması.

### İşler

- `AGENTS.md` içindeki Firebase kuralını güncelle:
  - Mevcut anlam: Firebase sadece FCM için.
  - Yeni anlam: Firebase client-side sadece FCM ve Crashlytics için; service role/secret client'a yazılmaz.
- `docs/04-setup-guide.md` Firebase kurulumuna Crashlytics notu eklenebilir.
- `docs/34-closed-test-manual-checklist.md` içine Crashlytics doğrulama maddesi ekle:
  - Android crash report geldi.
  - iOS crash report geldi.
  - dSYM uyarısı yok.
  - PII crash loglarında görünmüyor.

## Faz 10 - CI/Release Süreci

### Amaç

Release build'lerde Crashlytics'in yanlışlıkla kapalı kalmasını veya symbol upload eksikliğini önlemek.

### İşler

- Release script'leri gözden geçir:
  - `scripts/flutter_build_release.ps1`
- Script'e `CRASHLYTICS_ENABLED` dart-define desteği ekle.
- `.env.example` içine güvenli flag eklenebilir:
  - `CRASHLYTICS_ENABLED=true`
- Release checklist'e Crashlytics dashboard kontrolü ekle.

### Doğrulama

- Release script `CRASHLYTICS_ENABLED` değerini build'e geçirir.
- Secret olmayan env örneği dışında gizli bilgi eklenmez.

## Test Planı

### Otomatik Testler

- `flutter analyze`
- `flutter test`
- Model/provider değişmediği için build_runner gerekmeyebilir; dependency değişimi sonrası gerekirse:
  - `dart run build_runner build --delete-conflicting-outputs`

### Manuel Android Test

1. Android release veya profile build yükle.
2. `CRASHLYTICS_ENABLED=true` ile aç.
3. Test crash tetikle.
4. Uygulamayı tekrar aç.
5. Firebase Console Crashlytics'te crash raporunu bekle.
6. Stack trace, app version ve device bilgilerini doğrula.

### Manuel iOS Test

1. iOS gerçek cihazda release/profile build yükle.
2. `CRASHLYTICS_ENABLED=true` ile aç.
3. Test crash tetikle.
4. Uygulamayı tekrar aç.
5. Firebase Console Crashlytics'te crash raporunu bekle.
6. dSYM warning olmadığını doğrula.

### Regression Test

- FCM kapalı, Crashlytics açık:
  - App açılır.
  - Firebase init çalışır.
  - FCM izin/token akışı çalışmaz.
- FCM açık, Crashlytics kapalı:
  - FCM mevcut davranışını korur.
  - Crashlytics collection kapalıdır.
- İkisi kapalı:
  - Firebase init atlanır.
  - App crash olmadan açılır.

## Riskler ve Önlemler

| Risk | Etki | Önlem |
|---|---|---|
| FCM flag'i Firebase init'i kapatır | Crashlytics çalışmaz | Firebase init koşulu iki flag'e göre güncellenecek. |
| iOS dSYM yüklenmez | Stack trace okunamaz | Release dSYM upload doğrulanacak. |
| PII loglanır | KVKK/gizlilik riski | Custom key ve reason alanları sınırlandırılacak. |
| Her catch non-fatal gönderilir | Gürültü artar | Sadece operasyonel kritik hatalar kaydedilecek. |
| Debug'da collection açık kalır | Test verisi dashboard'u kirletir | Debug collection kapalı veya flag kontrollü olacak. |
| FlutterFire mevcut config'i bozar | FCM etkilenir | Config diff dikkatle incelenecek. |

## Kabul Kriterleri

- `flutter analyze` hatasız geçer.
- `flutter test` geçer.
- Android build başarılıdır.
- iOS pod install/build başarılıdır.
- Android test crash Crashlytics dashboard'a düşer.
- iOS test crash Crashlytics dashboard'a düşer.
- FCM mevcut token ve notification davranışını korur.
- `CRASHLYTICS_ENABLED` flag'i release script ile build'e aktarılır.
- Crash loglarında PII veya secret görülmez.
- `AGENTS.md` ve test checklist Firebase/Crashlytics kapsamını doğru yansıtır.

## Önerilen Commit Dağılımı

1. `feat: add crashlytics dependency and configuration`
2. `feat: report fatal flutter errors to crashlytics`
3. `feat: record critical notification errors as non-fatal`
4. `docs: add crashlytics integration plan and checklist`

Commit'ler bağımsız doğrulanabilir olmalı. Generated veya lock dosyaları ilgili dependency commit'i içinde yer almalı.

