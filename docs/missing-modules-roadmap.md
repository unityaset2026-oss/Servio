# Eksik Moduller ve Uygulama Sirasi

Bu rapor, mevcut kod tabani ile `docs/` altindaki MVP/PRD planlari karsilastirilarak
hazirlandi. Durum ozeti: proje temel marketplace iskeletini ve talep-teklif omurgasini
kurmus durumda; ancak production MVP icin kritik entegrasyonlar henuz eksik.

Tahmini tamamlanma orani: **%35-40**.

## Degerlendirme Kriterleri

- Kullanici tarafindan gorulebilen ekran ve akisin varligi.
- Supabase schema/RLS/RPC destegi.
- Edge Function veya dis servis entegrasyonunun gercek implementasyonu.
- Repository/controller/UI baglantisinin tamamlanma seviyesi.
- Test ve dogrulama kapsami.

## Kritik Bulgular

1. Route guard eksigi var: `offerDetail`, `appointmentCreate`,
   `appointmentDetail`, `conversations`, `chatDetail` route'lari router'da var
   ama `RouteGuards.accessFor` icinde authenticated sayilmiyor.
2. R2/media upload akisi tamam degil: `image_picker` dependency var ama job media
   ekrani sadece placeholder snackbar gosteriyor. R2 upload servisleri
   `UnimplementedError` firlatiyor.
3. `supabase/functions` klasoru yok. Dokumanlarda tarif edilen R2, push ve Iyzico
   Edge Function implementasyonlari repo'da bulunmuyor.
4. Odeme/escrow akisi MVP icin bloklayici seviyede eksik.
5. Admin panel yalnizca iskelet ekran seviyesinde.
6. Acil servis, canli konum, dispute ve dinamik komisyon icin dokumanlarda tablo
   ve akistan bahsediliyor; ancak migration ve uygulama entegrasyonu eksik.
7. Testler geciyor fakat coverage yaklasik **%23.31**. Proje hedefi olan %50'nin
   altinda.

## Modullere Gore Eksikler

### 1. Routing ve Guvenlik Guard'lari

Durum: Kucuk ama kritik.

Eksikler:
- `offerDetail`, `appointmentCreate`, `appointmentDetail`, `conversations`,
  `chatDetail` route'lari authenticated route listesine alinmali.
- Route guard testleri bu yeni route'lari kapsayacak sekilde guncellenmeli.

Neden once:
- Basit bir degisiklikle hem guvenlik modelini hem de navigasyon tutarliligini
  duzeltir.
- Sonraki modullerde eklenecek ekranlar icin dogru zemin saglar.

### 2. Medya ve R2 Upload

Durum: MVP bloklayici.

Eksikler:
- Job fotograf secimi `image_picker` ile gercek hale getirilmeli.
- `R2UploadService.uploadWithSignedUrl` implemente edilmeli.
- `MediaRepository.uploadFile` implemente edilmeli.
- `create-r2-upload-url` ve `delete-r2-object` Edge Function'lari yazilmali.
- Job create akisi secilen gorselleri R2'ye yukleyip `image_urls` alanina yazmali.
- Provider evrak, portfolyo ve avatar upload akislari ayni altyapiyi kullanmali.

Neden erken:
- Talep, evrak, portfolyo, chat gorsel paylasimi ve profil avatar akislari buna
  bagimli.
- R2 altyapisi oturmadan admin evrak inceleme ve provider onboarding tamamlanamaz.

### 3. Provider Onay Sureci ve Admin MVP

Durum: Backend alanlari kismen var, UI iskelet.

Eksikler:
- Admin dashboard gercek veriyle baglanmali.
- Provider basvuru listesi, detay sayfasi, evrak goruntuleme, onay/red/revizyon
  aksiyonlari eklenmeli.
- `verification_status`, `verification_note`, `verified_at`, `verified_by`
  alanlari admin UI'dan yonetilmeli.
- Onay bekleyen provider'larin teklif verememesi zaten kismen var; admin onayi
  olmadan marketplace'e cikmama akisi uc uca test edilmeli.
- Admin olmayan kullanicilarin admin route'a erisimi test edilmeli.

Neden medyadan sonra:
- Evrak inceleme upload altyapisina bagli.
- Provider onayi olmadan teklif ve acil servis kurallari production icin eksik
  kalir.

### 4. Teklif Sonrasi Randevu Akisi

Durum: Kismen var.

Eksikler:
- Teklif kabulunden sonra randevu planlama aksiyonu daha net ve zorunlu hale
  getirilmeli.
- Randevu listesi musteri ve provider ana navigasyona eklenmeli.
- Randevu detay ekranlari route guard kapsaminda olmali.
- `update_appointment_status` icin controller/widget testleri eklenmeli.
- Iptal kurallari product karari olarak netlestirilmeli: iptal edilen randevuda
  job `accepted`, `pending` veya `cancelled` mi kalacak?

Neden admin/onaydan sonra:
- Provider'in onayli oldugu garanti edilmeden randevu akisi production kurallarina
  oturmaz.

### 5. Odeme ve Iyzico Escrow

Durum: Repository iskeleti var, gercek akisin buyuk kismi yok.

Eksikler:
- `iyzico-init-3ds`, `iyzico-3ds-callback`,
  `iyzico-create-sub-merchant`, `iyzico-transfer`, `iyzico-refund`
  Edge Function'lari eklenmeli.
- Odeme ekrani, kart formu, 3D Secure WebView/callback sonucu eklenmeli.
- Basarili odeme sonrasi `transactions` kaydi olusmali.
- Teklif kabul/randevu akisi odeme zorunlulugu ile baglanmali.
- Is tamamlaninca provider transfer/payout sureci calismali.
- Iade talebi ve refund akisi eklenmeli.
- Iyzico secret'lari sadece server/Edge Function tarafinda kalmali.

Neden bu sirada:
- Talep-teklif-randevu omurgasi olmadan odeme akisini dogru baglamak zor.
- Ancak MVP cikisi icin en kritik ticari bloklayicilardan biridir.

### 6. Bildirim ve FCM

Durum: Repository var, servis bos.

Eksikler:
- Firebase config gercek credentials ile etkinlestirilmeli.
- Notification permission flow eklenmeli.
- FCM token kaydi uygulama acilisinda veya login sonrasi yapilmali.
- Background handler ve local notification gosterimi eklenmeli.
- Edge Function'lar:
  - yeni mesaj bildirimi
  - yeni teklif bildirimi
  - teklif kabul bildirimi
  - randevu hatirlatma
  - acil servis bildirimi
- Bildirim listesi ekrani ve badge/unread sayaci eklenmeli.
- Bildirime tiklayinca ilgili ekrana deep-link/navigasyon yapilmali.

Neden odemeden sonra veya paralel:
- Mesaj/teklif/randevu/odeme olaylari netlesmeden notification payload'lari
  surekli degisir.
- Fakat provider ve musteri deneyimi icin MVP'de gereklidir.

### 7. Chat Tamamlama

Durum: Basit text chat ve realtime stream var.

Eksikler:
- Conversation listesinde gercek karsi taraf adi/avatar bilgisi gosterilmeli.
- Okundu bilgisi update edilmeli ve unread count eklenmeli.
- Gorsel mesaj gonderme R2 upload ile entegre edilmeli.
- Typing/presence MVP icin opsiyonel, ama dokuman hedefinde var.
- Chat notification Edge Function ile baglanmali.
- Chat controller ve screen testleri eklenmeli.

Neden bildirim ve medya ile iliskili:
- Gorsel mesaj medya altyapisina, yeni mesaj push'u notification altyapisina
  bagli.

### 8. Acil Servis, Harita ve Canli Konum

Durum: `is_urgent`, `emergency_service`, `emergency_radius_km` gibi alanlar var;
uc uca akisi yok.

Eksikler:
- `live_locations` migration'i eklenmeli.
- Harita/pin ile konum secimi eklenmeli.
- Geolocator ile kullanici konumu alinmali.
- Acil servis CTA ve acil talep akisi eklenmeli.
- Uygun provider bulma radius/kategori/musaitlik kurallari server tarafinda
  calismali.
- Acil cagri push bildirimi eklenmeli.
- Kabul sonrasi canli konum/mesafe takip ekrani eklenmeli.
- Provider "yola cikti" aksiyonu notification ile baglanmali.

Neden sonraya:
- Medya, provider onayi, notification ve location altyapisi hazir olmadan bu
  modul cok fazla hareketli parca icerir.

### 9. Review, Favori ve Arama

Durum: Review repository var; UI/akislari eksik.

Eksikler:
- Is tamamlandiktan sonra review formu tetiklenmeli.
- Provider profilinde yorumlar listelenmeli.
- Ortalama puan ve toplam yorum senkronizasyonu dogrulanmali.
- Favori provider tablosu/modeli/repository/UI eklenmeli.
- Basit arama UI'i kategori + lokasyon + yakinlik ile gelistirilmeli.
- Full-text search endpoint veya repository metodu netlestirilmeli.

Neden daha sonra:
- Temel is akisi, odeme ve tamamlanma status'leri stabil olmadan review tetigi
  dogru calismaz.

### 10. Dispute, Iade ve Dinamik Komisyon

Durum: Dokumanda var, uygulamada yok.

Eksikler:
- `disputes` ve `commission_rules` migration'lari eklenmeli.
- Dispute repository/controller/admin UI eklenmeli.
- Komisyon kurallari kategori veya provider bazli yonetilmeli.
- Odeme aninda aktif komisyon kurali transaction'a yazilmali.
- Iade talepleri admin tarafindan onay/red/processed durumuna alinmali.

Neden odemeden sonra:
- Dispute ve komisyon kurallari transaction/escrow akisi olmadan anlamli
  calismaz.

### 11. Test ve Kalite Borcu

Durum: Testler geciyor ama coverage dusuk.

Eksikler:
- Coverage hedefi once %35, sonra %50 seviyesine cikarilmali.
- Yeni kritik moduller icin testler:
  - route guard route kapsami
  - media upload happy/error path
  - provider admin approval
  - appointment status transitions
  - payment repository/function contract
  - notification token registration
  - chat send/read/unread
  - review create/list
- DB/RPC edge case testleri icin local Supabase test veya SQL test duzeni
  kurulmalidir.

## Onerilen Uygulama Sirasi

### Faz 1: Temel Stabilizasyon (TAMAMLANDI)

Hedef: Mevcut akisin guvenli ve test edilebilir hale gelmesi.

1. Route guard eksiklerini kapat.
2. Route guard testlerini guncelle.
3. Mevcut TODO/placeholder listesini issue gibi netlestir.
4. `flutter analyze`, `flutter test`, `flutter test --coverage` baseline'ini
   kaydet.

Kabul kriterleri:
- Tum aktif route'lar dogru access seviyesinde.
- Analyze/test temiz.   

### Faz 2: Medya ve Dosya Upload Altyapisi (TAMAMLANDI)

Hedef: R2 signed upload altyapisini tum dosya ihtiyaclari icin ortak hale getirmek.

1. R2 Edge Function'larini ekle.
2. R2 upload servislerini implemente et.
3. Job media picker ve upload akisini tamamla.
4. Provider evrak upload akisini ayni altyapiya bagla.
5. Portfolio/avatar upload icin ortak helper veya controller kullan.

Kabul kriterleri:
- Talep fotografi gercek URL olarak kaydedilir.
- Evrak dosyasi admin tarafindan gorulebilir URL olarak saklanir.
- Upload hata durumlari UI'da anlasilir gosterilir.

### Faz 3: Provider Onay ve Admin MVP (TAMAMLANDI)

Hedef: Onayli provider disindaki kullanicilarin marketplace aksiyonlarina
girememesi ve adminin basvuru yonetebilmesi.

1. Admin dashboard'u repository verisine bagla.
2. Provider basvuru listesi ve detay ekranlarini ekle.
3. Evrak goruntuleme, onay, red, revizyon akisini ekle.
4. Kategori CRUD icin basit admin ekranlari ekle.
5. Admin guard ve permission testlerini genislet.

Kabul kriterleri:
- Admin provider'i onaylayabilir/reddedebilir.
- Provider red/revizyon gerekcesini gorur.
- Onaysiz provider teklif veremez.

### Faz 4: Randevu Akisini Tamamlama

Hedef: Teklif kabulunden sonra randevu ve is status takibini netlestirmek.

1. Randevu listesi ekranlari ekle.
2. Teklif kabul sonrasi randevu planlama CTA'sini guclendir.
3. Appointment status UI ve testlerini tamamla.
4. Iptal kurallarini urun karari olarak uygulamaya yansit.

Kabul kriterleri:
- Musteri ve provider randevularini listeleyebilir.
- Provider isi baslatip tamamlayabilir.
- Job status appointment status ile tutarli kalir.

### Faz 5: Odeme ve Escrow (ERTELENECEK)

Hedef: MVP'nin ticari cekirdegini calisir hale getirmek.

1. Iyzico Edge Function'larini ekle.
2. Sub-merchant kaydini provider onboarding/admin surecine bagla.
3. 3D Secure odeme ekranini ekle.
4. Transaction kaydini ve status gecislerini tamamla.
5. Is tamamlaninca transfer/payout akisini ekle.
6. Refund request ve admin iade karar akisini ekle.

Kabul kriterleri:
- Teklif kabul/randevu oncesi odeme alinabilir.
- Basarili odeme transaction olusturur.
- Tamamlanan is icin provider'a aktarim tetiklenebilir.

### Faz 6: Notification ve Chat Hardening (ERTELENECEK)

Hedef: Kullanici aksiyonlarinin iki tarafa anlik ve guvenilir iletilmesi.

1. FCM init, permission, token registration.
2. Notification Edge Function'lari.
3. Notification listesi ve deep link.
4. Chat unread/read ve participant bilgileri.
5. Chat gorsel mesaj upload entegrasyonu.

Kabul kriterleri:
- Yeni teklif, teklif kabul, randevu ve mesaj bildirimleri gelir.
- Bildirime tiklaninca ilgili ekran acilir.
- Chat unread bilgisi gorunur.

### Faz 7: Acil Servis ve Canli Konum 

Hedef: PRD'deki ayirt edici acil servis akisini MVP'ye dahil etmek.

1. `live_locations` migration ve RLS.
2. Harita/pin/GPS konum secimi.
3. Acil servis talebi olusturma.
4. Radius/kategori/musait provider dispatch.
5. Canli konum ve mesafe takip ekrani.
6. "Yola cikti" bildirimi.

Kabul kriterleri:
- Musteri acil servis cagrisi olusturabilir.
- Uygun provider'lara bildirim gider.
- Kabul sonrasi iki taraf konum/mesafe takibi gorebilir.

### Faz 8: Review, Search, Favorites 

Hedef: Marketplace kalitesini ve tekrar kullanimi tamamlamak.

1. Review formu ve tamamlanan is sonrasi tetik.
2. Provider profilinde yorumlar.
3. Favori provider altyapisi.
4. Basit arama ve filtreleme.
5. Full-text search repository/API baglantisi.

Kabul kriterleri:
- Tamamlanan is icin yorum yapilabilir.
- Provider puani profil ve listelerde gorunur.
- Musteri favori provider kaydedebilir.

### Faz 9: Dispute, Komisyon ve Operasyonel Admin

Hedef: Odeme sonrasi operasyonel surecleri tamamlamak.

1. `disputes` ve `commission_rules` migration'lari.
2. Dispute olusturma ve admin cozum ekrani.
3. Dinamik komisyon yonetimi.
4. CSV export ve finans raporla
ri.
5. Yorum/sikayet moderasyonu.

Kabul kriterleri:
- Admin dispute/iade/komisyon kararlarini yonetebilir.
- Transaction komisyonu aktif kurala gore hesaplanir.

### Faz 10: Test, UAT ve Release Hazirligi

Hedef: MVP cikis kalitesini yakalamak.

1. Coverage'i en az %50 seviyesine cikar.
2. Ana happy path E2E manuel testlerini dokumante et.
3. RLS ve RPC edge case testlerini calistir.
4. Android/iOS gercek cihaz testleri.
5. Store hazirliklari, privacy policy, KVKK ve sozlesme metinleri.
6. Beta/UAT bulgularini kapat.

Kabul kriterleri:
- `flutter analyze`, `flutter test`, `flutter test --coverage` temiz.
- Coverage %50 veya ustu.
- Kritik happy path'ler gercek cihazda dogrulanmis.

## En Mantikli Kisa Vadeli Sprint

Ilk sprint icin onerilen dar kapsam:

1. Route guard eksiklerini kapat.
2. R2 upload altyapisini bitir.
3. Job fotograf upload'u gercek hale getir.
4. Provider evrak upload'u gercek hale getir.
5. Admin provider onay/red ekranini ekle.
6. Bu akislara controller/widget testleri ekle.

Bu sprint tamamlandiginda proje, talep-teklif omurgasinin yanina gercek dosya ve provider
onay surecini de eklemis olur. Sonraki en mantikli adim odeme/escrow akisini tamamlamaktir.
