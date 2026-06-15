# Phase Roadmap: Auth, Admin, Booking, Notifications

Bu dokuman, mevcut MVP omurgasinin uzerine hangi fazda ne yapilacagini
uygulama sirasi ile tanimlar. Hedef, birbirine bagli isleri dogru sira ile
ilerletmek ve tekrar is cikarmamaktir.

## Karar Ozeti

- **Google sign-in** once tamamlanacak.
- **Faz 3**: admin dashboard ve provider onay akisi.
- **Faz 4**: randevu akisi.
- **Faz 7**: bildirim ve FCM.

Bu siralama bilincli olarak secildi:

- Auth ve rol modeli netlesmeden admin panel dogru sekilde korunamaz.
- Provider onay akisi oturmadan booking/randevu kurallari eksik kalir.
- Bildirimler booking, onay ve operasyon olaylarina bagli oldugu icin
  daha sonra stabilize edilmelidir.

## 0. Hazirlik: Google Sign-In

### Hedef

Servio icin web ve mobil tarafta tekil bir social login kapisi acmak.

### Kapsam

- Supabase Auth uzerinde Google provider ayari
- Google Cloud Console tarafinda OAuth client kurulumu
- Redirect URL ve consent screen ayarlari
- Mobil ve web icin login akisinin aynilastirilmasi
- Login sonrası rol bazli yonlendirme
- Admin kullanici icin rol kontrolu

### Yapilacaklar

1. Google OAuth provider aktif edilir.
2. `SITE_URL`, redirect URL ve local dev URL'ler tanimlanir.
3. Flutter app icinde Google sign-in butonu ve flow'u eklenir.
4. Login sonrasi kullanicinin rolune gore hedef ekran secilir.
5. Admin rolune sahip kullanicilar icin admin route'a giris dogrulanir.
6. Testler ile auth redirect davranisi kapsanir.

### Kabul Kriterleri

- Google ile login yapabilen kullanici sisteme girer.
- Yeni kullanici ilk giriste dogru onboarding akisine gider.
- Admin kullanici admin panel yoluna yonlendirilir.
- Yetkisiz kullanici admin route'a giremez.

### Bağımlılıklar

- Supabase Auth ayarlari
- Google Cloud OAuth config
- Mevcut route guard ve auth redirect yapisi

---

## Faz 3: Admin Dashboard ve Provider Onay Akisi

### Hedef

Provider basvurularini inceleyen, onaylayan ve reddeden bir operasyon paneli
olusturmak.

### Tavsiye Edilen Uygulama Yapisi

- Ayri frontend uygulamasi
- Ortak backend: Supabase
- Admin web icin ayrik deploy
- Yetkilendirme: RLS + admin role

### Kapsam

#### 3.1 Admin Dashboard
- toplam kullanici sayisi
- pending provider basvuru sayisi
- toplam job sayisi
- aktif job sayisi
- transaction sayisi
- acik refund talepleri

#### 3.2 Provider Applications
- pending basvuru listesi
- provider detail
- belge goruntuleme
- not ekleme
- approve
- reject
- revision request

#### 3.3 Audit ve Log
- admin aksiyon kaydi
- onay/reddetme gecmisi
- not ve durum degisikligi takibi

### Yapilacaklar

1. Admin web uygulamasi scaffold edilir.
2. Admin auth ve role guard kurulur.
3. Dashboard summary metrikleri baglanir.
4. Provider listesi ve detail ekranlari yapilir.
5. Document preview ve action butonlari eklenir.
6. Admin aksiyonlari server-side islenir.
7. Audit log tutulur.
8. RLS politikalarinin admin operasyonlarini destekledigi dogrulanir.

### Kabul Kriterleri

- Admin sadece kendi yetkili ekranlarina girebilir.
- Pending provider basvurusu listelenir.
- Provider belge goruntulenir.
- Admin karari veritabani ve audit log'a yazilir.

### Bagimli Olan Alanlar

- Provider document upload
- Provider profile status alanlari
- Supabase RLS
- Admin role modeli

---

## Faz 4: Randevu Akisi

### Hedef

Teklif kabulunden sonra isin randevuya baglanmasini saglamak.

### Kapsam

- randevu olusturma
- musteri randevu listesi
- provider randevu listesi
- randevu detay
- status transition'lar
- iptal / erteleme kurallari

### Yapilacaklar

1. Randevu data modeli ve state akisi netlestirilir.
2. Randevu olusturma UI'i tamamlanir.
3. Liste ve detay ekranlari eklenir.
4. Randevu durum degisiklikleri test edilir.
5. Teklif kabulü ile randevu arasindaki bag kurulur.
6. Iptal senaryolarinin job status etkisi belirlenir.

### Kabul Kriterleri

- Teklif kabulunden sonra randevu akisi calisir.
- Musteri ve provider randevu durumunu gorebilir.
- Durum degisiklikleri tutarli sekilde ilerler.

### Bagimli Olan Alanlar

- Provider onay durumu
- Job / offer state machine
- Notification altyapisi icin event'ler

---

## Faz 7: Bildirim ve FCM

### Hedef

Operasyon ve kullanıcı akışlarinda degisimleri anlik bildirimle iletmek.

### Kapsam

- FCM token kaydi
- notification permission flow
- background handler
- local notification gosterimi
- event bazli push akislari

### Bildirim Olaylari

- yeni mesaj
- yeni teklif
- teklif kabulü
- randevu hatirlatma
- provider basvuru karari
- refund durumu
- acil servis bildirimleri

### Yapilacaklar

1. Firebase config etkinlestirilir.
2. Token kaydi login sonrasi yapilir.
3. Notification payload modeli netlestirilir.
4. Edge function veya server-side event emitter kurulumu yapilir.
5. Ekran derin baglantilari tanimlanir.
6. Notification listesi ve unread count eklenir.

### Kabul Kriterleri

- Kullanici yeni olaylar icin push alir.
- Bildirime tiklayinca dogru ekrana gider.
- Bildirimler tutarsiz veya duplicate davranmaz.

### Bagimli Olan Alanlar

- Booking
- Chat
- Provider approval
- Payment / refund

---

## Uygulama Sirası

### Sprint 1
- Google sign-in
- admin role redirect
- auth testleri

### Sprint 2
- Faz 3 admin dashboard scaffold
- provider review list/detail
- approve/reject flow

### Sprint 3
- Faz 4 randevu list/detail
- status transitions
- booking edge cases

### Sprint 4
- Faz 7 notification altyapisi
- token registration
- event-driven push

## Notlar

- Admin dashboard icin ayrik frontend uygulamasi tercih edilir.
- Backend ortak kalir; Supabase schema, RLS ve edge function'lar tek yerden
  yonetilir.
- Fazlar arasinda rollback kolayligi icin her faz ayri PR ve ayri deploy
  mantigi ile ilerlemelidir.
