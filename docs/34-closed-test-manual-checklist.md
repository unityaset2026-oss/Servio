# Kapalı Test Öncesi Manuel Test Checklist

Bu doküman, kapalı test sürecinden önce admin paneli ve mobil uygulamanın gerçek kullanıcı akışlarıyla detaylı kontrol edilmesi için hazırlanmıştır.

## Test Bilgileri

| Alan | Değer |
|---|---|
| Test tarihi | |
| Test eden | |
| Mobil build numarası | |
| Admin web deploy URL | |
| Backend ortamı | Staging / Production-like |
| Android cihaz / OS | |
| iOS cihaz / OS | |
| Müşteri test hesabı | |
| Hizmet veren test hesabı | |
| Admin test hesabı | |
| Supabase proje | |
| Iyzico ortamı | Sandbox / Live |

## Sonuç Formatı

Her senaryoda işaretleme:

- [ ] Pass
- [ ] Fail
- [ ] Blocked
- Not: hata açıklaması, ekran görüntüsü, cihaz, log veya DB kaydı

Kritik hata sınıfları:

- P0: Crash, veri kaybı, yetkisiz erişim, ödeme/para hareketi hatası
- P1: Ana akışı engelleyen hata
- P2: Yanlış metin, UI bozulması, filtre/sıralama sorunu
- P3: Küçük görsel veya iyileştirme notu

---

## 1. Genel Ortam Hazırlığı

### ENV-01 - Backend ve Build Doğrulama

Checklist:

- [ ] Mobil uygulama doğru Supabase URL ve anon key ile build edildi.
- [ ] Admin web doğru Supabase URL ile deploy edildi.
- [ ] Admin server-side env değerleri deploy ortamında tanımlı.
- [ ] R2 upload ve signed URL akışı çalışıyor.
- [ ] Firebase FCM/APNs ayarları staging build için geçerli.
- [ ] Firebase Crashlytics aktif ve raporlama çalışıyor.
- [ ] Google Maps API key Android ve iOS bundle/package için geçerli.
- [ ] Iyzico sandbox veya test ortamı hazır.
- [ ] Supabase migrations güncel.
- [ ] Edge Functions güncel deploy edildi.
- [ ] Test için admin, müşteri ve hizmet veren hesapları hazır.

Beklenen sonuç:

- Mobil ve admin aynı backend verisini gösterir.
- Env eksikliğine bağlı boş ekran, 500 hata veya crash yoktur.

### ENV-02 - Test Verisi Hazırlığı

Checklist:

- [ ] En az 1 onaylı hizmet veren var.
- [ ] En az 1 pending hizmet veren başvurusu var.
- [ ] En az 1 rejected veya needs revision hizmet veren başvurusu var.
- [ ] En az 3 aktif kategori var.
- [ ] En az 1 normal talep oluşturulabilir.
- [ ] En az 1 acil talep oluşturulabilir.
- [ ] En az 1 teklif, randevu, ödeme ve yorum test verisi üretilebilir.
- [ ] SRV puan, kampanya ve promotion testleri için bakiye/veri hazır.
- [ ] Supabase tabloları gerektiğinde kontrol edilebiliyor.

Beklenen sonuç:

- Senaryolar veri eksikliği nedeniyle bloke olmaz.

---

## 2. Admin Paneli - Auth ve Yetki

### ADM-AUTH-01 - Admin Login

Adımlar:

1. Admin web login sayfasını aç.
2. Geçersiz e-posta/şifre ile giriş dene.
3. Geçerli ama admin olmayan kullanıcıyla giriş dene.
4. Geçerli admin hesabıyla giriş yap.
5. Sayfayı yenile.
6. Yeni sekmede `/admin` route'unu aç.

Checklist:

- [ ] Geçersiz bilgilerde anlaşılır hata mesajı görünüyor.
- [ ] Admin olmayan kullanıcı admin paneline giremiyor.
- [ ] Admin kullanıcı dashboard'a yönleniyor.
- [ ] Refresh sonrası session korunuyor.
- [ ] Yeni sekmede admin route'u açılabiliyor.
- [ ] Logout çalışıyor.
- [ ] Logout sonrası admin route'u login'e yönlendiriyor.

### ADM-AUTH-02 - Route Koruması

Adımlar:

1. Logout yap.
2. `/admin/users`, `/admin/providers`, `/admin/jobs`, `/admin/transactions` route'larını direkt açmayı dene.
3. Admin olmayan kullanıcıyla aynı route'ları dene.

Checklist:

- [ ] Oturumsuz kullanıcı login'e gider.
- [ ] Admin olmayan kullanıcı yetkisiz erişim ekranı veya login akışına gider.
- [ ] Korumalı sayfa içeriği kısa süreli de olsa görünmez.
- [ ] Browser back ile korumalı içerik tekrar görünmez.

---

## 3. Admin Paneli - Dashboard ve Navigasyon

### ADM-DASH-01 - Dashboard Veri Kontrolü

Adımlar:

1. Admin dashboard'u aç.
2. Stat kartlarını kontrol et.
3. Son aktiviteler veya özet tabloları kontrol et.
4. Mobil genişlikte veya dar ekranda dashboard'u kontrol et.

Checklist:

- [ ] Kullanıcı, hizmet veren, iş, ödeme gibi sayaçlar backend ile tutarlı.
- [ ] Loading state düzgün görünüyor.
- [ ] Empty state düzgün görünüyor.
- [ ] Hata durumunda kullanıcıya anlaşılır mesaj veriliyor.
- [ ] Kartlar ve tablolar taşmıyor.
- [ ] Sidebar/nav aktif sayfayı doğru gösteriyor.

### ADM-NAV-01 - Menü ve Sayfa Geçişleri

Checklist:

- [ ] Dashboard açılıyor.
- [ ] Users sayfası açılıyor.
- [ ] Providers sayfası açılıyor.
- [ ] Provider detail sayfası açılıyor.
- [ ] Jobs sayfası açılıyor.
- [ ] Offers sayfası açılıyor.
- [ ] Appointments sayfası açılıyor.
- [ ] Transactions sayfası açılıyor.
- [ ] Refunds sayfası açılıyor.
- [ ] Reviews sayfası açılıyor.
- [ ] Categories sayfası açılıyor.
- [ ] Audit sayfası açılıyor.
- [ ] SRV ana sayfası açılıyor.
- [ ] SRV campaigns sayfası açılıyor.
- [ ] SRV promotions sayfası açılıyor.
- [ ] SRV suspicious sayfası açılıyor.
- [ ] SRV wallets sayfası açılıyor.

Beklenen sonuç:

- Hiçbir sayfa 404/500 üretmez.
- Sayfalar arası geçişte session kaybolmaz.

---

## 4. Admin Paneli - Kullanıcı Yönetimi

### ADM-USR-01 - Kullanıcı Listeleme ve Arama

Adımlar:

1. `/admin/users` sayfasını aç.
2. Arama alanına müşteri adı, telefon veya e-posta gir.
3. Sayfalama ile ileri/geri git.
4. Rol/durum filtreleri varsa uygula.

Checklist:

- [ ] Kullanıcı listesi yükleniyor.
- [ ] Arama sonucu doğru kayıtları getiriyor.
- [ ] Boş arama sonucu empty state gösteriyor.
- [ ] Sayfalama doğru çalışıyor.
- [ ] Tarih, rol ve durum alanları okunabilir.
- [ ] Çok uzun isim/e-posta UI taşırmıyor.

### ADM-USR-02 - Kullanıcı Detay ve Durum Kontrolü

Adımlar:

1. Bir müşteri kaydını aç veya satır detayını kontrol et.
2. Bir hizmet veren kullanıcı kaydını kontrol et.
3. Admin olmayan ama provider profile'ı olan kullanıcıyı kontrol et.

Checklist:

- [ ] Kullanıcı temel bilgileri doğru.
- [ ] Rol bilgisi doğru.
- [ ] Profil bağlantısı doğru sayfaya götürüyor.
- [ ] Kayıt tarihi ve son aktivite tarihleri doğru formatta.
- [ ] Hassas bilgiler gereksiz yere gösterilmiyor.

---

## 5. Admin Paneli - Hizmet Veren Başvuru ve Belgeler

### ADM-PROV-01 - Provider Liste ve Filtreler

Adımlar:

1. `/admin/providers` sayfasını aç.
2. Pending, approved, rejected, needs revision filtrelerini kontrol et.
3. Kategori veya lokasyon filtresi varsa uygula.
4. Arama ile provider bul.

Checklist:

- [ ] Provider listesi yükleniyor.
- [ ] Durum filtreleri doğru sonuç veriyor.
- [ ] Arama doğru çalışıyor.
- [ ] Provider kart/satır bilgilerinde isim, kategori, şehir, durum görünüyor.
- [ ] Empty state düzgün.

### ADM-PROV-02 - Provider Detay İnceleme

Adımlar:

1. Pending provider detayına gir.
2. Kişisel bilgileri kontrol et.
3. Hizmet kategorisi ve çalışma bölgelerini kontrol et.
4. Belgeleri aç/indir/önizle.
5. Admin notu alanını kontrol et.

Checklist:

- [ ] Detay sayfası doğru provider'ı gösteriyor.
- [ ] Belgeler erişilebilir.
- [ ] Eksik belge varsa açık şekilde görünüyor.
- [ ] R2 URL veya signed URL hatası yok.
- [ ] Çok uzun açıklama/not UI'ı bozmuyor.

### ADM-PROV-03 - Provider Onaylama

Adımlar:

1. Pending provider detayını aç.
2. Onay aksiyonunu çalıştır.
3. Onay modal/dialog içeriğini kontrol et.
4. İşlemi onayla.
5. Mobil hizmet veren hesabında durumu kontrol et.

Checklist:

- [ ] Onay aksiyonu görünür.
- [ ] Onay öncesi confirmation var.
- [ ] Başarılı işlem sonrası provider approved olur.
- [ ] Admin liste/detay yeni durumu gösterir.
- [ ] Mobil uygulamada hizmet veren ana akışa erişebilir.
- [ ] Audit log kaydı oluşur.

### ADM-PROV-04 - Revizyon İsteme ve Reddetme

Adımlar:

1. Pending provider detayını aç.
2. Revizyon iste ve admin notu gir.
3. Mobil hizmet veren hesabıyla notu kontrol et.
4. Başka bir provider için reject işlemi yap.

Checklist:

- [ ] Not zorunluysa boş notla işlem yapılamaz.
- [ ] Revizyon durumu admin listede görünür.
- [ ] Mobilde revizyon notu anlaşılır görünür.
- [ ] Reject durumu admin listede görünür.
- [ ] Mobilde reject durumu ve açıklama görünür.
- [ ] Audit log kaydı oluşur.

---

## 6. Admin Paneli - Kategori Yönetimi

### ADM-CAT-01 - Kategori Listeleme ve Oluşturma

Adımlar:

1. `/admin/categories` sayfasını aç.
2. Yeni kategori oluştur.
3. Slug otomatik oluşuyorsa kontrol et.
4. Kaydet.
5. Mobil uygulama ana sayfasında kategori görünürlüğünü kontrol et.

Checklist:

- [ ] Kategori listesi yükleniyor.
- [ ] Zorunlu alan validasyonları çalışıyor.
- [ ] Slug benzersizliği korunuyor.
- [ ] Yeni kategori admin listede görünür.
- [ ] Aktif kategori mobilde görünür.
- [ ] Pasif kategori mobilde görünmez veya ürün kararına uygun davranır.

### ADM-CAT-02 - Kategori Düzenleme

Adımlar:

1. Mevcut kategoriyi düzenle.
2. Ad, açıklama, icon veya aktiflik alanlarını değiştir.
3. Kaydet.
4. Mobilde kategori ve ilgili arama sonuçlarını kontrol et.

Checklist:

- [ ] Değişiklikler admin listede görünür.
- [ ] Mobilde güncel kategori adı görünür.
- [ ] Kategori pasifleştirilince yeni talep oluşturma davranışı doğru.
- [ ] Mevcut işlerin kategori ilişkisi bozulmaz.

---

## 7. Admin Paneli - İş, Teklif ve Randevu İzleme

### ADM-JOB-01 - İş Listesi ve Detay

Adımlar:

1. `/admin/jobs` sayfasını aç.
2. Status filtresi uygula.
3. Müşteri adı veya başlık ile arama yap.
4. İş detayını aç.

Checklist:

- [ ] İş listesi doğru yükleniyor.
- [ ] Status filtreleri doğru.
- [ ] İş başlığı, kategori, müşteri, şehir, bütçe ve tarih doğru.
- [ ] Acil işler normal işlerden ayırt ediliyor.
- [ ] Detayda teklif/randevu bağlantıları doğru.

### ADM-OFF-01 - Teklif Listesi ve Durum Kontrolü

Adımlar:

1. `/admin/offers` sayfasını aç.
2. Pending, accepted, rejected filtrelerini kontrol et.
3. Mobilde teklif oluştur.
4. Admin listede yeni teklifi ara.
5. Müşteri mobilde teklifi kabul/reddet.
6. Admin listede durum güncellemesini kontrol et.

Checklist:

- [ ] Yeni teklif admin listede görünür.
- [ ] Teklif tutarı doğru formatta.
- [ ] Teklif tarihi doğru locale/format ile görünür.
- [ ] Kabul/reddet sonrası durum güncellenir.
- [ ] Provider ve job bağlantıları doğru.

### ADM-APT-01 - Randevu Listesi

Adımlar:

1. `/admin/appointments` sayfasını aç.
2. Mobilde kabul edilen teklif için randevu oluştur.
3. Admin listede randevuyu bul.
4. Randevu durum değişikliklerini mobilde uygula.

Checklist:

- [ ] Randevu admin listede görünür.
- [ ] Tarih/saat doğru timezone ile gösterilir.
- [ ] Müşteri ve provider bilgileri doğru.
- [ ] Scheduled, in progress, completed, cancelled durumları doğru yansır.
- [ ] Mobil durum değişimi admin panelde yenileme sonrası görünür.

---

## 8. Admin Paneli - Ödeme, İade ve Finans

### ADM-PAY-01 - Transaction Listeleme

Adımlar:

1. `/admin/transactions` sayfasını aç.
2. Mobilde ödeme başlat veya mevcut transaction'ı kullan.
3. Transaction durumunu admin panelde kontrol et.
4. Status/tarih filtrelerini uygula.

Checklist:

- [ ] Transaction listesi yükleniyor.
- [ ] Tutar, komisyon, net tutar ve durum doğru.
- [ ] Payment provider referansı varsa görünür.
- [ ] Başarılı/başarısız ödeme durumları ayrışır.
- [ ] Tarih filtreleri doğru çalışır.

### ADM-REF-01 - İade Talebi Yönetimi

Adımlar:

1. Mobilde veya DB seed ile iade talebi oluştur.
2. `/admin/refunds` sayfasında talebi bul.
3. Talep detayını kontrol et.
4. Approve ve reject yollarını ayrı verilerle test et.

Checklist:

- [ ] İade talebi admin listede görünür.
- [ ] İade tutarı asıl ödeme tutarını aşamaz.
- [ ] Onay işleminde confirmation var.
- [ ] Ret işleminde not veya gerekçe davranışı doğru.
- [ ] Mobil ödeme geçmişinde sonuç görünür.
- [ ] Audit log kaydı oluşur.

---

## 9. Admin Paneli - Yorum, Moderasyon ve Audit

### ADM-REV-01 - Yorum Moderasyonu

Adımlar:

1. `/admin/reviews` sayfasını aç.
2. Mobilde tamamlanmış iş için yorum oluştur.
3. Yorumu admin listede bul.
4. Moderasyon aksiyonlarını dene.

Checklist:

- [ ] Yorum listesi yükleniyor.
- [ ] Puan, yorum metni, müşteri/provider bağlantıları doğru.
- [ ] Uygunsuz yorum gizleme veya durum değiştirme çalışır.
- [ ] Mobil public profilde moderasyon sonucu doğru görünür.
- [ ] Audit log kaydı oluşur.

### ADM-AUD-01 - Audit Log Kontrolü

Adımlar:

1. Provider onayla/reddet.
2. Kategori güncelle.
3. Refund approve/reject yap.
4. `/admin/audit` sayfasını aç.

Checklist:

- [ ] Admin aksiyonları audit log'a yazılıyor.
- [ ] Aktör admin ID/e-posta bilgisi doğru.
- [ ] Aksiyon tipi doğru.
- [ ] Entity ID doğru.
- [ ] Tarih sıralaması doğru.
- [ ] Hassas secret/key loglanmıyor.

---

## 10. Admin Paneli - SRV Points, Kampanya ve Promotion

### ADM-SRV-01 - SRV Wallet ve Hareketler

Adımlar:

1. `/admin/srv/wallets` sayfasını aç.
2. Hizmet veren wallet kaydını bul.
3. Mobilde SRV kazandıran veya harcatan akış çalıştır.
4. Admin panelde hareketleri kontrol et.

Checklist:

- [ ] Wallet bakiyesi doğru.
- [ ] Transaction listesi doğru.
- [ ] Kazanım/harcama açıklaması doğru.
- [ ] Çift kayıt oluşmuyor.
- [ ] Negatif bakiye oluşmuyor.

### ADM-SRV-02 - Kampanya Yönetimi

Adımlar:

1. `/admin/srv/campaigns` sayfasını aç.
2. Mobil provider hesabıyla kampanya oluştur.
3. Admin listede kampanyayı bul.
4. Onay/red veya durum aksiyonlarını test et.

Checklist:

- [ ] Kampanya admin listede görünür.
- [ ] Kampanya tarihleri doğru.
- [ ] Lokasyon/kategori bilgileri doğru.
- [ ] Onaylanan kampanya mobil müşteri tarafında görünür.
- [ ] Reddedilen kampanya mobilde doğru durumla görünür.

### ADM-SRV-03 - Promotion ve Suspicious Kontrolü

Adımlar:

1. `/admin/srv/promotions` sayfasını aç.
2. Mobil provider promotion başlat.
3. `/admin/srv/suspicious` sayfasını kontrol et.

Checklist:

- [ ] Promotion listesi güncel.
- [ ] Harcanan SRV doğru düşer.
- [ ] Süresi biten promotion doğru duruma geçer.
- [ ] Şüpheli hareketler listesi yüklenir.
- [ ] İnceleme aksiyonları audit log'a düşer.

---

## 11. Mobil Uygulama - Kurulum, Dil ve Genel UI

### MOB-GEN-01 - Temiz Kurulum ve İlk Açılış

Adımlar:

1. Android ve iOS uygulamayı temiz kur.
2. İlk açılış/splash/onboarding akışını kontrol et.
3. İnternet kapalıyken uygulamayı aç.
4. İnterneti açıp tekrar dene.

Checklist:

- [ ] Splash takılı kalmıyor.
- [ ] Onboarding doğru sırayla ilerliyor.
- [ ] Offline durumda anlaşılır hata veya fallback var.
- [ ] İnternet geri gelince akış toparlanıyor.
- [ ] Crash yok.

### MOB-GEN-02 - Dil Değiştirme ve Locale Kontrolü

Adımlar:

1. Uygulamayı Türkçe aç.
2. Ana ekran, işler, teklifler, randevular, profil metinlerini kontrol et.
3. Dili İngilizce yap.
4. Aynı ekranları tekrar kontrol et.
5. Uygulamayı kapatıp aç.

Checklist:

- [ ] Dil seçimi kalıcı.
- [ ] UI stringleri seçilen dile dönüyor.
- [ ] Tarihler seçilen dile göre formatlanıyor.
- [ ] Offer list/detail tarihleri İngilizcede Türkçe ay adı göstermiyor.
- [ ] Para formatı ürün kararına uygun.
- [ ] Uzun İngilizce metinler buton/kart dışına taşmıyor.

### MOB-GEN-03 - Tab Bar ve Navigasyon

Checklist:

- [ ] Home tab açılıyor.
- [ ] Jobs tab açılıyor.
- [ ] Offers tab açılıyor.
- [ ] Calendar tab açılıyor.
- [ ] Messages tab açılıyor.
- [ ] Profile tab açılıyor.
- [ ] Back davranışı doğal.
- [ ] Deep link veya notification route varsa doğru ekrana gider.

---

## 12. Mobil Uygulama - Auth ve Profil

### MOB-AUTH-01 - Kayıt ve Login

Adımlar:

1. Yeni müşteri hesabı oluştur.
2. Zorunlu alan validasyonlarını dene.
3. KVKK/sözleşme onaylarını test et.
4. Çıkış yap ve tekrar giriş yap.
5. Yanlış şifre ile giriş dene.

Checklist:

- [ ] Zorunlu alanlar boş geçilemiyor.
- [ ] Telefon/e-posta format validasyonu çalışıyor.
- [ ] Onaylar verilmeden devam edilemiyor.
- [ ] Başarılı kayıt sonrası doğru profile gider.
- [ ] Login/logout çalışıyor.
- [ ] Yanlış bilgilerde anlaşılır hata var.

### MOB-AUTH-02 - Hizmet Veren Profil Kurulumu

Adımlar:

1. Yeni hizmet veren hesabıyla kayıt ol.
2. Kişisel bilgileri doldur.
3. Kategori seç.
4. Hizmet bölgelerini seç.
5. Belge yükle.
6. Başvuruyu gönder.

Checklist:

- [ ] Her adımda validasyon çalışıyor.
- [ ] Geri/ileri navigasyon veri kaybettirmiyor.
- [ ] Belge yükleme progress gösteriyor.
- [ ] Upload hata durumunda tekrar denenebiliyor.
- [ ] Başvuru sonrası pending ekranı görünür.
- [ ] Admin panelde başvuru ve belgeler görünür.

### MOB-AUTH-03 - Provider Başvuru Durumu

Checklist:

- [ ] Pending provider doğru bekleme ekranını görür.
- [ ] Approved provider ana uygulamaya erişir.
- [ ] Needs revision provider admin notunu görür.
- [ ] Rejected provider ret açıklamasını görür.
- [ ] Durum admin panelde değişince mobil refresh sonrası güncellenir.

---

## 13. Mobil Uygulama - Müşteri Ana Akışı

### MOB-CUST-01 - Ana Sayfa ve Provider Arama

Adımlar:

1. Müşteri hesabıyla giriş yap.
2. Kategori listesini kontrol et.
3. Yakındaki provider listesini kontrol et.
4. Arama yap.
5. Filtreleri uygula.
6. Provider public profile aç.

Checklist:

- [ ] Kategoriler doğru.
- [ ] Arama sonucu doğru.
- [ ] Filtreler doğru.
- [ ] Yakındaki provider mesafe/lokasyon mantığı doğru.
- [ ] Provider profilinde ad, kategori, puan, portfolyo ve yorumlar doğru.
- [ ] Favoriye ekle/çıkar çalışıyor.

### MOB-CUST-02 - Normal Talep Oluşturma

Adımlar:

1. Yeni talep oluştur.
2. Kategori seç.
3. Başlık ve açıklama gir.
4. Lokasyon seç.
5. Görsel ekle.
6. Bütçe ve tercih edilen tarihi gir.
7. Özeti kontrol edip gönder.

Checklist:

- [ ] Zorunlu alan validasyonları çalışıyor.
- [ ] Lokasyon seçimi ve harita çalışıyor.
- [ ] Görsel upload çalışıyor.
- [ ] Yanlış dosya tipi reddediliyor.
- [ ] Talep başarıyla oluşturuluyor.
- [ ] Talep müşteri işler listesinde görünüyor.
- [ ] Provider uygun kategoride/bölgede talebi görüyor.
- [ ] Admin jobs listesinde talep görünüyor.

### MOB-CUST-03 - Teklifleri Görme ve Karar Verme

Adımlar:

1. Provider hesabıyla talebe teklif ver.
2. Müşteri hesabında teklifler ekranını aç.
3. Teklif detayını incele.
4. Teklifi kabul et.
5. Başka veriyle teklif reddetmeyi test et.

Checklist:

- [ ] Yeni teklif müşteri tarafında görünür.
- [ ] Teklif tutarı, süre, provider bilgisi doğru.
- [ ] Kabul confirmation var.
- [ ] Kabul sonrası iş status doğru değişir.
- [ ] Diğer teklifler ürün kararına göre doğru duruma geçer.
- [ ] Reddedilen teklif doğru listelenir.
- [ ] Admin offers listesi güncellenir.

---

## 14. Mobil Uygulama - Hizmet Veren Ana Akışı

### MOB-PROV-01 - Uygun İşleri Görme

Adımlar:

1. Approved provider ile giriş yap.
2. Uygun işler ekranını aç.
3. Kategori/lokasyon uyumunu kontrol et.
4. Talep detayını aç.

Checklist:

- [ ] Sadece uygun işler listeleniyor.
- [ ] Acil ve normal işler ayırt ediliyor.
- [ ] Talep detayında müşteri, kategori, açıklama, lokasyon ve medya doğru.
- [ ] Uygun olmayan kategori/bölge işi görünmüyor.
- [ ] Pull-to-refresh çalışıyor.

### MOB-PROV-02 - Teklif Oluşturma

Adımlar:

1. Uygun iş detayından teklif ver.
2. Tutar, süre ve açıklama gir.
3. Eksik/hatalı alanları dene.
4. Teklifi gönder.
5. My Offers ekranını kontrol et.

Checklist:

- [ ] Validasyonlar çalışıyor.
- [ ] Teklif başarıyla oluşuyor.
- [ ] Aynı işe duplicate teklif davranışı doğru.
- [ ] Teklif provider My Offers listesinde görünür.
- [ ] Müşteri teklifleri listesinde görünür.
- [ ] Admin offers listesinde görünür.

### MOB-PROV-03 - Kabul Edilen İş ve Randevu

Adımlar:

1. Müşteri teklifi kabul etsin.
2. Provider kabul edilen işi açsın.
3. Randevu oluştur veya randevu detayına git.
4. İş durumlarını ilerlet.

Checklist:

- [ ] Provider kabul bildirimi veya ekran güncellemesi alır.
- [ ] Kabul edilen iş aktif işler bölümünde görünür.
- [ ] Randevu oluşturma çalışır.
- [ ] Randevu tarihi/saat doğru.
- [ ] İş status değişimleri iki cihazda doğru görünür.
- [ ] Admin appointments/jobs listesi güncellenir.

---

## 15. Mobil Uygulama - Acil Servis ve Canlı Konum

### MOB-EMG-01 - Müşteri Acil Talep Oluşturma

Adımlar:

1. Müşteri hesabıyla acil servis akışını aç.
2. Konum izni ver.
3. Acil kategori/açıklama gir.
4. Talebi gönder.
5. Provider cihazında yakın acil işleri kontrol et.

Checklist:

- [ ] Konum izni istenir.
- [ ] İzin reddinde fallback davranışı doğru.
- [ ] Acil talep oluşturulur.
- [ ] Yakındaki uygun provider talebi görür.
- [ ] Uzak/uygunsuz provider talebi görmez.
- [ ] Admin jobs listesinde acil talep görünür.

### MOB-EMG-02 - Yola Çıktı ve Canlı Takip

Adımlar:

1. Provider acil talebi kabul etsin.
2. Provider yola çıktı durumuna geçsin.
3. Müşteri canlı takip ekranını açsın.
4. Provider konumu değiştikçe müşteri ekranını kontrol et.

Checklist:

- [ ] Canlı takip ekranı açılıyor.
- [ ] Harita marker'ları doğru.
- [ ] Mesafe/son güncelleme bilgisi doğru.
- [ ] Arka plan/ekran kilidi davranışı ürün kararına uygun.
- [ ] Bildirim gönderiliyorsa müşteri cihazına gelir.
- [ ] Admin panelde iş/randevu durumu güncellenir.

---

## 16. Mobil Uygulama - Mesajlaşma ve Bildirimler

### MOB-CHAT-01 - Sohbet Başlatma

Adımlar:

1. Kabul edilen teklif sonrası müşteri mesaj ekranına git.
2. Provider tarafında konuşmayı aç.
3. İki taraftan metin mesajı gönder.

Checklist:

- [ ] Conversation iki tarafta görünür.
- [ ] Mesaj realtime gelir.
- [ ] Okunmamış sayaç doğru.
- [ ] Zaman formatı doğru.
- [ ] Boş mesaj gönderilemez.
- [ ] Admin tarafında ilgili job/offer bağlantısı korunur.

### MOB-CHAT-02 - Medya, Düzenleme ve Silme

Adımlar:

1. Görsel mesaj gönder.
2. Metin mesajını düzenle.
3. Mesajı sil.
4. Karşı cihazda sonucu kontrol et.

Checklist:

- [ ] Görsel upload çalışıyor.
- [ ] Placeholder/loading state düzgün.
- [ ] Düzenlenen mesajda gösterge varsa doğru.
- [ ] Silinen mesaj iki tarafta doğru görünür.
- [ ] Soft delete DB alanları doğru.
- [ ] Görsel mesajda izin verilen aksiyonlar doğru.

### MOB-NOTIF-01 - Push Notification

Checklist:

- [ ] Yeni teklif bildirimi gelir.
- [ ] Teklif kabul bildirimi gelir.
- [ ] Yeni mesaj bildirimi gelir.
- [ ] Randevu bildirimi gelir.
- [ ] Provider yola çıktı bildirimi gelir.
- [ ] Acil çağrı bildirimi uygun provider'a gelir.
- [ ] Bildirime tıklayınca doğru ekrana gider.
- [ ] Uygulama kapalıyken bildirim davranışı doğru.
- [ ] Foreground bildirim davranışı doğru.

---

## 17. Mobil Uygulama - Randevu, Ödeme ve Değerlendirme

### MOB-APT-01 - Randevu Akışı

Adımlar:

1. Kabul edilen tekliften randevu oluştur.
2. Müşteri ve provider takvim ekranlarını kontrol et.
3. Randevu detayını aç.
4. Durum güncellemelerini test et.

Checklist:

- [ ] Randevu iki tarafta görünür.
- [ ] Takvim tarihi doğru.
- [ ] Detayda müşteri/provider ve talep bilgisi doğru.
- [ ] İptal veya durum değişikliği doğru çalışır.
- [ ] Admin appointments güncellenir.

### MOB-PAY-01 - Ödeme Akışı

Adımlar:

1. Ödeme yapılabilir randevu/iş detayını aç.
2. Ödeme başlat.
3. Test kartı ile başarılı ödeme yap.
4. Başarısız ödeme senaryosunu ayrı test et.
5. Admin transactions sayfasını kontrol et.

Checklist:

- [ ] Ödeme tutarı doğru.
- [ ] Iyzico yönlendirme/callback çalışıyor.
- [ ] Başarılı ödeme mobilde paid görünür.
- [ ] Başarısız ödeme anlaşılır hata verir.
- [ ] Çift tıklama çift ödeme oluşturmaz.
- [ ] Admin transaction kaydı doğru.

### MOB-REV-01 - Hizmet Tamamlama ve Yorum

Adımlar:

1. İşi completed durumuna getir.
2. Müşteri provider'a yorum versin.
3. Provider müşteri değerlendirmesi varsa test et.
4. Public profilde yorumları kontrol et.

Checklist:

- [ ] Sadece tamamlanmış iş yorumlanabilir.
- [ ] Aynı taraf aynı iş için duplicate yorum oluşturamaz.
- [ ] Puan ve metin validasyonu çalışır.
- [ ] Public profilde puan ortalaması güncellenir.
- [ ] Admin reviews listesinde yorum görünür.

---

## 18. Mobil Uygulama - SRV Points, Kampanya ve Sadakat

### MOB-SRV-01 - Wallet ve Transaction

Adımlar:

1. Provider SRV wallet ekranını aç.
2. SRV kazandıran bir iş tamamla veya seed veri kullan.
3. SRV harcatan promotion/kampanya akışını çalıştır.

Checklist:

- [ ] Wallet bakiyesi doğru.
- [ ] Transaction geçmişi doğru.
- [ ] Kazanım/harcama açıklamaları doğru.
- [ ] Negatif bakiye oluşmaz.
- [ ] Admin SRV wallet ile tutarlı.

### MOB-SRV-02 - Kampanya Oluşturma ve Görünürlük

Adımlar:

1. Provider kampanya oluştur.
2. Tarih, lokasyon, indirim oranı gir.
3. Admin panelde kampanyayı kontrol et/onayla.
4. Müşteri hesabında kampanyayı ara.

Checklist:

- [ ] Kampanya form validasyonu çalışır.
- [ ] Geçmiş tarih seçilemez veya doğru hata verir.
- [ ] Kampanya admin panelde görünür.
- [ ] Onaylanan kampanya müşteri tarafında görünür.
- [ ] Süresi biten kampanya görünmez veya pasif görünür.

### MOB-SRV-03 - Sadakat ve İndirim

Adımlar:

1. Uygun müşteri/provider ilişkisiyle sadakat ödülünü kontrol et.
2. İndirim talebi oluştur.
3. Provider onay/red akışını test et.
4. Ödeme veya teklif tutarına etkisini kontrol et.

Checklist:

- [ ] Sadakat hakkı doğru hesaplanır.
- [ ] İndirim talebi duplicate oluşturmaz.
- [ ] Onaylanan indirim tutara doğru yansır.
- [ ] Reddedilen indirim tekrar kullanılabilirlik kuralına uygun.
- [ ] Admin SRV ekranlarıyla tutarlı.

---

## 19. Mobil Uygulama - Profil, Favori ve Ayarlar

### MOB-PROF-01 - Profil Görüntüleme ve Düzenleme

Adımlar:

1. Müşteri profilini aç/düzenle.
2. Provider profilini aç/düzenle.
3. Avatar veya portfolyo görseli ekle.
4. Lokasyon düzenle.

Checklist:

- [ ] Profil bilgileri doğru yüklenir.
- [ ] Zorunlu alan validasyonu çalışır.
- [ ] Telefon/e-posta formatı korunur.
- [ ] Görsel upload çalışır.
- [ ] Lokasyon değişikliği provider arama sonuçlarına yansır.
- [ ] Admin users/providers ekranıyla tutarlı.

### MOB-FAV-01 - Favoriler

Adımlar:

1. Provider public profile aç.
2. Favoriye ekle.
3. Favoriler ekranını kontrol et.
4. Favoriden çıkar.
5. Uygulamayı kapatıp aç.

Checklist:

- [ ] Favoriye ekleme çalışır.
- [ ] Favoriler listesinde provider görünür.
- [ ] Favoriden çıkarma çalışır.
- [ ] State uygulama yeniden açılınca korunur.
- [ ] Duplicate favori oluşmaz.

---

## 20. Güvenlik ve Veri İzolasyonu

### SEC-01 - Kullanıcılar Arası Veri İzolasyonu

Checklist:

- [ ] Müşteri başka müşterinin işini göremez.
- [ ] Provider uygun olmayan işi göremez.
- [ ] Provider başka provider'ın teklifini düzenleyemez.
- [ ] Müşteri başka müşterinin konuşmasını açamaz.
- [ ] Admin olmayan kullanıcı admin API route'larına erişemez.
- [ ] Client tarafında service_role key veya secret yok.
- [ ] RLS ihlali beklenen yerde güvenli hata verir.

### SEC-02 - Dosya ve Medya Güvenliği

Checklist:

- [ ] Yanlış dosya tipi reddedilir.
- [ ] Büyük dosya limit davranışı doğru.
- [ ] Upload yarıda kesilirse yarım kayıt oluşmaz veya cleanup yapılır.
- [ ] Başka kullanıcı private dosyaya erişemez.
- [ ] Public olması gereken medya doğru görünür.

---

## 21. Performans, Stabilite ve UX

### PERF-01 - Liste ve Scroll Performansı

Checklist:

- [ ] Provider search uzun listede akıcı.
- [ ] Jobs list uzun veride akıcı.
- [ ] Offers list uzun veride akıcı.
- [ ] Chat uzun konuşmada kullanılabilir.
- [ ] Admin tablolar uzun veride sayfalama ile çalışır.
- [ ] Görseller lazy/cache davranışıyla yüklenir.

### UX-01 - Responsive ve Taşma Kontrolü

Checklist:

- [ ] Küçük iPhone ekranında metin taşması yok.
- [ ] Büyük Android ekranda layout bozulmuyor.
- [ ] Admin panel desktop genişlikte düzgün.
- [ ] Admin panel tablet/dar genişlikte kullanılabilir.
- [ ] Uzun İngilizce metinler butonlardan taşmıyor.
- [ ] Hata/empty/loading state her ana ekranda anlaşılır.

### STAB-01 - Hata Dayanıklılığı

Checklist:

- [ ] İnternet kesilince ana akışlar crash olmuyor.
- [ ] API 500 durumunda kullanıcıya hata gösteriliyor.
- [ ] Pull-to-refresh hata sonrası toparlıyor.
- [ ] Hızlı çift tıklama duplicate kayıt oluşturmuyor.
- [ ] Uygulama arka plana alınıp dönünce state bozulmuyor.
- [ ] Token expire sonrası login yönlendirmesi doğru.

---

## 22. Kapalı Test Öncesi Final Onay

Checklist:

- [ ] P0 hata yok.
- [ ] Açık P1 hata yok veya kapalı test için bilinçli kabul edildi.
- [ ] Android smoke test tamamlandı.
- [ ] iOS smoke test tamamlandı.
- [ ] Admin panel smoke test tamamlandı.
- [ ] Ödeme sandbox smoke test tamamlandı.
- [ ] Push notification smoke test tamamlandı.
- [ ] Maps/location smoke test tamamlandı.
- [ ] Provider onboarding ve admin approval smoke test tamamlandı.
- [ ] Normal iş -> teklif -> kabul -> randevu -> ödeme -> yorum uçtan uca tamamlandı.
- [ ] Acil çağrı -> provider kabul -> canlı takip uçtan uca tamamlandı.
- [ ] SRV wallet/kampanya/promotion smoke test tamamlandı.
- [ ] TestFlight/Play Console kapalı test build notları hazır.
- [ ] Crashlytics Android crash report geldi.
- [ ] Crashlytics iOS crash report geldi.
- [ ] dSYM uyarısı yok.
- [ ] PII crash loglarında görünmüyor.
- [ ] Crashlytics app version ve build number doğru.
- [ ] Gizlilik politikası, hesap silme ve destek bilgileri mağaza gerekliliklerine uygun.

## Açık Hata Takibi

| ID | Platform | Alan | Öncelik | Özet | Durum | Link/Not |
|---|---|---|---|---|---|---|
| | | | | | | |

## Kapalı Teste Çıkış Kararı

| Karar | İşaret |
|---|---|
| Kapalı teste çıkabilir | [ ] |
| Bloklu, çıkamaz | [ ] |
| Şartlı çıkabilir | [ ] |

Notlar:

- 
