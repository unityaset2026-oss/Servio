# Taraflar Arasi Degerlendirme Entegrasyon Plani

## Amac

Hizmet tamamlandiktan sonra hem musterinin hizmet vereni hem de hizmet verenin musteriyi puanlayip yorumlayabilmesini eksiksiz hale getirmek.

Mevcut uygulamada yalnizca musteri tamamlanan is icin hizmet verene degerlendirme yazabiliyor. Bu plan, iki tarafli degerlendirme icin veri modeli, RLS, Flutter UI, repository/controller, profil gosterimi, admin moderasyon ve test kapsaminda gereken isleri listeler.

## Mevcut Durum

Ilgili dosyalar:

- `lib/features/reviews/domain/review.dart`
- `lib/features/reviews/data/review_repository.dart`
- `lib/features/reviews/presentation/controllers/review_providers.dart`
- `lib/features/reviews/presentation/screens/review_create_screen.dart`
- `lib/features/reviews/presentation/widgets/review_form.dart`
- `lib/features/appointments/presentation/screens/appointment_detail_screen.dart`
- `lib/features/profile/presentation/screens/public_provider_profile_screen.dart`
- `supabase/migrations/20260603195000_initial_schema.sql`
- `supabase/migrations/20260603195300_rls_policies.sql`
- `supabase/migrations/20260617100000_add_review_constraints.sql`

Tespitler:

- `reviews` tablosu `provider_id` hedefli tek yonlu tasarlanmis.
- `Review` modeli `reviewer_id`, `provider_id`, `rating`, `comment` alanlarini tasiyor; genel bir `reviewee_id` veya `direction` yok.
- `ReviewRepository.canReview()` sadece `jobs.customer_id = userId` ve `status = completed` kontrolu yapiyor.
- RLS policy sadece isi yaptiran musterinin tamamlanan is icin review eklemesine izin veriyor.
- `unique_review_job unique(job_id)` ayni is icin yalnizca tek review'a izin veriyor. Bu, iki tarafli review gereksinimiyle uyumsuz.
- Ortalama puan ve yorum sayisi yalnizca `provider_profiles.avg_rating` ve `provider_profiles.total_reviews` uzerinden hesaplanmis.
- Musterinin aldigi puanlari gosteren profil alani, sayaç veya public/private listeleme akisi yok.

## Urun Kararlari

Uygulamadan once netlestirilmesi gereken kararlar:

- Musteri yorumlari public olacak; diger kullanicilar musteriye yazilan gorunur yorumlari kanit olarak gorebilecek.
- Hizmet veren musteriyi yazili yorumla mi degerlendirecek, yoksa sadece puan yeterli mi?
- Ayni is icin her taraf en fazla bir review yazacak. Bu kural DB unique constraint ile zorunlu olmali.
- Review duzenleme olacak mi? MVP icin onerilen: duzenleme yok, admin silme/gizleme var.
- Yorumlar aninda public mi yayinlanacak, yoksa moderasyon durumuna mi girecek? MVP icin onerilen: aninda yayin, admin gizleme.
- Dusuk puanlarda sikayet/itiraz akisi tetiklenecek mi? MVP disi birakilabilir.

## Onerilen Veri Modeli

Mevcut `reviews` tablosunu iki tarafli hale getirmek icin en temiz model:

```sql
create type public.review_target_type as enum ('provider', 'customer');

alter table public.reviews
  add column target_type public.review_target_type,
  add column reviewee_id uuid,
  add column updated_at timestamptz,
  add column hidden_at timestamptz,
  add column hidden_by uuid references public.profiles(id),
  add column moderation_note text;
```

Gecis sonrasi kolon anlami:

- `job_id`: Degerlendirmenin ait oldugu tamamlanmis is.
- `reviewer_id`: Yorumu yazan profil.
- `reviewee_id`: Yorumu alan profil. Provider review'lari icin provider'in `profile_id` degeri kullanilir.
- `target_type`: `provider` veya `customer`.
- `provider_id`: Geriye donuk uyumluluk ve provider rating performansi icin korunabilir. Uzun vadede sadece provider hedefli review'larda dolu olur.
- `rating`: 1-5.
- `comment`: Opsiyonel, max 500 karakter.
- `hidden_at`, `hidden_by`, `moderation_note`: Admin moderasyon icin.

Kisitlar:

```sql
alter table public.reviews
  drop constraint if exists unique_review_job;

alter table public.reviews
  add constraint reviews_unique_job_reviewer_target
  unique (job_id, reviewer_id, target_type);

alter table public.reviews
  add constraint reviews_rating_range
  check (rating between 1 and 5);

alter table public.reviews
  add constraint reviews_no_self_review
  check (reviewer_id <> reviewee_id);
```

Indexler:

```sql
create index if not exists idx_reviews_reviewee_target_created
  on public.reviews(reviewee_id, target_type, created_at desc)
  where hidden_at is null;

create index if not exists idx_reviews_job_target
  on public.reviews(job_id, target_type);
```

## Rating Sayaçlari

Provider icin mevcut alanlar korunur:

- `provider_profiles.avg_rating`
- `provider_profiles.total_reviews`

Musteri icin yeni alanlar onerilir:

```sql
alter table public.profiles
  add column customer_avg_rating numeric(3,2) not null default 0,
  add column customer_total_reviews int not null default 0;
```

Alternatif olarak `profile_ratings` gibi ayri aggregate tablo kurulabilir. MVP icin `profiles` uzerindeki iki alan daha basit ve yeterli.

Trigger mantigi:

- `target_type = 'provider'` ise ilgili provider profilinin ortalama puani guncellenir.
- `target_type = 'customer'` ise ilgili profile kaydinin `customer_avg_rating` ve `customer_total_reviews` alanlari guncellenir.
- INSERT, DELETE ve moderasyon gizleme acisindan UPDATE desteklenmelidir.
- Public listelerde `hidden_at is null` filtrelenmelidir.

## RLS Plani

Okuma:

- Provider'a yazilan gorunur yorumlar public okunabilir.
- Musteriye yazilan yorumlar icin urun kararina gore:
  - Secenek A: Sadece ilgili musteri, yorumu yazan provider ve admin okuyabilir.
  - Secenek B: Musteri profili public olacaksa gorunur yorumlar public okunabilir.
- Uygulanan karar: Musteri yorumlari provider yorumlari gibi public okunabilir; gizlenen yorumlar public listelerde gorunmez.

Ekleme:

- Musteri provider'i degerlendirebilir:
  - `reviewer_id = auth.uid()`
  - `target_type = 'provider'`
  - Ilgili `jobs.id = job_id`
  - `jobs.customer_id = auth.uid()`
  - `jobs.status = 'completed'`
  - `reviewee_id`, `jobs.accepted_offer.provider_id -> provider_profiles.profile_id` ile eslesmeli
- Provider musteriyi degerlendirebilir:
  - `reviewer_id = auth.uid()`
  - `target_type = 'customer'`
  - Auth kullanicisinin provider profile'i, tamamlanan isin kabul edilen provider'i olmali
  - `reviewee_id = jobs.customer_id`
  - `jobs.status = 'completed'`

Silme/gizleme:

- Admin delete yerine `hidden_at` ile soft hide kullanmali.
- Eski admin delete policy geriye donuk korunabilir ama UI soft hide kullanmali.

## Flutter Domain ve Repository Plani

### Domain

Yeni enum:

```dart
enum ReviewTargetType {
  provider,
  customer,
}
```

`Review` modeli alanlari:

```dart
required String id;
required String jobId;
required String reviewerId;
required String revieweeId;
required ReviewTargetType targetType;
required int rating;
String? providerId;
String? comment;
DateTime? createdAt;
DateTime? updatedAt;
DateTime? hiddenAt;
```

Generated dosyalar `build_runner` ile uretilmeli.

### Repository

Mevcut metotlar yon bilgisiyle genellestirilmeli:

```dart
Future<Review> createReview(Review review);
Future<bool> canReview({
  required String jobId,
  required String userId,
  required ReviewTargetType targetType,
});
Future<Review?> getReviewByJobAndTarget(String jobId, ReviewTargetType targetType);
Future<List<Review>> getReviewsForReviewee({
  required String revieweeId,
  required ReviewTargetType targetType,
  PageRequest page = const PageRequest(),
});
Future<List<Review>> getReviewsWrittenBy(String reviewerId);
```

Geriye uyumluluk icin `getProviderReviews(providerId)` kisa vadede korunabilir, ancak yeni implementasyon `revieweeId + targetType` uzerinden calismali.

## UI ve Akis Plani

### 1. Review create ekrani genellestirme

`ReviewCreateScreen` su parametreleri almali:

- `jobId`
- `reviewerId`
- `revieweeId`
- `targetType`
- `revieweeName`
- `providerId` opsiyonel

UI metinleri:

- Provider hedefi: `Hizmet vereni değerlendir`
- Customer hedefi: `Müşteriyi değerlendir`
- Ortak buton: `Değerlendir`
- Comment placeholder: `Deneyiminizi kısaca anlatın (opsiyonel)`

### 2. Randevu detayinda iki tarafli CTA

`AppointmentDetailScreen` tamamlanan randevuda role gore CTA gostermeli:

- Musteri ise: `Hizmet vereni değerlendir`
- Provider ise: `Müşteriyi değerlendir`

Kontroller:

- CTA sadece `AppointmentStatus.completed` icin gorunur.
- Ayni taraf review yazmissa `Bu iş için değerlendirmenizi zaten yaptınız.` gosterilir.
- Diger tarafin review yazip yazmamasi bu tarafin CTA'sini engellemez.
- SRV puan CTA'si mevcut isleyisini korumali.

### 3. Profil gosterimleri

Provider public profil:

- Mevcut rating ve yorum listesi yeni modele tasinir.
- Sadece `target_type = provider` ve `hidden_at is null` review'lar gosterilir.

Musteri profil veya is gecmisi:

- Musterinin aldigi ortalama puan gosterilecekse `customer_avg_rating` ve `customer_total_reviews` kullanilir.
- Musteri yorumlari public degilse sadece provider ile ilgili is baglaminda veya profil sahibine gosterilir.

### 4. Admin moderasyon

Admin web tarafinda yorum listesi iki hedef tipini desteklemeli:

- Filtre: `Provider yorumları`, `Müşteri yorumları`, `Gizlenenler`
- Alanlar: is id, yazan kullanici, hedef kullanici/provider, puan, yorum, tarih, durum
- Aksiyonlar: gizle, geri al, not ekle

## Supabase Migration Fazlari

### Faz 1 - Semayi genislet

- `review_target_type` enum ekle.
- `reviews` tablosuna `target_type`, `reviewee_id`, `updated_at`, moderasyon alanlari ekle.
- Eski kayitlar icin backfill:
  - `target_type = 'provider'`
  - `reviewee_id = provider_profiles.profile_id`
- `target_type` ve `reviewee_id` not null yap.
- `unique_review_job` constraint'ini kaldir.
- `(job_id, reviewer_id, target_type)` unique constraint ekle.
- Yeni indexleri ekle.

### Faz 2 - Trigger ve aggregate

- `profiles.customer_avg_rating` ve `profiles.customer_total_reviews` ekle.
- Provider aggregate trigger'ini `target_type = provider` filtresiyle guncelle.
- Customer aggregate trigger'i ekle.
- INSERT/DELETE/UPDATE icin aggregate refresh fonksiyonu yaz.

### Faz 3 - RLS

- Eski insert policy kaldirilip iki ayri insert policy eklenir:
  - Customer can review provider for own completed job.
  - Provider can review customer for own completed job.
- Select policy hedef tipine gore ayrilir.
- Admin soft hide/update policy eklenir.

## Test Plani

### Unit test

- `ReviewTargetType` JSON parse/serialize.
- `Review.fromJson/toJson` yeni alanlar.
- `ReviewRepository.canReview`:
  - Müşteri tamamlanan kendi isinde provider'i degerlendirebilir.
  - Müşteri tamamlanmamis is icin degerlendiremez.
  - Provider kendi kabul edilmis tamamlanan isinde musteriyi degerlendirebilir.
  - Provider baska provider'in isindeki musteriyi degerlendiremez.
  - Ayni taraf ayni target icin ikinci review yazamaz.
  - Bir tarafin review'u diger tarafin review'unu engellemez.
- `ReviewCreateController` target type ve trimmed comment payload'unu dogru gonderir.

### Widget test

- Tamamlanan randevuda musteri icin `Hizmet vereni değerlendir` CTA'si gorunur.
- Tamamlanan randevuda provider icin `Müşteriyi değerlendir` CTA'si gorunur.
- Review yazilmis tarafta tekrar CTA yerine already reviewed state gorunur.
- Rating secilmeden submit pasif kalir.

### Integration/manual test

- Musteri tamamlanan isi acip provider'a 5 yildiz ve yorum verir.
- Provider profili ortalama puan ve yorum sayisi guncellenir.
- Provider ayni isi acip musteriyi puanlar.
- Musteri aggregate puani guncellenir.
- Musteri review'u provider review'unu, provider review'u musteri review'unu engellemez.
- Tamamlanmamis is icin iki tarafta da review aksiyonu gorunmez veya pasif kalir.
- Admin bir yorumu gizlediginde public listede gorunmez ve aggregate dogru guncellenir.

## Uygulama Sirasi

1. Migration: review hedef modeli, backfill, unique constraint ve indexler.
2. Migration: aggregate alanlari ve trigger'lar.
3. Migration: iki tarafli RLS policy'leri.
4. Flutter domain model ve generated dosyalar.
5. Repository metotlarini target-aware hale getirme.
6. Controller/provider parametrelerini genellestirme.
7. Review create ekranini iki hedef tipi destekleyecek sekilde guncelleme.
8. Appointment detail role-aware CTA entegrasyonu.
9. Provider public profil review query'sini yeni modele tasima.
10. Musteri rating gosterimi icin secilen UI alanini ekleme.
11. Admin web moderasyon guncellemesi.
12. Unit/widget testleri.
13. Manuel test senaryolarini `docs/18-app-improvements-manual-test-scenarios.md` icine ekleme.

## Riskler ve Dikkat Noktalari

- `unique_review_job` kaldirilmadan iki tarafli akis calismaz.
- Eski provider yorumlarinin `reviewee_id` backfill'i hatali olursa provider puanlari bozulur.
- Provider hedefli review'larda `provider_id` ve `reviewee_id` tutarsiz kalmamali.
- RLS icinde accepted provider kontrolu dogru kurulmazsa provider baska musterileri degerlendirebilir.
- Public select policy musteri yorumlarini istemeden herkese acabilir.
- Aggregate trigger'lar `hidden_at` filtresini hesaba katmazsa gizlenen yorumlar puani etkilemeye devam eder.
- Route extra tuple'i genisleyecegi icin bildirim/deep link akislari kontrol edilmeli.

## Dogrulama Komutlari

```bash
dart run build_runner build --delete-conflicting-outputs
flutter analyze
flutter test
supabase db push
```

Admin web degisirse:

```bash
cd admin-web
npm run lint
npm run typecheck
```

## Basari Kriterleri

- Tamamlanan bir is icin musteri provider'a, provider musteriyi ayri ayri degerlendirebilir.
- Her taraf ayni is ve hedef tipi icin yalnizca bir review yazabilir.
- Bir tarafin review yazmasi diger tarafin review hakkini kapatmaz.
- Provider ortalama puani ve yorum sayisi dogru guncellenir.
- Musteri ortalama puani ve yorum sayisi dogru guncellenir veya urun karariyla gizli tutuluyorsa ilgili private ekranda dogru gorunur.
- RLS, tamamlanmamis veya ilgisiz isler icin review insert'lerini reddeder.
- Public provider profilinde yalnizca provider'a yazilan gorunur yorumlar listelenir.
- Admin yorumlari hedef tipine gore filtreleyip gizleyebilir.
