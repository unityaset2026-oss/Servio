# SRV Points Integration Plan

Kaynak doküman: `docs/Servio Puan Sistemi SRV.docx`

Bu plan, SRV Puan sistemini mevcut Servio mimarisine entegre etmek için fazlara ayrılmış teknik uygulama planıdır. Plan, mevcut ürün kararlarına göre hazırlanmıştır: uygulamada müşteri tarafı yalnızca `Bireysel`, hizmet veren tarafı `Hizmet Veren` olarak kalır. Kaynak dokümandaki kurumsal/premium paket fikirleri MVP kapsamı dışında, ileride açılacak gelir modülleri olarak ele alınır.

## Temel Ürün Kararları

- SRV Puan nakde çevrilemez, banka hesabına aktarılamaz, coin/token değildir ve yatırım aracı değildir.
- SRV Puan sadece Servio içinde indirim, kampanya, reklam ve görünürlük avantajları için kullanılır.
- MVP'de gerçek ödeme, komisyon, payout ve marketplace split payment aktif değildir.
- Puan sadece tamamlanan, müşteri tarafından doğrulanan ve aktif itiraz/iade bulunmayan hizmetten sonra kazanılır.
- Talep açmak, teklif almak, mesajlaşmak veya sadece kayıt olmak puan kazandırmaz.
- Serbest puan transferi yoktur; müşteri yalnızca gerçek bir hizmet/iş akışı üzerinden hizmet verene SRV gönderebilir.
- Hizmet veren reklam veya kampanya öne çıkarma aldığında SRV bakiyesi gerçekten düşer.
- Acil servis sıralamasında reklam sınırlı etki sağlar; konum, müsaitlik, hızlı dönüş, SRV puanı, memnuniyet ve tamamlanan iş sayısı önceliklidir.

## Feature Flags

Bu flag'ler `AppConfig`, Supabase config tablosu veya remote config ile yönetilebilir. MVP için önerilen başlangıç değerleri:

| Flag | MVP | İleride |
|---|---|---|
| `srv_points_enabled` | açık | açık |
| `srv_transfer_enabled` | açık | açık |
| `campaigns_enabled` | açık | açık |
| `srv_ads_enabled` | açık | açık |
| `cash_payments_enabled` | kapalı | açılabilir |
| `commission_enabled` | kapalı | açılabilir |
| `paid_ads_enabled` | kapalı | açılabilir |
| `provider_subscription_enabled` | kapalı | açılabilir |
| `marketplace_split_payment_enabled` | kapalı | açılabilir |

## Faz 0 - Mevcut Mimari Denetimi ve Çakışmaları Netleştirme

### Kapsam

- Mevcut `payments`, `jobs`, `offers`, `appointments`, `reviews`, `profile`, `notifications` ve `admin-web` akışları SRV sistemi için incelenir.
- SRV'nin hangi statüde tetikleneceği netleştirilir.
- Mevcut ödeme tabloları MVP'de aktif olmayacağı için SRV ile ödeme/komisyon bağı ayrıştırılır.

### Kontrol Edilecek Alanlar

- Flutter:
  - `lib/features/jobs/**`
  - `lib/features/offers/**`
  - `lib/features/appointments/**`
  - `lib/features/reviews/**`
  - `lib/features/profile/**`
  - `lib/features/notifications/**`
  - `lib/features/payments/**`
- Admin:
  - `admin-web/src/components/layout/admin-shell.tsx`
  - `admin-web/src/lib/data/**`
  - `admin-web/src/app/admin/**`
- Backend:
  - `supabase/migrations/**`
  - `supabase/functions/**`

### Statü Kararı

Kaynak dokümandaki `order_status = completed_confirmed` mantığı mevcut sistemde şu şekilde uygulanmalı:

- Appointment/job tamamlandıktan sonra müşteri doğrulama aksiyonu alınır.
- `jobs` veya `appointments` üzerinde SRV tetikleyici için kesin statü gerekir:
  - Öneri: `appointments.status = completed` tek başına yeterli olmasın.
  - Yeni alan veya statü: `customer_confirmed_at`, `completion_confirmed_by`, `completion_confirmed_at`.
  - SRV puan verme RPC'si yalnızca bu doğrulama tamamlandığında çalışsın.

### Çıktı

- SRV tetiklenecek kesin business event: `service_completed_confirmed`.
- SRV puanları ödeme/komisyon akışından bağımsız çalışır.
- İtiraz/iade modülü varsa SRV status `pending` veya `under_review` olarak tutulur.

## Faz 1 - Database, RLS ve Domain Modeli

### Kapsam

- SRV cüzdanı, SRV hareketleri, kampanyalar ve provider promotion tabloları eklenir.
- Her hareket tek bir transaction kaydı olarak tutulur; profil üzerinde tek sayı mantığı kullanılmaz.
- RLS kullanıcıların kendi SRV verilerini okuyabileceği, ancak kritik işlemleri yalnızca RPC/Edge Function üzerinden yapabileceği şekilde yazılır.

### Yeni Supabase Migration

Önerilen dosya:

```text
supabase/migrations/<timestamp>_srv_points_campaigns_promotions.sql
```

### Yeni Enumlar

```sql
create type public.srv_wallet_role as enum ('customer', 'provider');

create type public.srv_transaction_type as enum (
  'service_reward',
  'provider_satisfaction_bonus',
  'provider_dissatisfaction_penalty',
  'discount_transfer_hold',
  'discount_transfer_release',
  'discount_transfer_refund',
  'ad_spend',
  'campaign_boost',
  'refund',
  'admin_adjustment'
);

create type public.srv_transaction_status as enum (
  'approved',
  'pending',
  'under_review',
  'cancelled',
  'refunded'
);

create type public.campaign_status as enum (
  'draft',
  'pending_review',
  'active',
  'rejected',
  'paused',
  'expired',
  'removed'
);

create type public.provider_promotion_status as enum (
  'active',
  'expired',
  'cancelled',
  'under_review'
);
```

### Yeni Tablolar

#### `srv_points_wallets`

Kullanıcı veya hizmet verenin cüzdan özetini tutar.

| Kolon | Açıklama |
|---|---|
| `id` | Wallet ID |
| `profile_id` | `profiles.id`; müşteri veya provider owner profile id |
| `provider_id` | Hizmet veren cüzdanı için `provider_profiles.id`, müşteri için null |
| `role` | `customer` veya `provider` |
| `total_points` | Toplam onaylı kazanım |
| `available_points` | Kullanılabilir SRV |
| `pending_points` | Bekleyen/incelemedeki SRV |
| `spent_points` | Harcanan SRV |
| `frozen_points` | Admin incelemesi nedeniyle dondurulan SRV |
| `updated_at` | Son güncelleme |

Constraint:

- Customer wallet için `profile_id + role` unique.
- Provider wallet için `provider_id + role` unique.
- Bakiye alanları negatif olmamalı.

#### `srv_points_transactions`

Her SRV hareketini tutar.

| Kolon | Açıklama |
|---|---|
| `id` | Transaction ID |
| `job_id` | İlişkili iş |
| `appointment_id` | İlişkili randevu |
| `offer_id` | İlişkili teklif |
| `from_profile_id` | Puan çıkan profil |
| `to_profile_id` | Puan giren profil |
| `from_provider_id` | Puan çıkan provider varsa |
| `to_provider_id` | Puan giren provider varsa |
| `transaction_type` | Enum |
| `points_amount` | Pozitif mutlak değer |
| `status` | Enum |
| `risk_flag` | Şüpheli işlem |
| `risk_reason` | Risk nedeni |
| `admin_note` | Admin notu |
| `created_by` | Sistem/admin/kullanıcı |
| `created_at` | Oluşturma |
| `confirmed_at` | Onay zamanı |

#### `srv_discount_requests`

Müşterinin hizmet işlemine bağlı SRV ile indirim talebini tutar.

| Kolon | Açıklama |
|---|---|
| `id` | Talep ID |
| `job_id` | İlişkili iş |
| `offer_id` | İlişkili teklif |
| `customer_id` | Müşteri profile id |
| `provider_id` | Provider profile id |
| `points_amount` | MVP için 40 SRV |
| `discount_rate` | MVP için %10 |
| `status` | `pending`, `accepted`, `rejected`, `released`, `refunded`, `cancelled` |
| `hold_transaction_id` | Beklemeye alınan SRV hareketi |
| `created_at` | Oluşturma |
| `responded_at` | Provider yanıt zamanı |
| `released_at` | Hizmet tamamlanınca provider'a aktarma zamanı |

#### `srv_loyalty_rewards`

Aynı müşteri-provider ilişkisi için sadakat durumunu ve kazanılan indirim hakkını tutar.

| Kolon | Açıklama |
|---|---|
| `id` | Kayıt ID |
| `customer_id` | Müşteri profile id |
| `provider_id` | Provider profile id |
| `completed_count` | Aynı provider ile tamamlanan hizmet sayısı |
| `reward_available` | 6. hizmet için %10 hak var mı |
| `reward_used_at` | Kullanıldıysa tarih |
| `updated_at` | Son güncelleme |

#### `campaigns`

Provider kampanyalarını tutar.

| Kolon | Açıklama |
|---|---|
| `id` | Campaign ID |
| `provider_id` | Provider profile id |
| `title` | Kampanya başlığı |
| `description` | Açıklama |
| `discount_rate` | İndirim oranı |
| `category_id` | Kategori |
| `city` | Şehir |
| `districts` | Hizmet bölgeleri |
| `image_url` | Kampanya görseli |
| `terms` | Kampanya şartları |
| `start_date` | Başlangıç |
| `end_date` | Bitiş |
| `status` | Campaign status |
| `is_boosted` | Öne çıkarılmış mı |
| `boost_start` | Boost başlangıç |
| `boost_end` | Boost bitiş |
| `created_at` | Oluşturma |
| `updated_at` | Güncelleme |

#### `provider_promotions`

Provider reklam/öne çıkarma kayıtlarını tutar.

| Kolon | Açıklama |
|---|---|
| `id` | Promotion ID |
| `provider_id` | Provider profile id |
| `promotion_type` | `profile_boost`, `category_boost`, `campaign_boost`, `offer_highlight` |
| `campaign_id` | Kampanya boost ise |
| `points_spent` | Harcanan SRV |
| `start_time` | Başlangıç |
| `end_time` | Bitiş |
| `status` | Promotion status |
| `created_at` | Oluşturma |

### RLS Planı

- Kullanıcı kendi wallet ve transaction özetlerini okuyabilir.
- Provider kendi provider wallet, campaign ve promotion kayıtlarını okuyabilir/yönetebilir.
- Campaign create/update provider tarafından yapılabilir; publish/force remove admin tarafından yapılabilir.
- SRV bakiye değiştiren işlemler client direct insert/update ile yapılmamalı; RPC veya Edge Function üzerinden olmalı.
- Admin tüm SRV hareketlerini okuyabilir, status/admin_note/risk alanlarını yönetebilir.

### Flutter Domain Dosyaları

Yeni feature önerisi:

```text
lib/features/srv_points/
├── data/
│   ├── srv_points_repository.dart
│   ├── campaign_repository.dart
│   └── promotion_repository.dart
├── domain/
│   ├── srv_wallet.dart
│   ├── srv_transaction.dart
│   ├── srv_transaction_type.dart
│   ├── srv_transaction_status.dart
│   ├── srv_discount_request.dart
│   ├── srv_loyalty_reward.dart
│   ├── campaign.dart
│   ├── campaign_status.dart
│   ├── provider_promotion.dart
│   └── provider_promotion_status.dart
└── presentation/
    ├── controllers/
    ├── screens/
    └── widgets/
```

Generated `freezed`/JSON dosyaları commit edilir.

## Faz 2 - SRV Kazanım Akışı ve Hizmet Doğrulama

### Kapsam

- Müşteri hizmeti doğruladığında +10 SRV kazanır.
- Hizmet veren müşteri değerlendirmesine göre +5 / 0 / -5 SRV alır.
- Aynı hizmet için SRV tekrar tekrar verilemez.
- Aktif itiraz/iade varsa puan beklemeye alınır veya verilmez.

### Backend RPC

#### `confirm_service_completion`

Müşteri tamamlanan hizmeti doğrular.

Parametreler:

- `p_job_id`
- `p_appointment_id`
- `p_satisfaction` değerleri: `satisfied`, `neutral`, `dissatisfied`

İş kuralları:

- Sadece işin müşterisi çağırabilir.
- Appointment/job tamamlanmış olmalı.
- Daha önce doğrulanmamış olmalı.
- Aktif dispute/refund yoksa:
  - Müşteri +10 SRV `service_reward`
  - Provider:
    - `satisfied`: +5 `provider_satisfaction_bonus`
    - `neutral`: 0 hareket veya kayıtlı nötr event
    - `dissatisfied`: -5 `provider_dissatisfaction_penalty`
- Risk tespit edilirse status `under_review` veya `pending` olur.
- Wallet bakiyeleri transaction içinde atomik güncellenir.

### Flutter UI

#### Yeni Ekran: `ServiceCompletionConfirmScreen`

Route önerisi:

```text
/jobs/:jobId/confirm-completion
```

İçerik:

- İş özeti
- Hizmet veren özeti
- Üç seçenekli memnuniyet kontrolü:
  - `Memnun kaldım` -> provider +5 SRV
  - `Orta / Kararsızım` -> provider 0 SRV
  - `Memnun kalmadım` -> provider -5 SRV
- SRV bilgilendirme metni:
  - `Hizmeti doğruladığınızda 10 SRV Puan kazanırsınız.`
- Confirm button
- İtiraz varsa veya kullanıcı emin değilse `Sorun Bildir` aksiyonu

#### Yeni Widgetlar

- `SrvEarnedResultCard`
- `SatisfactionChoiceCard`
- `SrvInfoNotice`
- `SrvNonCashDisclosure`

### Entegrasyon Noktaları

- Appointment detail ekranında tamamlanan iş için `Hizmeti Doğrula` CTA.
- Review create ekranı varsa memnuniyet/SRV etkisi review akışıyla birleştirilebilir.
- Job/appointment tamamlandıktan sonra müşteri doğrulama yapılmadan SRV verilmez.

### Test Planı

- Müşteri doğrularsa +10 SRV eklenir.
- Provider `satisfied` ile +5 alır.
- Provider `neutral` ile bakiye değişmez.
- Provider `dissatisfied` ile -5 alır; bakiye negatif olmayacaksa alt sınır kuralı uygulanır.
- Aynı job için ikinci kez doğrulama yapılamaz.
- Dispute/refund varsa puan pending/under_review olur.

## Faz 3 - SRV Profil Görünümü ve Puan Geçmişi

### Kapsam

- Müşteri ve hizmet veren profilinde SRV özeti görünür.
- Kullanıcı puan geçmişini görebilir.
- SRV'nin nakde çevrilemez olduğu her ilgili ekranda net görünür.

### Yeni Ekranlar

#### `SrvWalletScreen`

Route:

```text
/srv/wallet
```

Rol bazlı içerik:

- Müşteri:
  - Toplam SRV
  - Kullanılabilir SRV
  - Gönderilen SRV
  - Tamamlanan hizmet sayısı
  - Kazanılan sadakat indirimi
  - Aynı hizmet verenden alınan hizmet sayıları
- Hizmet veren:
  - Toplam SRV
  - Kullanılabilir SRV
  - Harcanan SRV
  - Tamamlanan iş sayısı
  - Memnuniyet oranı
  - Ortalama yıldız
  - Profil görünürlüğü durumu

#### `SrvTransactionsScreen`

Route:

```text
/srv/transactions
```

Filtreler:

- Tümü
- Kazanılan
- Gönderilen
- Reklam/kampanya harcaması
- Bekleyen/incelemede
- İade/iptal

#### `SrvLoyaltyScreen`

Route:

```text
/srv/loyalty
```

İçerik:

- Provider bazlı 5/5 tamamlanan hizmet ilerlemesi
- 6. hizmette %10 indirim hakkı
- Kullanılmış/kullanılabilir haklar

### Yeni Widgetlar

- `SrvBalanceCard`
- `SrvWalletSummaryGrid`
- `SrvTransactionTile`
- `SrvTransactionStatusChip`
- `SrvTransactionTypeIcon`
- `SrvLoyaltyProgressCard`
- `SrvDisclosureBanner`
- `SrvEmptyState`

### Mevcut Ekran Entegrasyonları

- `ProfileScreen`: SRV özet kartı eklenir.
- `ProviderHomeScreen`: SRV puanı ve görünürlük durumu küçük kart olarak gösterilir.
- `CustomerHomeScreen`: kullanılabilir SRV kısa özet olarak gösterilebilir.
- `PublicProviderProfileScreen`: provider SRV puanı, memnuniyet oranı ve rozet görünür.
- Provider arama/kartları: SRV puanı ve varsa `Öne Çıkan` etiketi gösterilir.

### Test Planı

- Wallet ekranı müşteri/provider için doğru alanları gösterir.
- Transaction listesi pagination ve filtrelerle çalışır.
- SRV açıklama metni görünür.
- Boş cüzdan/boş geçmiş state'i düzgün görünür.

## Faz 4 - SRV ile İndirim Talebi ve Transfer Akışı

### Kapsam

- Müşteri gerçek bir teklif/iş üzerinden hizmet verene SRV göndererek indirim talep edebilir.
- MVP kuralı: `40 SRV gönder -> %10 indirim talep et`.
- SRV önce beklemeye alınır, provider kabul ederse hizmet tamamlanınca provider'a aktarılır.
- Hizmet iptal edilirse SRV müşteriye iade edilir.

### Backend RPC

#### `request_srv_discount`

Parametreler:

- `p_offer_id`
- `p_points_amount` MVP'de sadece 40

Kurallar:

- Sadece talebin müşterisi çağırabilir.
- Offer pending/uygun durumda olmalı.
- Customer wallet available >= 40 olmalı.
- Serbest transfer yok; `offer_id` ve `job_id` zorunlu.
- 40 SRV customer available'dan düşer, pending/hold olarak kaydedilir.
- `srv_discount_requests.status = pending`.

#### `respond_srv_discount_request`

Parametreler:

- `p_discount_request_id`
- `p_accept boolean`

Kurallar:

- Sadece ilgili provider çağırabilir.
- Kabul edilirse teklif üzerinde indirim bilgisi gösterilir.
- Reddedilirse SRV müşteriye iade edilir.

#### `release_srv_discount_transfer`

Kurallar:

- Hizmet tamamlanıp müşteri doğruladığında çalışır.
- Hold edilen SRV provider wallet'a geçer.
- İş iptal edilirse `refund_srv_discount_transfer` çalışır.

### Flutter UI

#### Yeni Ekran: `SrvDiscountRequestScreen`

Route:

```text
/offers/:offerId/srv-discount
```

İçerik:

- Teklif özeti
- Mevcut SRV bakiyesi
- MVP seçeneği: `40 SRV ile %10 indirim talep et`
- Nakde çevrilemez bilgilendirme
- Onay butonu

#### Yeni Ekran: `SrvIncomingTransfersScreen`

Provider tarafı:

- Gelen indirim talepleri
- Talep edilen SRV
- İndirim oranı
- İş/offer bağlantısı
- Kabul / Reddet

#### Yeni Widgetlar

- `SrvDiscountOptionCard`
- `SrvDiscountRequestStatusCard`
- `SrvIncomingTransferTile`
- `SrvHoldNotice`

### Mevcut Ekran Entegrasyonları

- `OfferDetailScreen`: müşteri için `SRV ile indirim talep et` CTA.
- `OfferDetailScreen`: provider için gelen indirim talebi aksiyonları.
- `JobDetailScreen`: kabul edilen SRV indirim durumu.
- Notification:
  - İndirim talebi gönderildi.
  - Provider kabul etti.
  - Provider reddetti.
  - Hizmet tamamlandı, SRV aktarıldı.
  - İptal edildi, SRV iade edildi.

### Test Planı

- 40 SRV'den az bakiye ile talep oluşturulamaz.
- Offer dışı serbest transfer mümkün değildir.
- Provider kabul ederse SRV hizmet tamamlanana kadar pending kalır.
- Hizmet tamamlanınca provider'a geçer.
- İş iptal edilirse customer'a iade edilir.

## Faz 5 - Sadakat İndirimi

### Kapsam

- Aynı müşteri aynı provider'dan 5 tamamlanmış hizmet alınca 6. hizmette 1 kez %10 indirim hakkı kazanır.
- Hak yalnızca aynı provider için geçerlidir.

### Backend

- `update_srv_loyalty_after_completion` RPC veya trigger.
- `srv_loyalty_rewards.completed_count` tamamlanan ve doğrulanan hizmetlerle güncellenir.
- `completed_count >= 5` olduğunda `reward_available = true`.
- 6. hizmette indirim kullanılırsa `reward_used_at` dolar ve sayaç kuralı yeniden başlatılır veya yeni cycle kaydı açılır.

### Flutter UI

#### Yeni Ekran: `SrvLoyaltyDetailScreen`

Route:

```text
/providers/:providerId/srv-loyalty
```

İçerik:

- Provider adı
- `Tamamlanan hizmet: 5/5`
- `Kazandığınız hak: 6. hizmette %10 indirim`
- Kullanılabilir hak varsa teklif/talep akışında uygulama CTA'sı

### Mevcut Ekran Entegrasyonları

- `PublicProviderProfileScreen`: müşteri-provider sadakat durumu.
- `OfferDetailScreen`: sadakat indirimi uygulanabilir bilgisi.
- `ProfileScreen` veya `SrvWalletScreen`: tüm sadakat hakları listesi.

### Test Planı

- 5 doğrulanmış hizmet sonrası hak oluşur.
- Farklı provider hizmetleri sayacı etkilemez.
- Hak yalnızca aynı provider'ın 6. hizmetinde görünür.
- Kullanılan hak tekrar kullanılamaz.

## Faz 6 - Provider Reklam / Öne Çıkarma

### Kapsam

- Hizmet veren 20 SRV harcayarak 1 günlük öne çıkarma alabilir.
- Harcama anında SRV bakiyesi düşer.
- Öne çıkarma provider listelerinde sınırlı skor avantajı sağlar.
- Acil servis sıralamasında reklam tek başına üst sıraya taşımaz.

### Backend RPC

#### `purchase_provider_promotion`

Parametreler:

- `p_promotion_type`
- `p_campaign_id nullable`
- `p_days default 1`

Kurallar:

- 1 gün = 20 SRV.
- Provider wallet available yeterli olmalı.
- Aktif duplicate promotion varsa yenisini engelle veya süre uzat; ürün kararı planlanmalı.
- `srv_points_transactions` içinde `ad_spend` veya `campaign_boost` kaydı oluşur.
- `provider_promotions` kaydı active olur.

### İlan/Görünüm Algoritması Entegrasyonu

Provider listeleri için önerilen skor:

```text
base_score =
  distance_score * 0.30 +
  availability_score * 0.20 +
  rating_score * 0.20 +
  completed_jobs_score * 0.15 +
  srv_score * 0.10 +
  response_speed_score * 0.05

promotion_boost = active_promotion ? limited_boost : 0
final_score = base_score + promotion_boost
```

Acil servis için promotion boost daha düşük ağırlıkla uygulanır:

```text
emergency_final_score =
  distance_score * 0.40 +
  availability_score * 0.25 +
  response_speed_score * 0.15 +
  satisfaction_score * 0.10 +
  srv_score * 0.07 +
  promotion_boost * 0.03
```

### Flutter UI

#### Yeni Ekran: `ProviderPromotionScreen`

Route:

```text
/provider/promotions/new
```

İçerik:

- Mevcut SRV bakiyesi
- Paket: `20 SRV = 1 günlük öne çıkarma`
- Nerelerde görüneceği:
  - Kategori sayfası
  - Şehir bazlı hizmet veren listesi
  - Öne çıkan hizmet verenler
  - Profil kartı etiketi
- Başlat butonu

#### Yeni Ekran: `ProviderPromotionHistoryScreen`

Route:

```text
/provider/promotions
```

İçerik:

- Aktif promotion
- Geçmiş promotion kayıtları
- Harcanan SRV
- Başlangıç/bitiş tarihleri

#### Yeni Widgetlar

- `ProviderPromotionPackageCard`
- `ActivePromotionStatusCard`
- `PromotionHistoryTile`
- `FeaturedProviderBadge`
- `SrvSpendConfirmationDialog`

### Mevcut Ekran Entegrasyonları

- `ProviderHomeScreen`: `Profilinizi öne çıkarın` CTA ve aktif görünürlük durumu.
- `ProviderProfileScreen`: SRV puanı ve promotion status.
- `ProviderSearchResultCard`: `Öne Çıkan Hizmet Veren` etiketi.
- `CustomerHomeScreen`: `Öne Çıkan Hizmet Verenler` bölümü.

### Test Planı

- Yetersiz bakiye ile promotion alınamaz.
- 20 SRV düşer ve transaction oluşur.
- Promotion süresi 24 saat aktif kalır.
- Süresi bitince listelerde boost/etiket kalkar.
- Acil servis listesinde uzak provider sadece reklam nedeniyle en üste çıkmaz.

## Faz 7 - Kampanya Sistemi

### Kapsam

- Hizmet veren kampanya oluşturabilir.
- Kampanya oluşturmak MVP'de ücretsizdir.
- Kampanyayı öne çıkarmak 20 SRV / 1 gün kuralıyla çalışır.
- Admin kampanyaları görebilir, yayından kaldırabilir veya onay/ret sürecine alabilir.

### Flutter UI

#### Yeni Ekran: `CampaignsScreen`

Müşteri tarafı:

Route:

```text
/campaigns
```

İçerik:

- Aktif kampanyalar
- Kategori/şehir filtreleri
- Öne çıkarılmış kampanyalar üstte veya ayrı bölümde

#### Yeni Ekran: `CampaignDetailScreen`

Route:

```text
/campaigns/:campaignId
```

İçerik:

- Kampanya görseli
- Başlık/açıklama
- İndirim oranı
- Şartlar
- Provider bilgisi
- Provider profiline git
- Bu kampanyayla talep oluştur CTA'sı

#### Yeni Ekran: `ProviderCampaignCreateScreen`

Route:

```text
/provider/campaigns/new
```

Alanlar:

- Kampanya başlığı
- Açıklama
- İndirim oranı
- Başlangıç tarihi
- Bitiş tarihi
- Kategori
- Şehir / hizmet bölgeleri
- Kampanya görseli
- Kampanya şartları

#### Yeni Ekran: `ProviderCampaignsScreen`

Route:

```text
/provider/campaigns
```

İçerik:

- Kampanyalarım
- Status
- Boost durumu
- Düzenle / duraklat / öne çıkar

### Yeni Widgetlar

- `CampaignCard`
- `CampaignForm`
- `CampaignStatusChip`
- `CampaignBoostBanner`
- `CampaignBoostActionSheet`
- `CampaignTermsSection`

### Backend

- `create_campaign`
- `update_campaign`
- `pause_campaign`
- `boost_campaign_with_srv`
- `expire_campaigns` cron/SQL scheduled job

### Admin Entegrasyonu

- Admin kampanyaları listeler.
- Kampanyayı yayından kaldırabilir.
- Şüpheli veya uygunsuz kampanyaya admin note ekleyebilir.
- Onay akışı istenirse `pending_review -> active/rejected` geçişi admin tarafından yapılır.

### Test Planı

- Provider kampanya oluşturur.
- Kampanya aktif tarih aralığında müşteri tarafında görünür.
- Kampanya boost edilirse 20 SRV düşer ve `is_boosted` true olur.
- Süresi bitmiş kampanya görünmez.
- Admin kaldırırsa kampanya müşteri tarafında görünmez.

## Faz 8 - Risk Analizi ve Kötüye Kullanım Önlemleri

### Kapsam

- Şüpheli SRV hareketleri otomatik işaretlenir.
- Riskli puanlar doğrudan kullanılabilir bakiyeye eklenmez.
- Admin inceleme ve müdahale edebilir.

### Risk Kuralları

İlk MVP için basit SQL/RPC kuralları:

- Aynı customer aynı provider'a 30 gün içinde 3'ten fazla SRV gönderdi.
- Aynı provider kısa sürede çok sayıda yeni hesaptan SRV aldı.
- Düşük tutarlı hizmette yüksek SRV transferi denendi.
- Çok kısa sürede olağandışı sayıda `Memnun kaldım` değerlendirmesi geldi.
- Aynı cihaz/IP desteği varsa aynı cihaz/IP kaynaklı anomali işaretlendi.

### Veri İhtiyaçları

- `profiles.phone_verified` veya auth phone status.
- Device id veya installation id.
- IP adresi: Edge Function/RPC context ile sınırlı olabilir; mümkün değilse sonraki faz.
- İşlem sıklığı.
- Aynı customer-provider tekrarları.
- Konum bilgisi.

### Backend

- `evaluate_srv_transaction_risk`
- `mark_srv_transaction_under_review`
- `admin_approve_srv_transaction`
- `admin_cancel_srv_transaction`
- `admin_freeze_srv_wallet`
- `admin_unfreeze_srv_wallet`

### Test Planı

- Normal işlem `approved`.
- Risk kuralına takılan işlem `under_review`.
- Under review puan kullanılabilir bakiyeye eklenmez.
- Admin onaylayınca bakiye güncellenir.
- Admin iptal edince pending/hold iade edilir.

## Faz 9 - Admin Web SRV Modülleri

### Kapsam

- Admin paneline SRV yönetim menüsü eklenir.
- Admin tüm SRV hareketlerini, şüpheli işlemleri, kampanyaları ve promotion kayıtlarını görür.
- Admin müdahale yetkileri uygulanır.

### Yeni Admin Routes

```text
admin-web/src/app/admin/srv/page.tsx
admin-web/src/app/admin/srv/suspicious/page.tsx
admin-web/src/app/admin/srv/campaigns/page.tsx
admin-web/src/app/admin/srv/promotions/page.tsx
admin-web/src/app/admin/srv/wallets/page.tsx
```

### Yeni Admin Data/Actions

```text
admin-web/src/lib/data/srv.ts
admin-web/src/actions/srv-actions.ts
admin-web/src/app/api/admin/srv/route.ts
admin-web/src/app/api/admin/srv/suspicious/route.ts
admin-web/src/app/api/admin/srv/campaigns/route.ts
admin-web/src/app/api/admin/srv/promotions/route.ts
```

### Yeni Admin Components

```text
admin-web/src/components/srv/srv-transaction-table.tsx
admin-web/src/components/srv/srv-wallet-table.tsx
admin-web/src/components/srv/suspicious-srv-table.tsx
admin-web/src/components/srv/campaign-review-table.tsx
admin-web/src/components/srv/promotion-table.tsx
admin-web/src/components/srv/srv-status-badge.tsx
admin-web/src/components/srv/srv-action-modal.tsx
```

### Admin Ekranları

#### `Tüm SRV Hareketleri`

Alanlar:

- İşlem ID
- Hizmet/job ID
- Kullanıcı
- Hizmet veren
- Puan türü
- Puan miktarı
- İşlem tarihi
- Durum
- Risk durumu
- Admin notu

Filtreler:

- Tür
- Durum
- Risk
- Kullanıcı
- Provider
- Tarih aralığı

#### `Şüpheli SRV İşlemleri`

İşlevler:

- Risk nedeni gösterimi
- Onayla
- İptal et
- Dondur
- Kullanıcıyı uyar
- Provider'ı uyar
- Hesabı incelemeye al

#### `Kampanya Yönetimi`

İşlevler:

- Listele
- Detay aç
- Yayından kaldır
- Onayla/reddet
- Admin notu yaz

#### `Reklam / Öne Çıkarma Kayıtları`

İşlevler:

- Aktif/geçmiş promotion kayıtları
- Provider bazlı harcama
- Süre ve status takibi
- Reklam kullanımını geçici kapatma

### Test Planı

- Admin SRV hareketlerini görür.
- Admin olmayan kullanıcı erişemez.
- Suspicious filtre doğru çalışır.
- Admin onay/iptal wallet bakiyesini doğru etkiler.
- Kampanya kaldırılınca mobilde görünmez.

## Faz 10 - Bildirim Entegrasyonu

### Kapsam

SRV sistemi mevcut notification altyapısına bağlanır.

### Bildirim Tipleri

- `srv_service_reward_earned`
- `srv_provider_bonus_applied`
- `srv_provider_penalty_applied`
- `srv_discount_requested`
- `srv_discount_accepted`
- `srv_discount_rejected`
- `srv_discount_released`
- `srv_discount_refunded`
- `srv_promotion_started`
- `srv_campaign_created`
- `srv_campaign_boosted`
- `srv_transaction_under_review`
- `srv_loyalty_reward_earned`

### Deep Link Hedefleri

- Wallet: `/srv/wallet`
- Transaction detail: `/srv/transactions`
- Discount request: `/offers/:offerId`
- Campaign detail: `/campaigns/:campaignId`
- Provider promotion: `/provider/promotions`

### Test Planı

- Foreground notification local gösterilir.
- Background/terminated push gelir.
- Tıklanınca doğru ekrana gider.
- FCM token yoksa in-app notification yine oluşur.

## Faz 11 - Test, Seed ve Manual QA

### Otomatik Testler

Flutter:

- Domain model parse/copy tests.
- Repository RPC parametre testleri.
- Controller state testleri.
- Widget tests:
  - `SrvBalanceCard`
  - `SrvTransactionTile`
  - `SrvDiscountOptionCard`
  - `ProviderPromotionPackageCard`
  - `CampaignCard`

Supabase:

- RPC integration tests:
  - completion confirm
  - discount request/accept/release/refund
  - promotion purchase
  - campaign boost
  - admin approve/cancel

Admin:

- SRV table rendering.
- Admin action success/error.
- Unauthorized access.

### Seed Data

Eklenmeli:

- Customer wallet with 80 SRV.
- Provider wallet with 135 SRV.
- Pending discount request.
- Active promotion.
- Active boosted campaign.
- Suspicious SRV transaction.
- Loyalty reward 4/5 and 5/5 examples.

### Manual Test Senaryoları

Yeni dosya önerisi:

```text
docs/20-srv-points-manual-test-scenarios.md
```

Kapsam:

- Hizmet doğrulama ile SRV kazanımı.
- Provider memnuniyet bonus/ceza.
- SRV wallet ve geçmiş.
- SRV ile indirim talebi.
- Provider indirim kabul/red.
- İptal sonrası SRV iadesi.
- Sadakat indirimi.
- Promotion satın alma.
- Kampanya oluşturma/boost.
- Admin suspicious review.
- Push/deep link.

## Önerilen Uygulama Sırası

1. Faz 0: Statü ve mevcut mimari denetimi
2. Faz 1: DB/RLS/domain modelleri
3. Faz 2: Hizmet doğrulama ve SRV kazanımı
4. Faz 3: Wallet, profil görünümü ve geçmiş
5. Faz 4: SRV indirim talebi/transfer hold-release-refund
6. Faz 5: Sadakat indirimi
7. Faz 6: Provider promotion
8. Faz 7: Kampanya sistemi
9. Faz 8: Risk analizi
10. Faz 9: Admin modülleri
11. Faz 10: Bildirim entegrasyonu
12. Faz 11: Test, seed ve QA

## MVP Kesiti

İlk yayın için minimum kapatılması gereken SRV kapsamı:

- SRV wallet ve transaction tabloları.
- Hizmet doğrulama sonrası müşteri +10 SRV.
- Provider memnuniyet etkisi +5 / 0 / -5.
- Müşteri/provider profilinde SRV görünümü.
- SRV transaction geçmişi.
- 40 SRV ile %10 indirim talebi.
- Provider indirim kabul/red.
- İptal/tamamlanma durumuna göre SRV iade/aktarım.
- 20 SRV ile 1 günlük provider promotion.
- Kampanya oluşturma.
- Kampanya boost için 20 SRV harcama.
- Admin tüm SRV hareketleri ve suspicious liste.

## Açık Kararlar

- Provider cezası (-5 SRV) bakiye sıfırın altına inebilir mi? Öneri: wallet negatif olmasın, ceza `total_points`/score etkisi olarak ayrı tutulabilir veya available 0'a kadar düşürülür.
- `Orta / Kararsızım` için transaction kaydı tutulacak mı? Öneri: audit için 0 puanlık event tutulabilir, wallet etkisi olmaz.
- Campaign publish otomatik mi, admin onaylı mı? MVP için otomatik active; admin kaldırma yetkisi olsun. Riskli kategoriler için admin review sonradan açılabilir.
- Promotion duplicate davranışı: aktif promotion varken süre uzatılsın mı, yeni kayıt engellensin mi? Öneri: süre uzatma.
- Sadakat hakkı 5/5 sonrası tek cycle mı yoksa her 5 hizmette tekrar mı? Öneri: her 5 doğrulanmış hizmette bir kez %10 hak.
- İtiraz/dispute akışı tamamlanmadan SRV pending mi kalacak, yoksa dispute açılırsa sonradan geri mi alınacak? Öneri: doğrulama anında approved, dispute açılırsa admin review/refund akışı.

## Riskler

- SRV bakiye güncellemeleri direct client update ile yapılırsa manipülasyon riski oluşur; tüm bakiye değişimleri RPC/Edge Function ile atomik olmalı.
- Promotion sıralama algoritması reklamı fazla güçlendirirse güven ve acil servis kalitesi bozulur.
- Serbest transfer açılırsa SRV sistemi kötüye kullanıma açık hale gelir; tüm transferler job/offer/appointment bağlı olmalı.
- FCM token entegrasyonu düzeltilmeden SRV bildirimleri güvenilir çalışmaz.
- Ödeme/komisyon modülü MVP'de kapalı olduğu için SRV hiçbir yerde para değeri gibi gösterilmemeli.

