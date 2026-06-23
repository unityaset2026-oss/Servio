# MVP Manuel Test Planı

**Kapsam:** MVP checklist'te manuel doğrulama bekleyen auth, ödeme, push notification, acil servis, admin ve gerçek cihaz akışları.
**Referans:** `docs/06-mvp-requirements.md`
**Son güncelleme:** 2026-06-20

---

## Test Ortamı

| Alan | Değer |
|---|---|
| Build | |
| Backend | Supabase staging / local |
| Admin web URL | |
| Android cihaz | |
| iOS cihaz | |
| Test eden | |
| Test tarihi | |

## Ön Koşullar

- [ ] Supabase staging projesi migration'ları güncel.
- [ ] `.env.local` / `--dart-define` değerleri staging servislerine bağlı.
- [ ] SMS provider Supabase Auth içinde aktif.
- [ ] Google OAuth ve Apple Sign-In provider ayarları tamam.
- [ ] Firebase project, FCM HTTP v1 service account ve APNs ayarları tamam.
- [ ] Google Maps API key Android/iOS uygulamalarına tanımlı.
- [ ] Cloudflare R2 bucket, public/custom domain ve signed upload env değerleri hazır.
- [ ] İyzico sandbox credentials ve callback URL'leri hazır.
- [ ] En az 1 müşteri, 1 hizmet veren, 1 admin test hesabı var.

---

## 1. Auth ve Oturum

| # | Test | Beklenen Sonuç | Android | iOS | Not |
|---|---|---|---|---|---|
| AUTH-01 | Telefon numarasıyla OTP iste | SMS kodu gelir, hata gösterilmez | | | |
| AUTH-02 | Doğru OTP kodunu gir | Kullanıcı oturum açar ve role göre yönlenir | | | |
| AUTH-03 | Hatalı OTP kodunu gir | Anlaşılır hata mesajı gösterilir | | | |
| AUTH-04 | E-posta/şifre ile kayıt ol | Profil ve legal consent kayıtları oluşur | | | |
| AUTH-05 | E-posta/şifre ile giriş yap | Kullanıcı role göre doğru ana ekrana yönlenir | | | |
| AUTH-06 | KVKK veya sözleşme onayı vermeden kayıt dene | Kayıt tamamlanmaz | | | |
| AUTH-07 | Google Sign-In ile giriş yap | Profil bootstrap olur, kullanıcı setup akışına yönlenir | | | |
| AUTH-08 | Apple Sign-In ile giriş yap | Profil bootstrap olur, kullanıcı setup akışına yönlenir | | | |
| AUTH-09 | Uygulamayı kapatıp tekrar aç | Oturum korunur, splash sonrası doğru ekrana geçer | | | |
| AUTH-10 | Çıkış yap | Session temizlenir, auth ekranına dönülür | | | |

---

## 2. Medya ve R2

| # | Test | Beklenen Sonuç | Android | iOS | Not |
|---|---|---|---|---|---|
| MEDIA-01 | Profil avatarı yükle | R2 upload başarılı, profil görseli görünür | | | |
| MEDIA-02 | Talep oluştururken fotoğraf ekle | Medya `media_files` kaydıyla talebe bağlanır | | | |
| MEDIA-03 | Sohbette görsel mesaj gönder | Görsel yüklenir ve karşı tarafta görünür | | | |
| MEDIA-04 | R2 public/custom domain görselini aç | Görsel cache ile yüklenir, placeholder'da takılmaz | | | |
| MEDIA-05 | Büyük görsel yükle | Boyut/format validasyonu doğru çalışır veya anlamlı hata verir | | | |

---

## 3. Talep, Teklif ve Randevu

| # | Test | Beklenen Sonuç | Android | iOS | Not |
|---|---|---|---|---|---|
| JOB-01 | Müşteri kategori seçip talep oluşturur | Talep DB'ye yazılır ve Taleplerim'de görünür | | | |
| JOB-02 | Hizmet veren açık talepleri listeler | Kendi kategori/bölgesine uygun talepler görünür | | | |
| JOB-03 | Hizmet veren teklif verir | Teklif müşteri talep detayında görünür | | | |
| JOB-04 | Müşteri teklifi onaylar | Job/offer status güncellenir | | | |
| JOB-05 | Onay sonrası randevu oluşturulur | Randevu müşteri ve hizmet veren listesinde görünür | | | |
| JOB-06 | Randevu status güncelle | Başladı/tamamlandı gibi geçişler doğru kaydedilir | | | |
| JOB-07 | Tamamlanan iş için değerlendirme yap | Review kaydı oluşur, provider profilinde görünür | | | |

---

## 4. Mesajlaşma ve Realtime

| # | Test | Beklenen Sonuç | Android | iOS | Not |
|---|---|---|---|---|---|
| CHAT-01 | Teklif/randevu sonrası sohbet aç | Conversation oluşur veya mevcut conversation açılır | | | |
| CHAT-02 | Müşteri text mesaj gönderir | Hizmet veren ekranında realtime görünür | | | |
| CHAT-03 | Hizmet veren text mesaj gönderir | Müşteri ekranında realtime görünür | | | |
| CHAT-04 | Görsel mesaj gönder | Görsel bubble doğru render edilir | | | |
| CHAT-05 | Sohbeti açıp mesajları oku | Okunmamış sayaç düşer, read state güncellenir | | | |
| CHAT-06 | İnternet kesilip geri gelir | Uygulama crash olmaz, yeni mesajlar tekrar yüklenir | | | |

---

## 5. Push Notification

| # | Test | Beklenen Sonuç | Android | iOS | Not |
|---|---|---|---|---|---|
| PUSH-01 | İlk açılışta bildirim izni ver | FCM token `notification_tokens` tablosuna kaydedilir | | | |
| PUSH-02 | Yeni mesaj gönder | Karşı tarafa push notification gider | | | |
| PUSH-03 | Yeni teklif oluştur | Müşteriye push notification gider | | | |
| PUSH-04 | Teklif onayla | Hizmet verene push notification gider | | | |
| PUSH-05 | Acil çağrı oluştur | Uygun hizmet verenlere push notification gider | | | |
| PUSH-06 | Hizmet veren "Yola Çıktım" der | Müşteriye push notification gider | | | |
| PUSH-07 | Notification'a tıkla | İlgili detay/sohbet ekranı açılır | | | |
| PUSH-08 | Uygulama kapalıyken push gönder | Sistem bildirimi görünür ve deep link çalışır | | | |
| PUSH-09 | FCM kill switch kapalı/açık test et | Kapalıyken token/push akışı devre dışı kalır | | | |

---

## 6. Acil Servis ve Canlı Konum

Detaylı harita testleri için `docs/manual-test-maps.md` kullanılmalı.

| # | Test | Beklenen Sonuç | Android | iOS | Not |
|---|---|---|---|---|---|
| EMG-01 | Müşteri acil servis CTA'sına basar | Acil talep formu açılır | | | |
| EMG-02 | GPS/pin ile konum seç | Lat/lng, şehir, ilçe ve adres forma taşınır | | | |
| EMG-03 | Acil talep oluştur | Job emergency flag ve konum alanlarıyla kaydedilir | | | |
| EMG-04 | Provider acil çağrıları listeler | Mesafe öncelikli uygun işler görünür | | | |
| EMG-05 | Provider acil çağrıyı kabul eder | Müşteri ve provider accepted state'i görür | | | |
| EMG-06 | Canlı takip ekranını iki cihazda aç | Provider/customer marker'ları ve mesafe görünür | | | |
| EMG-07 | Provider hareket eder | Mesafe ve son güncelleme zamanı yenilenir | | | |
| EMG-08 | Provider "Yola Çıktım" der | Appointment status `provider_en_route` olur ve push gider | | | |

---

## 7. Ödeme ve İyzico Sandbox

| # | Test | Beklenen Sonuç | Android | iOS | Web/Admin | Not |
|---|---|---|---|---|---|---|
| PAY-01 | Hizmet veren sub merchant oluşturur | `provider_sub_merchants` kaydı ve İyzico key oluşur | | | | |
| PAY-02 | Müşteri kabul edilen teklif için ödeme başlatır | İyzico 3DS init başarılı döner | | | | |
| PAY-03 | 3DS doğrulama başarılı tamamlanır | Transaction `paid` olarak kaydedilir | | | | |
| PAY-04 | 3DS doğrulama başarısız olur | Kullanıcıya hata gösterilir, randevu açılmaz | | | | |
| PAY-05 | İş tamamlanır | Payout/split payment kuralı tetiklenir | | | | |
| PAY-06 | Müşteri iade talebi oluşturur | Refund request admin panelde görünür | | | | |
| PAY-07 | Admin iade onaylar/reddeder | Refund status ve varsa İyzico refund id güncellenir | | | | |
| PAY-08 | Ödeme geçmişi açılır | Transaction listesi doğru tutar/status ile görünür | | | | |

---

## 8. Admin Web

| # | Test | Beklenen Sonuç | Web | Not |
|---|---|---|---|---|
| ADM-01 | Admin olmayan kullanıcı `/admin` açar | Login/forbidden akışına yönlenir | | |
| ADM-02 | Admin kullanıcı giriş yapar | Dashboard açılır | | |
| ADM-03 | Dashboard istatistikleri kontrol et | Staging DB ile tutarlı sayılar görünür | | |
| ADM-04 | Kullanıcı listesinde filtre/arama yap | Sonuçlar doğru filtrelenir | | |
| ADM-05 | Provider başvuru detayını aç | Profil, evrak ve durum bilgileri görünür | | |
| ADM-06 | Provider onayla | Provider uygulamada approved state'e geçer | | |
| ADM-07 | Provider revizyon iste | Not provider durum ekranında görünür | | |
| ADM-08 | Provider reddet | Not provider durum ekranında görünür | | |
| ADM-09 | Kategori oluştur/güncelle/pasifleştir | Mobil katalog doğru güncellenir | | |
| ADM-10 | Job/offer/appointment listelerini aç | Kayıtlar pagination/filtre ile görünür | | |
| ADM-11 | Transaction/refund listelerini aç | Ödeme ve iade kayıtları görünür | | |
| ADM-12 | Komisyon oranı yönetimini test et | Kategori/kullanıcı bazlı oran kuralı çalışır | | |
| ADM-13 | Dispute/itiraz workflow test et | Talep, karar ve durum geçişleri kaydedilir | | |
| ADM-14 | Yorum/şikayet moderasyonu test et | Moderasyon aksiyonu public görünürlüğe yansır | | |

---

## 9. Gerçek Cihaz ve Dayanıklılık

| # | Test | Beklenen Sonuç | Android | iOS | Not |
|---|---|---|---|---|---|
| DEV-01 | Küçük ekran Android cihazda ana akış | Taşma/overlap olmaz, ana CTA'lar erişilebilir | | | |
| DEV-02 | Büyük ekran Android cihazda ana akış | Layout düzgün ölçeklenir | | | |
| DEV-03 | iPhone küçük ekran ana akış | Taşma/overlap olmaz | | | |
| DEV-04 | iPhone büyük ekran ana akış | Layout düzgün ölçeklenir | | | |
| DEV-05 | İnternet kesikken talep/mesaj işlemi dene | Crash olmaz, anlamlı hata gösterilir | | | |
| DEV-06 | Token expire/session invalid senaryosu | Kullanıcı güvenli şekilde login'e yönlenir | | | |
| DEV-07 | Kritik butonlara hızlı çift tıkla | Çift kayıt/çift ödeme/çift teklif oluşmaz | | | |
| DEV-08 | Uygulamayı background/foreground yap | Session, FCM ve realtime akışları bozulmaz | | | |

---

## Test Özeti

| Alan | Pass | Fail | Bloklu | Not |
|---|---:|---:|---:|---|
| Auth | | | | |
| Medya/R2 | | | | |
| Talep/Teklif/Randevu | | | | |
| Mesajlaşma | | | | |
| Push | | | | |
| Acil servis | | | | |
| Ödeme | | | | |
| Admin | | | | |
| Gerçek cihaz | | | | |

## Bulgular

| ID | Alan | Önem | Açıklama | Durum | Link/Not |
|---|---|---|---|---|---|
| | | | | | |
