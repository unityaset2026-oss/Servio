# Servio Shorebird Release ve Patch Rehberi

Bu doküman, Servio Android uygulamasının Shorebird ile mağaza sürümünün
hazırlanmasını ve mağaza incelemesi beklenmeden uygun Dart değişikliklerinin
patch olarak yayınlanmasını açıklar.

Dokümandaki komutlar Windows PowerShell ve Servio proje yapısına göre
hazırlanmıştır.

## 1. Temel Kavramlar

### Release

Release, Google Play'e yüklenecek yeni uygulama paketidir. Yeni bir sürüm ve
build numarası taşır. Android tarafında oluşan temel çıktı AAB dosyasıdır.

Örnek sürüm:

```yaml
version: 1.0.3+24
```

- `1.0.3`: Kullanıcıya gösterilen sürüm adı.
- `24`: Google Play tarafından kullanılan ve her yeni mağaza paketinde artması
  gereken build numarası.

### Patch

Patch, daha önce Shorebird ile oluşturulup mağazaya gönderilmiş belirli bir
release üzerindeki uygun Dart değişikliklerini internet üzerinden kullanıcılara
ulaştırır. Yeni AAB yüklenmesini ve mağaza incelemesini gerektirmez.

Patch bağımsız bir uygulama sürümü değildir. Her patch mutlaka bir base release
sürümüne bağlıdır.

### Kullanıcı Patch'i Ne Zaman Görür?

Servio'da Shorebird otomatik güncelleme açıktır. Uygulama ilk açılışta patch'i
arka planda indirir. İndirilen değişiklik, uygulamanın tamamen kapatılıp yeniden
açıldığı sonraki çalıştırmada aktif olur.

## 2. Release mi, Patch mi?

| Değişiklik | İşlem |
|---|---|
| Dart iş mantığı, ekran veya validasyon değişikliği | Patch kullanılabilir |
| Mevcut saf Dart bağımlılığının güncellenmesi | Genellikle patch kullanılabilir |
| Android Kotlin/Java veya iOS Swift/Objective-C değişikliği | Yeni release gerekir |
| `AndroidManifest.xml`, Gradle veya signing değişikliği | Yeni release gerekir |
| Yeni native Flutter plugin'i eklenmesi | Yeni release gerekir |
| Yeni görsel, font veya başka asset eklenmesi/değişmesi | Yeni release gerekir |
| Flutter SDK/engine sürümünün değişmesi | Yeni release gerekir |
| Uygulama izinlerinin değişmesi | Yeni release gerekir |
| Paket adı, ikon, splash veya Firebase native ayarının değişmesi | Yeni release gerekir |

Shorebird native veya asset farkı uyarısı verirse sebebi anlaşılmadan
`--allow-native-diffs` veya `--allow-asset-diffs` kullanılmamalıdır.

## 3. Servio Shorebird Yapılandırması

Proje kökündeki `shorebird.yaml`, Servio uygulamasını Shorebird hesabındaki
uygulamayla eşleştirir. Dosyadaki `app_id` gizli bilgi değildir ve Git'te
tutulmalıdır.

Servio'nun mevcut Shorebird uygulama kimliği:

```yaml
app_id: 23dc0d00-f697-4538-b81a-da7aa16551ec
```

Bu değer production uygulamasının Shorebird release geçmişini belirler.
Yeni bir Shorebird uygulamasına geçilmesi kararlaştırılmadıkça
değiştirilmemeli ve proje için tekrar `shorebird init` çalıştırılmamalıdır.

`shorebird.yaml`, `pubspec.yaml` içindeki assets listesinde bulunmalıdır.
Android uygulamasında internet izni de tanımlı olmalıdır.

Bu proje daha önce Shorebird ile başlatıldığı için tekrar `shorebird init`
çalıştırılmamalıdır.

## 4. Gereksinimler

Release veya patch öncesinde aşağıdakiler hazır olmalıdır:

- Flutter SDK
- Shorebird CLI
- Java 17 ve Android SDK
- Yetkili Shorebird hesabı
- Android release keystore ve `android/key.properties`
- `android/app/google-services.json`
- Proje kökünde geçerli `.env.local`
- Temiz ve doğrulanmış Git commit'i
- İnternete bağlı fiziksel Android test cihazı

Kurulum kontrolü:

```powershell
flutter --version
shorebird --version
shorebird doctor
shorebird login
```

Hesap ve mevcut release kontrolü:

```powershell
shorebird releases list
```

## 5. Release ve Patch Anahtarları

### 5.1 Mobil Ortam Değerleri

Servio release ve patch derlemeleri proje kökündeki `.env.local` dosyasını
kullanır. Dosya `.env.example` şablonundan oluşturulur, gerçek production
değerleriyle doldurulur ve Git'e eklenmez.

| Değişken | Durum | Kaynak | Kullanım |
|---|---|---|---|
| `SUPABASE_URL` | Zorunlu | Supabase Dashboard → Project Settings → API | Production Supabase proje URL'si |
| `SUPABASE_ANON_KEY` | Zorunlu | Supabase Dashboard → Project Settings → API | Mobil istemcide kullanılabilen production anon/publishable key |
| `R2_PUBLIC_URL` | Zorunlu | Cloudflare R2 custom domain/CDN ayarı | Uygulamadaki herkese açık medya dosyalarının base URL'si |
| `GOOGLE_MAPS_API_KEY` | Zorunlu | Google Cloud Console → APIs & Services → Credentials | Mevcut uygulamadaki doğrudan Maps Static API HTTP istekleri için ayrı key |
| `GOOGLE_MAPS_ANDROID_API_KEY` | Önerilen | Google Cloud Console → APIs & Services → Credentials | Native Android Maps SDK key'i; yoksa paketle eşleşen Firebase key'ine fallback edilir |
| `FCM_ENABLED` | Opsiyonel | Servio release kararı | Push bildirimlerini açar; production için `true` |
| `CRASHLYTICS_ENABLED` | Opsiyonel | Servio release kararı | Crashlytics raporlamasını açar; production için `true` |
| `CRASHLYTICS_TEST_ENABLED` | Opsiyonel | Yalnızca kontrollü test kararı | Bilinçli test crash'ini açar; normal release ve patch için `false` |

Production `.env.local` şablonu:

```env
SUPABASE_URL=https://<production-project-ref>.supabase.co
SUPABASE_ANON_KEY=<production-anon-or-publishable-key>
R2_PUBLIC_URL=https://<production-media-domain>
GOOGLE_MAPS_API_KEY=<maps-static-api-key>
GOOGLE_MAPS_ANDROID_API_KEY=<android-maps-sdk-key>
FCM_ENABLED=true
CRASHLYTICS_ENABLED=true
CRASHLYTICS_TEST_ENABLED=false
```

`GOOGLE_MAPS_ANDROID_API_KEY`, Google Cloud tarafında Android uygulamasına
kısıtlanmalıdır:

- Package name: `com.servio.servio`
- Production upload/app-signing sertifikasının SHA-1 ve SHA-256 değerleri
- API restriction: yalnızca Maps SDK for Android

`GOOGLE_MAPS_API_KEY` mevcut kodda `Image.network` ile Maps Static API'ye
doğrudan gönderilir. Bu nedenle native Android SDK key'iyle aynı key
kullanılmamalıdır. En azından Maps Static API ile sınırlandırılmalı, kota ve
faturalandırma uyarıları tanımlanmalıdır. Uzun vadede statik harita URL'leri
backend tarafında imzalanarak üretilmelidir; URL signing secret mobil uygulamaya
kesinlikle eklenmez.

### 5.2 Android Release Signing

Google Play'e gönderilecek AAB, mevcut Servio upload keystore'u ile
imzalanmalıdır. Yayınlanmış uygulama için rastgele yeni keystore
oluşturulmamalıdır.

Gerekli dosyalar:

| Dosya | Konum | Git Durumu |
|---|---|---|
| Upload keystore | Tercihen `android/app/upload-keystore.jks` | Commit edilmez |
| Signing ayarları | `android/key.properties` | Commit edilmez |

`android/key.properties` şablonu:

```properties
storePassword=<upload-keystore-password>
keyPassword=<upload-key-password>
keyAlias=<upload-key-alias>
storeFile=app/upload-keystore.jks
```

`storeFile` yolu `android/` klasörüne göre çözülür. Keystore farklı
konumdaysa yol buna göre değiştirilir. Keystore dosyası ile parolalar aynı
depolama alanında tutulmamalı; keystore şifreli yedekte, parolalar kurumsal
parola yöneticisinde saklanmalıdır.

Keystore doğrulaması:

```powershell
keytool -list -v -keystore android/app/upload-keystore.jks
```

Bu komut parola ister. Parola komut satırına parametre olarak yazılmamalıdır.

### 5.3 Firebase Yapılandırması

Android release için `android/app/google-services.json` bulunmalıdır. Dosya
Firebase Console'da package name'i `com.servio.servio` olan production Android
uygulamasından indirilir. Firebase client yapılandırması service-account
secret'i değildir; yine de yalnızca doğru Firebase projesinden alınmalı ve
Google API key kısıtları uygulanmalıdır.

FCM veya Crashlytics için mobil `.env.local` dosyasına Firebase Admin SDK,
FCM server key veya service-account JSON değeri yazılmaz.

### 5.4 Shorebird ve Google Play Yetkileri

- Shorebird için ayrı bir key dosyası kullanılmaz. Yetkili hesap
  `shorebird login` ile oturum açar.
- `shorebird.yaml` içindeki `app_id` public uygulama kimliğidir; secret
  değildir.
- Google Play'e manuel AAB yüklemesinde Play Console yetkili kullanıcı hesabı
  gerekir.
- Otomatik CI yayını kurulursa Play service-account JSON yalnızca CI secret
  kasasında saklanır; repoya, `.env.local` dosyasına veya mobil uygulamaya
  eklenmez.

### 5.5 Mobil Uygulamaya Eklenmeyecek Secret'lar

Aşağıdaki değerler release veya patch `dart-define` değeri değildir:

- `SUPABASE_SERVICE_ROLE_KEY`
- `R2_ACCESS_KEY_ID`
- `R2_SECRET_ACCESS_KEY`
- Firebase Admin SDK private key
- FCM server key
- Google Play service-account JSON/private key
- Keystore parolaları

Bu değerler yalnızca ilgili backend, Edge Function, CI veya parola yöneticisi
ortamında saklanır.

### 5.6 Derleme ve Patch Tutarlılığı

- Release ve ona atılacak patch aynı production `.env.local`, Firebase
  projesi, package name ve Shorebird `app_id` değerini kullanmalıdır.
- `.env.local`, keystore, `android/key.properties` ve service-account dosyaları
  Git'e eklenmemelidir.
- Terminal çıktısı, ekran görüntüsü veya destek kaydı paylaşılırken
  gerçek değerler gizlenmelidir.
- Production değerlerinin staging/test değerleriyle değiştirilmediği patch
  öncesinde kontrol edilmelidir.

Normal Flutter AAB kontrolü için projedeki script kullanılabilir:

```powershell
./scripts/flutter_build_release.ps1
```

Shorebird komutlarında aynı dosya şu şekilde aktarılır:

```powershell
shorebird release android '--' --dart-define-from-file=.env.local
```

PowerShell'de ayırıcı olan `--` mutlaka `'--'` şeklinde tırnaklanmalıdır.

## 6. Git ve Branch Süreci

Servio'da üretim değişiklikleri doğrudan `main` veya `develop` branch'ine
commitlenmez.

1. Değişiklik için `develop` üzerinden `feature/*` veya `fix/*` branch'i açılır.
2. Kod ve testler tamamlanır.
3. Conventional Commit formatında commit oluşturulur.
4. Branch remote'a gönderilir.
5. Pull Request ile `develop` branch'ine alınır.
6. Üretim release'i için `develop` üzerinden `main` branch'ine Pull Request
   açılır ve merge commit ile birleştirilir.

Örnek:

```powershell
git switch develop
git pull --ff-only origin develop
git switch -c fix/nearby-map-timeout

# Kod değişiklikleri ve doğrulamalar

git add <degisen-dosyalar>
git commit -m "fix: improves nearby map reliability"
git push -u origin fix/nearby-map-timeout
```

`.env.local` ve signing dosyaları `git add` komutuna dahil edilmemelidir.

## 7. Yeni Android Release Hazırlama

### 7.1 Sürümü Belirleme

Önce mevcut Shorebird ve Google Play sürümleri kontrol edilir:

```powershell
shorebird releases list
```

Ardından `pubspec.yaml` içindeki sürüm artırılır. Örneğin:

```yaml
version: 1.0.3+24
```

Kurallar:

- Build numarası Google Play'e daha önce yüklenmiş tüm build numaralarından
  büyük olmalıdır.
- Aynı `versionName+versionCode` ile ikinci Shorebird release oluşturulmaz.
- Shorebird çıktısındaki release sürümü ile Play Console'a yüklenen AAB'nin
  sürümü birebir aynı olmalıdır.

### 7.2 Kod Doğrulaması

```powershell
flutter pub get
flutter analyze
flutter test
git status --short
git diff --check
```

Generated model/provider değiştiyse ayrıca çalıştırılır:

```powershell
dart run build_runner build --delete-conflicting-outputs
```

Release aşağıdaki durumlarda oluşturulmamalıdır:

- Analiz veya test hatası varsa
- Commitlenmemiş, kapsamı bilinmeyen değişiklik varsa
- `.env.local` production değerleri doğrulanmadıysa
- Release signing debug key'e düşüyorsa
- Kritik manuel testler tamamlanmadıysa

### 7.3 Shorebird Release Oluşturma

Proje kökünde çalıştırılır:

```powershell
shorebird release android '--' --dart-define-from-file=.env.local
```

Shorebird devam onayı istediğinde aşağıdakiler kontrol edilir:

- App adı Servio mu?
- Platform Android mi?
- Release version `pubspec.yaml` ile aynı mı?
- Flutter sürümü beklenen sürüm mü?

Bilgiler doğruysa yayınlama onaylanır. Komut sonunda AAB genellikle şu konumda
oluşur:

```text
build/app/outputs/bundle/release/app-release.aab
```

Release kontrolü:

```powershell
shorebird releases list
shorebird releases info --release-version 1.0.3+24
```

### 7.4 Release'i Cihazda Önizleme

USB ile bağlı cihazda:

```powershell
shorebird preview --platform android --release-version 1.0.3+24
```

Kontrol edilmesi gereken temel akışlar:

- Açılış ve giriş
- Müşteri ve hizmet veren profilleri
- Talep, teklif ve randevu
- Mesajlaşma ve bildirimler
- Konum izni, harita ve yakındaki yerler
- Dosya/görsel yükleme
- Ödeme veya ödeme simülasyonu
- Crashlytics ve FCM

### 7.5 Google Play'e Gönderme

1. Play Console'da ilgili uygulamayı açın.
2. Önce internal veya kapalı test kanalında yeni sürüm oluşturun.
3. Shorebird'ün oluşturduğu `app-release.aab` dosyasını yükleyin.
4. Play Console'daki version code ile Shorebird release sürümünü karşılaştırın.
5. Sürüm notlarını ekleyin.
6. Test kullanıcılarıyla smoke test yapın.
7. Sonuçlar temizse üretime kademeli veya tam yayın yapın.

Shorebird release oluşturmak AAB'yi Google Play'e otomatik yüklemez. Play
Console yüklemesi ayrıca yapılmalıdır.

### 7.6 Release Kaydını Etiketleme

Store'a gönderilen commit etiketlenir:

```powershell
git tag v1.0.3+24
git push origin v1.0.3+24
```

Etiket, ileride doğru base release üzerinden patch branch'i açmak için
gereklidir.

## 8. Android Patch Hazırlama

### 8.1 Patch Öncesi Karar

Önce değişikliğin patch ile gönderilebilir olduğu doğrulanır:

- Değişiklik yalnızca Dart/generated Dart kodunda mı?
- Android/iOS native dosyaları değişmedi mi?
- Yeni asset veya font eklenmedi mi?
- Flutter sürümü değiştirilmedi mi?
- Yeni native plugin eklenmedi mi?

Bu sorulardan biri uygun değilse patch yerine yeni mağaza release'i
hazırlanır.

### 8.2 Doğru Base Release'ten Branch Açma

Patch, hedef release'in Git etiketinden hazırlanmalıdır:

```powershell
git fetch --tags origin
git switch -c fix/v1.0.3-patch-1 v1.0.3+24
```

Değişiklik tamamlandıktan sonra:

```powershell
flutter analyze
flutter test
git diff --check

git add <degisen-dosyalar>
git commit -m "fix: resolves production map timeout"
git push -u origin fix/v1.0.3-patch-1
```

Patch değişikliği de kod incelemesinden geçmelidir.

### 8.3 Patch'i Yüklemeden Kontrol Etme

`--dry-run`, patch'i oluşturur ve doğrular ancak Shorebird'e yüklemez:

```powershell
shorebird patch android `
  --release-version 1.0.3+24 `
  --dry-run `
  '--' --dart-define-from-file=.env.local
```

Native veya asset diff uyarısı varsa işlem durdurulur ve farkın nedeni
incelenir.

### 8.4 Patch'i Staging Kanalına Gönderme

Patch doğrudan stable kanalına gönderilmemelidir. Önce staging kullanılır:

```powershell
shorebird patch android `
  --release-version 1.0.3+24 `
  --track=staging `
  '--' --dart-define-from-file=.env.local
```

Oluşan patch numarasını kaydedin. Kontrol komutları:

```powershell
shorebird patches list --release-version 1.0.3+24
shorebird patches info --release-version 1.0.3+24 --patch-number 1
```

### 8.5 Staging Patch'i Cihazda Test Etme

```powershell
shorebird preview `
  --platform android `
  --release-version 1.0.3+24 `
  --track=staging
```

Test sırası:

1. Base release'i açın.
2. İnternet bağlantısı açıkken uygulamayı kullanın ve patch'in inmesini
   bekleyin.
3. Uygulamayı son uygulamalar ekranından tamamen kapatın.
4. Uygulamayı yeniden açın.
5. Patch ile değişen akışı ve temel regresyon senaryolarını test edin.
6. Crashlytics'te yeni fatal/non-fatal hata oluşmadığını kontrol edin.

### 8.6 Patch'i Stable Kanalına Alma

Staging testi başarılıysa patch stable kanalına terfi ettirilir:

```powershell
shorebird patches promote `
  --release-version 1.0.3+24 `
  --patch-number 1
```

Ardından durum tekrar kontrol edilir:

```powershell
shorebird patches list --release-version 1.0.3+24
```

## 9. Patch Rollback

Canlı patch sonrasında crash, veri kaybı, giriş problemi, ödeme hatası veya ana
akışı engelleyen sorun görülürse patch hemen geri alınmalıdır.

En güvenli yöntem:

1. Shorebird Console'u açın.
2. Servio uygulamasını seçin.
3. İlgili release sürümünü açın.
4. Aktif patch satırındaki üç nokta menüsünü açın.
5. `Rollback` işlemini onaylayın.

Rollback sonrasında cihazlar bir sonraki güncelleme kontrolünde önceki iyi
patch'e veya base release'e döner. Değişiklik kullanıcıda uygulamanın sonraki
yeniden başlatılmasında görünür.

Rollback sonrası mutlaka:

- Olay kaydı oluşturun.
- Etkilenen sürüm ve patch numarasını kaydedin.
- Crashlytics ve backend loglarını saklayın.
- Düzeltmeyi yeni bir patch numarasıyla tekrar staging kanalında test edin.

## 10. Sık Karşılaşılan Sorunlar

### PowerShell `dart-define` Parametresini Tanımıyor

PowerShell'de ayırıcıyı tırnaklayın:

```powershell
shorebird release android '--' --dart-define-from-file=.env.local
```

### Release Version Bulunamadı

- `pubspec.yaml` sürümünü kontrol edin.
- `shorebird releases list` çalıştırın.
- Patch komutunda `--release-version` değerini açıkça verin.
- Hedef release'in platformunun Android olduğundan emin olun.

### Patch Cihazda Görünmüyor

- Cihaz internete bağlı olmalıdır.
- Cihazda kurulu base sürüm ile hedef release version aynı olmalıdır.
- Patch doğru track üzerinde olmalıdır.
- Uygulama patch'i indirdikten sonra tamamen kapatılıp yeniden açılmalıdır.
- `shorebird patches list` ile patch'in aktif durumunu kontrol edin.

### Native Changes Uyarısı

`android/`, `ios/`, Gradle, manifest, plugin veya `pubspec.lock` farklarını
kontrol edin. Sebep anlaşılmıyorsa patch yayınlamayın ve yeni release
hazırlayın.

### Asset Changes Uyarısı

Yeni veya değişen görsel, font ve `pubspec.yaml` asset kayıtlarını kontrol
edin. Patch bu dosyaları kullanıyorsa yeni release gerekir.

### Patch Boyutu Beklenenden Büyük

- Fazla sayıda generated dosya değişmiş olabilir.
- Büyük bir Dart dependency güncellenmiş olabilir.
- Release ile patch aynı build parametrelerini kullanmıyor olabilir.
- Obfuscation ayarları release ile patch arasında farklı olabilir.

### Yanlış Backend'e Bağlanıyor

Release ve patch komutlarında aynı production `.env.local` dosyasının
kullanıldığını kontrol edin. Yanlış backend'e bağlanan patch stable'a
alınmamalıdır.

## 11. Operasyon Kaydı

Her release ve patch için aşağıdaki bilgiler kayıt altında tutulmalıdır:

| Alan | Açıklama |
|---|---|
| Tarih/saat | İşlemin yapıldığı zaman |
| Sorumlu kişi | Release veya patch'i yayınlayan kişi |
| Git commit | Tam commit SHA |
| Git tag | Örneğin `v1.0.3+24` |
| Release version | Örneğin `1.0.3+24` |
| Patch number | Patch yoksa boş |
| Track | `staging` veya `stable` |
| Ortam | Production |
| ENV SHA-256 | Gerçek değerleri kaydetmeden kullanılan `.env.local` dosyasının hash'i |
| Shorebird app ID | `23dc0d00-f697-4538-b81a-da7aa16551ec` |
| Test cihazı | Model ve Android sürümü |
| Test sonucu | Pass / Fail / Rollback |
| Play Console durumu | Internal / Closed / Production |
| Not | Bilinen riskler ve değişiklik özeti |

ENV dosyasının içeriğini kayda geçirmeden parmak izini almak için:

```powershell
(Get-FileHash .env.local -Algorithm SHA256).Hash
```

Patch kaydındaki hash, hedef release kaydındaki hash ile aynı olmalıdır.

## 12. Hızlı Kontrol Listeleri

### Yeni Release

- [ ] Doğru branch ve onaylı PR kullanıldı.
- [ ] `pubspec.yaml` sürümü artırıldı.
- [ ] `.env.local` içinde dört zorunlu production değeri boş değil.
- [ ] `FCM_ENABLED=true`, `CRASHLYTICS_ENABLED=true` ve `CRASHLYTICS_TEST_ENABLED=false`.
- [ ] `.env.local` SHA-256 değeri operasyon kaydına yazıldı.
- [ ] `android/key.properties` içindeki dört signing alanı doğrulandı.
- [ ] Mevcut upload keystore ve alias `keytool` ile doğrulandı.
- [ ] Keystore'un şifreli yedeği ve parolaların parola yöneticisi kaydı mevcut.
- [ ] `google-services.json`, Firebase production projesine ve `com.servio.servio` paketine ait.
- [ ] Native Maps key package/SHA ile, Static Maps key ise API/kota ile kısıtlı.
- [ ] `shorebird.yaml` app ID değeri değiştirilmedi.
- [ ] Yetkili Shorebird ve Play Console hesaplarına erişim doğrulandı.
- [ ] `flutter analyze` geçti.
- [ ] `flutter test` geçti.
- [ ] Shorebird release sürümü doğru göründü.
- [ ] AAB internal/kapalı teste yüklendi.
- [ ] Fiziksel cihaz smoke testi geçti.
- [ ] Git tag oluşturuldu.
- [ ] Play Console üretim yayını onaylandı.

### Yeni Patch

- [ ] Değişiklik yalnızca patch ile desteklenen dosyalarda.
- [ ] Doğru release tag'inden branch açıldı.
- [ ] `.env.local` SHA-256 değeri hedef release kaydıyla aynı.
- [ ] `shorebird.yaml` app ID hedef release ile aynı.
- [ ] Firebase production dosyası ve `com.servio.servio` package name değişmedi.
- [ ] `flutter analyze` ve `flutter test` geçti.
- [ ] `--dry-run` başarılı.
- [ ] Native/asset diff uyarısı yok.
- [ ] Patch önce staging'e gönderildi.
- [ ] Fiziksel cihazda iki açılışla doğrulandı.
- [ ] Crashlytics kontrol edildi.
- [ ] Doğru patch stable'a terfi ettirildi.
- [ ] Release/patch operasyon kaydı güncellendi.

## 13. Resmi Kaynaklar

- Shorebird release: <https://docs.shorebird.dev/code-push/release/>
- Shorebird patch: <https://docs.shorebird.dev/code-push/patch/>
- Patch staging: <https://docs.shorebird.dev/code-push/guides/staging-patches/>
- Yerel preview: <https://docs.shorebird.dev/code-push/preview/>
- Patch rollback: <https://docs.shorebird.dev/code-push/rollback/>
- Google Play rehberi:
  <https://docs.shorebird.dev/code-push/guides/stores/play-store/>
- Sorun giderme: <https://docs.shorebird.dev/code-push/troubleshooting/>
- Android uygulama imzalama:
  <https://developer.android.com/studio/publish/app-signing>
- Google Play App Signing:
  <https://support.google.com/googleplay/android-developer/answer/9842756>
- Google Maps Platform API key güvenliği:
  <https://developers.google.com/maps/api-security-best-practices>
- Maps Static API key ve URL signing:
  <https://developers.google.com/maps/documentation/maps-static/get-api-key>
