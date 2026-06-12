# Teklif Modülü — Uygulama Planı

## Hedef

Talep oluşturma akışından sonra hizmet verenin uygun talepleri görebildiği, teklif
verebildiği; müşterinin gelen teklifleri görüntüleyip kabul/reddedebildiği MVP teklif
akışını tamamlamak.

Bu modül, sonraki `appointments`, `payments`, `chat` ve `notifications` modüllerine
temiz veri ve durum geçişi sağlayacak şekilde tasarlanır.

---

## Kapsam

### Dahil

- Hizmet veren için uygun açık talepler listesi.
- Talep detayında hizmet veren için teklif verme aksiyonu.
- Teklif oluşturma formu:
  - fiyat
  - açıklama
  - tahmini süre
- Hizmet verenin kendi tekliflerini görmesi.
- Müşterinin kendi talebine gelen teklifleri görmesi.
- Müşterinin teklifi kabul etmesi veya reddetmesi.
- Teklif kabul edilince:
  - seçilen teklif `accepted`
  - aynı talepteki diğer pending teklifler `rejected`
  - iş durumu `accepted`
- Teklif oluşturulunca iş durumu `pending` ise `offered` yapılır.
- Onaylı hizmet veren dışındaki kullanıcıların teklif verememesi.
- Controller, repository ve temel UI testleri.

### Hariç

- Ödeme başlatma ve Iyzico escrow.
- Randevu tarihi seçimi ve appointment oluşturma.
- Chat/conversation başlatma.
- Push notification gönderimi.
- Acil servis kabul akışı.
- Fotoğraf/video upload entegrasyonu.

Bu hariçler ayrı modüllerde ele alınacak. Teklif kabulü sonrası sadece state geçişleri
hazırlanır.

---

## Mevcut Durum

### Var Olan Altyapı

- `lib/features/offers/domain/offer.dart`
- `lib/features/offers/domain/offer_status.dart`
- `lib/features/offers/data/offer_repository.dart`
- `lib/features/offers/presentation/controllers/offer_providers.dart`
- `lib/features/jobs/data/job_repository.dart`
- `lib/features/jobs/presentation/screens/job_detail_screen.dart`
- `lib/features/jobs/presentation/controllers/job_detail_controller.dart`
- `lib/features/jobs/presentation/screens/my_jobs_screen.dart`
- `lib/features/catalog/presentation/screens/provider_home_screen.dart`
- `docs/01-database-schema.md`
- `docs/02-rls-policies.md`

### Eksikler

- Hizmet verenin gerçek açık talep listesi yok veya home ekranında dummy/pasif içerik var.
- Talep detayında role göre müşteri/hizmet veren davranışı ayrışmıyor.
- Teklif formu ekranı yok.
- Hizmet verenin kendi teklifleri için ekran yok.
- Teklif kabul/reddetme işlemleri repository seviyesinde atomik değil.
- Kabul edilen teklif sonrası diğer teklifleri reddeden güvenli operasyon yok.
- `offers` controller mevcut ama feature akışını taşıyacak kadar ayrıntılı değil.
- Test kapsamı yok.

---

## İş Kuralları

### Teklif Verme

1. Sadece `provider` rolündeki kullanıcı teklif verebilir.
2. Sadece `verification_status = approved` olan hizmet veren teklif verebilir.
3. Hizmet veren sadece kendi `category_id` değeriyle eşleşen açık taleplere teklif verebilir.
4. Açık talep durumları:
   - `pending`
   - `offered`
5. `accepted`, `in_progress`, `completed`, `cancelled` durumundaki taleplere teklif verilemez.
6. Aynı hizmet veren aynı talebe birden fazla aktif teklif veremez.
7. Teklif fiyatı zorunlu ve `> 0` olmalı.
8. Tahmini süre opsiyonel ama girilirse boş string olarak kaydedilmemeli.
9. Açıklama opsiyonel ama girilirse trim edilerek kaydedilmeli.
10. Teklif oluşturulduktan sonra talep `pending` ise `offered` yapılmalı.

### Teklif Görüntüleme

1. Müşteri sadece kendi talebine gelen teklifleri görebilir.
2. Hizmet veren sadece kendi tekliflerini görebilir.
3. Hizmet veren açık talep detayında kendi teklif durumunu görebilmeli:
   - teklif yok
   - teklif beklemede
   - teklif kabul edildi
   - teklif reddedildi
   - teklif iptal edildi

### Teklif Kabul / Red

1. Sadece talebin sahibi müşteri teklifi kabul veya reddedebilir.
2. Sadece `pending` durumundaki teklif kabul edilebilir.
3. Teklif kabul edilince:
   - seçilen teklif `accepted`
   - talep `accepted`
   - aynı `job_id` altındaki diğer `pending` teklifler `rejected`
4. Teklif reddedilince sadece ilgili teklif `rejected` olur.
5. Talep `accepted` olduktan sonra başka teklif kabul edilemez.
6. Kabul işlemi mümkünse tek RPC/transaction ile yapılmalı.

---

## Veri Modeli ve Backend İhtiyaçları

### Mevcut Tablolar

`offers` tablosu MVP için yeterli alanlara sahip:

- `id`
- `job_id`
- `provider_id`
- `price`
- `description`
- `estimated_duration`
- `status`
- `created_at`
- `updated_at`

`jobs.status` değerleri teklif akışı için yeterli:

- `pending`
- `offered`
- `accepted`
- `in_progress`
- `completed`
- `cancelled`

### Önerilen Migration

Yeni tablo gerekmiyor; fakat veri bütünlüğü için aşağıdaki eklemeler önerilir.

Dosya:

`supabase/migrations/<timestamp>_harden_offer_flow.sql`

İçerik:

```sql
-- Aynı hizmet veren aynı talebe birden fazla aktif/pending teklif açamasın.
CREATE UNIQUE INDEX IF NOT EXISTS idx_offers_unique_provider_job
  ON public.offers(job_id, provider_id)
  WHERE status IN ('pending', 'accepted');

-- Listeleme performansı.
CREATE INDEX IF NOT EXISTS idx_offers_job_status
  ON public.offers(job_id, status);

CREATE INDEX IF NOT EXISTS idx_offers_provider_status
  ON public.offers(provider_id, status);
```

### RPC: Teklif Kabul Etme

Kabul işlemi çoklu update gerektirdiği için client tarafında ayrı ayrı update yapmak
yerine Supabase RPC önerilir.

Fonksiyon adı:

`accept_offer`

Parametreler:

- `p_offer_id uuid`

Davranış:

1. Offer satırı bulunur.
2. İlgili job bulunur.
3. `jobs.customer_id = auth.uid()` kontrol edilir.
4. Job status `pending` veya `offered` değilse hata döner.
5. Offer status `pending` değilse hata döner.
6. Seçilen teklif `accepted` yapılır.
7. Aynı job altındaki diğer pending teklifler `rejected` yapılır.
8. Job `accepted` yapılır.
9. Kabul edilen offer döner.

Örnek taslak:

```sql
CREATE OR REPLACE FUNCTION public.accept_offer(p_offer_id uuid)
RETURNS public.offers
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public
AS $$
DECLARE
  v_offer public.offers;
  v_job public.jobs;
BEGIN
  SELECT * INTO v_offer
  FROM public.offers
  WHERE id = p_offer_id
  FOR UPDATE;

  IF NOT FOUND THEN
    RAISE EXCEPTION 'offer_not_found';
  END IF;

  SELECT * INTO v_job
  FROM public.jobs
  WHERE id = v_offer.job_id
  FOR UPDATE;

  IF NOT FOUND THEN
    RAISE EXCEPTION 'job_not_found';
  END IF;

  IF v_job.customer_id <> auth.uid() THEN
    RAISE EXCEPTION 'not_job_owner';
  END IF;

  IF v_job.status NOT IN ('pending', 'offered') THEN
    RAISE EXCEPTION 'job_not_open_for_acceptance';
  END IF;

  IF v_offer.status <> 'pending' THEN
    RAISE EXCEPTION 'offer_not_pending';
  END IF;

  UPDATE public.offers
  SET status = 'rejected', updated_at = now()
  WHERE job_id = v_offer.job_id
    AND id <> v_offer.id
    AND status = 'pending';

  UPDATE public.offers
  SET status = 'accepted', updated_at = now()
  WHERE id = v_offer.id
  RETURNING * INTO v_offer;

  UPDATE public.jobs
  SET status = 'accepted', updated_at = now()
  WHERE id = v_offer.job_id;

  RETURN v_offer;
END;
$$;
```

Not: `SECURITY DEFINER` fonksiyonu migration içinde güvenli `search_path`, explicit owner ve
gerekli `GRANT EXECUTE` ayarlarıyla tanımlanmalı.

### RLS Kontrolü

Mevcut `docs/02-rls-policies.md` teklif akışı için genel olarak doğru. Uygulama sırasında
aşağıdaki noktalar test edilmeli:

- Pending provider teklif veremez.
- Başka kategorideki provider ilgili job'a teklif veremez.
- Customer başkasının teklifini göremez.
- Provider başkasının teklifini göremez.
- Customer sadece kendi job offer status değerlerini değiştirebilir.
- RPC sadece job owner için çalışır.

---

## Repository Planı

Dosya:

`lib/features/offers/data/offer_repository.dart`

### Eklenecek Metotlar

```dart
Future<Offer> createOfferForJob({
  required String jobId,
  required String providerId,
  required double price,
  String? description,
  String? estimatedDuration,
});

Future<Offer> createOfferFromMap(Map<String, dynamic> data);

Future<Offer?> getProviderOfferForJob({
  required String jobId,
  required String providerId,
});

Future<Offer> rejectOffer(String offerId);

Future<Offer> cancelOffer(String offerId);

Future<Offer> acceptOffer(String offerId);
```

### Mevcut Metot Güncellemeleri

`createOffer(Offer offer)` mevcut hali generated model üzerinden insert yapıyor. `id` alanı
required olduğu için yeni teklif oluştururken kullanışsız olabilir. Güvenli MVP pattern'i:

- `createOfferForJob` RPC çağırır.
- UI/controller teklif oluştururken doğrudan `create_offer` RPC kullanır.
- RPC offer insert + job `pending -> offered` geçişini tek transaction içinde yapar.
- `createOfferFromMap` düşük seviye/legacy kullanım için kalabilir, controller'da kullanılmaz.
- `createOffer` test/backward compatibility için kalabilir.

### `createOfferForJob`

RPC parametreleri:

- `p_job_id`
- `p_provider_id`
- `p_price`
- `p_description`
- `p_estimated_duration`

RPC tarafında provider ownership, provider approval, job status ve category match
kontrolleri yapılır. Boş opsiyonel değerler `null` kaydedilir.

### `acceptOffer`

RPC çağırır:

```dart
final response = await _supabase.rpc(
  'accept_offer',
  params: {'p_offer_id': offerId},
);
return Offer.fromJson(response);
```

### `rejectOffer`

`updateOfferStatus(offerId, OfferStatus.rejected)` kullanabilir.

### `cancelOffer`

Provider kendi pending teklifini iptal edebilmek istenirse:

`updateOfferStatus(offerId, OfferStatus.cancelled)`

MVP'de iptal UI'ı opsiyonel; repository metodu eklenebilir.

---

## Job Repository Planı

Dosya:

`lib/features/jobs/data/job_repository.dart`

### Güncellenecek Metotlar

`getAvailableJobs` şu an sadece `categoryId` ve `city` alıyor. Provider çalışma ilçeleri ve
onay durumu profile katmanından kontrol edilerek çağrılmalı.

Öneri:

```dart
Future<List<Job>> getAvailableJobs({
  required String categoryId,
  String? city,
  List<String>? districts,
  bool urgentOnly = false,
  PageRequest page = const PageRequest(),
});
```

Filtreler:

- `status IN ('pending', 'offered')`
- `category_id = categoryId`
- `city = city` opsiyonel
- `district IN districts` opsiyonel
- `is_urgent = true` opsiyonel

Not: Çalışma ilçesi filtrelemesi MVP'de client query ile yapılabilir; RLS zaten kategori ve
approved provider kontrolünü yapar.

---

## Controller Planı

### 1. `OfferCreateController`

Yeni dosya:

`lib/features/offers/presentation/controllers/offer_create_controller.dart`

State:

```dart
class OfferCreateState {
  final bool isSubmitting;
  final RepositoryException? failure;
}
```

Provider:

```dart
final offerCreateControllerProvider = StateNotifierProvider.autoDispose<
    OfferCreateController,
    OfferCreateState>((ref) {
  return OfferCreateController(
    offerRepository: ref.watch(offerRepositoryProvider),
  );
});
```

Metotlar:

| Metot | Amaç |
|---|---|
| `submitOffer(...)` | `create_offer` RPC ile teklif oluşturur |
| `clearFailure()` | UI hata gösteriminden sonra failure temizler |

`submitOffer` parametreleri:

- `jobId`
- `providerId`
- `price`
- `description`
- `estimatedDuration`

Başarıda:

- Offer döner.
- Job `pending` ise RPC içinde `offered` yapılır.
- `jobControllerProvider`, `offerControllerProvider`, ilgili `jobDetailControllerProvider`
  invalidate edilir veya ekran seviyesinde refresh edilir.

### 2. `OfferActionController`

Yeni dosya:

`lib/features/offers/presentation/controllers/offer_action_controller.dart`

State:

```dart
class OfferActionState {
  final String? activeOfferId;
  final bool isAccepting;
  final bool isRejecting;
  final RepositoryException? failure;
}
```

Metotlar:

| Metot | Amaç |
|---|---|
| `acceptOffer(String offerId)` | RPC ile teklif kabul eder |
| `rejectOffer(String offerId)` | Teklifi reddeder |
| `cancelOffer(String offerId)` | Provider kendi teklifini iptal eder |

Başarıda invalidate:

- `jobControllerProvider`
- `offerControllerProvider`
- ilgili `profileViewProvider`
- ilgili `jobDetailControllerProvider`

### 3. `ProviderAvailableJobsController`

Yeni dosya:

`lib/features/jobs/presentation/controllers/provider_available_jobs_controller.dart`

State:

`AsyncControllerState<List<Job>>`

Metotlar:

| Metot | Amaç |
|---|---|
| `loadAvailableJobs(ProviderProfile providerProfile, {String? city})` | Provider için açık işleri yükler |
| `refresh(...)` | Pull-to-refresh |

Bu controller `JobController` içine sıkıştırılmamalı. Çünkü customer job listesi ve provider
marketplace listesi farklı filter/state ihtiyacına sahip.

---

## UI Planı

### 1. Hizmet Veren Açık Talepler Ekranı

Yeni dosya:

`lib/features/jobs/presentation/screens/provider_available_jobs_screen.dart`

Route:

- `RoutePaths.providerJobs = '/provider/jobs'`
- route adı: `provider-jobs`

İçerik:

- AppBar: `Talepler`
- Onay durumu kontrolü:
  - pending/rejected/needs_revision ise teklif ekranı yerine durum mesajı
  - approved ise liste
- Liste kartları:
  - başlık
  - il/ilçe
  - bütçe
  - tercih edilen tarih
  - acil badge
  - teklif sayısı opsiyonel
- Boş state:
  - `Şu an uygun talep bulunmuyor.`
- Error state:
  - retry butonu
- Pull-to-refresh

Navigasyon:

- Karta tıklayınca `JobDetailScreen(job: job)` açılır.

### 2. Talep Detayı Role-Based Aksiyonlar

Dosya:

`lib/features/jobs/presentation/screens/job_detail_screen.dart`

Mevcut customer odaklı ekran role-aware yapılır.

Customer görünümü:

- Mevcut düzenleme/silme aksiyonları kalır.
- Teklifler listesi görünür.
- Pending tekliflerde:
  - `Kabul Et`
  - `Reddet`
- Kabul edilen teklifte:
  - status badge
  - sonraki adım bilgilendirmesi: `Randevu ve ödeme adımı sonraki aşamada açılacak.`

Provider görünümü:

- Edit/delete yok.
- Eğer job açık ise:
  - Teklif yoksa `Teklif Ver`
  - Kendi pending teklifi varsa `Teklifiniz beklemede`
  - Reddedildiyse `Teklifiniz reddedildi`
  - Kabul edildiyse `Teklifiniz kabul edildi`
- Provider başka provider tekliflerini görmemeli.
- RLS zaten korur; UI da sadece kendi teklifini göstermeli.

### 3. Teklif Verme Ekranı

Yeni dosya:

`lib/features/offers/presentation/screens/offer_create_screen.dart`

Route:

- `RoutePaths.offerCreate = '/offers/create'`
- `extra`: `Job`

Form alanları:

- Fiyat:
  - zorunlu
  - numeric keyboard
  - `> 0`
  - Türkçe para formatı gösterimi opsiyonel
- Tahmini süre:
  - opsiyonel
  - örnek hint: `2 saat`, `1 gün`
  - max 50 karakter
- Açıklama:
  - opsiyonel
  - max 500 karakter

Submit:

- `Teklif Gönder`
- loading state
- çift tıklama engeli
- başarıda:
  - snackbar: `Teklifiniz gönderildi.`
  - geri dön veya job detail refresh
- hata:
  - repository failure mesajı snackbar

### 4. Tekliflerim Ekranı

Yeni dosya:

`lib/features/offers/presentation/screens/my_offers_screen.dart`

Route:

- `RoutePaths.myOffers = '/offers/list'`
- route adı: `my-offers`

İçerik:

- Provider'ın kendi teklifleri.
- Kartta:
  - fiyat
  - status
  - tahmini süre
  - oluşturulma tarihi
  - job bilgisi MVP'de opsiyonel
- MVP v1 için job title join yapılmayabilir; ama daha iyi UX için repository select join önerilir.

Repository opsiyonu:

```dart
Future<List<ProviderOfferListItem>> getProviderOfferList(String providerId)
```

Eğer yeni DTO istenmezse ilk sürüm sadece `Offer` listesi olabilir.

### 5. Teklif Kartları

Yeni widget dosyaları:

- `lib/features/offers/presentation/widgets/offer_card.dart`
- `lib/features/offers/presentation/widgets/offer_status_chip.dart`
- `lib/features/offers/presentation/widgets/offer_form.dart`
- `lib/features/jobs/presentation/widgets/provider_job_card.dart`

Kurallar:

- UI string'leri Türkçe.
- Widget dosyaları 350 satırı geçmemeli.
- Ortak kullanılan chip/card sadece birden fazla feature kullanıyorsa shared'a taşınmalı.

---

## Routing Planı

Dosyalar:

- `lib/core/constants/route_paths.dart`
- `lib/core/router/app_router.dart`
- `lib/core/router/route_guards.dart`

Eklenecek path'ler:

```dart
static const providerJobs = '/provider/jobs';
static const offerCreate = '/offers/create';
static const myOffers = '/offers/list';
```

Route access:

- `providerJobs`: authenticated
- `offerCreate`: authenticated
- `myOffers`: authenticated

Rol kontrolü UI/controller seviyesinde ayrıca yapılmalı. İleride `RouteAccess.provider`
eklenirse ayrı refactor olarak ele alınabilir.

---

## Navigasyon Entegrasyonu

### Provider Home

Dosya:

`lib/features/catalog/presentation/screens/provider_home_screen.dart`

Yapılacaklar:

- Dummy `Yakındaki Talepler` datası kaldırılır veya gerçek listeye bağlanır.
- Bottom/nav item `Talepler` route'a yönlenir:
  - `context.go(RoutePaths.providerJobs)`
- `Tekliflerim` için CTA veya nav item eklenir.

### Customer Job Detail

Dosya:

`lib/features/jobs/presentation/screens/job_detail_screen.dart`

Yapılacaklar:

- Customer için gelen teklifler üzerinde kabul/red butonları.
- Kabul sonrası job detail refresh.

---

## Validation Planı

### Teklif Formu

- Fiyat boş olamaz.
- Fiyat sayısal olmalı.
- Fiyat `0` veya negatif olamaz.
- Açıklama max 500 karakter.
- Tahmini süre max 50 karakter.
- Trim edilen açıklama/tahmini süre boşsa `null` kaydedilir.

### Durum Validation

Controller seviyesinde:

- Provider profile null ise submit yok.
- Provider status approved değilse submit yok.
- Job status açık değilse submit yok.
- Aynı job için mevcut pending/accepted teklif varsa yeni teklif yok.

Database/RLS seviyesinde:

- Provider approved değilse insert yok.
- Job owner değilse accept/reject yok.
- RPC owner kontrolü yapar.

---

## Error Handling

Kullanılacak tip:

- `RepositoryException`
- `repositoryExceptionFromObject`

UI hata mesajları:

- Teklif gönderilemedi:
  - `Teklif gönderilemedi. Lütfen tekrar deneyin.`
- Teklif kabul edilemedi:
  - `Teklif kabul edilemedi. Lütfen tekrar deneyin.`
- Teklif reddedilemedi:
  - `Teklif reddedilemedi. Lütfen tekrar deneyin.`
- Yetkisiz/uygun olmayan provider:
  - `Teklif verebilmek için başvurunuzun onaylanması gerekiyor.`

Hata teknik detayları UI'a basılmaz.

---

## Test Planı

### Model Testleri

Dosya:

`test/features/offers/data/offer_model_test.dart`

Testler:

- `Offer.fromJson` snake_case response değerlerini modele çevirir.
- `Offer.toJson` snake_case map üretir.
- `OfferStatus.value` doğru database string'ini döndürür.

### Repository / RPC Integration Testleri

Supabase local üzerinde manuel veya integration test olarak:

- `createOfferForJob` `create_offer` RPC ile offer insert eder.
- Job `pending` ise RPC içinde `offered` olur.
- `getOffersForJob` liste döner.
- `getProviderOffers` liste döner.
- `getProviderOfferForJob` kayıt varsa döner.
- `getProviderOfferForJob` kayıt yoksa null döner.
- `updateOfferStatus` status update eder.
- `acceptOffer` RPC accepted offer döner.
- Supabase hatası `RepositoryException` olarak map edilir.

### Controller Testleri

Dosyalar:

- `test/features/offers/presentation/controllers/offer_create_controller_test.dart`
- `test/features/offers/presentation/controllers/offer_action_controller_test.dart`
- `test/features/jobs/presentation/controllers/provider_available_jobs_controller_test.dart`

`OfferCreateController`:

- initial state doğru.
- başarılı submit offer döner.
- submit sırasında `isSubmitting=true`.
- hata durumunda `failure` set edilir.
- submit `createOfferForJob` kullanır.
- controller job status update çağırmaz.

`OfferActionController`:

- accept success state'i temizler.
- accept failure `failure` set eder.
- reject success.
- reject failure.
- activeOfferId doğru set/clear edilir.

`ProviderAvailableJobsController`:

- load success data set eder.
- load empty list.
- load failure error set eder.

### Widget Testleri

Dosyalar:

- `test/features/offers/presentation/screens/offer_create_screen_test.dart`
- `test/features/jobs/presentation/screens/provider_available_jobs_screen_test.dart`
- `test/features/offers/presentation/screens/my_offers_screen_test.dart`
- mevcut `job_detail_screen_test.dart` yoksa eklenir.

Testler:

- Teklif formu alanları render olur.
- Fiyat boşsa submit disabled veya validation hata gösterir.
- Geçerli form submit çağırır.
- Provider jobs empty state gösterir.
- Provider jobs list item render olur.
- Customer job detail pending offer için kabul/red aksiyonlarını gösterir.

### RLS / Integration Manual Test

Supabase local üzerinde:

- Customer kendi job'ına gelen teklifleri görür.
- Başka customer göremez.
- Approved provider teklif verir.
- Pending provider teklif veremez.
- Başka kategori provider job'ı göremez veya teklif veremez.
- Customer accept RPC çalışır.
- Başka customer accept RPC çalışmaz.

---

## Uygulama Paketleri

### Paket 1: Repository ve Migration

Dosyalar:

- `supabase/migrations/<timestamp>_harden_offer_flow.sql`
- `lib/features/offers/data/offer_repository.dart`
- `test/features/offers/data/offer_model_test.dart`

İşler:

1. Unique/index migration ekle.
2. `create_offer` ve `accept_offer` RPC ekle.
3. Repository metotlarını ekle.
4. Model unit testlerini ve mümkünse repository integration testlerini yaz.
5. `flutter test test/features/offers/data/offer_model_test.dart`

### Paket 2: Controller Katmanı

Dosyalar:

- `lib/features/offers/presentation/controllers/offer_create_controller.dart`
- `lib/features/offers/presentation/controllers/offer_action_controller.dart`
- `lib/features/jobs/presentation/controllers/provider_available_jobs_controller.dart`
- ilgili test dosyaları

İşler:

1. Create/action/list controller state sınıflarını yaz.
2. Provider invalidate stratejisini netleştir.
3. Controller testlerini yaz.
4. Targeted testleri çalıştır.

### Paket 3: Provider Açık Talepler Listesi

Dosyalar:

- `lib/features/jobs/presentation/screens/provider_available_jobs_screen.dart`
- `lib/features/jobs/presentation/widgets/provider_job_card.dart`
- `lib/core/constants/route_paths.dart`
- `lib/core/router/app_router.dart`
- `lib/core/router/route_guards.dart`
- `lib/features/catalog/presentation/screens/provider_home_screen.dart`

İşler:

1. Route ekle.
2. Liste ekranı ekle.
3. Provider home navigasyonunu bağla.
4. Empty/loading/error states.
5. Widget testleri.

### Paket 4: Teklif Verme Ekranı

Dosyalar:

- `lib/features/offers/presentation/screens/offer_create_screen.dart`
- `lib/features/offers/presentation/widgets/offer_form.dart`
- `lib/features/offers/presentation/widgets/offer_status_chip.dart`

İşler:

1. Route ekle.
2. Job detail provider aksiyonundan offer create'e geç.
3. Form validation.
4. Submit success/failure davranışı.
5. Widget/controller testleri.

### Paket 5: Customer Teklif Yönetimi

Dosyalar:

- `lib/features/jobs/presentation/screens/job_detail_screen.dart`
- `lib/features/jobs/presentation/controllers/job_detail_controller.dart`
- `lib/features/offers/presentation/widgets/offer_card.dart`

İşler:

1. Customer teklif kartlarını kabul/red aksiyonlarıyla göster.
2. `OfferActionController` bağla.
3. Accept/reject sonrası refresh.
4. Job status değişimini UI'da göster.
5. Testler.

### Paket 6: Tekliflerim Ekranı

Dosyalar:

- `lib/features/offers/presentation/screens/my_offers_screen.dart`
- route dosyaları
- provider home navigasyon

İşler:

1. Provider offers listesi.
2. Status chip.
3. Empty/loading/error states.
4. Gerekirse cancel pending offer aksiyonu.
5. Testler.

### Paket 7: Final Doğrulama ve Dokümantasyon

İşler:

1. `docs/06-mvp-requirements.md` ilgili checklist güncellemesi.
2. `docs/08-api-specifications.md` teklif repository sözleşmesini güncelle.
3. `flutter analyze`
4. `flutter test`
5. Manuel happy path:
   - customer job oluşturur
   - approved provider açık job görür
   - provider teklif verir
   - customer teklif görür
   - customer kabul eder
   - job accepted olur
   - diğer teklifler rejected olur

---

## Dosya Listesi

### Yeni Dosyalar

```text
lib/features/offers/presentation/controllers/offer_create_controller.dart
lib/features/offers/presentation/controllers/offer_action_controller.dart
lib/features/offers/presentation/screens/offer_create_screen.dart
lib/features/offers/presentation/screens/my_offers_screen.dart
lib/features/offers/presentation/widgets/offer_card.dart
lib/features/offers/presentation/widgets/offer_form.dart
lib/features/offers/presentation/widgets/offer_status_chip.dart
lib/features/jobs/presentation/controllers/provider_available_jobs_controller.dart
lib/features/jobs/presentation/screens/provider_available_jobs_screen.dart
lib/features/jobs/presentation/widgets/provider_job_card.dart
test/features/offers/data/offer_model_test.dart
test/features/offers/presentation/controllers/offer_create_controller_test.dart
test/features/offers/presentation/controllers/offer_action_controller_test.dart
test/features/jobs/presentation/controllers/provider_available_jobs_controller_test.dart
test/features/offers/presentation/screens/offer_create_screen_test.dart
test/features/offers/presentation/screens/my_offers_screen_test.dart
test/features/jobs/presentation/screens/provider_available_jobs_screen_test.dart
supabase/migrations/<timestamp>_harden_offer_flow.sql
```

### Güncellenecek Dosyalar

```text
lib/features/offers/data/offer_repository.dart
lib/features/offers/presentation/controllers/offer_providers.dart
lib/features/jobs/data/job_repository.dart
lib/features/jobs/presentation/controllers/job_detail_controller.dart
lib/features/jobs/presentation/screens/job_detail_screen.dart
lib/features/catalog/presentation/screens/provider_home_screen.dart
lib/core/constants/route_paths.dart
lib/core/router/app_router.dart
lib/core/router/route_guards.dart
docs/06-mvp-requirements.md
docs/08-api-specifications.md
```

---

## Kabul Kriterleri

Modül tamamlandı sayılmak için:

- Approved provider kendi kategorisindeki açık işleri görebiliyor.
- Pending/rejected provider teklif veremiyor.
- Provider açık job detayından teklif verebiliyor.
- Aynı provider aynı job'a ikinci aktif teklif veremiyor.
- Teklif sonrası job status `offered` oluyor.
- Customer talep detayında gelen teklifleri görebiliyor.
- Customer pending teklifi reddedebiliyor.
- Customer pending teklifi kabul edebiliyor.
- Kabul sonrası:
  - accepted offer tek kalıyor
  - diğer pending teklifler rejected oluyor
  - job status accepted oluyor
- Provider kendi tekliflerini listede görebiliyor.
- Loading/error/empty state'ler var.
- Targeted testler geçiyor.
- `flutter analyze` geçiyor.
- `flutter test` geçiyor.

---

## Riskler ve Notlar

### Atomik Kabul İşlemi

En büyük risk, kabul işlemini client tarafında birden fazla update ile yapmak. Bu yarış
durumu üretir. Kabul mutlaka RPC/transaction ile yapılmalı.

### Provider Profile ID

`offers.provider_id`, `profiles.id` değil `provider_profiles.id` tutuyor. UI ve controller
katmanında doğru ID kullanılmalı:

- auth session user id: `profile.id`
- provider offer id: `providerProfile.id`

Bu karıştırılırsa RLS ve foreign key hatası oluşur.

### Job Status Geçişleri

Teklif oluşturulunca `pending -> offered`; kabul edilince `offered -> accepted`. Eğer job
status zaten `offered` ise tekrar update gereksiz.

### Randevu ve Ödeme Bağımlılığı

Teklif kabulünden sonra gerçek ürün akışı randevu ve ödeme gerektirir. Bu modül kabul
sonrası sadece veriyi hazırlar; kullanıcıya sonraki adımın daha sonra açılacağı net bir UI
mesajı gösterilebilir.

### Bildirimler

Yeni teklif, teklif kabul/red bildirimleri bu modülde direkt gönderilmeyecek. Ancak ileride
notification modülünün bağlanabilmesi için accept/create success noktaları net tutulmalı.

---

## Önerilen Geliştirme Sırası

1. Migration + repository.
2. Controller testleriyle controller katmanı.
3. Provider açık işler listesi.
4. Teklif verme ekranı.
5. Customer teklif kabul/red aksiyonları.
6. Tekliflerim ekranı.
7. Full analyze/test ve dokümantasyon güncellemesi.

Bu sıra, her paketin kendi başına test edilebilir olmasını ve büyük UI refactor riskinin
repository/controller davranışları oturduktan sonra alınmasını sağlar.
