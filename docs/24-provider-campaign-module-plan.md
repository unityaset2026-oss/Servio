# Provider Campaign Module Plan

## Amaç

Hizmet veren kendi kampanyasını oluşturabilsin, müşteriler aktif kampanyaları görebilsin, hizmet veren isterse kampanyasını SRV puan harcayarak öne çıkarabilsin.

## Kapsam

- Hizmet veren kampanya oluşturur.
- Kampanya tarih aralığına göre aktif veya pasif görünür.
- Müşteri kampanyaları listeleyip detayına girer.
- Kampanya kartından hizmet veren profiline veya talep oluşturma akışına gider.
- Hizmet veren kendi kampanyalarını yönetir: listele, düzenle, duraklat, öne çıkar.
- Admin uygunsuz kampanyayı kaldırabilir.
- Kampanya boost işlemi SRV puan harcar.

## MVP Kararları

- Kampanya oluşturmak ücretsizdir.
- İndirim oranı MVP'de sabit `%10` olabilir.
- Kampanya oluşturulunca doğrudan `active` olur.
- Admin onay süreci ikinci faza bırakılır.
- Boost maliyeti tek sabitten yönetilir: `20 SRV / 1 gün`.
- Kampanya görseli için mevcut R2 upload akışı kullanılır.

## Mevcut Durum

Projede kampanya altyapısının bir kısmı hazır:

- `campaigns` tablosu migration içinde var.
- `Campaign` ve `CampaignStatus` domain modelleri var.
- `CampaignRepository` var.
- `CampaignsScreen`, `CampaignDetailScreen`, `ProviderCampaignCreateScreen`, `ProviderCampaignsScreen` başlamış durumda.
- Route tanımları `routes_srv_points.dart` içinde mevcut.

Tamamlanması gereken ana boşluklar:

- Kategori seçimi hard-coded string yerine `categories` tablosundan alınmalı.
- Müşteri kampanya listesi filtreleri repository parametrelerine bağlanmalı.
- Kampanya düzenleme ekranı tamamlanmalı.
- Kampanya görsel upload akışı bağlanmalı.
- Boost maliyeti tüm kodda tek sabite çekilmeli.
- Tarih ve status kuralları backend tarafında garanti altına alınmalı.

## Veri Modeli

Mevcut `campaigns` tablosu kullanılabilir:

| Kolon | Açıklama |
|---|---|
| `id` | Kampanya ID |
| `provider_id` | Provider profile ID |
| `title` | Kampanya başlığı |
| `description` | Açıklama |
| `discount_rate` | İndirim oranı |
| `category_id` | Kategori |
| `city` | Şehir |
| `districts` | Hizmet bölgeleri |
| `image_url` | Kampanya görseli |
| `terms` | Kampanya şartları |
| `start_date` | Başlangıç tarihi |
| `end_date` | Bitiş tarihi |
| `status` | Kampanya durumu |
| `is_boosted` | Öne çıkarılmış mı |
| `boost_start` | Boost başlangıcı |
| `boost_end` | Boost bitişi |
| `created_at` | Oluşturulma tarihi |
| `updated_at` | Güncellenme tarihi |

## Status Akışı

MVP status akışı:

```text
draft -> active -> paused
active -> expired
active -> removed
```

Admin onayı eklenirse ikinci faz akışı:

```text
draft -> pending_review -> active/rejected
active -> removed
```

## Backend Planı

Tamamlanması gereken RPC'ler:

- `create_campaign`
- `update_campaign`
- `pause_campaign`
- `boost_campaign_with_srv`
- `expire_campaigns`

Backend kuralları:

- Sadece provider profili olan kullanıcı kampanya oluşturabilir.
- Provider sadece kendi kampanyasını güncelleyebilir.
- Provider `removed` gibi admin statülerine geçiş yapamaz.
- Müşteri sadece `status = active` olan ve tarih aralığında geçerli kampanyaları görür.
- Süresi dolan kampanyalar `expired` olur.
- Boost için provider wallet bakiyesi kontrol edilir.
- Boost başarılı olunca provider wallet bakiyesi düşer.
- Boost işleminde `srv_points_transactions` içine `campaign_boost` kaydı yazılır.
- Aktif duplicate boost varsa ürün kararı netleşmeli: süre uzatma veya tekrar engelleme.

## RLS Planı

Public read:

- Sadece aktif ve tarih aralığında geçerli kampanyalar okunabilir.

Provider read:

- Provider kendi tüm kampanyalarını görebilir.

Provider insert:

- `provider_id`, auth kullanıcısına bağlı provider profiliyle eşleşmeli.

Provider update:

- Sadece kendi kampanyası güncellenebilir.
- Admin statüleri provider tarafından set edilemez.

Admin:

- Tüm kampanyaları görebilir.
- Kampanyayı yayından kaldırabilir.
- İkinci fazda onay/ret akışını yönetebilir.

## Flutter Modül Yapısı

Kısa vadede mevcut `lib/features/srv_points/` altındaki kampanya dosyaları tamamlanabilir. Orta vadede kampanya büyüdükçe ayrı feature daha temiz olur:

```text
lib/features/campaigns/
├── data/
│   └── campaign_repository.dart
├── domain/
│   ├── campaign.dart
│   └── campaign_status.dart
└── presentation/
    ├── controllers/
    │   └── campaign_providers.dart
    ├── screens/
    │   ├── campaigns_screen.dart
    │   ├── campaign_detail_screen.dart
    │   ├── provider_campaigns_screen.dart
    │   └── provider_campaign_form_screen.dart
    └── widgets/
        ├── campaign_card.dart
        ├── campaign_form.dart
        ├── campaign_status_chip.dart
        ├── campaign_boost_action_sheet.dart
        └── campaign_terms_section.dart
```

## Ekranlar

### ProviderCampaignsScreen

Route:

```text
/provider/campaigns
```

İçerik:

- Kampanyalarım listesi
- Status chip
- Tarih aralığı
- Boost durumu
- Düzenle aksiyonu
- Duraklat aksiyonu
- Öne çıkar aksiyonu
- Yeni kampanya CTA

### ProviderCampaignCreateScreen

Route:

```text
/provider/campaigns/new
```

Alanlar:

- Kampanya başlığı
- Açıklama
- İndirim oranı
- Kategori
- Şehir
- İlçeler
- Başlangıç tarihi
- Bitiş tarihi
- Kampanya görseli
- Kampanya şartları

Validasyon:

- Başlık zorunlu.
- Başlangıç ve bitiş tarihi zorunlu.
- Bitiş tarihi başlangıçtan önce olamaz.
- Kategori zorunlu olmalı veya provider kategorisi varsayılan alınmalı.
- Kampanya süresi için üst limit belirlenmeli.

### CampaignsScreen

Route:

```text
/campaigns
```

İçerik:

- Aktif kampanyalar
- Kategori filtresi
- Şehir filtresi
- İlçe filtresi
- Öne çıkan kampanyalar üstte veya ayrı bölümde
- Boş state
- Hata state

### CampaignDetailScreen

Route:

```text
/campaigns/:campaignId
```

İçerik:

- Kampanya görseli
- İndirim oranı
- Başlık ve açıklama
- Tarih aralığı
- Şehir ve ilçeler
- Kampanya şartları
- Hizmet veren bilgisi
- Hizmet veren profiline git CTA
- Bu kampanyayla talep oluştur CTA

## Provider ve Controller Planı

Gerekli provider'lar:

- `activeCampaignsProvider`
- `campaignDetailProvider`
- `providerCampaignsProvider`
- `campaignFormControllerProvider`
- `campaignBoostControllerProvider`
- `campaignFiltersProvider`

Filtre modeli önerisi:

```dart
class CampaignFilters {
  const CampaignFilters({
    this.categoryId,
    this.city,
    this.districts = const [],
    this.boostedOnly = false,
  });

  final String? categoryId;
  final String? city;
  final List<String> districts;
  final bool boostedOnly;
}
```

## Repository Planı

Mevcut `CampaignRepository` korunabilir. Tamamlanması gereken davranışlar:

- `createCampaign` RPC ile provider kimliğini backend'de çözmeli.
- `updateCampaignMetadata` sadece provider'ın kendi kampanyasını güncellemeli.
- `pauseCampaign` sadece aktif veya draft kampanyalarda çalışmalı.
- `boostCampaign` SRV harcama sonucunu döndürmeli.
- `getActiveCampaigns` tarih aralığı filtresini backend veya SQL tarafında garanti etmeli.
- `getProviderCampaigns` tüm status'leri döndürmeli.

## UI Entegrasyonları

Provider tarafı:

- `ProviderHomeScreen` içine `Kampanyalarım` CTA eklenir.
- Aktif kampanya sayısı ve boost durumu gösterilebilir.
- Wallet ekranından kampanya boost geçmişine geçiş eklenebilir.

Müşteri tarafı:

- `CustomerHomeScreen` içine `Kampanyalar` girişi eklenir.
- Kategori sayfasında ilgili kategori kampanyaları gösterilebilir.
- Provider profilinde provider'ın aktif kampanyaları gösterilebilir.

Talep oluşturma entegrasyonu:

- Kampanya detayından iş oluşturma akışına gidildiğinde `campaignId` extra/query ile taşınır.
- İndirim uygulama mantığı ödeme/offer aşamasında ayrıca netleştirilmeli.

## Admin Entegrasyonu

MVP:

- Admin kampanyaları listeler.
- Kampanyayı yayından kaldırır.

İkinci faz:

- Kampanya onay/ret akışı.
- Admin note.
- Uygunsuz içerik raporlama.
- Kampanya metni ve görsel moderasyonu.

## Test Planı

Repository testleri:

- Provider kampanya oluşturur.
- Provider sadece kendi kampanyasını günceller.
- Aktif kampanyalar sadece tarih aralığında döner.
- Süresi dolmuş kampanya listelenmez.
- Duraklatılmış kampanya müşteri tarafında görünmez.
- Boost yetersiz bakiye ile başarısız olur.
- Boost başarılı olunca SRV düşer ve transaction oluşur.

Controller/widget testleri:

- Kampanya form validasyonları.
- Tarih seçimi.
- Boş kampanya listesi.
- Kampanya detay not found state.
- Boost action sheet.
- Repository hata state'leri.

Manuel test senaryoları:

- Provider kampanya oluşturur ve kampanyalarım listesinde görür.
- Müşteri aktif kampanyayı listede görür.
- Müşteri kampanya detayından provider profiline gider.
- Provider kampanyayı duraklatır, müşteri listesinde görünmez.
- Provider kampanyayı boost eder, müşteri listesinde öne çıkar.
- Süresi biten kampanya listeden kalkar.

## Uygulama Sırası

1. Backend RPC ve RLS kurallarını netleştir.
2. `CampaignRepository` metodlarını gerçek RPC'lerle doğrula.
3. Kategori ve şehir filtrelerini provider parametrelerine bağla.
4. Kampanya oluşturma formunu gerçek kategori ve görsel upload ile tamamla.
5. Provider kampanya yönetim ekranına edit, pause ve boost akışlarını bağla.
6. Müşteri kampanya detayından provider profiline ve talep oluşturma akışına geçiş ekle.
7. Repository ve controller testlerini ekle.
8. `flutter analyze` çalıştır.
9. `flutter test` çalıştır.

## Açık Kararlar

- Kampanya oluşturulunca doğrudan aktif mi olacak, yoksa admin onayına mı düşecek?
- İndirim oranı MVP'de gerçekten sabit `%10` mu kalacak?
- Aktif duplicate boost'ta süre mi uzatılacak, yoksa işlem engellenecek mi?
- Kampanyayla talep oluşturulduğunda indirim ödeme aşamasına nasıl yansıyacak?
- Kampanya görseli zorunlu mu olacak, opsiyonel mi kalacak?
- Kampanya süresi için maksimum gün sınırı ne olacak?
