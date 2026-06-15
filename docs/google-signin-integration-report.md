# Google Sign-In Entegrasyon Durum Raporu

## Amaç

Bu rapor, Servio projesindeki Google Sign-In entegrasyonunun mevcut durumunu,
eksik kalan parçaları ve tamamlanması için yapılması gereken işleri listeler.

## Özet Durum

Kod tarafında Google OAuth başlatma butonu ve Supabase OAuth çağrısı mevcut.
Ancak entegrasyon uçtan uca tamamlanmış görünmüyor. En kritik eksikler:

- iOS deep link callback ayarı yok
- Android deep link callback ayarı yok
- Supabase Auth provider konfigürasyonu repo içinden doğrulanamıyor
- Google ile ilk girişte `profiles` kaydı oluşturma akışı eksik veya belirsiz

Sonuç: `Google ile devam et` butonu görünse de entegrasyon "tamamlandı" kabul
edilemez.

## Mevcut Kod Durumu

### Var Olan Parçalar

- UI butonu mevcut:
  [lib/features/auth/presentation/widgets/social_auth_buttons.dart](../lib/features/auth/presentation/widgets/social_auth_buttons.dart)
- Auth controller üzerinden OAuth çağrısı mevcut:
  [lib/features/auth/presentation/controllers/auth_controller.dart](../lib/features/auth/presentation/controllers/auth_controller.dart)
- Supabase OAuth tetikleme kodu mevcut:
  [lib/features/auth/data/supabase_auth_repository.dart](../lib/features/auth/data/supabase_auth_repository.dart)
- Redirect URI olarak şu değer kullanılıyor:
  `io.supabase.servio://login-callback/`

### Eksik veya Riskli Parçalar

- iOS `Info.plist` içinde URL scheme kaydı görünmüyor
- Android `AndroidManifest.xml` içinde callback `intent-filter` görünmüyor
- OAuth sonrası kullanıcı profili bootstrap akışı net değil
- Supabase dashboard tarafındaki provider ayarları repo içinden doğrulanamıyor

## Tespit Edilen Sorunlar

### 1. iOS callback yapılandırması eksik

Google OAuth dönüşü için iOS tarafında custom URL scheme tanımlı olmalı.
Mevcut `Info.plist` içinde `CFBundleURLTypes` / `CFBundleURLSchemes` kaydı yok.

Yapılması gereken:

- `ios/Runner/Info.plist` içine `io.supabase.servio` için URL scheme eklenmeli
- Gerekirse Supabase Flutter dokümantasyonuna göre callback formatı tekrar teyit edilmeli

Beklenen sonuç:

- Safari veya ASWebAuthenticationSession üzerinden dönen OAuth callback'i uygulama yakalayabilmeli

### 2. Android callback yapılandırması eksik

Android tarafında OAuth callback yakalamak için `intent-filter` gerekiyor.
Mevcut manifest içinde launcher dışında ilgili bir filter görünmüyor.

Yapılması gereken:

- `android/app/src/main/AndroidManifest.xml` içine callback için `intent-filter` eklenmeli
- `scheme`, `host` ve path, kullanılan redirect URI ile birebir eşleşmeli

Beklenen sonuç:

- Tarayıcı veya Chrome Custom Tabs dönüşünde uygulama callback'i alabilmeli

### 3. Supabase Auth provider ayarları doğrulanmalı

Kod tek başına yeterli değil. Supabase dashboard tarafında Google provider doğru
konfigüre edilmezse login akışı çalışmaz.

Yapılması gereken:

- Supabase dashboard içinde Google provider etkin mi kontrol edilmeli
- Google OAuth client ID ve secret tanımlı mı doğrulanmalı
- Authorized redirect URL içinde kullanılan callback URI yer almalı
- Gerekirse staging ve production için ayrı değerler tanımlanmalı

Beklenen sonuç:

- OAuth akışı Google -> Supabase -> uygulama zincirinde sorunsuz tamamlanmalı

### 4. İlk Google girişinde profil oluşturma akışı eksik

Email/şifre kayıt akışında `profiles` ve consent kayıtları yazılıyor. Google OAuth
akışında benzer bir post-login persistence görünmüyor. Bu nedenle kullanıcı auth
olsa bile uygulama tarafında profil kurulum akışı bozulabilir veya eksik veriyle açılabilir.

Yapılması gereken:

- Google ile ilk oturum açan kullanıcı için `profiles` tablosuna kayıt yazılmalı
- Gerekli minimum alanlar belirlenmeli:
  - `id`
  - `email`
  - `full_name`
  - `role`
  - `customer_type` gerekiyorsa
  - `is_profile_completed`
- Consent alanları product kararına göre:
  - login sonrası ayrı ekranda zorunlu alınmalı veya
  - social signup sırasında ayrı onay akışı işletilmeli

Beklenen sonuç:

- Google ile giriş yapan kullanıcı da email/şifre kullanıcılarıyla aynı temel veri modeline sahip olmalı

### 5. Rol seçimi ve social auth ilişkisi netleştirilmeli

Kodda OAuth öncesi son seçilen rol `SharedPreferences` ile saklanıyor. Bu,
teknik olarak yeterli olabilir; ancak ürün davranışı net değil.

Kontrol edilmesi gerekenler:

- Kullanıcı login ekranında `Hizmet Alan` seçip Google ile devam ederse beklenen akış ne?
- `Hizmet Veren` seçip Google ile devam ederse provider onboarding akışı doğru açılıyor mu?
- Mevcut kullanıcı farklı rol beklentisiyle tekrar social login yaparsa ne olacak?

Yapılması gereken:

- Rol seçim davranışı ürün kuralı olarak yazılı hale getirilmeli
- Aynı kurala göre onboarding ve profile setup yönlendirmeleri test edilmeli

### 6. Test kapsamı eksik

Google Sign-In için şu an görünür bir entegrasyon testi veya akış testi yok.

Yapılması gereken:

- Repository düzeyinde OAuth başlatma testi
- Auth controller düzeyinde social login state testi
- Router/redirect testleri:
  - Google login sonrası customer home
  - Google login sonrası provider setup
  - Google login sonrası pending provider status
- Mümkünse manuel QA checklist dokümante edilmeli

## Yapılacaklar Listesi

### Kod

- `ios/Runner/Info.plist` içine URL scheme ekle
- `android/app/src/main/AndroidManifest.xml` içine callback `intent-filter` ekle
- OAuth sonrası ilk girişte profile bootstrap akışını ekle
- Consent ve rol davranışını social signup için netleştir
- Gerekli testleri yaz

### Supabase

- Google provider enable kontrolü
- OAuth credentials doğrulaması
- Redirect URL listesi doğrulaması
- Staging/production ayrımı varsa her ortam için tekrar kontrol

### QA

- iOS cihazda Google login dene
- Android cihazda Google login dene
- İlk giriş senaryosu dene
- Mevcut kullanıcı tekrar giriş senaryosu dene
- Provider seçili social login senaryosu dene
- Customer seçili social login senaryosu dene
- Giriş iptali ve hata senaryosu dene

## Önerilen Uygulama Sırası

1. Native callback ayarlarını tamamla
2. Supabase provider ayarlarını doğrula
3. OAuth sonrası profil bootstrap akışını ekle
4. Redirect ve onboarding akışlarını test et
5. Manuel QA checklist ile iOS/Android doğrulaması yap

## Kabul Kriterleri

Google Sign-In entegrasyonu tamamlandı sayılabilmesi için aşağıdaki maddelerin
tamamı sağlanmalı:

- Google login iOS'ta çalışıyor
- Google login Android'de çalışıyor
- OAuth dönüşü uygulamaya doğru geliyor
- İlk girişte gerekli profile kaydı oluşuyor
- Kullanıcı doğru onboarding/home ekranına yönleniyor
- Provider ve customer senaryoları ayrı ayrı çalışıyor
- Başarısız login ve iptal akışları kontrollü yönetiliyor

## Sonuç

Mevcut yapı "başlangıç seviyesi entegrasyon kodu var" durumunda. Ancak platform
callback, provider konfigürasyonu ve profil bootstrap eksikleri nedeniyle
entegrasyon tamamlanmış değil. Production'a alınmadan önce bu rapordaki işler
tamamlanmalı.
