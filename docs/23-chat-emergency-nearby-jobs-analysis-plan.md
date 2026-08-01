# Sohbet, Acil Çağrı ve Yakın Talepler - Analiz ve Plan

Tarih: 2026-06-27

Bu dokuman, uctaki belirtileri degil, repo icindeki gercek veri akisini baz alir.

## 1) Bir ustanin farkli tekliflerinde mesaj atinca ayri sohbet gorunmesi

### Mevcut durum

- Sohbet acma akisi `jobId + providerId` uzerinden calisiyor.
- `ConversationBootstrapController.openConversation()` -> `ChatRepository.getOrCreateConversationForJob(jobId, providerId)` cagiriyor.
- DB tarafinda da `get_or_create_conversation_for_job(p_job_id, p_provider_id)` sadece `public.conversations(job_id, provider_id)` icin tekillik sagliyor.
- `offers` ekranindaki mesajlasma aksiyonu da ayni sekilde `offer.jobId + offer.providerId` ile konusma aciyor.

### Analiz

Bu davranis mevcut tasarima gore normal: sohbetin kimligi is + hizmet veren ciftine bagli.  
Eger urun beklentisi "aynı musteriyle ayni usta arasinda tek sohbet" ise, su anki model bunu desteklemiyor.

Bu noktada iki farkli yorum var:

1. `Is bazli sohbet` isteniyorsa: mevcut davranis dogru, sorun degil.
2. `Musteri + usta bazli tek sohbet` isteniyorsa: bug var.

### Muhtemel kok neden

- Konusma anahtari is merkezli.
- Teklifler farkli islere ait oldugu icin ayri sohbet olmasi bekleniyor.
- Eger beklenti aksiyse, `conversations` modelinde `job_id` tekil kimlik olarak kullaniliyor; bu da thread birlestirmeyi engelliyor.

### Gerekli degisiklik kapsamı

Eger tek sohbet isteniyorsa:

- Konusma anahtarini `customer_id + provider_id` seviyesine cikar.
- `get_or_create_conversation_for_job` yerine yeni bir RPC/akıs tasarla.
- `conversation_summary`, unread count, delete-for-me ve notification payload'larini yeni modele gore guncelle.
- Job baglamini conversation icinde ek metadata olarak tut; ama ana thread kimligini job'a baglama.

### Test plani

- Aynı musteri + ayni usta icin iki farkli teklif akisi ac.
- Konusma listesinde tek satir gorunmesini bekle.
- Son mesajin job baglami degisse bile ayni thread icinde kalmasini kontrol et.
- Okunmamıs sayacın iki tekliften gelen mesajlarda tek thread uzerinden artmasini test et.

---

## 2) Acil cagrilar bazen dusmuyor

### Mevcut durum

- Acil bildirim gonderimi `supabase/functions/send-emergency-call-notification/index.ts` icinde.
- Sunucu tarafı su filtreleri uyguluyor:
  - `job.is_urgent == true`
  - ayni `category_id`
  - provider `is_available == true`
  - provider `emergency_service == true`
  - provider `verification_status == approved`
  - `job.city` ile `profile.city` esitligi
  - koordinat varsa Haversine mesafe kontrolu
  - mesafe `provider.emergency_radius_km` icinde olmali
- Provider panelindeki liste `EmergencyRepository.getNearbyEmergencyJobs()` uzerinden geliyor.
- Fakat Flutter repository su anda eski imzayi kullaniyor:
  - kod `p_provider_id` gonderiyor
  - DB'deki harden edilmis RPC `public.get_nearby_emergency_jobs(p_provider_id, p_category_id, p_limit)` ise lokasyon ve radius'u DB'den okuyor
  - eldeki Dart imzasi ile SQL imzasi uyusmuyor

### Analiz

Burada birden fazla risk var:

1. **RPC imza uyusmazligi**
   - Flutter tarafi ile Supabase function signature farkli.
   - Bu, panelde liste/sayac verisinin hic gelmemesine veya hata ile dusmesine neden olabilir.

2. **Konum verisi eksikligi**
   - Bildirim fonksiyonu job ve provider profilinde sehir/koordinat bekliyor.
   - `city` yoksa veya koordinatlar anlamsizsa bazi talepler filtrelenebilir.

3. **Sehir bazli sert eleme**
   - Aynı kategori ve ayni ilce gibi gorunen talepler, `city` farki, bos profil lokasyonu veya radius asimi nedeniyle elenebilir.

4. **Uygulama icindeki gorunum ile push ayri kurallarda calisiyor**
   - Push olmasa bile liste ekraninin olmasi gerekir.
   - Liste de yoksa sorun sadece bildirim degil, sorgu veya veri modeli tarafinda.

### Gerekli degisiklik kapsamı

- `EmergencyRepository.getNearbyEmergencyJobs()` imzasini harden edilmis RPC ile uyumlu hale getir.
- Provider koordinatini ve city bilgisini DB'den okuyup tek kaynak yap.
- Bildirim fonksiyonundaki elme sebeplerini logla:
  - kategori uyusmazligi
  - city uyusmazligi
  - koordinat yok
  - radius disi
  - token yok
- Provider panelinde "neden bos" durumunu ayristir:
  - veri yok
  - konum eksik
  - onay bekliyor
  - acil servis kapali

### Test plani

- Onayli ve emergency-service acik bir provider ile ayni kategoride acil is olustur.
- Job city ve koordinatlar dolu olsun; panelde gorunmeli.
- Provider profilinde konum bosken city-only fallback calisiyor mu kontrol et.
- Provider radius 5 km ise 4 km icindeki is gorunmeli, 6 km disindaki gorunmemeli.
- FCM token olan ve olmayan provider icin ayri test yap.

---

## 3) Yakindaki taleplerin ana sayfada 3-5 km bazinda dogru gorunmesi

### Mevcut durum

- Hizmet veren ana sayfasi `provider_home_provider.dart` icinde `jobRepository.getAvailableJobs(...)` kullaniyor.
- Bu sorgu su anda sadece:
  - `category_id`
  - `status in ('pending', 'offered')`
  - opsiyonel `city`
  - opsiyonel `district`
  filtreleriyle calisiyor.
- Yani su anki "Yakindaki Talepler" gercekte mesafe bazli degil; sehir/ilce bazli.

### Analiz

Bu nedenle 3-5 km gibi bir beklenti mevcut veri sorgusuyla karsilanamaz.
UI'da "yakın" yazmasi, backend tarafinda da mesafe anlamina gelmiyor.

### Gerekli degisiklik kapsamı

- Provider profilinden `latitude` / `longitude` al.
- Talep kaydindan `latitude` / `longitude` al.
- `availableJobs` icin mesafe bazli yeni bir sorgu veya RPC tanimla.
- Siralama:
  - once radius icinde olanlar
  - sonra distance asc
  - sonra `created_at desc` gibi bir tie-breaker
- Fallback:
  - konum yoksa sehir/ilce bazli liste
  - konum varsa 3-5 km hedefli liste

### Tavsiye edilen kabul kurali

- Ana sayfa kartlari 5 km icine kadar gosterilsin.
- Ayrica 3 km icindekiler daha ustte siralansin.
- Konum verisi yoksa davranis tamamen bos kalmasin; sehir bazli geri dusus olsun.

### Test plani

- Provider profilinde koordinat varken 2 km, 4 km ve 7 km icindeki taleplerin siralamasini kontrol et.
- Koordinat yokken city/district fallback calisiyor mu test et.
- Ayrica `Yakındaki Talepler` kartinda sayi ve liste ayni filtreyi kullaniyor mu dogrula.
- Refresh ile yeni talep geldiginde liste guncelleniyor mu kontrol et.

---

## Uygulama Sirasi

1. Emergency tarafindaki RPC imza uyusmazligini gider.
2. Acil bildirim ve panel filtrelerini ayni veri kaynaginda birlestir.
3. Yakın talepler icin mesafe bazli ortak sorgu ekle.
4. Sohbet icin urun kararini netlestir:
   - job bazli kalacaksa sadece dokumante et
   - tek thread isteniyorsa conversation modelini degistir
5. Son olarak manuel test ve analizer kos.

---

## Kontrol Listesi

- [ ] `EmergencyRepository.getNearbyEmergencyJobs` RPC imzasi backend ile uyumlu
- [ ] Acil cagri paneli konum eksikliginde dogru fallback veriyor
- [ ] Push bildirimi ve panel listeleme ayni filtre mantigini kullaniyor
- [ ] Yakın talepler 3-5 km bazli siralanıyor
- [ ] Sohbet thread kimligi icin urun karari net
- [ ] Bu degisiklikler icin manuel test senaryolari tamam
