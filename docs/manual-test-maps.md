# Harita / Konum — Manuel Test Listesi

**Kapsam:** Konum seçme ekranı, canlı takip ekranı, harita etkileşimleri
**Cihazlar:** Android (fiziksel + emülatör), iOS (fiziksel + simülatör)
**Ön koşul:** Google Maps API key yüklü, konum izni verilmiş

---

## 1. Konum Seçme Ekranı (`/emergency/location`)

### 1.1 GPS Konum Alma

| # | Test Adımı | Beklenen Sonuç | Android | iOS |
|---|---|---|---|---|
| 1.1.1 | Konum izni verilmiş cihazda ekranı aç | Harita mevcut GPS konumunda açılır, mor marker gösterilir | | |
| 1.1.2 | Yüklenirken CircularProgressIndicator görünür | Loading spinner gösterilir, konum alınınca kaybolur | | |
| 1.1.3 | Ekran açıldığında kamera kullanıcının konumuna zoom'lanır | Zoom seviyesi ~16, kullanıcı konumu merkezde | | |
| 1.1.4 | Alt panelde enlem/boylam değerleri görünür | 6 ondalık hassasiyetle koordinatlar yazar | | |
| 1.1.5 | Alt panelde ters geocoding adresi görünür | Sokak, ilçe, şehir bilgisi yazar | | |
| 1.1.6 | Alt panelde şehir ve ilçe ayrı gösterilir | "İstanbul, Beyoğlu" formatında | | |

### 1.2 Konum İzni Reddedilirse

| # | Test Adımı | Beklenen Sonuç | Android | iOS |
|---|---|---|---|---|
| 1.2.1 | Konum servisi kapalıyken ekranı aç | "Konum servisi kapalı. Lütfen cihaz ayarlarından açınız." hatası | | |
| 1.2.2 | Konum izni reddedilmişken ekranı aç | "Konum izni reddedildi" hatası, Tekrar Dene butonu | | |
| 1.2.3 | "Kalıcı red" durumunda ekranı aç | "Konum izni kalıcı olarak reddedilmiş" hatası, Manuel Seçime Devam Et butonu | | |
| 1.2.4 | Hata ekranında "Tekrar Dene" butonuna bas | Tekrar konum alma dener, başarılı olursa haritaya geçer | | |
| 1.2.5 | Hata ekranında "Manuel Seçime Devam Et" butonuna bas | Varsayılan İstanbul konumuyla geri döner | | |

### 1.3 Harita Etkileşimleri

| # | Test Adımı | Beklenen Sonuç | Android | iOS |
|---|---|---|---|---|
| 1.3.1 | Haritada başka bir noktaya dokun | Marker dokunulan noktaya taşınır, adres güncellenir | | |
| 1.3.2 | Marker'ı sürükle (basılı tut + taşı) | Marker yeni konuma gelir, bırakınca adres güncellenir | | |
| 1.3.3 | Haritayı kaydır (pan) ve bırak | Kamera durduğunda marker görünür bölgenin ortasına taşınır, adres güncellenir | | |
| 1.3.4 | Haritayı zoom yap (pinch) | Zoom çalışır, marker konumu değişmez | | |
| 1.3.5 | Marker ile harita ortasındaki crosshair icon hizalı mı? | Crosshair ortada sabit, marker onunla aynı hizada | | |
| 1.3.6 | mavi nokta (myLocation) görünüyor mu? | Kullanıcının gerçek GPS konumunda mavi nokta | | |

### 1.4 Adres Ters Geocoding

| # | Test Adımı | Beklenen Sonuç | Android | iOS |
|---|---|---|---|---|
| 1.4.1 | Boş arazide marker'ı hareket ettir | Adres yoksa boş kalır veya en yakın bilinen yer gösterilir, crash olmaz | | |
| 1.4.2 | Deniz/göl üstünde marker'ı hareket ettir | Adres gelmezse crash olmaz, eski adres kalır veya boşalır | | |
| 1.4.3 | İnternet yokken marker hareket ettir | Geocoding başarısız olur, crash olmaz, eski değer kalır | | |

### 1.5 Buton Davranışları

| # | Test Adımı | Beklenen Sonuç | Android | iOS |
|---|---|---|---|---|
| 1.5.1 | "Bu Konumu Kullan" butonuna bas | EmergencyLocationResult ile önceki ekrana dönülür (lat, lng, city, district, address dolu) | | |
| 1.5.2 | "GPS Konumuna Dön" butonuna bas | Marker GPS konumuna geri döner, adres güncellenir | | |
| 1.5.3 | AppBar'daki "Onayla" butonuna bas | "Bu Konumu Kullan" ile aynı davranış | | |
| 1.5.4 | Konum yüklenmeden "Onayla" butonu pasif mi? | Buton disable, tıklanamaz | | |
| 1.5.5 | Geri tuşuyla ekranı kapat | Konum seçilmeden geri dönülür, EmergencyRequestScreen'de konum seçilmemiş olarak kalır | | |

### 1.6 Acil Çağrı Akışı Entegrasyonu

| # | Test Adımı | Beklenen Sonuç | Android | iOS |
|---|---|---|---|---|
| 1.6.1 | Acil çağrı → Konum Seç → haritadan konum seç → Onayla | Konum bilgileri EmergencyRequestScreen'e taşınır, "Konum Seçildi" yazar | | |
| 1.6.2 | Seçilen konumla acil çağrıyı tamamla | Job oluşur, latitude/longitude/city/district/address DB'de kaydedilir | | |
| 1.6.3 | Konum seçmeden geri dön → tekrar Konum Seç'e gir | Her seferinde yeniden GPS alır, önceki seçim korunmaz | | |

---

## 2. Canlı Takip Ekranı (`/emergency/tracking`)

**Ön koşul:** Bir acil iş için randevu oluşmuş olmalı, iki taraf da uygulamada

### 2.1 Ekran Yükleme

| # | Test Adımı | Beklenen Sonuç | Android | iOS |
|---|---|---|---|---|
| 2.1.1 | Acil randevu detayından "Canlı Takip" butonuna bas | Canlı Takip ekranı açılır | | |
| 2.1.2 | Ekran açıldığında status header görünür | Planlandı → Yolda → Başladı → Tamamlandı chip'leri | | |
| 2.1.3 | İlk açılışta "Konum bekleniyor..." mesajı | Henüz konum verisi yoksa placeholder gösterilir | | |
| 2.1.4 | Konum verisi gelince harita render edilir | GoogleMap widget'ı konumlarla birlikte görünür | | |

### 2.2 Provider Tarafı (Usta)

| # | Test Adımı | Beklenen Sonuç | Android | iOS |
|---|---|---|---|---|
| 2.2.1 | Provider ekranı açtığında kendi konumu marker'da turuncu | Provider marker turuncu renkte, "Usta" info window | | |
| 2.2.2 | Provider ekranında müşteri konumu varsa mor marker | Müşteri marker mor renkte, "Müşteri" info window | | |
| 2.2.3 | Provider her 10 saniyede bir GPS konumu gönderir | `live_locations` tablosunda kayıt güncellenir | | |
| 2.2.4 | Provider "Yola Çıktım" butonuna basar | Buton sadece `scheduled` durumunda görünür | | |
| 2.2.5 | "Yola Çıktım" sonrası randevu durumu güncellenir | Status `provider_en_route` olur | | |
| 2.2.6 | Provider interneti kesilip geri gelince | Konum güncellemesi kaldığı yerden devam eder, crash olmaz | | |
| 2.2.7 | Provider uygulamayı arka plana atıp geri getirir | Tracking devam eder, stream kopmaz | | |

### 2.3 Müşteri Tarafı

| # | Test Adımı | Beklenen Sonuç | Android | iOS |
|---|---|---|---|---|
| 2.3.1 | Müşteri ekranı açtığında ustanın konumunu görür | Usta konumu varsa turuncu marker | | |
| 2.3.2 | Müşteri kendi konumunu mor marker'da görür | Müşteri marker mor renkte | | |
| 2.3.3 | Müşteri GPS göndermez (sadece stream alır) | `live_locations` tablosunda müşteri kaydı oluşmaz | | |
| 2.3.4 | Müşteri "Yola Çıktım" butonunu görmez | Buton sadece provider'da render edilir | | |

### 2.4 Mesafe Hesaplama

| # | Test Adımı | Beklenen Sonuç | Android | iOS |
|---|---|---|---|---|
| 2.4.1 | Her iki konum da varsa mesafe gösterilir | "Tahmini Mesafe: X.X km" alt panelde görünür | | |
| 2.4.2 | Provider hareket ettikçe mesafe güncellenir | Mesafe değeri gerçek zamanlı değişir | | |
| 2.4.3 | Sadece bir tarafın konumu varsa mesafe gösterilmez | Mesafe satırı gizli | | |
| 2.4.4 | Aynı konumdaysa mesafe 0.0 km gösterir | 0.0 km veya çok küçük değer | | |

### 2.5 Son Güncelleme Zamanı

| # | Test Adımı | Beklenen Sonuç | Android | iOS |
|---|---|---|---|---|
| 2.5.1 | Konum güncellendiğinde saat bilgisi yenilenir | "Son güncelleme: HH:MM:SS" formatında | | |
| 2.5.2 | Güncelleme sırasında LinearProgressIndicator | updating=true iken ince progress bar görünür | | |

### 2.6 Hata Durumları

| # | Test Adımı | Beklenen Sonuç | Android | iOS |
|---|---|---|---|---|
| 2.6.1 | Stream hatası alınırsa hata mesajı gösterilir | "Canlı konum hatası: ..." alt panelde kırmızı yazı | | |
| 2.6.2 | GPS kapalıyken periodic update başarısız olur | Sessizce hatayı yutar, crash olmaz | | |
| 2.6.3 | Süresi dolmuş (expired) konum kaydı gelirse | Kayıt yok sayılır, eski konum korunur | | |

### 2.7 Marker ve Harita Görünümü

| # | Test Adımı | Beklenen Sonuç | Android | iOS |
|---|---|---|---|---|
| 2.7.1 | İki marker da görünür durumda | Biri turuncu (usta), biri mor (müşteri) | | |
| 2.7.2 | Marker'lara tıklayınca info window açılır | "Usta" veya "Müşteri" yazar | | |
| 2.7.3 | Harita zoom controls gizli | +/− butonları görünmez | | |
| 2.7.4 | myLocationEnabled açık | Kullanıcının kendi mavi noktası görünür | | |
| 2.7.5 | Uygulama karanlık modda harita düzgün görünür | Harita her temada çalışır | | |

### 2.8 Ekran Kapatma / Navigasyon

| # | Test Adımı | Beklenen Sonuç | Android | iOS |
|---|---|---|---|---|
| 2.8.1 | Geri tuşuyla ekranı kapat | Stream subscription iptal edilir, timer durur | | |
| 2.8.2 | Tekrar aynı ekrana gir | Yeni stream başlatılır, konumlar yeniden yüklenir | | |
| 2.8.3 | Uygulama destroy edilir (swipe to kill) | `dispose()` çağrılır, stream ve timer temizlenir | | |

---

## 3. Konum İzinleri (Cihaz Seviyesi)

| # | Test Adımı | Beklenen Sonuç | Android | iOS |
|---|---|---|---|---|
| 3.1 | İlk açılışta konum izni istenir | Sistem diyaloğu: "Konumunuza erişmek istiyor" | | |
| 3.2 | "Sadece uygulamayı kullanırken" izin verilir | Harita konumu gösterir | | |
| 3.3 | "İzin verme" seçilir | Hata ekranı gösterilir | | |
| 3.4 | Ayarlardan konum izni kapatılıp uygulamaya dönülür | Tekrar izin istenir veya hata gösterilir | | |
| 3.5 | Arka planda konum (always) izni | iOS: Info.plist'te açıklama varsa istenir, Android: arka plan konum izni | | |

---

## 4. API Key ve Google Servisleri

| # | Test Adımı | Beklenen Sonuç | Android | iOS |
|---|---|---|---|---|
| 4.1 | Google Cloud Console'da API key kısıtlaması doğru | Sadece Maps SDK for Android/iOS enabled | | |
| 4.2 | Billing enabled | $200/ay ücretsiz kota yeterli | | |
| 4.3 | Yanlış API key ile uygulama açılır | Harita boş gri ekran veya "Error loading map" | | |
| 4.4 | Play Services güncel değil (Android) | Uyarı gösterilir, harita çalışmaz | | |

---

**Test Tarihi:**
**Test Eden:**
**Build:**
**Sonuç:** [ ] Pass / [ ] Fail — bulgular ekte
