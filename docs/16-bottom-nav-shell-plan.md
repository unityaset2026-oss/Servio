# Bottom Navigation Shell Plan

## Bağlam

Bottom navigation ile açılan bazı ekranlar şu anda ayrı sayfa gibi stack'e
ekleniyor. Bu yüzden kullanıcı `BottomNavBar` dışındaki tam ekran route'lara
geçiyor ve bottom navigation görünürlüğü kayboluyor.

Mevcut davranış:

- Müşteri ana ekranında `Keşfet`, `İşlerim`, `Randevu`, `Mesajlar` tabları
  `context.push(...)` ile açılıyor.
- Müşteri `Profil` tabı aynı `Scaffold` içinde gösteriliyor.
- Provider ana ekranında `Talepler`, `Teklifler`, `Mesajlar`, `Profil` aynı
  `Scaffold` içinde gösteriliyor.
- Provider `Randevu` tabı `context.push(RoutePaths.appointmentsList)` ile ayrı
  sayfa olarak açılıyor.
- Root router tüm bu ekranları bağımsız `GoRoute` olarak tanımlıyor.

Hedef davranış:

- Bottom navigation tablarına basıldığında ilgili ekran bottom bar görünür
  kalacak şekilde açılmalı.
- Detay, oluşturma, edit, bildirim, canlı takip gibi tab dışı akışlar mevcut
  tam sayfa davranışını korumalı.

## Hedefler

- Müşteri ve provider bottom navigation tablarını route seviyesinde shell içine
  almak.
- Tab geçişlerinde `push` yerine tab branch değişimi kullanmak.
- Bottom navigation seçili index'ini URL/route ile uyumlu tutmak.
- Detay ekranlarına geçişte mevcut geri dönüş davranışını korumak.
- Mevcut feature-first dosya yapısını bozmadan, navigasyon kabuğunu ortak ve
  test edilebilir bir yapıya taşımak.

## Kapsam Dışı

- Ekran tasarımlarını yeniden yapmak.
- Auth, onboarding veya profile setup redirect mantığını değiştirmek.
- Detail/create/edit route'ların bottom bar altında açılıp açılmayacağına dair
  ürün davranışını genişletmek.
- Typed go_router refactor'u yapmak.
- Repository, Supabase veya domain model değişikliği yapmak.

## Önerilen Yaklaşım

`go_router` içinde `StatefulShellRoute.indexedStack` kullanılmalı. Bu yapı her
tab için ayrı navigation branch sağlar, tab state'ini korur ve shell builder
içinde tek bir bottom navigation scaffold render eder.

İki ayrı shell önerilir:

- Customer shell: `home`, `providerSearch`, `myJobs`, `appointmentsList`,
  `conversations`, `profile`
- Provider shell: `providerHome`, `providerJobs`, `myOffers`,
  `appointmentsList`, `conversations`, `providerProfile`

Customer ve provider shell'leri rol bazlı redirect kurallarıyla korunmalı.
Provider pending durumundaki kısıtlar mevcut provider home davranışıyla uyumlu
şekilde shell navigation içinde uygulanmalı.

## Uygulama Planı

### 1. Mevcut Tab Envanterini Netleştir

Dosyalar:

- `lib/features/catalog/presentation/screens/customer_home_screen.dart`
- `lib/features/catalog/presentation/screens/provider_home_screen.dart`
- `lib/core/constants/route_paths.dart`
- `lib/core/router/routes_misc.dart`
- `lib/core/router/routes_jobs.dart`
- `lib/core/router/routes_offers.dart`
- `lib/core/router/routes_appointments.dart`
- `lib/core/router/routes_profile.dart`

Yapılacaklar:

- Customer tab index ve route eşleşmesini dokümante et.
- Provider tab index ve route eşleşmesini dokümante et.
- Tab dışı route'ları listele: create/detail/edit/notifications/location/review.
- `RouteGuards.accessFor(...)` içinde shell altındaki path'lerin aynı erişim
  seviyesinde kaldığını doğrula.

Beklenen sonuç:

- Hangi route'ların bottom nav altında, hangilerinin tam sayfa açılacağı net
  olur.

### 2. Ortak Bottom Navigation Shell Widget'larını Oluştur

Önerilen dosyalar:

- `lib/core/router/app_shell.dart`
- veya feature ayrımı tercih edilirse:
  `lib/features/catalog/presentation/widgets/customer_navigation_shell.dart`
  `lib/features/catalog/presentation/widgets/provider_navigation_shell.dart`

Yapılacaklar:

- `StatefulNavigationShell` alan bir customer shell widget'ı oluştur.
- `navigationShell.goBranch(index)` ile tab değiştir.
- Aynı index'e tekrar basıldığında ilgili branch'in initial route'una dönmek
  için `initialLocation: index == navigationShell.currentIndex` kullan.
- Customer floating action button davranışını shell'e taşı:
  `Profil` tabında gizli, diğer tablarda `RoutePaths.jobCreate` açacak.
- `CustomerHomeScreen` içindeki `_selectedNavIndexProvider` kullanımını kaldır.
- `CustomerHomeScreen` sadece ana sayfa içeriğini render edecek şekilde sadeleşir.

Provider için:

- `StatefulNavigationShell` alan provider shell widget'ı oluştur.
- Provider pending kısıtını shell `onDestinationSelected` içinde koru.
- `ProviderHomeScreen` içindeki `providerNavIndexProvider` tab state'i için
  kullanılmayacak hale getir.
- `ProviderHomeScreen` sadece panel içeriğini render edecek şekilde sadeleşir.
- `Randevu` tabındaki post-frame `context.push(...)` davranışını kaldır.

Beklenen sonuç:

- Bottom navigation tek sorumluluğa sahip shell widget'larında yönetilir.
- Tab içerikleri kendi route'ları üzerinden render edilir.

### 3. Router'ı StatefulShellRoute'a Taşı

Dosya:

- `lib/core/router/app_router.dart`

Yapılacaklar:

- `miscRoutes` içindeki `home` ve `providerHome` bağımsız route'larını shell
  branch root'larına taşı.
- Customer branch'leri:
  - `/`
  - `/providers/search`
  - `/jobs/list`
  - `/appointments/list`
  - `/chat`
  - `/profile`
- Provider branch'leri:
  - `/provider/home`
  - `/provider/jobs`
  - `/offers/list`
  - `/appointments/list`
  - `/chat`
  - `/profile/provider`
- Aynı route'un iki shell'de kullanılması sorun çıkarırsa role özel alias path
  ekleme seçeneğini değerlendir:
  - `/provider/appointments`
  - `/provider/chat`
- Shell dışında kalacak route'ları mevcut listelerde tut:
  - `jobCreate`, `jobDetail`
  - `offerCreate`, `offerDetail`
  - `appointmentCreate`, `appointmentDetail`
  - `chatDetail`
  - `notifications`
  - `profileEdit`, `portfolioEdit`, `providerPublicProfile`
  - emergency, location, review route'ları

Beklenen sonuç:

- Tab route'ları shell altında açılır.
- Tab dışı route'lar tam sayfa açılmaya devam eder.

### 4. Route Dosyalarını Çakışmasız Hale Getir

Dosyalar:

- `lib/core/router/routes_misc.dart`
- `lib/core/router/routes_jobs.dart`
- `lib/core/router/routes_offers.dart`
- `lib/core/router/routes_appointments.dart`
- `lib/core/router/routes_profile.dart`

Yapılacaklar:

- Shell branch'e taşınan route'ları bağımsız route listelerinden çıkar veya
  sadece shell içinde kullanılacak helper route factory'lerine ayır.
- Route name çakışmalarını engelle.
- Eğer customer/provider için aynı ekran farklı shell altında açılacaksa name
  değerlerini role göre ayrıştır.

Beklenen sonuç:

- `GoRouter` duplicate path/name hatası üretmez.
- Router dosyaları okunabilir kalır.

### 5. Navigasyon Çağrılarını Güncelle

Dosyalar:

- `lib/features/catalog/presentation/screens/customer_home_screen.dart`
- `lib/features/catalog/presentation/screens/provider_home_screen.dart`
- İlgili widget testleri ve tab entry point kullanan widget'lar

Yapılacaklar:

- Customer `_onNavChanged` içindeki `context.push(...)` çağrılarını kaldır.
- Search entry gibi ana ekran içindeki kullanıcı aksiyonları için ürün kararı:
  - Tab açması isteniyorsa shell branch değişimi kullanılmalı.
  - Arama akışı ayrı detay gibi değerlendirilecekse `push` kalabilir.
- Provider `navIndex == 3` post-frame push bloğunu kaldır.
- Home section action'larında tab değiştirme gerekiyorsa shell erişimiyle branch
  değişimi yapılmalı.

Beklenen sonuç:

- Bottom navigation tabları artık ayrı sayfa olarak açılmaz.
- İçerik içindeki detay akışları mevcut stack davranışını korur.

### 6. Redirect ve Rol Davranışını Doğrula

Dosyalar:

- `lib/core/router/app_router.dart`
- `lib/core/router/route_guards.dart`
- `lib/features/auth/presentation/navigation/auth_redirector.dart`

Yapılacaklar:

- Authenticated customer için varsayılan hedefin customer shell home olduğunu
  doğrula.
- Authenticated provider için varsayılan hedefin provider shell home olduğunu
  doğrula.
- Provider kullanıcının `/` path'ine gelmesi halinde
  `RoutePaths.providerHome` redirect davranışını koru.
- Pending provider için kapalı tabların açılmasını engelle.
- Unauthenticated kullanıcıların shell route'lara erişemediğini doğrula.

Beklenen sonuç:

- Mevcut auth/profile redirect davranışı bozulmaz.

### 7. Testleri Güncelle

Önerilen test kapsamı:

- Customer shell:
  - `Keşfet`, `İşlerim`, `Randevu`, `Mesajlar`, `Profil` tablarına basınca
    bottom navigation görünür kalır.
  - Seçili tab index'i doğru güncellenir.
- Provider shell:
  - `Randevu` tabı artık ayrı sayfaya push edilmeden shell içinde açılır.
  - Pending provider kısıtlı tablara basınca snackbar görür ve tab değişmez.
  - `Mesajlar` tabı conversation list'i shell içinde gösterir.
- Router smoke:
  - Customer tab path'leri render edilir.
  - Provider tab path'leri render edilir.
  - Detail/create route'ları hâlâ push stack ile açılır.

Komutlar:

```bash
flutter analyze
flutter test
```

Beklenen sonuç:

- Router ve tab davranışı regression testleriyle korunur.

## Riskler ve Kararlar

- `appointmentsList` ve `conversations` hem customer hem provider shell'de aynı
  path ile kullanılmak istenirse go_router duplicate path/name problemi
  oluşabilir. Bu durumda role özel alias route eklemek daha güvenlidir.
- Existing `.claude/rules/routing.md` dokümanı `GoRoute` pattern'ini temel
  alıyor. `StatefulShellRoute` geçişi yapılırsa routing kural dokümanı da
  güncellenmelidir.
- `CustomerHomeScreen` ve `ProviderHomeScreen` şu anda hem içerik hem navigation
  sorumluluğu taşıyor. Shell refactor sırasında bu iki sorumluluk ayrılmalı.
- Tab içinden açılan detay ekranlarında bottom bar'ın görünmesi istenirse plan
  kapsamı genişler; bu plan yalnızca bottom nav tab hedeflerini shell içinde
  açmayı hedefler.

## Kabul Kriterleri

- Customer bottom nav tablarına basınca bottom navigation kaybolmaz.
- Provider `Randevu` tabına basınca bottom navigation kaybolmaz.
- Browser/deep link path'i tab seçili index'iyle uyumludur.
- Detail/create/edit route'ları mevcut tam sayfa davranışını korur.
- `flutter analyze` hatasız geçer.
- İlgili widget/router testleri geçer.
