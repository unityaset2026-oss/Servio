# Mesajlar UI ve Sohbet Aksiyonları İyileştirme Planı

## Amaç

Mesajlar sekmesi ve sohbet detay ekranı, kullanıcıların aktif işlerini hızlı okuyup doğru aksiyona geçebileceği operasyonel bir arayüze dönüştürülecek. Sohbet içindeki `Teklifleri Gör`, `Teklif Detayı`, `Konum Paylaş`, `İş Detayı`, `Randevu Durumu` ve `Ödeme Durumu` gibi görünen aksiyonlar gerçek veri ve navigasyonla çalışır hale getirilecek.

## Mevcut Durum

İlgili dosyalar:

- `lib/features/chat/presentation/screens/conversations_screen.dart`
- `lib/features/chat/presentation/screens/chat_detail_screen.dart`
- `lib/features/chat/presentation/widgets/message_bubble.dart`
- `lib/features/chat/data/chat_repository.dart`
- `lib/features/chat/domain/conversation_summary.dart`
- `lib/features/offers/data/offer_repository.dart`
- `lib/core/router/routes_misc.dart`
- `lib/core/constants/route_paths.dart`

Tespitler:

- Mesajlar listesinde arama alanı görünüyor ama pasif (`enabled: false`).
- Konuşma kartları gerçek `ConversationSummary` ile geliyor ancak iş başlığı, iş durumu, teklif durumu ve konum özeti yok.
- `_JobChip` sabit metin gösteriyor: provider için `İş: Servio Talebi`, müşteri için `İş: Hizmet Talebi`.
- Sohbet detayındaki app bar `İş detayı` butonu boş `onPressed` kullanıyor.
- `_QuickActionsBar` içindeki chip'ler görünüyor ancak tamamı boş `onPressed` kullanıyor.
- `ConversationSummary` içinde `jobId` var; teklif id, accepted offer, job title, job location, job status gibi aksiyonları bağlayacak bilgiler yok.
- Chat route, `ConversationSummary` veya sadece `conversationId` ile açılabiliyor. Sadece id ile açıldığında header ve job context eksik kalıyor.
- Mesaj gönderme, görsel gönderme, mesaj edit/delete ve read marker altyapısı mevcut.

## Ürün Hedefleri

1. Mesajlar listesi daha taranabilir olmalı.
2. Sohbet detayı, taraf ve iş bağlamını net göstermeli.
3. Hızlı aksiyonlar görünen ama çalışmayan UI öğeleri olmaktan çıkmalı.
4. Müşteri ve provider rolleri için aksiyonlar farklı ama tutarlı olmalı.
5. Konum paylaşımı, mevcut harita/konum altyapısıyla entegre olmalı.
6. Veri eksikse butonlar sessizce boşa çalışmamalı; kullanıcıya anlaşılır fallback gösterilmeli.

## Kapsam

Bu plan şu iki ana işi kapsar:

- Mesajlar sayfası ve sohbet içeriği UI iyileştirmesi.
- Sohbetlerde teklif, iş detayı, konum paylaşımı, randevu ve ödeme aksiyonlarının işlevsel hale getirilmesi.

Bu plan şunları kapsamaz:

- Yeni ödeme sağlayıcı entegrasyonu.
- Sohbet içinde sesli mesaj.
- Uçtan uca şifreleme.
- Meilisearch veya global kullanıcı arama.
- Admin chat denetim ekranı.

## Önerilen Veri Modeli ve API Değişiklikleri

### 1. Conversation summary zenginleştirme

`get_my_conversations` RPC veya repository mapping sonucunda `ConversationSummary` modeline şu alanlar eklenmeli:

```dart
String? jobTitle;
String? jobStatus;
String? jobCity;
String? jobDistrict;
double? jobLatitude;
double? jobLongitude;
String? acceptedOfferId;
String? latestOfferId;
String? latestOfferStatus;
double? latestOfferPrice;
DateTime? appointmentStartAt;
String? appointmentStatus;
String? paymentStatus;
```

Neden gerekli:

- Liste kartında sabit `İş: Hizmet Talebi` yerine gerçek iş başlığı gösterilir.
- `Teklifleri Gör` müşteri için ilgili job detayına veya teklif listesine gider.
- `Teklif Detayı` provider için kendi teklifine veya accepted offer'a gider.
- `Konum Paylaş` ve `Konumu Gör` job konumuyla çalışır.
- `Randevu Durumu` ve `Ödeme Durumu` chip'leri durum bazlı görünür.

### 2. Chat detail context endpoint

Sadece `conversationId` ile açılan bildirim/deep link senaryoları için ek bir repository metodu gerekir:

```dart
Future<ConversationSummary> getConversationSummary(String conversationId);
```

Alternatif: `get_my_conversations` çıktısından id filtrelemek. Ancak bildirimden gelindiğinde liste provider'ı henüz yüklenmemiş olabilir. Bu yüzden doğrudan conversation summary RPC daha sağlamdır.

### 3. Teklif erişim metotları

Mevcut `OfferRepository` şu metotlara sahip:

- `getOffersForJob(jobId)`
- `getProviderOffers(providerId)`
- `getProviderOfferForJob(jobId, providerId)`
- `acceptOffer(offerId)`
- `updateOfferStatus(offerId, status)`

Eksik kalan ihtiyaç:

```dart
Future<Offer> getOfferById(String offerId);
Future<Offer?> getAcceptedOfferForJob(String jobId);
```

`OfferDetailScreen` şu an `extra` olarak tam `Offer` bekliyor. Chat aksiyonundan sadece `offerId` geldiğinde detay ekranına gidebilmek için ya route `offerId` desteklemeli ya da chat tarafı önce offer fetch edip sonra navigate etmeli.

## UI İyileştirme Planı

### Faz 1 - Mesajlar listesi

Dosya: `lib/features/chat/presentation/screens/conversations_screen.dart`

Yapılacaklar:

- Pasif arama alanını çalışan client-side filtreye çevir.
- Filtrelenecek alanlar:
  - Karşı taraf adı
  - Son mesaj
  - İş başlığı
  - Şehir/ilçe
- Liste kartında şu hiyerarşi kullanılmalı:
  - Karşı taraf adı + zaman
  - İş başlığı ve durum chip'i
  - Son mesaj preview
  - Teklif/ödeme/randevu mini durum satırı
- Unread state daha belirgin ama sakin olmalı:
  - Sol border veya hafif arka plan tonu
  - Unread badge
  - Bold title
- Empty state rollere göre ayrılmalı:
  - Müşteri: `Teklif kabul edildiğinde sohbetler burada görünür.`
  - Provider: `Kabul edilen işlerinizde müşterilerle buradan yazışabilirsiniz.`
- Error state içinde `Tekrar Dene` aksiyonu olmalı.
- Pull-to-refresh eklenmeli.

Kabul kriterleri:

- Arama alanına yazınca liste anında filtrelenir.
- Arama boşken tüm konuşmalar görünür.
- Unread conversation görsel olarak ayırt edilir.
- Kart üzerinde gerçek iş başlığı görünür.
- Silme aksiyonu mevcut davranışı korur.

### Faz 2 - Sohbet detay header

Dosya: `lib/features/chat/presentation/screens/chat_detail_screen.dart`

Yapılacaklar:

- Header sadece kişi adı değil iş bağlamı da göstermeli:
  - Karşı taraf adı
  - İş başlığı
  - İş/teklif durum chip'i
- `Çevrimiçi` sabit metni kaldırılmalı veya gerçek presence yoksa `Sohbet`/`Servio` gibi nötr metne çevrilmeli.
- `İş detayı` icon button gerçek navigasyon yapmalı:
  - `jobId` varsa `RoutePaths.jobDetail`
  - `jobId` yoksa snackbar: `İş bilgisi bulunamadı.`
- Header, `summary == null` olduğunda `getConversationSummary(conversationId)` ile kendini tamamlamalı.

Kabul kriterleri:

- Bildirimden sadece conversation id ile açılan sohbette header boş kalmaz.
- İş detayı butonu ilgili iş ekranını açar.
- Veri eksikse kullanıcı Türkçe hata görür.

### Faz 3 - Mesaj alanı ve bubble kalitesi

Dosyalar:

- `lib/features/chat/presentation/screens/chat_detail_screen.dart`
- `lib/features/chat/presentation/widgets/message_bubble.dart`

Yapılacaklar:

- Gün ayırıcı gerçek tarihe göre hesaplanmalı; sabit `Bugün` kaldırılmalı.
- Mesaj listesinde tarih gruplama yapılmalı.
- İlk yüklemede ve yeni mesajda scroll davranışı iyileştirilmeli:
  - Kullanıcı dipteyse yeni mesajda dibe kay.
  - Kullanıcı eski mesaj okuyorsa zorla kaydırma yapma.
- Gönder butonu input boşken disabled olmalı.
- Mesaj gönderilirken loading/sending state gösterilmeli.
- Görsel yükleme hata mesajı detaylandırılmalı.
- Message bubble içinde uzun metin, görsel ve edit/delete menüsü mobilde taşma yapmamalı.

Kabul kriterleri:

- Farklı günlerde atılan mesajlarda doğru gün ayırıcı görünür.
- Boş mesaj gönderilemez.
- Görsel upload sırasında input alanı kullanılabilir kalır veya net loading gösterir.
- Mesaj bubble'larında text overflow olmaz.

## Sohbet Aksiyonları Planı

### Aksiyon matrisi

| Aksiyon | Müşteri | Provider | Gerekli veri | Hedef |
|---|---|---|---|---|
| İş Detayı | Var | Var | `jobId` | `RoutePaths.jobDetail` |
| Teklifleri Gör | Var | Yok | `jobId` | Job detail içindeki teklifler bölümü veya offer list |
| Teklif Detayı | Yok | Var | `latestOfferId` veya `acceptedOfferId` | `RoutePaths.offerDetail` |
| Konum Paylaş | Var | Var | Cihaz GPS / seçilen konum | Chat message veya location payload |
| Konumu Gör | Var | Var | `jobLatitude`, `jobLongitude` veya paylaşılan konum | `RoutePaths.locationView` |
| Randevu Durumu | Var | Var | appointment id/status | appointment detail/list |
| Ödeme Durumu | Var | Var | offer/payment status | offer detail/payment section |

### 1. Teklifleri Gör

Müşteri davranışı:

- `jobId` varsa `JobDetailScreen` açılır.
- Job detail içinde teklif bölümüne otomatik scroll isteniyorsa route extra genişletilir:

```dart
class JobDetailExtra {
  const JobDetailExtra({required this.jobId, this.initialSection});
}
```

İlk iterasyonda daha basit yaklaşım:

- `context.push(RoutePaths.jobDetail, extra: jobId)`
- Job detail mevcut route extra tiplerini desteklemiyorsa önce route yapısı incelenip uyumlu hale getirilir.

Provider davranışı:

- Bu chip provider’da gösterilmez; onun yerine `Teklif Detayı` gösterilir.

Fallback:

- `jobId == null`: `Teklif bilgisi bulunamadı.`

### 2. Teklif Detayı

Provider davranışı:

- Öncelik sırası:
  1. `acceptedOfferId`
  2. `latestOfferId`
  3. `getProviderOfferForJob(jobId, providerId)`
- Offer fetch edilir ve `RoutePaths.offerDetail` extra olarak `Offer` ile açılır.

Müşteri davranışı:

- Müşteri için tekil teklif detayı yerine `Teklifleri Gör` daha doğru.
- Eğer accepted offer varsa ikincil aksiyon olarak `Kabul Edilen Teklif` gösterilebilir.

Fallback:

- Offer bulunamazsa snackbar: `Teklif bilgisi bulunamadı.`

### 3. Konum Paylaş

Kısa vadeli güvenli yaklaşım:

- Mevcut `RoutePaths.locationPicker` açılır.
- Kullanıcı GPS veya pin ile konum seçer.
- Seçilen konum chat mesajı olarak metin formatında gönderilir:

```text
Konum paylaşıldı: <adres>
https://www.google.com/maps/search/?api=1&query=<lat>,<lng>
```

Orta vadeli doğru yaklaşım:

- `Message` modeline location payload alanları eklenir:

```dart
double? latitude;
double? longitude;
String? locationAddress;
String? locationTitle;
```

- `messages` tablosuna aynı alanlar eklenir.
- `send_chat_message` RPC bu alanları destekler.
- `MessageBubble` özel location card render eder.
- Location card tap edildiğinde `RoutePaths.locationView` açılır.

Öneri:

- MVP için kısa vadeli metin linki uygulanabilir.
- Ürün kalitesi için orta vadeli typed location message tercih edilmeli.

Kabul kriterleri:

- Konum paylaş chip'i boş çalışmaz.
- İzin reddinde Türkçe hata gösterilir.
- Paylaşılan konum karşı tarafta açılabilir.

### 4. Randevu Durumu

Davranış:

- Accepted offer/job için randevu varsa `RoutePaths.appointmentDetail`.
- Randevu yoksa ilgili appointment create flow veya bilgi snackbar:
  - Müşteri: `Henüz randevu oluşturulmadı.`
  - Provider: `Randevu müşteri onayı sonrası görünür.`

Gerekli veri:

- Conversation summary veya detail context içinde appointment id/status.
- Yoksa `appointments` repository üzerinden `jobId` ile lookup gerekir.

### 5. Ödeme Durumu

Davranış:

- Accepted offer varsa `OfferDetailScreen` açılır; ödeme bölümü orada görünür.
- Payment status summary içinde varsa chip rengi/metni güncellenir:
  - `Ödeme Bekliyor`
  - `Ödeme Güvende`
  - `Ödeme Tamamlandı`
  - `İade / İtiraz`

Gerekli veri:

- `acceptedOfferId`
- payment/transaction status

## Teknik Uygulama Sırası

### Adım 1 - Veri contract netleştirme

- `ConversationSummary` alanlarını genişlet.
- `get_my_conversations` RPC çıktısını güncelle.
- Generated dosyaları `build_runner` ile üret.
- `conversation_summary_test.dart` testlerini güncelle.

### Adım 2 - Chat context provider

- `ChatRepository.getConversationSummary(conversationId)` ekle.
- `conversationSummaryProvider(conversationId)` ekle.
- `ChatDetailScreen`, `summary` yoksa provider’dan context yüklesin.
- Loading/error state ekle.

### Adım 3 - Mesajlar listesi UI

- `ConversationsScreen` `ConsumerStatefulWidget` veya local search `StateProvider` ile arama desteklesin.
- Kart layout’u gerçek job/offer status alanlarını kullansın.
- Pull-to-refresh ve retry aksiyonları eklensin.
- Widget testleri güncellensin.

### Adım 4 - Sohbet detay UI

- Header gerçek context ile güncellensin.
- Gün ayırıcı ve scroll davranışı düzelsin.
- Input disabled/loading davranışı eklensin.
- `MessageBubble` responsive kontrollerden geçirilsin.

### Adım 5 - Aksiyon controller

Yeni controller önerisi:

```dart
final chatActionControllerProvider =
    StateNotifierProvider<ChatActionController, ChatActionState>(...);
```

Sorumluluklar:

- `openJobDetail`
- `openOffers`
- `openOfferDetail`
- `shareLocation`
- `openAppointmentStatus`
- `openPaymentStatus`

Not:

- Navigasyon doğrudan controller içinde yapılmamalı. Controller veri fetch/mutation yapar; screen başarı sonucuna göre `context.push` yapar.

### Adım 6 - Konum paylaşımı

- İlk iterasyon: text + Google Maps link.
- İkinci iterasyon: typed location message schema.
- `CurrentLocationService` tekrar kullanılabilir.
- `LocationPickerScreen` ile manuel düzeltme desteklenir.

### Adım 7 - Test ve manuel doğrulama

Unit/widget testleri:

- `ConversationSummary` yeni alan parsing.
- `ChatRepository.getConversationSummary`.
- Search filtreleme.
- Empty/error/retry state.
- Quick action chip visibility by role.
- Missing data fallback snackbar.
- Location share success/error.

Manuel testler:

- Müşteri yeni teklif sonrası sohbeti açar, `Teklifleri Gör` doğru işe gider.
- Provider kabul edilen iş sohbetini açar, `Teklif Detayı` doğru teklife gider.
- Her iki rol de `İş Detayı` ile aynı job detayını açar.
- Konum paylaşılır, karşı tarafta link/card açılır.
- Bildirimden sohbet açıldığında header ve aksiyonlar yüklenir.
- İnternet kesildiğinde mesaj gönderme ve aksiyon hataları anlaşılır gösterilir.

## Riskler ve Kararlar

### Risk: Offer detail route tam Offer bekliyor

Karar:

- Ya chat aksiyonu offer fetch edip `Offer` extra ile route açacak.
- Ya `OfferDetailScreen` `offerId` ile açılabilecek hale getirilecek.
- Daha sürdürülebilir seçenek: `OfferDetailScreen` için `offerId` route desteği eklemek.

### Risk: Conversation summary çok şişebilir

Karar:

- Liste için sadece hızlı tarama alanları summary'de olmalı.
- Detay aksiyonları için ağır veriler lazy provider ile çekilmeli.

### Risk: Konum mesajı metin link olarak kalırsa UX zayıf olur

Karar:

- MVP'de text link kabul edilebilir.
- Nihai ürün için typed location message card planlanmalı.

### Risk: Realtime liste güncellemeleri filtreyle çakışabilir

Karar:

- Arama state local tutulmalı.
- Stream yeni veri getirdiğinde filtre yeniden uygulanmalı.

## Kabul Kriterleri

- Mesajlar listesi görsel olarak daha düzenli, taranabilir ve rol bağlamına uygun olur.
- Arama çalışır.
- Sohbet header'ı gerçek taraf ve iş bilgisini gösterir.
- Boş `onPressed` kalan chat aksiyonu bulunmaz.
- `Teklifleri Gör`, `Teklif Detayı`, `İş Detayı`, `Konum Paylaş`, `Randevu Durumu`, `Ödeme Durumu` aksiyonları ya gerçek hedefe gider ya da anlaşılır fallback gösterir.
- Bildirim/deep link ile açılan sohbetlerde context eksik kalmaz.
- `flutter analyze` geçer.
- Chat repository/controller/widget testleri güncellenir ve geçer.

## Önerilen Commit Dağılımı

1. `feat: enrich chat conversation context`
2. `feat: improve conversations list ui`
3. `feat: improve chat detail ui`
4. `feat: wire chat quick actions`
5. `test: cover chat ui actions`

