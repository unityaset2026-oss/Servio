# Faz 8 Planı: Review, Search, Favorites

## Amaç

Bu fazın amacı, Servio'nun mevcut talep-teklif-randevu-akışını tamamlanan iş sonrası
geri bildirim, hizmet veren keşfi ve tekrar kullanım mekanizmaları ile güçlendirmektir.
Bu faz sonunda müşteri:

- tamamlanan iş için yorum ve puan verebilir,
- hizmet verenleri arayıp filtreleyebilir,
- beğendiği hizmet verenleri favorilere ekleyebilir.

Hizmet veren tarafında ise puan ve yorumlar profil güveni oluşturur; listeleme ve
profil ekranlarında görünür hale gelir.

---

## Kapsam

### Dahil

1. Tamamlanan iş sonrası review oluşturma akışı
2. Provider profilinde review listesi ve özet rating görünümü
3. Favori provider veri modeli, repository ve UI akışı
4. Basit provider arama ve filtreleme ekranı
5. Supabase tabanlı full-text search / provider search API bağlantısı
6. Testler ve doğrulama

### Hariç

- Harici arama altyapısı (`Meilisearch`, `Algolia` vb.)
- Review görsel yükleme
- Provider yorum cevabı
- Çok gelişmiş sıralama/öneri motoru
- Acil servis keşif akışının bu ekranlara tam entegrasyonu

---

## Mevcut Durum Özeti

Kod tabanında faz için bazı temel parçalar hazır:

- `reviews` tablosu ve RLS kuralı dokümanlarda tanımlı.
- `Review` domain modeli mevcut:
  [review.dart](/Users/mehmetakif/projects/servio/lib/features/reviews/domain/review.dart:1)
- `ReviewRepository` içinde `createReview` ve `getProviderReviews` var:
  [review_repository.dart](/Users/mehmetakif/projects/servio/lib/features/reviews/data/review_repository.dart:1)
- Provider profil domain modelinde `avgRating` ve `totalReviews` alanları var:
  [provider_profile.dart](/Users/mehmetakif/projects/servio/lib/features/profile/domain/provider_profile.dart:1)
- Müşteri ana ekranda arama girişi sadece görsel iskelet seviyesinde:
  [customer_home_screen.dart](/Users/mehmetakif/projects/servio/lib/features/catalog/presentation/screens/customer_home_screen.dart:1)
- Provider profil ekranı kendi kullanıcısının profilini gösteriyor; public provider keşif
  profili akışı henüz ayrıştırılmış değil:
  [provider_profile_screen.dart](/Users/mehmetakif/projects/servio/lib/features/profile/presentation/screens/provider_profile_screen.dart:1)

Eksik olan kritik parçalar:

- review tetikleme ve “bu iş için yorum yapılabilir mi” kontrolü,
- favori provider tablosu/modeli/repository/UI,
- provider arama sorgusu ve ekranı,
- public provider profilinin review + favori aksiyonları ile sunulması.

Kod tabanında planda değinilmeyen ama mevcut olan parçalar:

- `providerProfileByIdProvider` (`profile_view_providers.dart:40-45`) — public profil
  sorgusu için yeniden kullanılabilecek mevcut bir `FutureProvider.family`.
- `JobAcceptedActionPanel` (`job_detail_screen.dart`) — completed job'larda da render
  ediliyor, review CTA için ikinci tetikleme noktası olarak kullanılabilir.
- `PageRequest` (`lib/core/data/page_request.dart`) — review listeleme ve provider
  search'te sayfalama için kullanılabilecek mevcut yardımcı sınıf.
- Bottom navigation “Keşfet” tab'ı (index 1) — şu anda `onTap: () {}` ile boş,
  provider search ekranı için doğal giriş noktası.

---

## Bağımlılıklar ve Sıralama

Bu faz şu varsayımlarla ilerlemelidir:

1. Job/appointment tamamlanma akışı stabil olmalı.
2. `provider_profiles.avg_rating` ve `total_reviews` trigger güncellemesi doğru çalışmalı.
3. Provider profili public listede gösterilecek kadar veri taşımalı.
4. Auth ve role guard’lar hazır olmalı.

Önerilen iş sırası:

1. Review eligibility ve review write path
2. Provider public listing / search query
3. Favorites altyapısı
4. UI ekranları ve route’lar
5. Test ve polish

Bu sıra kritik; çünkü search sonuç kartı ve public provider profili rating/favorite
verisine dayanacak.

---

## İş Paketleri

## 1. Review Akışı

### Hedef

Müşteri, yalnızca kendi tamamlanmış işi için tek sefer review bırakabilsin.

### Veri ve backend işleri

`ReviewRepository` aşağıdaki metotlarla genişletilmeli:

- `Future<bool> canReview(String jobId, String userId)`
- `Future<Review?> getReviewByJob(String jobId)`
- `Future<List<Review>> getUserReviews(String userId)`

Gerekirse Supabase tarafında bir RPC eklenmeli:

- `public.can_review_job(p_job_id uuid, p_user_id uuid)`

Ancak mevcut RLS ve tablo yapısı yeterliyse önce repository tabanlı kontrol tercih edilmeli.
Yeni RPC yalnızca sorgu karmaşıklığı veya performans gerekçesiyle eklenmeli.

### İş kuralları

- Review sadece `jobs.status = 'completed'` ise oluşturulabilir.
- Review yazan kişi `jobs.customer_id` ile aynı kullanıcı olmalı.
- Her `job_id` için en fazla 1 review olmalı.
- Provider ID doğrudan formdan değil, job/appointment ilişkisinden doğrulanmalı.
- Rating 1-5 aralığında zorunlu olmalı.
- Comment opsiyonel olabilir ama boş ise trim sonrası `null` yazılması tercih edilmeli.

### Önerilen migration değişiklikleri

Yeni migration ile şu güvence eklenmeli:

- `reviews.job_id` için unique constraint
- Gerekirse `created_at desc` index’i
- `on_review_deleted` trigger: mevcut `update_provider_rating()` trigger’ı sadece INSERT
  için çalışıyor. Admin bir review sildiğinde `avg_rating` ve `total_reviews`
  güncellenmez. Silme işlemi için de bir trigger eklenmeli veya mevcut trigger
  INSERT+DELETE kapsayacak şekilde genişletilmeli.

Örnek hedefler:

- duplicate review race condition engellenir
- aynı iş için UI bug’ı olsa bile ikinci kayıt DB seviyesinde reddedilir
- review silindiğinde provider rating özeti doğru güncellenir

### Uygulama katmanı

Yeni/iyileştirilecek dosyalar:

- `lib/features/reviews/presentation/controllers/review_providers.dart`
- `lib/features/reviews/presentation/controllers/review_controller.dart`
- `lib/features/reviews/presentation/screens/review_create_screen.dart`
- `lib/features/reviews/presentation/widgets/review_form.dart`
- `lib/features/reviews/presentation/widgets/review_list_item.dart`
- `lib/features/reviews/presentation/widgets/rating_stars.dart`

Controller sorumlulukları:

- review form submit
- duplicate submit kilidi
- eligibility state
- submit sonrası ilgili provider/job/profile provider invalidation

### Tetikleme noktası

Review CTA en güvenli şekilde şu noktalardan biri üzerinden açılmalı:

1. `appointment_detail_screen.dart` içinde iş `completed` olduğunda
2. `job_detail_screen.dart` içinde iş `completed` ve customer owner ise
3. “Taleplerim” veya “Randevularım” geçmiş listesinde “Değerlendir” aksiyonu

Önerilen MVP yaklaşımı:

- İlk tetik `appointment_detail_screen.dart` ve/veya `job_detail_screen.dart` üzerinden
  verilsin.
- Liste ekranında ikinci yüzey daha sonra eklenebilir.

**Dikkat edilmesi gereken mevcut davranışlar:**

- `appointment_detail_screen.dart:70` satırında customer için terminal status'te
  `context.pop(true)` çağrılıyor. Bu, kullanıcının “Tamamlandı” durumunu gördükten
  hemen sonra sayfadan atılmasına neden olur. Review CTA eklenmeden önce bu `pop`
  davranışı kaldırılmalı veya sadece review sonrası pop yapılacak şekilde
  değiştirilmelidir. **Aksi takdirde review CTA hiçbir zaman görünmez.**
- `JobAcceptedActionPanel` (`job_detail_screen.dart`) — `completed` job'larda da
  render ediliyor. Bu panele “Değerlendir” butonu eklenerek ikinci bir tetikleme
  noktası oluşturulabilir.

### UI gereksinimleri

- 1-5 yıldız seçimi
- yorum alanı
- submit loading state
- başarı toast/snackbar
- “Bu iş için zaten değerlendirme yaptınız” empty/info state

### Kabul kriterleri

- Tamamlanan iş için review açılabiliyor.
- Tamamlanmayan iş için review açılamıyor.
- Aynı iş için ikinci review oluşturulamıyor.
- Review sonrası provider rating özeti yenileniyor.

---

## 2. Provider Profilinde Yorumlar

### Hedef

Provider public profilinde puan özeti ve yorum listesi görünür olsun.

### Mimari karar

Mevcut `ProviderProfileScreen` oturum sahibinin kendi profilini gösteriyor. Faz 8 için
ayrı bir public profil akışı eklenmeli. Aynı ekranı çok fazla koşullu hale getirmek
bakımı zorlaştırır.

Önerilen yapı:

- `provider_profile_screen.dart` mevcut “self profile” davranışını korur
- yeni ekran: `public_provider_profile_screen.dart`

### Yeni route önerileri

`route_paths.dart` içine:

- `providerPublicProfile = '/providers/detail'`
- `providerSearch = '/providers/search'`
- `favorites = '/favorites/providers'`

`app_router.dart` içinde ilgili `GoRoute` tanımları eklenmeli.

### Veri ihtiyacı

Public profil ekranı şu alanları göstermeli:

- provider temel profil bilgisi
- kategori adı
- şehir/ilçe
- `avgRating`
- `totalReviews`
- `totalJobs`
- portfolyo önizlemeleri
- review listesi
- favori durumu

Bu nedenle tek bir “public provider detail” sorgusu veya birleşik view-model gerekir.
Mevcut `profileViewProvider` auth kullanıcısına bağlı olduğu için doğrudan tekrar
kullanılamaz.

Önerilen ekleme:

- `publicProviderProfileProvider(providerProfileId)`
- buna bağlı repository metodu:
  `getPublicProviderProfile(String providerProfileId)`

**Mevcut altyapıdan yararlanma:**

`profile_view_providers.dart:40-45` satırında `providerProfileByIdProvider(providerProfileId)`
adında bir `FutureProvider.family` zaten mevcut. Bu provider, verilen ID'ye sahip provider
profilini auth bağımsız olarak çekmektedir. Public profil view modeli oluşturulurken bu
mevcut provider genişletilerek (review listesi, favori durumu eklenerek) kullanılabilir;
sıfırdan yeni bir provider yazmak gerekmez. Benzer şekilde repository katmanında da
`getProviderProfileById` metodu zaten mevcut.

### Review listeleme

İlk sürümde sayfalı ama basit yaklaşım yeterli:

- ilk 10 yorum
- “Tümünü gör” opsiyonel
- sonsuz scroll bu faz için zorunlu değil

Review item içeriği:

- müşteri adı veya anonimize kısa ad
- rating yıldızları
- yorum metni
- tarih

### Kabul kriterleri

- Provider public profilinde ortalama puan ve yorum sayısı görünür.
- Review listesi created_at azalan sıralanır.
- Review yoksa uygun empty state görünür.

---

## 3. Favorites Altyapısı

### Hedef

Müşteri hizmet verenleri favorileyebilsin, favori listesini görebilsin ve kaldırabilsin.

### Veri modeli

Yeni tablo önerisi:

`favorite_providers`

Alanlar:

- `id uuid primary key`
- `customer_id uuid not null references profiles(id)`
- `provider_id uuid not null references provider_profiles(id)`
- `created_at timestamptz not null default now()`

Kısıtlar:

- `unique(customer_id, provider_id)`

Index:

- `idx_favorite_providers_customer_id`
- `idx_favorite_providers_provider_id`

### RLS kuralları

- kullanıcı sadece kendi favorilerini okuyabilir
- kullanıcı sadece kendi adına favori ekleyebilir
- kullanıcı sadece kendi favorisini silebilir
- provider veya anonim kullanıcı başkasının favorilerini göremez

### Domain ve repository

Yeni feature önerisi:

`lib/features/favorites/`

Yapı:

- `data/favorite_provider_repository.dart`
- `domain/favorite_provider.dart`
- `presentation/controllers/favorite_providers.dart`
- `presentation/screens/favorite_providers_screen.dart`
- `presentation/widgets/favorite_provider_card.dart`

Repository metotları:

- `Future<void> addFavorite({required String customerId, required String providerId})`
- `Future<void> removeFavorite({required String customerId, required String providerId})`
- `Future<bool> isFavorite({required String customerId, required String providerId})`
- `Future<List<FavoriteProvider>> getFavorites(String customerId)`

### UI yüzeyleri

1. Public provider profilinde favori butonu
2. Search sonuç kartında favori toggle
3. Müşteri profilinden veya ana navigasyondan “Favori Ustalarım” ekranı

### İş kuralları

- Sadece customer rolü favori ekleyebilir.
- Kendi provider hesabını favorileme durumu UI’de hiç sunulmamalı.
- Duplicate add idempotent davranmalı; unique constraint ve repository guard birlikte kullanılmalı.
- Favori listesi makul bir üst limitle sınırlandırılmalı (örnek: max 50). Bu limit
  `AppConstants` sınıfında `maxFavorites` sabiti olarak tanımlanabilir. Limit UI'de
  bilgi olarak gösterilmeli ve aşım durumunda kullanıcıya uyarı verilmeli.

### Kabul kriterleri

- Müşteri provider’ı favorileyebilir.
- Favori kaldırabilir.
- Favori listesi tekrar açıldığında kalıcı olarak korunur.

---

## 4. Arama ve Filtreleme

### Hedef

Müşteri kategori, metin ve temel lokasyon kriterleri ile hizmet veren arayabilsin.

### MVP arama kapsamı

İlk sürümde şu filtreler yeterli:

- metin sorgusu
- kategori
- şehir
- ilçe
- minimum rating
- sıralama: puan, yorum sayısı, iş sayısı

Bu fazda yakınlık/radius araması opsiyonel bırakılmalı; çünkü mevcut şemada kesin
geo sorgu altyapısının bu bağlamda tamamlandığı görünmüyor. Eğer provider çalışma
bölgeleri serbest metin ise önce şehir/ilçe bazlı filtreleme tercih edilmeli.

### Veri kaynağı kararı

İki seçenek var:

1. `provider_profiles` + `profiles` + `categories` join tabanlı repository sorgusu
2. Supabase RPC ile normalize edilmiş arama çıktısı

Önerilen yaklaşım:

- Basit filtreler için önce repository select/join sorgusu
- Metin araması join üzerinde karmaşıklaşırsa RPC’ye geçiş

### Full-text search

Dokümanlarda jobs için text index var, provider search için hazır index görünmüyor.
Bu nedenle Faz 8’de provider araması için ek migration gerekebilir.

Önerilen seçenekler:

1. Basit `ilike` tabanlı MVP araması
2. Sonra provider alanları için FTS destekleyen RPC

Pragmatik öneri:

- İlk teslimatta `ilike` + filtre ile çalışır sürüm çıkar.
- Aynı faz içinde ikinci adım olarak `search_providers` RPC eklenir.

RPC aday imzası:

`search_providers(
  p_query text default null,
  p_category_id uuid default null,
  p_city text default null,
  p_district text default null,
  p_min_rating numeric default null,
  p_sort_by text default 'rating'
)`

### UI ekranı

Yeni ekran:

- `lib/features/catalog/presentation/screens/provider_search_screen.dart`

Yeni widget’lar:

- `provider_search_bar.dart`
- `provider_filter_sheet.dart`
- `provider_search_result_card.dart`
- `provider_search_empty_state.dart`

Davranış:

- search input debounce
- filtre bottom sheet
- loading / empty / error state
- sonuç kartından public profile’a geçiş

### Search sonuç kartı içeriği

- avatar
- provider adı
- kategori
- şehir/ilçe
- rating
- review sayısı
- iş sayısı
- favori ikonu

### Kabul kriterleri

- Query ile provider listesi filtrelenebiliyor.
- Kategori/lokasyon/rating filtreleri birlikte çalışıyor.
- Sonuç kartından provider detayına gidilebiliyor.

---

## 5. Route, Navigasyon ve Ekran Yerleşimi

### Yeni route’lar

Önerilen eklemeler:

- `RoutePaths.providerSearch`
- `RoutePaths.providerPublicProfile`
- `RoutePaths.favoriteProviders`
- `RoutePaths.reviewCreate`

### Giriş noktaları

- `customer_home_screen.dart` içindeki arama alanı gerçek arama ekranına yönlendirir
- **"Keşfet" tab'ı** (bottom navigation index 1) — şu anda `onTap: () {}` ile tamamen
  boş. Bu tab provider search ekranına yönlendirilmeli; arama alanına ek olarak en
  doğal ikinci giriş noktasıdır.
- uygun kart ve liste aksiyonları public provider profile açar
- appointment/job detayında review CTA görünür
- müşteri profil veya home secondary CTA içinden favoriler ekranı açılır

### Guard davranışı

- search ekranı auth gerektirir
- favorite ekranı customer kullanıcıya özel olmalı
- review create ekranı customer + eligible job state ile açılmalı

UI guard tek başına yeterli değildir; repository/DB doğrulaması korunmalıdır.

---

## 6. Test Planı

### Unit test

Eklenmesi gereken temel testler:

- `ReviewRepository.canReview`
- `ReviewRepository.getReviewByJob`
- favorite repository add/remove/isFavorite
- provider search filter mapping
- rating stars widget davranışı

Önerilen dosyalar:

- `test/features/reviews/data/review_repository_test.dart`
- `test/features/favorites/data/favorite_provider_repository_test.dart`
- `test/features/catalog/data/provider_search_repository_test.dart`

### Controller test

- review submit success/failure
- duplicate submit lock
- favorite toggle optimistic/non-optimistic davranış
- search controller loading-success-error akışı

### Widget test

- review form validation
- public provider profile empty review state
- favorite list empty state
- search screen filter rendering

### Manuel doğrulama

1. Tamamlanmış iş için müşteri review bırakır.
2. Aynı işe ikinci kez review açmaya çalışınca engellenir.
3. Review sonrası provider public profilde rating güncellenir.
4. Search ile provider bulunur ve detaya gidilir.
5. Provider favorilenir, favoriler ekranında görünür, kaldırılabilir.

### Faz sonu komutları

```bash
flutter analyze
flutter test
flutter test --coverage
```

---

## Önerilen Uygulama Sırası

## Sprint 1: Data ve güvenlik

1. Review unique constraint ve `on_review_deleted` trigger migration
2. `favorite_providers` migration + RLS + index
3. Provider search için repository sorgusu veya RPC
4. Domain modelleri ve repository testleri

## Sprint 2: Review ve public provider profile

1. Review controller + form ekranı
2. Appointment completed `context.pop(true)` davranışını düzeltme (review CTA görünürlüğü için)
3. Review CTA’yı appointment/job detail’e bağlama (+ `JobAcceptedActionPanel` değerlendirilecek)
4. Public provider profile view modeli (mevcut `providerProfileByIdProvider` genişletilerek)
5. Review listesi ve rating özeti UI

## Sprint 3: Search ve favorites UI

1. Provider search ekranı
2. "Keşfet" tab'ının search ekranına bağlanması
3. Filtre sheet ve sonuç kartları
4. Favorite toggle entegrasyonu (public profil + search kartı)
5. Favoriler ekranı

## Sprint 4: Stabilizasyon

1. Router cleanup
2. Empty/loading/error state polish
3. Test açıklarını kapatma
4. Analyze/test/coverage doğrulama

---

## Riskler ve Önlemler

### 1. Public provider veri modeli dağınık olabilir

Risk:
Mevcut profil verisi “self profile” odaklı; public kullanım için yeniden sorgu
toplanması gerekebilir.

Önlem:
Tek bir “public provider detail” repository metodu tasarlanmalı; ekran katmanı farklı
kaynakları kendisi birleştirmemeli.

### 2. Review tetiği yanlış ekranda kaybolabilir

Risk:
Tamamlanan işe ulaşım kullanıcı için yeterince görünür olmazsa feature teknik olarak
çalışır ama kullanılamaz kalır.

Önlem:
CTA en az bir ana detay ekranında görünür olmalı; ayrıca geçmiş listede badge/label
eklenmesi backlog’a yazılmalı.

### 3. Search performansı join sorgularında düşebilir

Risk:
Provider, profile ve category join’leri ile `ilike` sorgusu büyüyebilir.

Önlem:
İlk sürümde düşük hacimde repository yaklaşımı yeterli; performans sorunu görülürse
RPC + ek index ile optimize edilir.

### 4. Favorites role kısıtı unutulabilir

Risk:
Provider hesabı veya admin yanlışlıkla favorite endpoint’lerini kullanabilir.

Önlem:
UI yanında repository ve RLS düzeyinde customer sahipliği doğrulanmalı.

### 5. Appointment completed pop review CTA’yı engeller

Risk:
`appointment_detail_screen.dart:70` satırındaki `context.pop(true)` çağrısı, customer
completed status’ünü gördüğü anda sayfadan atar. Review CTA aynı ekrana eklenirse
kullanıcı butonu görmeden sayfa kapanır.

Önlem:
Review CTA implementasyonu sırasında bu `pop` davranışı değiştirilmeli; pop sadece
review gönderildikten sonra veya kullanıcı "Atla" dedikten sonra yapılmalı.

### 6. Review silme trigger’ı eksik

Risk:
Mevcut `update_provider_rating()` trigger’ı sadece INSERT için çalışıyor. Admin bir
review silerse `avg_rating` ve `total_reviews` güncellenmez, profil verisi bozulur.

Önlem:
`on_review_deleted` trigger’ı eklenmeli veya mevcut trigger INSERT+DELETE kapsayacak
şekilde genişletilmeli.

---

## Faz 8 Tamamlanma Tanımı

Bu plan, aşağıdaki çıktılar üretildiğinde tamamlanmış sayılmalı:

- customer completed job için review bırakabiliyor
- review sonrası ve review silindiğinde provider rating özeti doğru güncelleniyor
- provider public profilinde review listesi ve rating özeti görünüyor
- customer provider arayıp filtreleyebiliyor ("Keşfet" tab’ı ve arama alanı çalışıyor)
- customer provider’ı favorileyip favori listesini görebiliyor
- aynı işe ikinci review DB seviyesinde engelleniyor
- appointment completed sonrası review CTA görünür durumda (erken pop yok)
- route ve state akışları stabil
- `flutter analyze` ve `flutter test` temiz

---

## Net Görev Listesi

1. `reviews` için duplicate koruması (unique constraint) ve `on_review_deleted` trigger migration’ını yaz.
2. `favorite_providers` tablo + RLS + repository oluştur, `AppConstants.maxFavorites` limitini tanımla.
3. Review eligibility kontrolünü (`canReview`, `getReviewByJob`) ve controller/form ekranını tamamla.
4. Appointment completed `context.pop(true)` davranışını review CTA görünecek şekilde düzelt.
5. Public provider profil ekranını self profile’dan ayır, mevcut `providerProfileByIdProvider`’ı genişlet.
6. Provider search repository/API yolunu belirle ve uygula.
7. Provider search ekranı + filtreleme UI’ını yap, "Keşfet" tab’ını search ekranına bağla.
8. Favori toggle’ı public profil ve search kartına entegre et, favoriler ekranını yap.
9. Tüm yeni route’ları `app_router.dart` ve `route_paths.dart` içinde tanımla.
10. Unit/controller/widget testlerini ekle.
11. `flutter analyze`, `flutter test`, `flutter test --coverage` ile doğrula.
