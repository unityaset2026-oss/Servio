# Large UI and Controller Refactor Plan

Bu plan, Servio kod tabanındaki cok buyuk UI/controller dosyalarini davranis degistirmeden kucultmek ve feature-first mimariye daha uygun hale getirmek icin hazirlanmistir.

## Hedef

- Presentation dosyalarini okunabilir ve test edilebilir parcalara ayirmak.
- Proje kuralina uygun olarak widget dosyalarini mumkun oldugunca 350 satir altina indirmek.
- `build()` metodlarini 50 satir civarinda tutmak.
- Refactor sirasinda mevcut kullanici davranisini korumak.
- `flutter analyze` ve `flutter test` kontrollerini her adimda temiz tutmak.

## Oncelik Sirasi

1. `lib/features/srv_points/presentation/widgets/srv_widgets.dart`
   - En yuksek oncelik.
   - 2189 satir civarinda ve birden fazla sorumlulugu tek dosyada topluyor.

2. `lib/features/chat/presentation/screens/chat_detail_screen.dart`
   - Kritik kullanici akisi.
   - Mesaj listesi, input, teklif, randevu ve ek aksiyonlari ayri widgetlara bolunmeli.

3. `lib/features/provider_portfolio/presentation/screens/portfolio_edit_screen.dart`
   - Form, medya, koleksiyon ve siralama davranislari ayrilmali.

4. `lib/features/emergency/presentation/screens/emergency_request_screen.dart`
   - Kritik akis.
   - Ses analizi, lokasyon, kategori, form ve submit bolumleri ayrilmali.

5. `lib/features/profile/presentation/screens/public_provider_profile_screen.dart`
   - Profil goruntuleme bolumleri component seviyesine indirilmeli.

6. `lib/features/profile/presentation/widgets/profile_tab_provider_body.dart`
   - Provider profil tab'i daha kucuk section widgetlara bolunmeli.

## Asama 1: SRV Widgets Ayrimi

Hedef: `srv_widgets.dart` dosyasini kucuk, amaca odakli widget dosyalarina bolmek.

Onerilen yapi:

```text
lib/features/srv_points/presentation/widgets/
├── srv_balance_card.dart
├── srv_transaction_tile.dart
├── srv_status_chip.dart
├── srv_campaign_card.dart
├── srv_campaign_form_fields.dart
├── srv_discount_request_card.dart
├── srv_loyalty_reward_card.dart
├── srv_promotion_card.dart
├── srv_empty_state.dart
├── srv_section_header.dart
├── srv_ui_helpers.dart
└── srv_widgets.dart
```

Kurallar:

- `srv_widgets.dart` mumkunse sadece barrel export dosyasi olarak kalmali.
- Mevcut import yuzeyi korunmali; ekranlarda minimum import degisikligi yapilmali.
- Her widget dosyasi ideal olarak 150-250 satir araliginda tutulmali.
- Ortak formatlama, renk ve label mantigi `srv_ui_helpers.dart` icine alinmali.
- UI string'leri Turkce kalmali.

## Asama 2: Buyuk Screen Dosyalarini Section Widgetlara Bolme

Her ekran icin once mevcut davranis korunacak, sonra UI bolumleri `widgets/` altina tasinacak.

### Chat Detail

Onerilen yapi:

```text
lib/features/chat/presentation/widgets/
├── chat_app_bar.dart
├── chat_message_list.dart
├── chat_input_bar.dart
├── chat_offer_panel.dart
├── chat_appointment_panel.dart
└── chat_attachment_actions.dart
```

Hedefler:

- `chat_detail_screen.dart` sadece provider okuma, sayfa scaffold'u ve section kompozisyonu yapsin.
- Mesaj listeleme ve input davranisi ayri widgetlarda olsun.
- Teklif/randevu panelleri domain aksiyonlarindan bagimsiz render edilebilir hale gelsin.

### Portfolio Edit

Onerilen yapi:

```text
lib/features/provider_portfolio/presentation/widgets/
├── portfolio_collection_list.dart
├── portfolio_item_grid.dart
├── portfolio_upload_section.dart
├── portfolio_item_editor.dart
├── portfolio_collection_editor.dart
└── portfolio_empty_state.dart
```

Hedefler:

- Koleksiyon yonetimi, item grid ve upload UI ayri dosyalara tasinsin.
- Dialog/form widgetlari ekran dosyasindan ayrilsin.
- Controller ile UI arasindaki callback yuzeyi netlestirilsin.

### Emergency Request

Onerilen yapi:

```text
lib/features/emergency/presentation/widgets/
├── emergency_voice_input_section.dart
├── emergency_category_section.dart
├── emergency_location_section.dart
├── emergency_radius_selector.dart
├── emergency_request_form.dart
└── emergency_submit_panel.dart
```

Hedefler:

- Ses analizi UI'i formdan ayrilsin.
- Lokasyon secimi ve radius kontrolu tekrar kullanilabilir hale gelsin.
- Submit enabled/disabled mantigi controller state uzerinden okunmaya devam etsin.

### Public Provider Profile

Onerilen yapi:

```text
lib/features/profile/presentation/widgets/
├── public_provider_header.dart
├── public_provider_stats.dart
├── public_provider_service_areas.dart
├── public_provider_portfolio_preview.dart
├── public_provider_reviews.dart
└── public_provider_cta_panel.dart
```

Hedefler:

- Profil ekrani section kompozisyonuna indirgensin.
- Review, portfolio ve CTA bolumleri bagimsiz test edilebilir olsun.

## Asama 3: Controller Sorumluluklarini Ayirma

Hedef controller dosyalari:

- `lib/features/profile/presentation/controllers/profile_setup_controller.dart`
- `lib/features/emergency/presentation/controllers/emergency_request_controller.dart`
- `lib/features/provider_portfolio/presentation/controllers/portfolio_controller.dart`

Yaklasim:

- Controller, state orchestration ve repository cagrilarina odaklansin.
- Validasyon, payload hazirlama, list mutation ve mapper mantiklari ayri dosyalara tasinsin.
- Yeni abstraction sadece gercek karmasiklik azaltiyorsa eklensin.

Onerilen yapi:

```text
lib/features/emergency/presentation/controllers/
├── emergency_request_controller.dart
├── emergency_request_state.dart
├── emergency_request_form_validator.dart
└── emergency_voice_analysis_mapper.dart
```

Benzer pattern profile ve portfolio controllerlari icin de uygulanabilir.

## Test Stratejisi

Her refactor kucuk PR'lara bolunmeli ve her PR sonunda su komutlar calismali:

```bash
flutter analyze
flutter test
```

Eklenmesi gereken focused testler:

- Ayrilan widgetlar icin render testleri.
- SRV transaction, campaign, wallet ve discount card status varyasyonlari.
- Chat input, attachment ve send state davranislari.
- Emergency form submit enabled/disabled durumlari.
- Portfolio collection/item mutation helper testleri.
- Controller helper/validator unit testleri.

Coverage dusmemeli. Mumkunse refactor edilen alanlarda coverage artirilmali.

## PR Bolme Plani

1. `refactor: split srv point widgets`
2. `refactor: extract chat detail screen sections`
3. `refactor: extract portfolio edit sections`
4. `refactor: extract emergency request sections`
5. `refactor: split provider profile presentation widgets`
6. `refactor: extract controller helpers`

## Basari Kriterleri

- Hedeflenen presentation dosyalarinin hicbiri 350 satir ustunde kalmamalidir. Kalirsa nedeni PR aciklamasinda belirtilmelidir.
- `build()` metodlari 50 satir civarina indirilmelidir.
- Kullanici davranisi degismemelidir.
- `flutter analyze` temiz gecmelidir.
- `flutter test` temiz gecmelidir.
- Coverage mevcut seviyenin altina dusmemelidir.
- Barrel export dosyalari disinda tek dosyada cok sayida ilgisiz widget tutulmamalidir.

