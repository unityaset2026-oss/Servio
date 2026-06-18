# Eksik Moduller ve Yol Haritasi

Bu dokuman, mevcut kod tabani ve MVP gereksinimleri karsilastirilerek hazirlandi.
Amaç, proje durumunu abartmadan okumak ve kalan isleri urun degeri ile teknik bagimliliklara
gore siralamak.

## Mevcut Durum Ozeti

- Tahmini tamamlanma orani: **%55**
- Temel marketplace omurgasi var: auth, profil, kategori, talep, teklif, randevu, chat,
  review, favoriler ve admin web iskeleti mevcut.
- Kritik bloklayicilar hala kaldi: tam payment/escrow, push notification, acil servis,
  canli konum, operasyonel admin aksiyonlari ve production hardening.
- `flutter analyze` temiz.
- Test altyapisi guclu, ama coverage hedefi hala MVP seviyesi icin yetersiz.

## Degerlendirme Kriterleri

Bu roadmap su sinyallere bakarak siralandi:

- Kullaniciya gorunen ekran ve akisin tamamligi
- Repository, controller ve UI baglantisinin uclu tamamligi
- Supabase schema, RPC ve Edge Function destekleri
- Production riski ve MVP cikisina etkisi
- Test kapsami ve gercek cihaz dogrulamasi

## Kisa Kapsam Ozeti

### Buyuk Olcude Hazir

- Auth omurgasi
- Profil ve onboarding akisi
- Talep olusturma ve listeleme
- Teklif verme ve teklif akisleri
- Randevu temel omurgasi
- Chat veri ve ekran iskeleti
- Review veri ve ekran iskeleti
- Favori provider altyapisi
- Admin web dashboard iskeleti

### Kismen Hazir

- Job medya upload
- Provider onay sureci
- Appointment uçtan uca deneyimi
- Arama ve filtreleme
- Admin operasyon ekranlari

### Eksik veya Zayif

- R2 upload’in tum akislarda tek altyapi olarak kullanimi
- FCM ve notification teslimati
- Iyzico escrow, transfer ve refund
- Acil servis, harita ve canli konum
- Dispute, dinamik komisyon ve finans raporlama
- Coverage ve gercek cihaz testleri

## Fazlar

### Faz 0: Stabilizasyon ve Mevcut Omurga

Durum: **Buyuk olcude tamamlandi**

Hedef: Mevcut marketplace omurgasini guvenli, test edilebilir ve route/guard acisindan
tutarlı hale getirmek.

Kapsam:

- Route guard kapsamini tum authenticated ekranlar icin dogrulama
- Auth, profile, job, offer, appointment ve chat akislarinda state tutarliligi
- Mevcut repo/controller testlerinin korunmasi
- Analyze/test temel saglamlik kontrolu

Exit kriterleri:

- Tum aktif route'lar dogru access seviyesinde siniflandirilmis olmali
- Ana navigation akislari tutarsiz state uretememeli
- `flutter analyze` temiz kalmali

### Faz 1: Medya ve R2 Altyapisi

Durum: **Oncelikli ve tamamlanmasi gereken ortak altyapi**

Hedef: Tum dosya ihtiyaclarini tek signed upload altyapisinda toplamak.

Kapsam:

- `create-r2-upload-url` ve `delete-r2-object` Edge Function akislari
- `R2UploadService` ve `MediaRepository` happy/error path davranislari
- Job foto/video upload akisi
- Provider evrak upload akisi
- Portfolio ve avatar upload’larda ortak helper kullanimi
- Upload hata durumlarinda temiz geri alma

Exit kriterleri:

- Job medya gercek R2 URL olarak kaydedilebilmeli
- Provider evraklari admin tarafindan gorulebilir sekilde saklanabilmeli
- Orphan object cleanup calismali

### Faz 2: Provider Onay ve Admin MVP

Durum: **Kismen var, ama operasyonel olarak eksik**

Hedef: Provider basvurusunu admin onay surecine baglamak ve onaysiz provider’in
marketplace aksiyonlarini kapatmak.

Kapsam:

- Admin dashboard'u gercek Supabase verisiyle beslemek
- Provider review queue, detay ve belge goruntuleme ekranlari
- Onay, red, revizyon aksiyonlari
- `verification_status`, `verification_note`, `verified_at`, `verified_by`
  alanlarinin UI akisinda kullanimi
- Admin olmayan kullanicilarin admin alanina erisememesi

Exit kriterleri:

- Admin provider'i onaylayip reddedebilmeli
- Provider karar notunu gorebilmeli
- Onaysiz provider teklif verememeli ve public listelerde gorunmemeli

### Faz 3: Randevu Akisi ve Iș Durumu

Durum: **Temel iskelet var, uclu tamamlik eksik**

Hedef: Teklif kabulunden sonra randevu planlama, listeleme ve durum degisikliklerini
netlestirmek.

Kapsam:

- Musteri ve provider randevu listeleri
- Randevu detay ekranlari
- Teklif kabulunden sonra appointment olusturma UX'i
- `update_appointment_status` akisinin UI ile esitlenmesi
- Iptal kurallarinin product kararina gore net uygulanmasi

Exit kriterleri:

- Randevu olusturma ve detay goruntuleme iki rolde de calismali
- Provider isi baslatip tamamlayabilmeli
- Job ve appointment status kurallari birbiriyle celismemeli

### Faz 4: Odeme, Escrow ve Iyzico

Durum: **MVP icin en kritik bloklayicilardan biri**

Hedef: Escrow temelli odeme akislarini calisir hale getirmek.

Kapsam:

- Iyzico Edge Function'lari
- Provider sub merchant onboarding
- Kart formu ve 3D Secure akisi
- Basarili odeme sonrasi transaction kaydi
- İş tamamlaninca transfer/payout akisi
- Refund request ve admin iade karari

Exit kriterleri:

- Teklif kabul / randevu akisi odeme ile baglanabilmeli
- Basarili odeme transaction olusturmali
- Tamamlanan is icin provider aktarimi tetiklenebilmeli

### Faz 5: Bildirim ve Chat Hardening

Durum: **Veri modeli var, teslimat katmani zayif**

Hedef: Yeni mesaj, teklif, randevu ve operasyon olaylarini kullaniciya guvenilir sekilde
iletmek.

Kapsam:

- FCM init, permission ve token registration
- Notification Edge Function'lari
- Notification listesi ve deep-link acilimi
- Chat unread/read state
- Chat participant bilgileri
- Chat gorsel mesaj upload entegrasyonu

Exit kriterleri:

- Yeni teklif, teklif kabul, randevu ve mesaj bildirimleri alinabilmeli
- Bildirimlerden ilgili ekrana gidilebilmeli
- Chat okunmamis mesaj sayisi gorulebilmeli

### Faz 6: Acil Servis, Harita ve Canli Konum

Durum: **PRD'de kritik, kodda henuz parcali**

Hedef: Uygulamanin ayirt edici acil servis akisini tamamlamak.

Kapsam:

- `live_locations` model ve RLS yapisi
- Harita/pin/GPS tabanli konum secimi
- Acil servis talebi olusturma
- Radius, kategori ve musaitlik bazli provider dispatch
- Canli konum ve mesafe takibi
- `yola cikti` durumunun bildirimle baglanmasi

Exit kriterleri:

- Musteri acil servis cagrisi olusturabilmeli
- Uygun provider'lara bildirim gidebilmeli
- Kabul sonrasi canli konum/mesafe takibi calismali

### Faz 7: Review, Search ve Favorites

Durum: **Temel veri katmani var, UX tamam degil**

Hedef: Tekrar kullanim ve marketplace kalitesini arttirmak.

Kapsam:

- Review formunun tamamlanan is sonrasi tetiklenmesi
- Provider profilinde yorum ve puan goruntuleme
- Favori provider deneyiminin tam listelenmesi
- Basit arama: kategori, lokasyon ve yakinlik
- Full-text search repository/API baglantisi

Exit kriterleri:

- Tamamlanan is icin yorum yapilabilmeli
- Provider puani profil ve listelerde gorunmeli
- Favori provider kaydedilip listelenebilmeli

### Faz 8: Dispute, Komisyon ve Finans Operasyonu

Durum: **Post-payment operasyon katmani**

Hedef: Odeme sonrasi operasyonel ihtiyaclari sistematik hale getirmek.

Kapsam:

- `disputes` ve `commission_rules` migration'lari
- Dispute olusturma ve admin cozum akisi
- Dinamik komisyon kurallari
- Transaction bazli komisyon snapshot'i
- CSV export ve finans raporlama
- Yorum/sikayet moderasyonu

Exit kriterleri:

- Admin dispute ve iade taleplerini yonetebilmeli
- Transaction komisyonu aktif kurala gore hesaplanabilmeli
- Finans raporlama ciktilari alinabilmeli

### Faz 9: Test, UAT ve Release Hazirligi

Durum: **Suren bir kalite fazi**

Hedef: MVP'yi gercek kullaniciya acmadan once riskleri azaltmak.

Kapsam:

- Coverage'i en az %50 seviyesine cikarmak
- Ana happy path E2E manuel testleri
- RLS ve RPC edge case testleri
- Android ve iOS gercek cihaz testleri
- Internet kesintisi, token expire ve hizli tiklama senaryolari
- Store hazirliklari, privacy policy, KVKK ve sozlesme kontrolleri

Exit kriterleri:

- `flutter analyze`, `flutter test`, `flutter test --coverage` temiz
- Coverage %50 veya uzeri
- Kritik happy path'ler gercek cihazda dogrulanmis

## Onerilen Uygulama Sirasi

Ilk 3 sprint icin en rasyonel siralama:

1. R2 medya altyapisini tum dosya akislarinda ortak hale getir.
2. Provider onay surecini admin tarafinda kapat.
3. Randevu detay ve status akisini netlestir.
4. Iyzico escrow ve transaction akisini ayağa kaldir.
5. FCM ve notification teslimatini kur.
6. Acil servis ve canli konumu ekle.
7. Review, favorites ve search deneyimini toparla.
8. Dispute, komisyon ve finans operasyonunu tamamla.
9. Son olarak coverage ve gercek cihaz testleri ile release hazirligi yap.

## Ilk Sprint Icin Dar Kapsam

Mevcut durumdan en hizli is degeri uretecek sprint:

1. Route guard kapsamini son kez kontrol et.
2. Job medya upload akisini gercek R2 upload ile bitir.
3. Provider evrak upload akisini ayni altyapiya bagla.
4. Admin provider review ekranini veriyle calistir.
5. Bu akislara controller ve widget testleri ekle.

Bu sprint tamamlandiginda proje, marketplace omurgasini dosya upload ve admin karar
akisiyle birlikte daha saglam bir seviyeye tasimis olur. Sonraki dogal adim payment/
escrow fazidir.
