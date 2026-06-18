# Faz 7 Planı: Acil Servis ve Canlı Konum

## Amaç

Bu fazın amacı, Servio'nun ödeme bağımsız en güçlü ayırt edici akışını MVP
seviyesinde tamamlamaktır: müşteri tek adımda acil servis çağrısı oluşturur,
uygun hizmet verenler hızlıca haberdar edilir, çağrı kabul sonrası iki taraf
canlı konum ve yaklaşma durumunu görebilir.

Bu faz sonunda ürün şu omurgaya sahip olmalıdır:

- müşteri acil çağrı açabilir,
- sistem uygun provider havuzunu server tarafında seçer,
- uygun provider’lara bildirim gider,
- provider çağrıyı kabul eder veya teklif verir,
- kabul sonrası canlı konum/mesafe takibi başlar,
- provider “yola çıktı” durumu müşteriye bildirilir.

---

## Kapsam

### Dahil

1. `live_locations` veri modeli, migration ve RLS
2. Acil servis iş oluşturma akışı
3. Harita / pin / GPS konum seçimi
4. Radius + kategori + uygunluk bazlı provider dispatch
5. Acil servis listeleme ve kabul akışı
6. Canlı konum paylaşımı ve mesafe takibi
7. “Yola çıktı” durumu ve notification entegrasyonu
8. Test, edge case ve doğrulama

### Hariç

- Gelişmiş rota optimizasyonu
- Çok duraklı rota / filo yönetimi
- Harici map optimization servisleri
- Acil servis için dinamik komisyon/ödeme farkları
- Çok gelişmiş geo-index tuning

---

## Mevcut Durum Özeti

Kod ve doküman tarafında bazı temel taşlar hazır, ancak uçtan uca akış yok:

- `jobs` içinde `is_urgent`, `latitude`, `longitude`, `city`, `district`
  alanları var:
  [job.dart](/Users/mehmetakif/projects/servio/lib/features/jobs/domain/job.dart:1)
- `provider_profiles` içinde `emergency_service` ve `emergency_radius_km`
  alanları var:
  [supabase_profile_repository.dart](/Users/mehmetakif/projects/servio/lib/features/profile/data/supabase_profile_repository.dart:26)
- `JobRepository.getAvailableJobs()` tarafında `urgentOnly` filtresi var:
  [job_repository.dart](/Users/mehmetakif/projects/servio/lib/features/jobs/data/job_repository.dart:52)
- `live_locations` tablo şeması dokümanda tanımlı ama migration olarak henüz yok:
  [01-database-schema.md](/Users/mehmetakif/projects/servio/docs/01-database-schema.md:524)
- Edge Function dokümanında `send-emergency-call-notification` ve
  `send-provider-en-route-notification` hedefi var:
  [07-edge-functions.md](/Users/mehmetakif/projects/servio/docs/07-edge-functions.md:511)

Kritik eksikler:

- `live_locations` migration yok
- Flutter tarafında harita/GPS/pin akışı yok
- acil servis CTA ve ayrı müşteri akışı yok
- provider için “yakındaki acil çağrılar” ekranı yok
- dispatch kuralı server-side uygulanmıyor
- canlı konum paylaşım servisi ve stream yok
- `provider_en_route` benzeri ara durum modeli eksik

---

## Bağımlılıklar ve Ön Koşullar

Bu faz için mevcut repo durumunda yeterli ön koşullar:

1. job oluşturma omurgası var
2. provider verification/status yapısı var
3. notification feature iskeleti var
4. auth + router altyapısı hazır

Bu faz başlamadan netleştirilmesi gereken teknik kararlar:

1. harita kütüphanesi:
   `google_maps_flutter` mı, başka bir çözüm mü
2. konum alma:
   `geolocator` / `permission_handler` birlikte mi kullanılacak
3. canlı konum güncelleme sıklığı:
   süre bazlı mı, mesafe bazlı mı
4. acil çağrı kabul modeli:
   direkt `offer` üzerinden mi, özel RPC ile mi

Önerilen varsayımlar:

- harita için `google_maps_flutter`
- konum için `geolocator`
- canlı konum için 5-10 saniye aralıklı veya anlamlı hareket bazlı güncelleme
- kabul modeli için mevcut `offers` omurgasını yeniden kullanma

---

## Fazın Ana Mimari Kararları

## 1. Acil servis ayrı feature olarak modellenmeli

Bu iş `jobs` içine küçük eklemelerle yürür, ama presentation ve controller
katmanında ayrı bir feature sınırı daha temiz olur.

Önerilen yapı:

`lib/features/emergency/`

- `data/`
- `domain/`
- `presentation/controllers/`
- `presentation/screens/`
- `presentation/widgets/`

Sebep:

- normal job create akışı ile acil akışın UX’i farklı
- canlı konum ve dispatch logic’i tek yerde toplanmalı
- test kapsamı daha net olur

## 2. Temel veri taşıyıcısı yine `jobs` olmalı

Ayrı `emergency_calls` tablosu açmak yerine ilk sürümde acil servis çağrısı,
`jobs.is_urgent = true` ile temsil edilmeli.

Ek job alanları gerekiyorsa migration ile tamamlanmalı:

- `emergency_radius_km`
- `live_location_enabled`

Bu alanlar dokümanda zaten hedeflenmiş:
  [01-database-schema.md](/Users/mehmetakif/projects/servio/docs/01-database-schema.md:155)

Bu yaklaşımın faydası:

- mevcut job-detail / offer / appointment zinciri korunur
- gereksiz tablo çoğalmaz
- provider tarafı mevcut talepler mantığıyla çalışır

## 3. Dispatch client tarafında yapılmamalı

Kategori, mesafe, müsaitlik ve onay kuralları Edge Function veya RPC tarafında
çalışmalı. Doküman da bunu öneriyor:
  [07-edge-functions.md](/Users/mehmetakif/projects/servio/docs/07-edge-functions.md:524)

---

## İş Paketleri

## 1. Veri Modeli ve Migration Katmanı

### Hedef

Acil servis ve canlı konum akışını DB seviyesinde güvenli şekilde taşımak.

### Gerekli migration’lar

#### A. `live_locations` tablosu

Dokümandaki şemaya uygun migration eklenmeli:

- `id`
- `job_id`
- `profile_id`
- `latitude`
- `longitude`
- `heading`
- `speed`
- `accuracy`
- `expires_at`
- `created_at`

Kaynak:
  [01-database-schema.md](/Users/mehmetakif/projects/servio/docs/01-database-schema.md:526)

#### B. `jobs` tablosu genişletmesi

Dokümanla uyum için `jobs` üzerinde aşağıdaki alanlar kontrol edilmeli:

- `emergency_radius_km numeric(5,2) default 5.00`
- `live_location_enabled boolean default false`

Mevcut migration’larda bunlar görünmüyor; bu yüzden ek migration gerekli.

#### C. Durum alanı genişletmesi

Canlı konum ve “yola çıktı” akışı için mevcut durum modeli yetersiz olabilir.

Bugünkü durum:

- `AppointmentStatus`: `scheduled`, `in_progress`, `completed`, `cancelled`
  [appointment_status.dart](/Users/mehmetakif/projects/servio/lib/features/appointments/domain/appointment_status.dart:1)

Önerilen ek durum:

- `provider_en_route`

Karar:

- Bu durum `appointments` üzerinde mi tutulacak,
- yoksa `jobs` üzerinde mi,
- yoksa ayrı event mantığıyla mı ilerleyecek

MVP için öneri:

- `appointments.status` içine `provider_en_route` eklenmeli
- müşteri tarafında takip ekranı buna göre ilerlemeli

### RLS işleri

`live_locations` için açık ve uygulanabilir policy’ler migration’a yazılmalı:

- işin müşterisi okuyabilir
- ilgili provider okuyabilir
- admin okuyabilir
- sadece iş tarafları insert edebilir
- eski/süresi dolmuş kayıtlar istemcide görünmemeli

Referans:
  [02-rls-policies.md](/Users/mehmetakif/projects/servio/docs/02-rls-policies.md:408)

### Kabul kriterleri

- `live_locations` migration uygulanır
- `jobs` acil servis alanlarını taşır
- canlı konum verisi yetkisiz kullanıcıya görünmez

---

## 2. Domain ve Repository Katmanı

### Hedef

Acil servis ve canlı konum için temiz repository/domain API oluşturmak.

### Yeni domain modelleri

Önerilen dosyalar:

- `lib/features/emergency/domain/live_location.dart`
- `lib/features/emergency/domain/emergency_dispatch_result.dart`
- `lib/features/emergency/domain/emergency_job_request.dart`

`LiveLocation` alanları:

- `id`
- `jobId`
- `profileId`
- `latitude`
- `longitude`
- `heading`
- `speed`
- `accuracy`
- `expiresAt`
- `createdAt`

### Repository önerileri

#### `EmergencyRepository`

Metotlar:

- `createEmergencyJob(...)`
- `getNearbyEmergencyJobs(...)`
- `acceptEmergencyCall(...)`
- `streamEmergencyJob(jobId)`
- `markProviderEnRoute(appointmentId or jobId)`

#### `LiveLocationRepository`

Metotlar:

- `updateLiveLocation(...)`
- `streamLiveLocations(jobId)`
- `deleteExpiredLocations()` opsiyonel

### Mevcut repository genişletmeleri

`JobRepository` şu açılardan genişletilebilir:

- `createEmergencyJobFromMap`
- provider tarafında acil çağrı listeleme için uygun metot

Ancak emergency-specific logic doğrudan `JobRepository` içine yığılmamalı.

### Server-side kontratlar

Dokümana göre hedef servisler:

- `EmergencyDispatchService`
- `LocationService`

Kaynaklar:
  [08-api-specifications.md](/Users/mehmetakif/projects/servio/docs/08-api-specifications.md:255)
  [08-api-specifications.md](/Users/mehmetakif/projects/servio/docs/08-api-specifications.md:505)

### Kabul kriterleri

- Flutter katmanı emergency ve live location verisini tipli modellerle kullanır
- dispatch/kabul/stream akışları repository düzeyinde izole olur

---

## 3. Müşteri Akışı: Acil Servis Çağrısı

### Hedef

Müşteri minimum adımla acil çağrı oluşturabilsin.

### Giriş noktaları

Önerilen yüzeyler:

1. `CustomerHomeScreen` içinde görünür bir acil CTA
2. kategori seçimi sonrası “Normal Talep” / “Acil Servis” ayrımı

### Yeni ekran önerileri

- `emergency_request_screen.dart`
- `emergency_location_picker_screen.dart`
- `emergency_request_success_screen.dart`

### Form alanları

MVP için minimum:

- kategori
- kısa başlık
- açıklama
- mevcut konum kullan / pin ile seç
- radius (default 5 km, opsiyonel düzenlenebilir)
- medya opsiyonel

### UX kuralı

Acil ekran normal job wizard kadar uzun olmamalı.

Önerilen akış:

1. kategori
2. konum onayı
3. kısa açıklama
4. gönder

### Teknik not

Mevcut `job_create_screen.dart` acil akış için fazla ağır.
Ortak validation/util kullanılsın, ama UI ayrı tutulmalı.

### Kabul kriterleri

- müşteri acil CTA’yı görür
- konumu doğrular
- acil çağrıyı gönderir
- çağrı `jobs.is_urgent = true` olarak oluşur

---

## 4. Harita, GPS ve Konum Seçimi

### Hedef

Kullanıcı konumunu güvenilir ve anlaşılır biçimde seçebilsin.

### Gereken entegrasyonlar

- GPS izin yönetimi
- mevcut konumu alma
- harita üzerinde pin bırakma
- şehir/ilçe/adres çözümleme gerekiyorsa reverse geocoding

### Paket kararları

Önerilen:

- `geolocator`
- `google_maps_flutter`
- gerekiyorsa `geocoding`

### UI davranışları

- izin yoksa açıklayıcı state
- GPS başarısızsa manuel pin fallback
- seçilen konum metin olarak da gösterilmeli

### Veri doğrulama

- latitude / longitude zorunlu
- radius pozitif olmalı
- konum yoksa acil talep gönderilememeli

### Kabul kriterleri

- kullanıcı GPS ile konum alabilir
- isterse pin ile düzeltebilir
- job’a koordinat doğru yazılır

---

## 5. Provider Dispatch ve Bildirim

### Hedef

Sadece uygun provider’lar acil çağrıyı almalı.

### Uygunluk kuralları

Provider seçiminde minimum şartlar:

- `verification_status = approved`
- `is_available = true`
- `emergency_service = true`
- kategori eşleşmesi
- provider’ın servis yarıçapı içinde olması
- opsiyonel: aynı şehir/ilçe ön filtresi

### Nerede çalışmalı

Server-side:

- Edge Function veya RPC
- service role ile provider adayları bulunur
- bildirim token’ları toplanır
- push gönderilir

### Önerilen server parçaları

- `send-emergency-call-notification`
- dispatch helper RPC veya function

Doküman referansı:
  [07-edge-functions.md](/Users/mehmetakif/projects/servio/docs/07-edge-functions.md:519)

### Provider listeleme yaklaşımı

İki katman önerilir:

1. push notification
2. provider uygulamasında “Acil Çağrılar” listesi

Bu liste, provider kendi uygunluk alanı dışındaki çağrıları okuyamasın diye
server tarafında filtrelenmeli.

### Kabul kriterleri

- uygun provider’lara bildirim gider
- uygun olmayan provider çağrıyı listede göremez
- dispatch client tarafında manipüle edilemez

---

## 6. Provider Akışı: Acil Çağrıyı Görme ve Kabul

### Hedef

Provider yakındaki acil çağrıları görüp hızlı aksiyon alabilsin.

### Yeni ekran önerileri

- `provider_emergency_jobs_screen.dart`
- `provider_emergency_job_detail_screen.dart`

### İşlevler

- acil çağrılar ayrı rozet ile listelenir
- mesafe bilgisi gösterilir
- kategori, ilçe, müşteri, açıklama gösterilir
- provider direkt kabul edebilir veya teklif verebilir

### Kabul modeli

MVP için en pratik seçenek:

- kabul işlemi mevcut `offer` oluşturma akışını hızlılaştırarak yapılır
- istenirse “Hemen Kabul Et” butonu altında fiyat ön tanımlı veya boş bir
  hızlı teklif ekranı açılır

Alternatif:

- `acceptEmergencyCall` ile özel teklif ve atama oluşturulur

### Ek iş kuralı

İlk kabul edenin kazanması kuralı varsa race condition server-side çözülmeli.

Öneri:

- RPC içinde job status kontrol edilerek atomik kabul yapılmalı

### Kabul kriterleri

- provider yakın acil çağrıları görebilir
- çağrıyı kabul ettiğinde diğer provider’lar için çağrı kapanır veya pasifleşir

---

## 7. Canlı Konum ve Mesafe Takip Ekranı

### Hedef

Kabul sonrası iki taraf gerçek zamanlı yaklaşma bilgisini görebilsin.

### Yeni ekran önerileri

- `live_tracking_screen.dart`

Kullanım yüzeyleri:

- müşteri appointment/job detail üzerinden
- provider active emergency job üzerinden

### Ekran içeriği

- harita
- müşteri konumu
- provider konumu
- tahmini mesafe
- son güncelleme zamanı
- provider durum chip’i (`yolda`, `ulaştı`, `iş başladı`)

### Veri akışı

- provider cihazı belirli aralıklarla `live_locations` update eder
- müşteri stream ile son provider konumunu izler
- müşteri isterse kendi konumunu da paylaşabilir

### Temizleme / TTL

`live_locations.expires_at` aktif kullanılmalı.

Öneri:

- her update `now + 60s` veya `now + 90s`
- stream tarafı `expires_at > now()` filtreler
- eski kayıtlar cron/cleanup ile sonradan temizlenebilir

### Kabul kriterleri

- canlı konum stream çalışır
- mesafe bilgisi güncellenir
- eski konum kayıtları canlı akışta görünmez

---

## 8. “Yola Çıktı” Durumu ve Notification

### Hedef

Provider yola çıktığını işaretlediğinde müşteri anında haberdar olsun.

### Domain etkisi

Ara durum gereklidir:

- `provider_en_route`

Bu durum hangi tabloda tutulacak kararı migration kısmında netleştirilmeli.

### UI yüzeyleri

- provider tarafında “Yola Çıktım” butonu
- müşteri tarafında notification ve ekran state değişimi

### Notification entegrasyonu

Doküman hedefi:

- `send-provider-en-route-notification`

Kaynak:
  [07-edge-functions.md](/Users/mehmetakif/projects/servio/docs/07-edge-functions.md:520)

### Kabul kriterleri

- provider tek aksiyonla “yola çıktı” durumuna geçer
- müşteri push notification alır
- takip ekranı bu durumu yansıtır

---

## 9. Router ve Uygulama Entegrasyonu

### Yeni route önerileri

`route_paths.dart` için:

- `emergencyRequest`
- `emergencyLocationPicker`
- `providerEmergencyJobs`
- `providerEmergencyJobDetail`
- `liveTracking`

### Mevcut ekran entegrasyonları

- `CustomerHomeScreen` içine acil CTA
- `ProviderHomeScreen` içine acil çağrı listesi giriş yüzeyi
- `job_detail_screen.dart` veya `appointment_detail_screen.dart` üzerinden
  tracking ekranı erişimi

### Guard davranışı

- pending provider acil çağrı kabul edemez
- customer olmayan kullanıcı acil talep oluşturamaz
- tracking ekranı sadece iş taraflarına açık olmalı

---

## 10. Test Planı

### Unit test

- emergency request payload mapping
- provider eligibility filter logic
- live location model serialization
- distance calculation helper

### Repository test

- `createEmergencyJob`
- `getNearbyEmergencyJobs`
- `acceptEmergencyCall`
- `updateLiveLocation`
- `streamLiveLocations`

### Controller test

- location permission success/failure
- emergency request submit
- provider accept race/failure
- tracking state updates

### Widget test

- acil CTA görünürlüğü
- location permission denied state
- empty emergency list
- tracking loading/error state

### Manuel test senaryoları

1. müşteri acil çağrı oluşturur
2. uygun provider push alır
3. provider çağrıyı açar ve kabul eder
4. müşteri kabul bilgisini görür
5. provider “yola çıktı” der
6. müşteri push alır
7. iki taraf canlı konum/mesafe takibini görür

### Faz sonu komutları

```bash
flutter analyze
flutter test
flutter test --coverage
```

---

## Önerilen Uygulama Sırası

## Sprint 1: Data ve server-side temel

1. `live_locations` migration + index + RLS
2. `jobs` acil servis alanı migration’ları
3. `provider_en_route` durum kararı ve schema güncellemesi
4. emergency repository/domain iskeleti

## Sprint 2: Müşteri acil çağrı oluşturma

1. GPS izin ve konum alma
2. harita/pin ekranı
3. emergency request screen
4. create emergency job submit akışı

## Sprint 3: Provider dispatch ve kabul

1. dispatch Edge Function/RPC
2. provider emergency list screen
3. accept emergency call akışı
4. notification entegrasyonu

## Sprint 4: Canlı konum ve “yola çıktı”

1. live tracking screen
2. provider live location update
3. customer stream izleme
4. en-route notification

## Sprint 5: Stabilizasyon

1. route guard ve permission düzeltmeleri
2. race condition ve expiry edge case’leri
3. testler
4. gerçek cihaz konum denemeleri

---

## Riskler ve Önlemler

### 1. Geo filtreleme doğruluğu

Risk:
provider uygunluğu yanlış hesaplanabilir.

Önlem:
ilk sürümde şehir/ilçe + radius birlikte kullanılmalı; mesafe hesabı server-side
tek yardımcı fonksiyonda toplanmalı.

### 2. Konum izni reddi

Risk:
acil çağrı akışı kullanıcı izin vermezse tıkanabilir.

Önlem:
manuel pin seçimi fallback’i zorunlu olmalı.

### 3. Canlı konum trafik yükü

Risk:
çok sık update gereksiz yük oluşturur.

Önlem:
throttle/debounce ve TTL kullanımı şart.

### 4. Provider kabul race condition

Risk:
aynı acil çağrıyı birden fazla provider kabul edebilir.

Önlem:
atomik RPC/transaction tabanlı kabul uygulanmalı.

### 5. Ara durum eksikliği

Risk:
`provider_en_route` gibi durumlar eklenmeden UI state karmaşıklaşır.

Önlem:
fazın başında state machine netleştirilmeli; sonradan UI’ye bırakılmamalı.

---

## Faz 7 Tamamlanma Tanımı

Bu faz aşağıdaki çıktılarla tamamlanmış sayılmalı:

- müşteri acil servis çağrısı oluşturabiliyor
- uygun provider’lar server-side kurallarla bulunuyor
- provider acil çağrıyı görebiliyor ve kabul edebiliyor
- canlı konum paylaşımı ve mesafe takibi çalışıyor
- “yola çıktı” bildirimi çalışıyor
- `flutter analyze` ve ilgili testler temiz

---

## Net Görev Listesi

1. `live_locations` migration ve RLS ekle.
2. `jobs` için eksik acil servis alanlarını ve gerekli state machine güncellemelerini ekle.
3. `lib/features/emergency/` altında domain/repository/controller yapısını kur.
4. Müşteri için acil çağrı oluşturma ekranını ve konum seçimini ekle.
5. Provider için acil çağrı listeleme ve kabul akışını ekle.
6. Dispatch ve notification logic’ini Edge Function/RPC ile bağla.
7. Canlı konum tracking ekranını ekle.
8. “Yola çıktı” durumunu ve bildirimini bağla.
9. Unit/repository/controller/widget testlerini ekle.
10. Gerçek cihaz konum testleriyle doğrula.
