# Kurulum ve Yapılandırma Rehberi

## Ön Gereksinimler

| Araç | Versiyon | Kontrol |
|---|---|---|
| Flutter | 3.22+ | `flutter --version` |
| Dart | 3.4+ | `dart --version` |
| Xcode (macOS) | 16+ | `xcodebuild -version` |
| Android Studio | Hedgehog+ | Android Studio → About |
| VS Code / Cursor | Son sürüm | - |

PRD kapsamındaki dış hesap ve maliyetler ŞİRKET tarafından sağlanmalıdır:

- Apple Developer Program hesabı
- Google Play Console hesabı
- SMS OTP sağlayıcı/Supabase Auth bütçesi
- Google Maps/Apple Maps API erişimi ve faturalandırma
- İyzico pazaryeri başvurusu ve canlı ortam bilgileri
- Cloudflare R2 hesabı ve medya domaini

## 1. Supabase Projesi Oluşturma

### 1.1 Supabase Dashboard

1. https://supabase.com adresine git, hesap oluştur
2. "New project" tıkla
3. Aşağıdaki bilgileri doldur:
   - **Name:** teknik-servis-pazaryeri
   - **Database Password:** (güçlü bir şifre belirle, `.env` dosyasına kaydet)
   - **Region:** Germany (Frankfurt) — Türkiye'ye en yakın
   - **Pricing Plan:** Free (başlangıç için)
4. "Create project" tıkla, 2-3 dk bekle

### 1.2 Veritabanı Şemasını Kur

1. Supabase Dashboard → SQL Editor
2. `01-database-schema.md` dosyasındaki SQL'i **sırasıyla** yapıştır ve çalıştır:
   - Önce tüm CREATE TABLE ifadelerini
   - Sonra trigger'ları
   - Sonra seed data'yı (kategoriler)
3. `02-rls-policies.md` dosyasındaki RLS policy'lerini çalıştır

### 1.3 API Anahtarlarını Al

1. Supabase Dashboard → Settings → API
2. Aşağıdaki değerleri kopyala:
   - **Project URL**
   - **anon public key**
   - **service_role key** (sadece Edge Functions için)

---

## 2. Cloudflare R2 Projesi Oluşturma

### 2.1 R2 Bucket

1. https://dash.cloudflare.com adresine git, hesap oluştur
2. R2 → "Create bucket" tıkla
3. **Bucket name:** `teknik-servis-media`
4. Medya dosyalarını prefix bazlı ayır:
   - `avatars/`
   - `job-images/`
   - `portfolio/`
   - `chat-images/`
   - `review-images/`

### 2.2 R2 API Token

1. R2 → Manage R2 API Tokens
2. Upload/delete için sınırlı yetkili token oluştur
3. Aşağıdaki değerleri `server-secrets.example` şablonuna göre Supabase Edge Function secrets tarafında sakla:
   - `R2_ACCOUNT_ID`
   - `R2_ACCESS_KEY_ID`
   - `R2_SECRET_ACCESS_KEY`
   - `R2_BUCKET_NAME`
4. Flutter client tarafında sadece public medya adresini kullan:
   - `R2_PUBLIC_URL`

> **Not:** `pub-*.r2.dev` bazı ağlarda TLS/middlebox sorunları çıkarabiliyor.
> Production için Cloudflare R2 custom domain önerilir. Custom domain yoksa
> uygulama `r2-public-object` Edge Function proxy'si üzerinden medya gösterir.

> **Not:** R2 secret değerleri Flutter client'a konmaz. Client, Supabase Edge Function'dan kısa süreli signed upload URL alır ve dosyayı doğrudan R2'ye yükler.

---

## 3. Firebase Projesi Oluşturma

### 3.1 Firebase Console

1. https://console.firebase.google.com adresine git
2. "Add project" tıkla
3. **Project name:** teknik-servis-pazaryeri
4. Google Analytics: İsteğe bağlı (MVP'de gerekli değil)

### 3.2 Android Yapılandırması

1. Firebase Console → Project settings → Add app → Android
2. **Android package name:** `com.teknikservis.pazaryeri`
3. `google-services.json` dosyasını indir
4. `android/app/` dizinine kopyala

### 3.3 iOS Yapılandırması

1. Firebase Console → Project settings → Add app → iOS
2. **iOS bundle ID:** `com.teknikservis.pazaryeri`
3. `GoogleService-Info.plist` dosyasını indir
4. `ios/Runner/` dizinine kopyala

### 3.4 Cloud Messaging ve Crashlytics

1. Firebase Console → Cloud Messaging
2. Cloud Messaging API'sinin aktif olduğundan emin ol
3. Firebase Console → Crashlytics
4. Crashlytics dashboard'unun aktif olduğundan emin ol
5. **iOS özel:** Apple Developer hesabından APNs key oluştur ve Firebase'e yükle

### 3.5 Google / Apple Sign-In

1. Supabase Dashboard → Authentication → Providers
2. Google provider'ı aktif et, OAuth client ID/secret değerlerini gir
3. Apple provider'ı aktif et, Services ID, Team ID, Key ID ve private key değerlerini gir
4. iOS bundle ID ve Android package name değerlerinin store hesaplarıyla aynı olduğundan emin ol
5. Redirect URL'leri Supabase Auth dokümanındaki callback URL ile eşleştir

---

## 4. Flutter Projesi Oluşturma

```bash
# Projeyi oluştur
flutter create teknik_servis_pazaryeri --org com.teknikservis

# Dizine gir
cd teknik_servis_pazaryeri

# Bağımlılıkları ekle (pubspec.yaml'a manuel ekle veya:)
flutter pub add supabase_flutter firebase_core firebase_messaging \
  flutter_riverpod riverpod_annotation go_router \
  freezed_annotation json_annotation \
  cached_network_image shimmer image_picker photo_view \
  google_maps_flutter geolocator geocoding \
  intl uuid http path_provider url_launcher

# Dev bağımlılıklar
flutter pub add --dev build_runner freezed json_serializable \
  riverpod_generator mocktail flutter_lints

# Dizin yapısını oluştur
mkdir -p lib/core/{config,constants,errors,router,services,theme,utils}
mkdir -p lib/features/{auth,profile,catalog,jobs,offers,appointments,chat,media,payments,reviews,notifications,provider_portfolio,admin}/{data,domain,presentation/{controllers,screens,widgets}}
mkdir -p lib/shared/{layouts,widgets}
mkdir -p assets/{images,icons,fonts}
mkdir -p test/{core,features,shared}
```

---

## 5. Supabase Yapılandırması (Flutter)

```dart
// lib/core/config/supabase_config.dart
import 'package:supabase_flutter/supabase_flutter.dart';

class SupabaseConfig {
  static Future<void> initialize() async {
    await Supabase.initialize(
      url: AppConfig.supabaseUrl,           // Supabase Dashboard → Settings → API → Project URL
      anonKey: AppConfig.supabaseAnonKey,   // Supabase Dashboard → Settings → API → anon public key
    );
  }
}
```

> **Not:** Flutter client sadece `SUPABASE_URL` ve `SUPABASE_ANON_KEY` alır.
> `SUPABASE_SERVICE_ROLE_KEY` asla client build'e girmez; sadece Edge Function
> veya CI secret tarafında `server-secrets.example` şablonuyla yönetilir.

---

## 6. Firebase Bildirim Servisi (Flutter)

```dart
// lib/core/services/fcm_service.dart
import 'package:firebase_messaging/firebase_messaging.dart';

@pragma('vm:entry-point')
Future<void> fcmBackgroundHandler(RemoteMessage message) async {
  // Arka planda gelen bildirimi işle
  // Supabase notifications tablosuna kaydet
}

class FcmService {
  Future<void> initialize({
    required Future<void> Function(String token) onToken,
  }) async {
    final messaging = FirebaseMessaging.instance;
    NotificationSettings settings = await messaging.requestPermission(
      alert: true,
      badge: true,
      sound: true,
    );

    if (settings.authorizationStatus == AuthorizationStatus.authorized) {
      final token = await messaging.getToken();
      if (token != null) {
        await onToken(token);
      }
    }
  }
}
```

---

## 7. GitHub Repo

```bash
git init
git add .
git commit -m "İlk commit: Proje iskeleti ve temel yapılandırma"
git branch -M main
git remote add origin https://github.com/KULLANICI_ADI/teknik-servis-pazaryeri.git
git push -u origin main
```

---

## 8. CI/CD (GitHub Actions + Fastlane)

```yaml
# .github/workflows/flutter-ci.yml
name: Flutter CI

on:
  push:
    branches: [main, develop]
  pull_request:
    branches: [main]

jobs:
  analyze:
    runs-on: ubuntu-latest
    steps:
      - uses: actions/checkout@v4
      - uses: subosito/flutter-action@v2
        with:
          flutter-version: '3.22.0'
      - run: flutter pub get
      - run: flutter analyze
      - run: flutter test

  build-android:
    needs: analyze
    runs-on: ubuntu-latest
    if: github.ref == 'refs/heads/main'
    steps:
      - uses: actions/checkout@v4
      - uses: subosito/flutter-action@v2
        with:
          flutter-version: '3.22.0'
      - run: flutter pub get
      - run: flutter build apk --release
      - uses: actions/upload-artifact@v4
        with:
          name: android-apk
          path: build/app/outputs/flutter-apk/app-release.apk
```

---

## 9. Admin Web Panel Yayını

Admin panel Flutter Web olarak aynı repo içinde geliştirilir ve ayrı domain/subdomain üzerinden yayınlanır.

| Ortam | URL |
|---|---|
| Staging | `admin-staging.domain.com` |
| Production | `admin.domain.com` veya `panel.domain.com` |

```bash
# Admin web build
flutter build web --release
```

Yayın seçenekleri:

- Cloudflare Pages
- Vercel
- Netlify
- Firebase Hosting

Admin erişim akışı:

1. Admin Supabase Auth ile giriş yapar.
2. Uygulama `profiles.role` alanını kontrol eder.
3. Rol `admin` değilse web panel erişimi engellenir.
4. RLS policy'leri admin olmayan kullanıcıların yönetim verilerine erişmesini engeller.

> **Güvenlik notu:** Admin kontrolü sadece Flutter Web tarafında yapılmaz. Supabase RLS policy'leri ve gerekli Edge Function kontrolleri de `profiles.role = 'admin'` şartını doğrular.

---

## 10. Ortam Değişkenleri (.env)

```env
# .env (bu dosya .gitignore'a eklenmeli)
SUPABASE_URL=https://XXXXX.supabase.co
SUPABASE_ANON_KEY=eyJhbGciOiJIUzI1NiIs...

# Firebase config dosyaları projeye eklenir (google-services.json, GoogleService-Info.plist)

# Maps / third-party
GOOGLE_MAPS_API_KEY=...

# Firebase flags
FCM_ENABLED=true
CRASHLYTICS_ENABLED=true

# Admin web
ADMIN_BASE_URL=https://admin.domain.com
```

---

## Kontrol Listesi (Kurulum Sonrası)

- [ ] `flutter doctor` — sıfır hata
- [ ] `flutter pub get` — başarılı
- [ ] `flutter analyze` — sıfır hata
- [ ] Supabase Dashboard → Table Editor → Tablolar görünüyor
- [ ] Supabase Dashboard → SQL Editor → `SELECT * FROM categories` çalışıyor
- [ ] Firebase Console → Cloud Messaging → aktif
- [ ] Supabase Auth → Google/Apple provider'ları aktif
- [ ] Maps API key ve faturalandırma aktif
- [ ] Apple Developer ve Google Play Console hesapları hazır
- [ ] GitHub repo oluşturuldu ve ilk commit push edildi
- [ ] `.env` dosyası `.gitignore`'da
- [ ] RLS policy'leri aktif (her tabloda RLS enabled)
