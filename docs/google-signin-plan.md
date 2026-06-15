# Google Sign-In Plan

Bu dokuman, Servio icin Google Sign-In entegrasyonunu adim adim tanimlar.
Hedef, mevcut email/sifre akisine ek olarak Google ile girisi calistirmak ve
rol bazli yonlendirmeyi bozmadan auth altyapisina baglamaktir.

## Karar

- Google Sign-In, **Supabase Auth uzerinden** yonetilecek.
- Tek backend: Supabase Auth + database + RLS.
- Flutter uygulama, Google login butonundan auth akisini baslatacak.
- Auth sonrasi kullanici rolune gore dogru ekrana yonlendirilecek.
- Admin web panel icin de ayni auth altyapisi kullanilacak.

## Neden bu yol

- Mevcut projede auth akisi zaten Supabase uzerinden ilerliyor.
- Supabase, sosyal login ve OAuth akislarini destekliyor.
- Rol bazli yonlendirme ve RLS modeli tek yerde kalir.
- Mobil ve web tarafinda farkli login provider'lari icin ikinci bir auth
  sistemi kurmaya gerek kalmaz.

## Hedef Kapsam

### Kullanici tarafi

- Google ile giris
- Google ile kayit
- Mevcut kullanici hesabina Google identity baglama
- Login sonrasi rol bazli yonlendirme

### Admin tarafi

- Google ile giris yapan admin kullanici admin route'a yonlendirilir
- Admin olmayan kullanici admin ekranlarina ulasamaz

### Operasyonel hedef

- Email/sifre ve Google login ayni hesapta calisir
- Yeni kullanici ilk giriste dogru onboarding akisine gider
- Mevcut kullanici tekrar giris yapinca profil ve rol akisi bozulmaz

---

## Sizin Yapmaniz Gerekenler

### 1. Google Cloud projesi hazirla

Google Sign-In icin once Google Cloud tarafinda OAuth uygulamasi olusturmaniz
gerekir.

Yapilacaklar:

1. Google Cloud Console'a girin.
2. Servio icin ilgili projeyi secin veya yeni proje olusturun.
3. OAuth consent screen'i acin ve uygulama bilgilerini doldurun.
4. Uygulamanin yayin durumunu belirleyin:
   - test asamasindaysa test kullanicilari ekleyin
   - production'a cikarken yayin durumunu ve alanlari tamamlayin
5. OAuth client ID olusturun.
6. Client type olarak **Web application** secin.

Not:
- Google resmi dokumanlari OAuth consent screen'in uygulamanin marka ve
  kapsam bilgisini gosterdigini belirtir.
- Eğer web uygulamasinin alan adi farkli ise authorised domain ve redirect
  URI'larin birebir dogru tanimlanmasi gerekir.

### 2. Google OAuth ayarlarina redirect URL ekle

Google Cloud'da OAuth client ayarlarken su alanlar tanimlanmalidir:

- **Authorized JavaScript origins**
- **Authorized redirect URIs**

Yerel gelistirme icin:

- `http://localhost:<port>` veya kullandiginiz local web origin
- Supabase callback URL: `http://127.0.0.1:54321/auth/v1/callback`

Production icin:

- ana domain
- gerekiyorsa admin web domaini
- Supabase project callback URL

### 3. Supabase Dashboard'da Google provider'i aktif et

Yapilacaklar:

1. Supabase Dashboard'a girin.
2. Authentication -> Providers -> Google bolumunu acin.
3. Google Cloud'dan aldiginiz Client ID ve Client Secret'i girin.
4. Site URL ve redirect ayarlarinin dogru oldugunu kontrol edin.
5. Local development icin redirect ve callback ayarlarinin calistigini
   dogrulayin.

### 4. Erişim ve test ortamlarini belirle

Test edeceginiz ortamlar:

- local Flutter app
- staging web admin
- production web admin
- production mobile app

Her ortam icin:

- ayrik callback URL
- ayrik origin
- Supabase auth redirect ayari

### 5. Google hesabı ile test kullanicisi ekle

OAuth consent screen test modunda ise:

- kendi Google hesabinizi test user olarak ekleyin
- gerekirse ekipteki diger hesaplari da ekleyin

Bu adim tamamlanmadan login akisi test ortaminda calismayabilir.

---

## Repo Icinde Yapilacaklar

### 1. Auth servis katmani

Mevcut email/sifre akisini bozmadan Google login ekleyecegiz.

Yapilacaklar:

- auth repository veya controller icinde Google sign-in metodu ekle
- loading / success / failure state'lerini yonet
- login sonrasi `goAfterAuth` akisini tekrar kullan

### 2. UI

Login ekraninda:

- `Google ile devam et` butonu aktif olacak
- loading state gosterilecek
- hata olursa kullaniciya snackbar veya inline mesaj verilecek

Mevcut TODO'lar:

- `lib/features/auth/presentation/widgets/social_auth_buttons.dart`

### 3. Flutter web ve mobile davranisi

Google login akisi platforma gore dogru calismali.

Tercih edilen davranis:

- web ortaminda OAuth redirect akisi
- mobilde Supabase destekli OAuth akisi veya native sign-in stratejisi

Not:
- Ayni provider'i hem web hem mobile icin kullanacaksak redirect akisi ve
  callback davranisi net test edilmelidir.
- Gerekirse mobile icin native ID token yolu ayrica ele alinabilir.

### 4. Role bazli yonlendirme

Login tamamlandiktan sonra:

- customer -> customer home
- provider -> provider home veya provider onboarding durumu
- admin -> admin route

Bu nedenle mevcut auth redirector mantigi Google login sonrasi da aynen
kullanilacak.

### 5. Identity linking

Google ile giren ve daha once email/sifre ile kayit olmus kullanicilar icin
hesap birlestirme davranisi test edilmelidir.

Hedef:

- ayni email icin yeni duplicate hesap olusmasin
- kullanici farkli login methodlariyla ayni hesaba ulasabilsin

---

## Uygulama Sirasi

### Adim 1

Google Cloud Console tarafini kur.

Checklist:

- proje secildi
- OAuth consent screen tamamlandi
- test users eklendi
- OAuth client ID olusturuldu
- Web application client secildi
- JavaScript origin eklendi
- redirect URI eklendi

### Adim 2

Supabase Dashboard tarafini kur.

Checklist:

- Google provider aktif
- Client ID / secret girildi
- Site URL dogru
- local callback dogru

### Adim 3

Kod tarafinda Google auth metodunu ekle.

Checklist:

- auth repository/controller metodu
- login button callback
- loading/error state
- post-login redirect

### Adim 4

Test et.

Checklist:

- local login
- staging login
- admin rol testleri
- duplicate account davranisi
- logout ve tekrar login

### Adim 5

Production'a hazirla.

Checklist:

- OAuth consent screen gerekirse publish
- domain ve redirect URI'lar production ile uyumlu
- test users temizlendi
- hata logging kontrol edildi

---

## Kabul Kriterleri

- Google ile giris yapan kullanici sisteme alinabiliyor.
- Yeni kullanici dogru onboarding akisine gidiyor.
- Mevcut kullanici tekrar login oldugunda profilini kaybetmiyor.
- Admin kullanici admin route'a yonlendiriliyor.
- Yetkisiz kullanici admin ekranina giremiyor.
- Local ve production redirect ayarlari birbiriyle uyumlu.

---

## Riskler

### 1. Yanlis redirect URI

Belirti:
- Google login aciliyor ama callback tamamlanmiyor.

Onlem:
- Google Cloud ve Supabase redirect ayarlarini birebir eslestir.

### 2. Test kullanicisi eksik

Belirti:
- OAuth consent screen test modunda login reddediliyor.

Onlem:
- Gerekli Google hesaplarini test user olarak ekle.

### 3. Duplicate account

Belirti:
- ayni email ile farkli auth methodlari duplicate hesap gibi davranir.

Onlem:
- identity linking davranisini test et.

### 4. Platform farki

Belirti:
- web calisiyor ama mobile callback veya tam tersi bozuluyor.

Onlem:
- web ve mobile icin ayri smoke test yap.

---

## Test Senaryolari

1. Yeni Google kullanicisi ile giris yap.
2. Daha once email/sifre ile kayit olmus kullanici Google ile giris yap.
3. Provider rolundeki kullanici Google ile giris yap.
4. Admin rolundeki kullanici Google ile giris yap.
5. Login sonrası logout yapip tekrar giris yap.
6. Yanlis callback ayari ile hata davranisini kontrol et.
7. Local development ortaminda login calisiyor mu test et.
8. Admin web uygulamasinda protected route davranisini test et.

---

## Teknik Referanslar

- Supabase Google login:
  https://supabase.com/docs/guides/auth/social-login/auth-google
- Supabase Auth:
  https://supabase.com/docs/guides/auth
- Flutter OAuth sign in:
  https://supabase.com/docs/reference/dart/auth-signinwithoauth
- Google OAuth consent screen:
  https://developers.google.com/workspace/guides/configure-oauth-consent
- Google OAuth web app guidance:
  https://developers.google.com/identity/protocols/oauth2/web-server

