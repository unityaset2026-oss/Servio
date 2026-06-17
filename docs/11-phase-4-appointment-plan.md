# Faz 4 Randevu Akisi Uygulama Plani

Bu dokuman, `docs/missing-modules-roadmap.md` icindeki Faz 4'un detayli uygulama
planidir. Hedef, teklif kabulunden sonra randevu akisini production'a daha yakin
hale getirmek, ancak odeme entegrasyonunu sonradan eklerken akisi bozmamaktir.

## Amac

- Musteri ve provider tarafinda randevu akisini gorunur ve yonetilebilir hale
  getirmek.
- Teklif kabulunden sonraki belirsizligi azaltmak.
- Job ve appointment status gecislerini tutarli hale getirmek.
- Sonradan eklenecek odeme/escrow fazi icin tek noktadan genisleyebilen bir
  karar yapisi birakmak.

## Temel Ilke

Faz 4, odeme bagimsiz cekirdek randevu akisi olarak uygulanacak.

Bugunku kural:
- Randevu planlama yetkisi, kabul edilmis teklif uzerinden calisir.

Faz 5'te genisletilecek kural:
- Randevu planlama yetkisi, kabul edilmis teklif + odeme durumu uygun ise
  calisir.

Bu nedenle Faz 4 boyunca randevuya izin verilip verilmedigi daginik `if`
bloklariyla degil, merkezi bir kural veya helper ile yonetilmelidir.

## Kapsam

### Dahil

- Musteri ve provider icin randevu listeleme deneyimi
- Teklif kabul sonrasi randevu olusturma CTA'sinin netlestirilmesi
- Randevu detay ekraninin status gecisleriyle tamamlanmasi
- Iptal davranisinin urun kurali olarak kodlanmasi
- Controller, widget ve route seviyesinde testlerin genisletilmesi

### Dahil Degil

- Iyzico odeme, escrow, refund, payout akislari
- Push notification ve deep-link tamamlama
- Acil servis ve canli konum
- Review ve tamamlanma sonrasi rating tetigi
- Chat hardening disindaki mesajlasma iyilestirmeleri

## Mevcut Durum Ozet

Kod tabaninda halihazirda su parcali yapi mevcut:

- Appointment repository seviyesinde `create_appointment_for_offer`,
  `getAppointmentByJobId`, listeleme ve `update_appointment_status` baglantilari
  var.
- Teklif kabul sonrasi `job detail` uzerinde randevu olusturma ve detayina gitme
  CTA'si mevcut.
- Appointment create ve detail ekranlari mevcut.
- Route guard kapsami appointment route'lari icin acilmis durumda.

Eksik olan kisimlar:

- Bagimsiz randevu listesi ve ana navigasyonda discoverability
- Randevuya izin verme kuralinin merkezi hale getirilmesi
- Iptal kurallarinin netlestirilmesi
- Status gecislerinin tum kritik ekranlarda senkron tutulmasi
- Test kapsaminin Faz 4 teslimine uygun seviyeye getirilmesi

## Urun Kararlari

Faz 4 kodlamasina baslamadan once asagidaki kararlar sabit kabul edilmelidir.

### 1. Randevu Olusturma Kapisi

Faz 4 icin gecici ama bilincli karar:

- `accepted offer` varsa musteri randevu planlayabilir.
- Odeme zorunlulugu Faz 4'te aranmaz.
- Bu kontrol tek bir helper/policy katmanina alinmalidir.

Onerilen isimler:

- `AppointmentAccessPolicy`
- `canScheduleAppointment`
- `canViewAppointmentActions`

### 2. Iptal Davranisi

Faz 4 icin onerilen kural:

- `scheduled` durumundaki randevu musteri veya provider tarafindan iptal
  edilebilir.
- `in_progress` durumundaki randevu sadece provider veya musteri tarafindan
  iptal edilebiliyorsa bu karar acikca yazilmalidir. Faz 4 icin daha guvenli
  secenek: `in_progress` iptali desteklenmez veya ciddi sekilde sinirlanir.
- `completed` ve `cancelled` terminal durumdur.
- Randevu iptal edilince `job` status'unun ne olacagi tek anlamli kuralla
  sabitlenmelidir.

Faz 4 icin tavsiye:

- Randevu iptal edilince `job` tekrar `accepted` durumuna donsun.
- Boylece odeme eklenmeden once tekrar planlama veya farkli manuel aksiyonlar
  icin alan kalir.
- Faz 5'te odeme geldikten sonra bu kural yeniden ele alinabilir.

### 3. Is Baslatma ve Tamamlama

- `scheduled -> in_progress` gecisini provider baslatir.
- `in_progress -> completed` gecisini provider baslatir.
- Musteri bu asamada sadece goruntuleme ve gerekiyorsa iptal aksiyonuna sahip
  olur.

## Teknik Yaklasim

### A. Merkezi Kural Katmani

Randevu aksiyonlari dogrudan UI icinde dagitilmamali.

Uygulanacak:

- Appointment olusturma izni icin ortak helper/policy
- Appointment detay aksiyonlarinin gorunurlugu icin ortak helper
- Sonradan odeme geldigi anda bu katmana `payment cleared` sarti eklenebilmeli

Beklenen sonuc:

- Faz 5'te onlarca ekran duzeltmek yerine tek karar noktasini guncellemek
  yeterli olur.

### B. Listeleme ve Navigasyon

Randevu akisi sadece teklif detayindan ulasilabilir durumda kalmamali.

Uygulanacak:

- Musteri randevu listesi ekrani
- Provider randevu listesi ekrani
- Role gore filtrelenmis veya role-aware tek ekran
- Ana navigasyon veya ilgili rolun ana sayfasinda randevuya giris noktasi
- Bos durum, hata durumu, loading durumu

Beklenen sonuc:

- Kullanici, kabul edilmis isleri ve yaklasan randevulari tek yerden gorebilir.

### C. Post-Acceptance UX Netlestirme

Teklif kabulunden sonra kullanicinin ne yapacagi cok acik olmalidir.

Uygulanacak:

- Musteri icin birincil CTA: `Randevu Planla`
- Randevu varsa birincil CTA: `Randevu Detayi`
- Provider icin randevu yoksa pasif bilgi mesaji yerine daha acik durum metni
- Gerekirse kabul edilen is panelinde deadline veya beklenen sonraki adim metni

Beklenen sonuc:

- Kabul sonrasi "simdi ne yapacagim" belirsizligi azalir.

### D. Status Senkronizasyonu

Appointment status degisikligi sadece detail ekranda degil, ilgili liste ve is
detayinda da tutarli gorunmelidir.

Uygulanacak:

- Detail ekraninda yapilan status update sonra ilgili provider/controller state
  guncellenmeli
- Liste ekrani donuste stale veri gostermemeli
- Job detail veya accepted action panel yenilenmeli

Beklenen sonuc:

- Kullanici geri dondugunde farkli ekranlarda celisen status gormez.

## Faz 4 Is Kirilimi

### Is Paketi 1: Kural ve State Netlestirme

Hedef:
- Odeme entegrasyonuna uyumlu karar yapisini once sabitlemek

Yapilacaklar:
- Appointment access policy/helper tasarla
- `accepted offer` tabanli gecici scheduling kuralini kodla
- Iptal sonrasi `job` davranisini netlestir
- Var olan RPC/migration davranisini bu kararlarla karsilastir
- Gerekirse roadmap ve ilgili dokumanlarda not dus

Teslim:
- Tek noktadan yonetilen `canScheduleAppointment` benzeri karar yapisi

### Is Paketi 2: Appointment List Screen

Hedef:
- Randevularin bagimsiz sekilde listelenebilmesi

Yapilacaklar:
- Yeni route path ekle
- Appointment list screen ekle
- Musteri/provider role'una gore dogru repository cagrisi yap
- Kart yapisi: tarih, saat, adres, status, ilgili is/provider/musteri bilgisi
- Empty state, error state, loading state tasarla
- Randevu kartindan detail ekrana gecis ekle

Teslim:
- Her iki rol icin de calisan randevu listesi

### Is Paketi 3: Navigation Entry Points

Hedef:
- Liste ekraninin bulunabilir olmasi

Yapilacaklar:
- Customer home, provider home veya uygun ortak giris noktasina randevu kisayolu
  ekle
- Gerekirse profile veya my-jobs/my-offers tarafindan ikinci giris noktasi ekle
- Role bazli label ve ikon kararini netlestir

Teslim:
- Kullanici en fazla 1-2 tikta randevularina ulasabilir

### Is Paketi 4: Post-Acceptance Panel Hardening

Hedef:
- Kabul sonrasi paneli Faz 4'un ana operasyon noktasina cevirmek

Yapilacaklar:
- CTA onceligini netlestir
- Randevu yoksa daha guclu yonlendirme metni ekle
- Randevu varsa tarih/status daha belirgin goster
- Policy katmani ile buton erisimi kontrol et
- Sonradan odeme gate'i eklenecek alani teknik borcsuz birak

Teslim:
- Kabul edilen is karti uzerinden randevu akisi net ve okunakli hale gelir

### Is Paketi 5: Appointment Detail Hardening

Hedef:
- Status gecislerini net ve guvenli hale getirmek

Yapilacaklar:
- Provider aksiyonlarini state makinesiyle birebir eslestir
- Terminal durumlarda aksiyonlari kaldir
- Iptal aksiyonunu urun kararina uygun sinirla
- Hata mesajlarini daha acik hale getir
- Status degisimi sonrasi parent ekranlari invalidate et veya yenile

Teslim:
- Detail ekrani operasyonel olarak kullanilabilir olur

### Is Paketi 6: Test ve Dogrulama

Hedef:
- Faz 4 degisikliklerinin geri donus riskini azaltmak

Yapilacaklar:
- Appointment access policy unit testleri
- Appointment list controller testleri
- Appointment list screen widget testleri
- Appointment detail action testleri
- Post-acceptance panel testleri
- Route guard ve route navigation testleri
- Status transition senaryolari icin repository/controller testleri

Teslim:
- Faz 4 kapsamindaki kritik akislar test altinda olur

## Onerilen Uygulama Sirasi

1. Kural ve state kararlarini sabitle.
2. Appointment access policy/helper ekle.
3. Appointment list route + screen + controller akislarini tamamla.
4. Ana navigasyon girislerini ekle.
5. Post-acceptance paneli policy ile yeniden duzenle.
6. Appointment detail hardening yap.
7. Tum ilgili testleri tamamla.
8. `flutter analyze` ve ilgili testleri calistir.

## Onerilen Dosya Etki Alani

Muhtemel degisiklik alanlari:

- `lib/core/constants/route_paths.dart`
- `lib/core/router/app_router.dart`
- `lib/features/appointments/data/appointment_repository.dart`
- `lib/features/appointments/presentation/controllers/**`
- `lib/features/appointments/presentation/screens/**`
- `lib/features/appointments/presentation/widgets/**`
- `lib/features/jobs/presentation/widgets/job_accepted_action_panel.dart`
- `lib/features/jobs/presentation/controllers/post_acceptance_controller.dart`
- `test/features/appointments/**`
- `test/features/jobs/**`
- `test/core/router/**`

Muhtemel yeni ekler:

- `lib/features/appointments/presentation/screens/appointments_screen.dart`
- `lib/features/appointments/presentation/widgets/appointment_card.dart`
- `lib/features/appointments/domain/appointment_access_policy.dart`

## Faz 5 Icin Simdiden Korunacak Noktalar

Faz 4 kodu yazilirken asagidaki kararlar alinmalidir:

- Randevu olusturma karari merkezi kalacak
- Payment repository dogrudan appointment UI icine dagitilmayacak
- `payment pending` gibi gelecekteki ara status'ler icin alan birakilacak
- CTA metinleri gelecekte `Odeme Tamamla` akisina donusebilecek sekilde
  kosullu kurgulanacak
- Job status gecisleri payment geldikten sonra genisletilebilir olacak

## Riskler ve Azaltma Plani

### Risk 1: Odeme Sonradan Gelince Akis Kirilir

Neden:
- Randevu olusturma karari ekranlara dagitilirsa

Azaltma:
- Policy/helper ile tek karar noktasi kullan

### Risk 2: Iptal Kurali Sonradan Degisir

Neden:
- Odeme ve refund kurallari gelince iptalin anlami degisebilir

Azaltma:
- Iptal davranisini tek servis/repository akisinda toplu yonet
- Dokumana Faz 4 gecici urun karari olarak isaret dus

### Risk 3: Liste ve Detail State'leri Uyusmaz

Neden:
- Update sonrasi ilgili provider'lar yenilenmezse

Azaltma:
- Status mutation sonrasi ilgili state invalidation plani yap

### Risk 4: Coverage Hedefi Yine Geri Kalir

Neden:
- UI eklenip testler ertelenirse

Azaltma:
- Her is paketinin bitis kriterine test maddesi koy

## Kabul Kriterleri

- Musteri randevularini bagimsiz bir listede gorebilir.
- Provider randevularini bagimsiz bir listede gorebilir.
- Kabul edilen iste randevu olusturma veya randevu detayina gitme akisi nettir.
- Provider `scheduled -> in_progress -> completed` gecislerini yapabilir.
- Iptal davranisi urun kararina uygun ve test altindadir.
- Job ve appointment status'leri celisksiz gorunur.
- Randevuya izin verme kurali merkezi bir yerde tanimlidir.
- Faz 5'te odeme sarti eklemek icin genisleme noktasi aciktir.

## Teknik Kabul Kriterleri

- `flutter analyze` temiz gecmeli
- Ilgili widget/unit testleri yesil olmali
- Yeni route'lar guard kurallariyla uyumlu olmali
- Kullanilmayan import ve kod birakilmamali

## Dogrulama Komutlari

```bash
flutter analyze
flutter test test/features/appointments
flutter test test/features/jobs
flutter test test/core/router
```

Gerekirse tam regresyon:

```bash
flutter test
flutter test --coverage
```

## Uygulama Notu

Bu planin ana amaci Faz 4'u hizli bitirmek degil, Faz 5 gelince tekrar yazilacak
bir randevu sistemi kurmaktan kacınmaktir. Bu nedenle en kritik karar,
"randevu ne zaman planlanabilir?" sorusunun merkezi ve genisletilebilir
tasarlanmasidir.
