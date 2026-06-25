# App Improvements Manual Test Scenarios

Branch: `refactor/app-improvements`

Bu doküman, `docs/17-app-improvements-integration-plan.md` tamamlanmış kabul edilerek gerçek Android/iOS cihazlarda uygulanacak manuel test senaryolarını içerir.

## Test Ortamı

| Alan | Değer |
|---|---|
| Build numarası | |
| Backend | Supabase staging / production-like |
| Admin web URL | |
| Android cihaz | |
| iOS cihaz | |
| Müşteri test hesabı | |
| Hizmet veren test hesabı | |
| Admin test hesabı | |
| Test eden | |
| Test tarihi | |

## Genel Ön Koşullar

- [ ] Staging DB migration'ları güncel.
- [ ] Edge Function deploy'ları güncel.
- [ ] Android ve iOS build aynı backend ortamına bağlı.
- [ ] R2 upload env değerleri doğru.
- [ ] FCM/APNs ayarları gerçek cihazlarda çalışıyor.
- [ ] Google Maps API key Android/iOS için geçerli.
- [ ] Admin web staging backend'e bağlı.
- [ ] En az 1 admin hesabı hazır.
- [ ] Test için en az 2 fiziksel cihaz hazır: biri müşteri, biri hizmet veren.
- [ ] Test sırasında Supabase tablolarını kontrol edebilecek erişim var.

## Test Veri Hazırlığı

- [ ] Onaylı hizmet veren hesabı: kategori, çalışma ilçeleri, acil servis açık, belge durumu uygun.
- [ ] İncelemede hizmet veren hesabı: `pending`.
- [ ] Revizyon isteyen hizmet veren hesabı: `needs_revision`, admin notu dolu.
- [ ] Reddedilmiş hizmet veren hesabı: `rejected`, admin notu dolu.
- [ ] Bireysel müşteri hesabı.
- [ ] En az 3 aktif kategori.
- [ ] Müşteri lokasyonuna yakın en az 2 hizmet veren.
- [ ] Hizmet veren kategori/bölgesine uygun en az 1 normal talep.
- [ ] Hizmet veren kategori/bölgesine uygun en az 1 acil talep.

## Sonuç İşaretleme

Her senaryoda:

- Android: `Pass / Fail / Blocked`
- iOS: `Pass / Fail / Blocked`
- Not: hata, ekran görüntüsü, DB kaydı veya log referansı

---

## 1. Auth ve Profil Tipi

### AUTH-01 - Giriş Ekranında Rol Tabları Kaldırılmış Olmalı

Checklist:

- [ ] Android cihazda uygulama temiz kurulumla açıldı.
- [ ] iOS cihazda uygulama temiz kurulumla açıldı.
- [ ] Test hesabı mevcut.
- [ ] Kullanıcı çıkış yapılmış durumda.

Adımlar:

1. Uygulamayı aç.
2. Giriş ekranına git.
3. E-posta/şifre alanlarının üstünü ve altını kontrol et.
4. `Hizmet Alan` ve `Hizmet Veren` tablarının görünmediğini doğrula.
5. Geçerli bireysel müşteri hesabıyla giriş yap.
6. Çıkış yap.
7. Geçerli hizmet veren hesabıyla giriş yap.

Beklenen sonuç:

- Giriş ekranında rol seçimi yok.
- Müşteri hesabı müşteri ana sayfasına gider.
- Hizmet veren hesabı hizmet veren ana sayfasına veya başvuru durumuna göre doğru ekrana gider.
- Login sırasında yanlış role bağlı hata oluşmaz.

Sonuç:

| Platform | Durum | Not |
|---|---|---|
| Android | | |
| iOS | | |

### AUTH-02 - Profil Tipi Sadece Bireysel ve Hizmet Veren Olmalı

Checklist:

- [ ] Yeni kullanıcı kaydı için kullanılmamış e-posta/telefon hazır.
- [ ] KVKK ve kullanıcı sözleşmesi onayları test edilecek.
- [ ] Uygulama çıkış yapılmış durumda.

Adımlar:

1. Kayıt/onboarding akışını başlat.
2. Profil tipi seçim ekranına gel.
3. Ekrandaki seçenekleri kontrol et.
4. `Kurumsal Kullanıcı` seçeneğinin görünmediğini doğrula.
5. `Bireysel` seçeneğini seç.
6. KVKK/sözleşme onayı vermeden devam etmeyi dene.
7. Onayları ver ve devam et.

Beklenen sonuç:

- Sadece `Bireysel` ve `Hizmet Veren` seçenekleri görünür.
- Kurumsal seçeneğe ait kart, metin, icon veya yönlendirme yoktur.
- Onaylar verilmeden devam edilemez.
- Bireysel seçim müşteri profil setup akışına gider.

Sonuç:

| Platform | Durum | Not |
|---|---|---|
| Android | | |
| iOS | | |

### AUTH-03 - Kurumsal Profil Uygulamanın Hiçbir Yerinde Görünmemeli

Checklist:

- [ ] Bireysel müşteri hesabıyla giriş yapıldı.
- [ ] Hizmet veren hesabıyla ayrıca test yapılacak.
- [ ] Profil, profil düzenleme, ana sayfa ve tab menüler kontrol edilecek.

Adımlar:

1. Bireysel müşteriyle giriş yap.
2. Ana sayfadaki rol/etiket alanlarını kontrol et.
3. Profil ekranına git.
4. Profil düzenleme ekranına git.
5. Tüm tab, kart ve alanlarda `Kurumsal`, şirket, vergi, firma gibi kurumsal profile özel alanları ara.
6. Hizmet veren hesabıyla giriş yap ve profil ekranlarını aynı şekilde kontrol et.

Beklenen sonuç:

- Kurumsal profil seçeneği, route'u, tab'ı veya düzenleme formu görünmez.
- Müşteri etiketi `Bireysel` olarak görünür.
- Hizmet veren profilinde kurumsal profile ait alan yoktur.
- Kurumsal profile giden eski deep link varsa güvenli ekrana yönlenir veya 404/geri dönüş davranışı düzgün çalışır.

Sonuç:

| Platform | Durum | Not |
|---|---|---|
| Android | | |
| iOS | | |

---

## 2. Hizmet Veren Başvuru ve Belge Akışı

### PROV-01 - Yeni Hizmet Veren Başvurusu ve Belge Yükleme

Checklist:

- [ ] Yeni hizmet veren test hesabı hazır.
- [ ] Cihazda PDF veya görsel belge dosyası hazır.
- [ ] R2 upload ortamı çalışıyor.
- [ ] En az 1 belge türü aktif.

Adımlar:

1. Yeni kullanıcıyla kayıt ol.
2. Profil tipi olarak `Hizmet Veren` seç.
3. Kişisel bilgileri doldur.
4. Hizmet kategorisi, çalışma ilçeleri ve acil servis tercihlerini doldur.
5. Belge adımına gel.
6. Zorunlu belge türü için dosya seç.
7. Upload tamamlanana kadar bekle.
8. Başvuruyu tamamla.
9. Admin panelinden provider document kaydını ve dosya URL'ini kontrol et.

Beklenen sonuç:

- Belge yükleme sırasında loading state görünür.
- Upload başarılıysa belge listesinde başarı durumu görünür.
- `provider_documents` kaydı doğru `provider_id` ve `document_type_id` ile oluşur.
- Dosya URL'i erişilebilir.
- Başvuru `pending` durumuna geçer.

Sonuç:

| Platform | Durum | Not |
|---|---|---|
| Android | | |
| iOS | | |

### PROV-02 - Aynı Belgeyi Yeniden Yükleme

Checklist:

- [ ] Pending veya needs revision durumunda hizmet veren hesabı hazır.
- [ ] Daha önce yüklenmiş bir belge türü var.
- [ ] Yeni bir dosya hazır.

Adımlar:

1. Hizmet veren setup/belge ekranını aç.
2. Daha önce yüklenmiş belge türünü seç.
3. Farklı bir dosya yükle.
4. Upload tamamlandıktan sonra ekranı yenile veya çıkıp tekrar gir.
5. Admin panelinde belge kayıtlarını kontrol et.

Beklenen sonuç:

- Uygulama duplicate/hatalı state'e düşmez.
- Belge yeni dosya ile güncellenir veya yeni versiyon davranışı ürün kararına uygun çalışır.
- Kullanıcıya hangi belgenin aktif olduğu net görünür.
- Eski dosya cleanup/record davranışı backend kuralına uygundur.

Sonuç:

| Platform | Durum | Not |
|---|---|---|
| Android | | |
| iOS | | |

### PROV-03 - Belge Upload Hatası ve Geri Alma

Checklist:

- [ ] Hizmet veren belge ekranında.
- [ ] İnternet bağlantısı kesilebilir durumda.
- [ ] Supabase/R2 kayıtları kontrol edilebilir.

Adımlar:

1. Belge yüklemeyi başlat.
2. Upload sırasında interneti kapat veya backend hata oluştur.
3. Hata mesajını gözlemle.
4. İnterneti aç.
5. Aynı belgeyi tekrar yükle.
6. DB ve R2/media kayıtlarında yarım kalmış kayıt var mı kontrol et.

Beklenen sonuç:

- Uygulama crash olmaz.
- Kullanıcıya anlaşılır Türkçe hata gösterilir.
- Loading state kapanır.
- Başarısız upload sonrası bozuk `provider_documents` kaydı kalmaz.
- Tekrar deneme başarılı olur.

Sonuç:

| Platform | Durum | Not |
|---|---|---|
| Android | | |
| iOS | | |

### PROV-04 - Başvuru Reddedildiğinde Destek Yönlendirmesi

Checklist:

- [ ] Admin panelinde `rejected` durumuna alınmış hizmet veren hesabı hazır.
- [ ] Admin notu dolu.
- [ ] Kullanıcı hizmet veren hesabıyla giriş yapacak.

Adımlar:

1. Reddedilmiş hizmet veren hesabıyla giriş yap.
2. Başvuru durum ekranını aç.
3. Başlık, açıklama, durum rozeti ve admin notunu kontrol et.
4. Birincil aksiyonları kontrol et.
5. `Başvuruyu Güncelle` veya belge düzenleme gibi yeniden başvuru aksiyonu olup olmadığını kontrol et.

Beklenen sonuç:

- Kullanıcıya başvurunun reddedildiği açıkça söylenir.
- Admin notu görünür.
- Kullanıcı destekle iletişime yönlendirilir.
- Yeniden başvuru/güncelleme aksiyonu gösterilmez.
- Talep görüntüleme, teklif verme ve acil çağrı kabul etme gibi hizmet veren işlemleri kapalıdır.

Sonuç:

| Platform | Durum | Not |
|---|---|---|
| Android | | |
| iOS | | |

### PROV-05 - Revizyon İstenen Başvuru

Checklist:

- [ ] Admin panelinde `needs_revision` durumuna alınmış hizmet veren hesabı hazır.
- [ ] Admin notu eksik/hatalı alanı açıklıyor.
- [ ] Kullanıcı hizmet veren hesabıyla giriş yapacak.

Adımlar:

1. Revizyon isteyen hizmet veren hesabıyla giriş yap.
2. Başvuru durum ekranını aç.
3. Admin notunu kontrol et.
4. `Başvuruyu Güncelle` aksiyonuna bas.
5. Profil/belge düzenleme adımlarına yönlenildiğini doğrula.
6. Eksik alanı düzeltip tekrar gönder.

Beklenen sonuç:

- Revizyon durumu reddedilme durumundan farklı görünür.
- Admin notu kullanıcıya görünür.
- Kullanıcı başvuruyu güncelleyebilir.
- Tekrar gönderim sonrası durum `pending` olur.

Sonuç:

| Platform | Durum | Not |
|---|---|---|
| Android | | |
| iOS | | |

---

## 3. Müşteri Ana Sayfası ve Yakındaki Hizmet Verenler

### HOME-C-01 - Ana Sayfa Verileri DB'den Gelmeli

Checklist:

- [ ] Bireysel müşteri hesabıyla giriş yapıldı.
- [ ] DB'de aktif kategoriler var.
- [ ] DB'de müşteriye yakın hizmet verenler var.
- [ ] Admin panelinden yeni kategori ekleme yetkisi var.

Adımlar:

1. Müşteri ana sayfasını aç.
2. Kategori bölümünü kontrol et.
3. Popüler hizmetler bölümünü kontrol et.
4. Yakınındakiler bölümünü kontrol et.
5. Admin panelinden yeni aktif kategori ekle.
6. Mobil uygulamada pull-to-refresh yap.
7. Yeni kategori/hizmet verisinin yansımasını kontrol et.

Beklenen sonuç:

- Ana sayfa mock/sabit veri göstermez.
- Kategoriler DB'deki aktif kayıtlarla uyumludur.
- Yakınındakiler bölümünde yakındaki hizmet verenler görünür.
- Refresh gerçek provider invalidation yapar, sadece bekleme animasyonu değildir.
- Pasif kategori mobilde görünmez.

Sonuç:

| Platform | Durum | Not |
|---|---|---|
| Android | | |
| iOS | | |

### HOME-C-02 - Yakındaki Hizmet Veren Kartları

Checklist:

- [ ] Müşteri profilinde şehir/ilçe veya konum bilgisi dolu.
- [ ] Aynı şehir/ilçede en az 2 hizmet veren var.
- [ ] En az 1 hizmet veren farklı ilçede var.

Adımlar:

1. Müşteri ana sayfasını aç.
2. `Yakınındakiler` bölümünü bul.
3. Kartlardaki bilgileri kontrol et.
4. Hizmet veren kartına bas.
5. Public provider profile veya detay ekranının açıldığını doğrula.
6. Favori aksiyonu varsa favoriye ekle/çıkar.

Beklenen sonuç:

- Bölüm yakındaki hizmet verenleri gösterir; müşteri taleplerini göstermez.
- Kartta hizmet veren adı, kategori/unvan, puan, yorum sayısı ve konum görünür.
- Kart detay ekranına gider.
- Veri yoksa anlamlı boş state gösterilir.

Sonuç:

| Platform | Durum | Not |
|---|---|---|
| Android | | |
| iOS | | |

### HOME-C-03 - Ana Sayfa Boş Veri Durumu

Checklist:

- [ ] Yakınında hizmet veren bulunmayan müşteri lokasyonu hazırlanmış.
- [ ] Veya staging filtreleriyle geçici olarak sonuçsuz lokasyon kullanılacak.

Adımlar:

1. Müşteri profil lokasyonunu sonuç üretmeyecek bir il/ilçe yap.
2. Ana sayfayı aç.
3. Yakınındakiler bölümünü kontrol et.
4. Pull-to-refresh yap.

Beklenen sonuç:

- Uygulama boş listeyi mock veriyle doldurmaz.
- `Yakınında hizmet veren bulunamadı` benzeri anlaşılır metin görünür.
- Refresh sonrası aynı boş state korunur.
- Ekranda taşma/overlap olmaz.

Sonuç:

| Platform | Durum | Not |
|---|---|---|
| Android | | |
| iOS | | |

---

## 4. Hizmet Veren Ana Sayfası, Aktif İşler ve Acil Çağrılar

### HOME-P-01 - Aktif İşler Gerçek Veriyle Dolmalı

Checklist:

- [ ] Onaylı hizmet veren hesabı hazır.
- [ ] Aynı provider'a ait kabul edilmiş teklifli aktif iş var.
- [ ] Job status aktif kabul edilen statülerden biri.
- [ ] Müşteri hesabı ikinci cihazda hazır.

Adımlar:

1. Hizmet veren hesabıyla giriş yap.
2. Hizmet veren ana sayfasını aç.
3. `Aktif İşler` bölümünü kontrol et.
4. Listedeki işi aç.
5. İş detayında müşteri, kategori, lokasyon, fiyat ve durum bilgilerini kontrol et.
6. Müşteri cihazında aynı işin durumunu kontrol et.

Beklenen sonuç:

- Aktif işler mock veri değildir.
- Provider'a ait gerçek aktif iş görünür.
- Karttan detay ekranına geçilir.
- İş bilgileri DB ile uyumludur.

Sonuç:

| Platform | Durum | Not |
|---|---|---|
| Android | | |
| iOS | | |

### HOME-P-02 - Aktif İş Yok Boş State

Checklist:

- [ ] Onaylı ama aktif işi olmayan hizmet veren hesabı hazır.
- [ ] Hesapta eski tamamlanmış işler olabilir.

Adımlar:

1. Aktif işi olmayan hizmet veren hesabıyla giriş yap.
2. Ana sayfayı aç.
3. `Aktif İşler` bölümünü kontrol et.
4. Pull-to-refresh yap.

Beklenen sonuç:

- `Şu anda aktif işiniz yok.` benzeri bilgilendirme görünür.
- Eski tamamlanmış veya iptal edilmiş işler aktif işlerde görünmez.
- Ekran boş state ile düzgün layout korur.

Sonuç:

| Platform | Durum | Not |
|---|---|---|
| Android | | |
| iOS | | |

### HOME-P-03 - Acil Çağrılar Hizmet Veren Paneline Düşmeli

Checklist:

- [ ] Müşteri cihazında acil çağrı oluşturulabilir.
- [ ] Hizmet veren `emergency_service = true`.
- [ ] Hizmet veren kategori ve lokasyonu acil çağrı ile eşleşiyor.
- [ ] Hizmet veren onaylı ve uygun çalışma bölgesinde.

Adımlar:

1. Müşteri cihazında acil çağrı oluştur.
2. Hizmet veren cihazında ana sayfayı aç.
3. Acil çağrı/banner/listesini kontrol et.
4. Gerekirse pull-to-refresh yap.
5. Acil çağrı detayına gir.
6. Çağrıyı kabul et.

Beklenen sonuç:

- Acil çağrı hizmet veren panelinde görünür.
- Kategori, lokasyon ve radius filtreleri doğru çalışır.
- Uygun olmayan provider cihazında aynı acil çağrı görünmez.
- Kabul sonrası müşteri cihazında durum değişir.
- Aynı acil çağrı başka provider tarafından kabul edilemez.

Sonuç:

| Platform | Durum | Not |
|---|---|---|
| Android | | |
| iOS | | |

### HOME-P-04 - Son Teklifler Gerçek Veriyle Gelmeli

Checklist:

- [ ] Provider hesabının en az 2 teklifi var.
- [ ] Tekliflerden biri pending, biri cancelled veya accepted olabilir.

Adımlar:

1. Hizmet veren ana sayfasını aç.
2. `Son Teklifler` bölümünü kontrol et.
3. Teklif kartlarından birine bas.
4. Teklif detayını aç.
5. Yeni teklif oluşturup ana sayfaya dön.
6. Refresh sonrası yeni teklifin listede üstte olduğunu doğrula.

Beklenen sonuç:

- Son teklifler gerçek DB verisiyle gelir.
- Sıralama en yeni teklif önce olacak şekildedir.
- Teklif kartı doğru detay ekranına gider.
- Veri yoksa `Henüz teklif vermediniz.` benzeri boş state görünür.

Sonuç:

| Platform | Durum | Not |
|---|---|---|
| Android | | |
| iOS | | |

---

## 5. Talep, Teklif ve Talep Detayı

### OFFER-01 - Aynı Talebe Tekrar Teklif Verilememeli

Checklist:

- [ ] Onaylı hizmet veren hesabı hazır.
- [ ] Provider'ın kategorisine/bölgesine uygun açık talep var.
- [ ] Provider bu talebe henüz teklif vermemiş.

Adımlar:

1. Hizmet veren hesabıyla açık talep detayına gir.
2. Teklif oluştur.
3. Teklif başarılı olduktan sonra aynı talep detayına tekrar gir.
4. Teklif verme butonunu/formunu kontrol et.
5. Direkt aksiyonla veya ekranı yenileyerek tekrar teklif vermeyi dene.

Beklenen sonuç:

- İlk teklif başarılı olur.
- Aynı talebe ikinci teklif formu açılmaz veya submit engellenir.
- Backend de tekrar teklifi reddeder.
- Kullanıcıya `Bu talebe zaten teklif verdiniz` benzeri anlaşılır hata/bilgi gösterilir.

Sonuç:

| Platform | Durum | Not |
|---|---|---|
| Android | | |
| iOS | | |

### OFFER-02 - Sadece İptal Edilen Teklif Sonrası Yeniden Teklif Verilebilmeli

Checklist:

- [ ] Provider'ın açık bir talebe verdiği pending teklif var.
- [ ] Teklif iptal etme aksiyonu erişilebilir.

Adımlar:

1. Hizmet veren teklif detayına gir.
2. Teklifi iptal et.
3. Aynı talep detayına geri dön.
4. Tekrar teklif verme formunun açıldığını doğrula.
5. Yeni tutar/açıklama ile tekrar teklif ver.
6. Müşteri cihazında yeni teklifin göründüğünü kontrol et.

Beklenen sonuç:

- Cancelled teklif sonrası yeniden teklif verilebilir.
- Yeni teklif ayrı kayıt veya doğru yeni aktif teklif olarak oluşur.
- Eski cancelled teklif aktif teklif gibi davranmaz.
- Müşteri tarafında güncel teklif görünür.

Sonuç:

| Platform | Durum | Not |
|---|---|---|
| Android | | |
| iOS | | |

### OFFER-03 - Reddedilen Teklif Sonrası Yeniden Teklif Verilememeli

Checklist:

- [ ] Provider'ın verdiği pending teklif var.
- [ ] Müşteri cihazı teklifi reddedebilecek durumda.

Adımlar:

1. Müşteri cihazında talep detayını aç.
2. Provider'ın teklifini reddet.
3. Hizmet veren cihazında aynı talep detayını aç.
4. Yeniden teklif vermeyi dene.

Beklenen sonuç:

- Reddedilen teklif sonrası yeniden teklif verme kapalıdır.
- Sistem sadece `cancelled` sonrası yeniden teklif verir.
- Hata/bilgi mesajı açık ve Türkçedir.

Sonuç:

| Platform | Durum | Not |
|---|---|---|
| Android | | |
| iOS | | |

### OFFER-04 - Talep Detayında Hizmet Veren Bilgisi Görünmeli

Checklist:

- [ ] Müşteri hesabında en az 2 teklif almış talep var.
- [ ] Teklif veren provider profillerinde ad, unvan, puan ve lokasyon dolu.

Adımlar:

1. Müşteri hesabıyla talep detayını aç.
2. `Teklifler` bölümüne git.
3. Her teklif kartında provider bilgilerini kontrol et.
4. Provider profiline gitme aksiyonu varsa kullan.
5. Eksik avatar veya puan olmayan provider kartını da kontrol et.

Beklenen sonuç:

- Teklif kartında hizmet veren adı veya işletme unvanı görünür.
- Puan/yorum, ilçe/şehir ve avatar varsa görünür.
- Eksik alanlar kartı bozmaz; fallback metin/avatar kullanılır.
- Müşteri hangi teklifin hangi hizmet verenden geldiğini net anlar.

Sonuç:

| Platform | Durum | Not |
|---|---|---|
| Android | | |
| iOS | | |

### OFFER-05 - Teklif Kabulü Sonrası Aktif İşe Dönüş

Checklist:

- [ ] Müşteri talebinde pending teklif var.
- [ ] Hizmet veren cihazı açık.
- [ ] Push notification izinleri açık.

Adımlar:

1. Müşteri cihazında teklifi kabul et.
2. Hizmet veren cihazında bildirim/durum değişimini gözlemle.
3. Hizmet veren ana sayfasına git.
4. Aktif işler bölümünü kontrol et.
5. İş detayına gir.

Beklenen sonuç:

- Teklif accepted olur.
- Job aktif kabul edilen statüye geçer.
- Hizmet verenin aktif işler bölümünde görünür.
- Müşteri tarafında diğer teklifler pasif/rejected davranışına uygun güncellenir.

Sonuç:

| Platform | Durum | Not |
|---|---|---|
| Android | | |
| iOS | | |

---

## 6. Mesaj CRUD ve Realtime

### CHAT-01 - Mesaj Gönderme ve Okuma

Checklist:

- [ ] Kabul edilmiş iş veya conversation açılabilecek teklif akışı var.
- [ ] Müşteri ve hizmet veren iki ayrı cihazda giriş yaptı.
- [ ] Realtime bağlantısı aktif.

Adımlar:

1. Müşteri cihazında sohbeti aç.
2. Text mesaj gönder.
3. Hizmet veren cihazında konuşma listesi ve sohbet detayını kontrol et.
4. Hizmet veren cevap yaz.
5. Müşteri cihazında realtime görünmesini bekle.
6. Okunmamış sayaçları kontrol et.

Beklenen sonuç:

- Mesajlar iki cihazda realtime görünür.
- Conversation last message güncellenir.
- Sohbet açıldığında unread state düşer.
- Mesaj sırası kronolojik doğrudur.

Sonuç:

| Platform | Durum | Not |
|---|---|---|
| Android | | |
| iOS | | |

### CHAT-02 - Kendi Mesajını Düzenleme

Checklist:

- [ ] Kullanıcı kendi gönderdiği text mesaja sahip.
- [ ] Karşı taraf cihazı sohbet ekranında açık.

Adımlar:

1. Kendi mesaj balonunda aksiyon menüsünü aç.
2. `Düzenle` aksiyonunu seç.
3. Mesaj metnini değiştir ve kaydet.
4. Karşı taraf cihazında realtime güncellemeyi kontrol et.
5. Mesaj üzerinde düzenlendi göstergesini kontrol et.

Beklenen sonuç:

- Sadece kendi mesajında düzenleme aksiyonu görünür.
- Boş metinle kaydetme engellenir.
- Düzenlenen mesaj iki tarafta güncellenir.
- `Düzenlendi` veya uygun indicator görünür.

Sonuç:

| Platform | Durum | Not |
|---|---|---|
| Android | | |
| iOS | | |

### CHAT-03 - Başkasının Mesajı Düzenlenememeli

Checklist:

- [ ] Sohbette karşı tarafın gönderdiği mesaj var.
- [ ] Kullanıcı sohbet detay ekranında.

Adımlar:

1. Karşı tarafın mesaj balonuna uzun bas veya aksiyon menüsünü açmayı dene.
2. Düzenleme aksiyonunu kontrol et.
3. Teknik olarak mümkünse aynı mesajı düzenlemeye çalışan edge case'i dene.

Beklenen sonuç:

- Başkasının mesajında `Düzenle` görünmez.
- Backend başkasının mesajını düzenleme isteğini reddeder.
- Uygulama anlaşılır hata gösterir veya aksiyonu hiç sunmaz.

Sonuç:

| Platform | Durum | Not |
|---|---|---|
| Android | | |
| iOS | | |

### CHAT-04 - Kendi Mesajını Silme Soft Delete

Checklist:

- [ ] Kullanıcı kendi gönderdiği text veya görsel mesaja sahip.
- [ ] Karşı taraf cihazı sohbet ekranında açık.

Adımlar:

1. Kendi mesaj balonunda aksiyon menüsünü aç.
2. `Sil` aksiyonunu seç.
3. Onay dialogunu kontrol et.
4. Silmeyi onayla.
5. İki cihazda mesaj görünümünü kontrol et.
6. DB'de mesaj kaydının soft delete alanlarını kontrol et.

Beklenen sonuç:

- Silme için onay istenir.
- Mesaj hard delete olmaz.
- `Bu mesaj silindi.` benzeri placeholder görünür.
- `deleted_at` ve `deleted_by` gibi alanlar doludur.
- Conversation last message davranışı ürün kuralına uygun güncellenir.

Sonuç:

| Platform | Durum | Not |
|---|---|---|
| Android | | |
| iOS | | |

### CHAT-05 - Silinmiş Mesaj Düzenlenememeli

Checklist:

- [ ] Soft delete edilmiş bir mesaj var.
- [ ] Sohbet ekranı iki cihazda açık.

Adımlar:

1. Silinmiş mesaj placeholder'ına uzun bas.
2. Aksiyon menüsünü kontrol et.
3. Düzenleme veya tekrar silme aksiyonu olup olmadığını kontrol et.

Beklenen sonuç:

- Silinmiş mesaj düzenlenemez.
- Gereksiz aksiyon menüsü gösterilmez.
- Realtime stream tekrar yüklenince mesaj silinmiş kalır.

Sonuç:

| Platform | Durum | Not |
|---|---|---|
| Android | | |
| iOS | | |

### CHAT-06 - Görsel Mesaj CRUD Davranışı

Checklist:

- [ ] Cihaz galerisinde test görseli var.
- [ ] Sohbet ekranı açık.
- [ ] R2 upload çalışıyor.

Adımlar:

1. Görsel mesaj gönder.
2. Karşı cihazda görselin yüklendiğini kontrol et.
3. Görsel mesajı sil.
4. İki cihazda placeholder görünümünü kontrol et.
5. Görsel mesajda düzenleme aksiyonu olup olmadığını kontrol et.

Beklenen sonuç:

- Görsel gönderim başarılıdır.
- Silme soft delete olarak çalışır.
- Görsel mesaj düzenleme desteklenmiyorsa aksiyon görünmez.
- Görsel silindikten sonra kırık image placeholder görünmez.

Sonuç:

| Platform | Durum | Not |
|---|---|---|
| Android | | |
| iOS | | |

---

## 7. Admin Panel Kategori Slug Otomasyonu

### ADM-CAT-01 - Yeni Kategori İçin Otomatik Slug

Checklist:

- [ ] Admin kullanıcıyla admin web'e giriş yapıldı.
- [ ] Kategori oluşturma yetkisi var.
- [ ] Mobil uygulama müşteri hesabıyla açık.

Adımlar:

1. Admin panelde kategoriler sayfasına git.
2. `Yeni Kategori` modalını aç.
3. Kategori adı olarak `Ev Temizliği` yaz.
4. Slug alanının otomatik `ev-temizligi` olduğunu kontrol et.
5. Icon ve sıra bilgisi gir.
6. Kaydet.
7. Mobil uygulamada kategorileri yenile.

Beklenen sonuç:

- Slug Türkçe karakterleri doğru normalize eder.
- Kategori başarılı oluşur.
- Mobil katalogda aktif kategori görünür.

Sonuç:

| Platform | Durum | Not |
|---|---|---|
| Web | | |

### ADM-CAT-02 - Manuel Slug Değişikliği Korunmalı

Checklist:

- [ ] Admin kategori oluşturma modalı açık.

Adımlar:

1. Kategori adı olarak `Klima ve Kombi` yaz.
2. Otomatik slug'ın oluştuğunu kontrol et.
3. Slug alanını manuel `iklimlendirme-servisi` yap.
4. Kategori adını `Klima Kombi Bakım` olarak değiştir.
5. Slug alanını tekrar kontrol et.
6. Kaydet.

Beklenen sonuç:

- Manuel değiştirilen slug korunur.
- Name değişince slug otomatik overwrite edilmez.
- Kategori manuel slug ile oluşur.

Sonuç:

| Platform | Durum | Not |
|---|---|---|
| Web | | |

### ADM-CAT-03 - Duplicate Slug Hatası

Checklist:

- [ ] Mevcut bir kategori slug'ı biliniyor.
- [ ] Admin kategori oluşturma modalı açık.

Adımlar:

1. Mevcut slug ile aynı slug üretecek kategori adı yaz.
2. Kaydetmeyi dene.
3. Hata mesajını kontrol et.
4. Slug'ı benzersiz yapıp tekrar kaydet.

Beklenen sonuç:

- Duplicate slug kaydedilmez.
- Hata mesajı kullanıcı tarafından anlaşılırdır.
- Benzersiz slug ile kayıt başarılı olur.

Sonuç:

| Platform | Durum | Not |
|---|---|---|
| Web | | |

---

## 8. Bildirimler ve Deep Link Regresyonu

### PUSH-01 - Yeni Teklif Bildirimi

Checklist:

- [ ] Müşteri cihazında push izni açık.
- [ ] Hizmet veren cihazında teklif verilecek açık talep var.
- [ ] Uygulama müşteri cihazında background veya terminated durumda test edilecek.

Adımlar:

1. Müşteri cihazını background'a al.
2. Hizmet veren cihazında müşterinin talebine teklif ver.
3. Müşteri cihazında push bildirimi bekle.
4. Bildirime bas.

Beklenen sonuç:

- Müşteriye yeni teklif bildirimi gelir.
- Bildirime basınca ilgili talep/teklif detayına gider.
- Talep detayında hizmet veren bilgili teklif görünür.

Sonuç:

| Platform | Durum | Not |
|---|---|---|
| Android | | |
| iOS | | |

### PUSH-02 - Teklif Kabul Bildirimi

Checklist:

- [ ] Hizmet veren cihazında push izni açık.
- [ ] Müşteri cihazında pending teklif var.

Adımlar:

1. Hizmet veren cihazını background'a al.
2. Müşteri cihazında teklifi kabul et.
3. Hizmet veren cihazında bildirimi bekle.
4. Bildirime bas.

Beklenen sonuç:

- Hizmet verene teklif kabul bildirimi gelir.
- Bildirim ilgili iş/teklif detayını açar.
- Ana sayfada aktif işler güncellenmiş görünür.

Sonuç:

| Platform | Durum | Not |
|---|---|---|
| Android | | |
| iOS | | |

### PUSH-03 - Chat Mesaj Bildirimi ve CRUD Sonrası Durum

Checklist:

- [ ] İki cihazda conversation hazır.
- [ ] Alıcı cihaz background durumda.

Adımlar:

1. Gönderici cihazdan mesaj gönder.
2. Alıcı cihazda push bildirimi bekle.
3. Bildirime basıp sohbeti aç.
4. Gönderici cihazda mesajı düzenle.
5. Alıcı cihazda realtime güncellemeyi kontrol et.
6. Gönderici cihazda mesajı sil.

Beklenen sonuç:

- Yeni mesaj bildirimi gelir.
- Bildirim sohbet detayını açar.
- Düzenleme ve silme için ekstra yanlış push gelmez.
- Sohbet ekranı güncel mesaj durumunu gösterir.

Sonuç:

| Platform | Durum | Not |
|---|---|---|
| Android | | |
| iOS | | |

---

## 9. Uçtan Uca Ana İş Akışı

### E2E-01 - Bireysel Müşteri Talep Oluşturur, Provider Teklif Verir, İş Aktifleşir

Checklist:

- [ ] Bireysel müşteri hesabı hazır.
- [ ] Onaylı hizmet veren hesabı hazır.
- [ ] Provider kategori/bölge olarak müşterinin talebine uygun.
- [ ] İki gerçek cihaz kullanılıyor.

Adımlar:

1. Müşteri cihazında bireysel hesapla giriş yap.
2. Ana sayfada kategorileri DB'den gördüğünü doğrula.
3. Yeni talep oluştur.
4. Hizmet veren cihazında uygun talepler/ana sayfayı yenile.
5. Talep detayına girip teklif ver.
6. Aynı talebe tekrar teklif verilemediğini doğrula.
7. Müşteri cihazında teklifleri aç.
8. Hizmet veren bilgili teklif kartını kontrol et.
9. Teklifi kabul et.
10. Hizmet veren cihazında aktif işler bölümünü kontrol et.
11. Sohbet açıp mesaj gönder, düzenle ve sil.

Beklenen sonuç:

- Tüm akış gerçek DB verisiyle ilerler.
- Teklif tekrar kuralı çalışır.
- Talep detayında provider bilgisi görünür.
- Kabul sonrası aktif işler güncellenir.
- Chat CRUD realtime çalışır.

Sonuç:

| Platform | Durum | Not |
|---|---|---|
| Android | | |
| iOS | | |

### E2E-02 - Acil Çağrı, Provider Paneli ve Canlı Takip

Checklist:

- [ ] Müşteri cihazında konum izni açık.
- [ ] Provider cihazında konum izni açık.
- [ ] Provider acil servis açık ve radius içinde.
- [ ] Harita testleri için gerçek cihaz kullanılıyor.

Adımlar:

1. Müşteri cihazında acil çağrı oluştur.
2. Konumu GPS veya harita pin ile seç.
3. Hizmet veren cihazında acil çağrının panelde göründüğünü doğrula.
4. Hizmet veren çağrıyı kabul et.
5. Müşteri cihazında durum değişimini kontrol et.
6. Canlı takip ekranını iki cihazda aç.
7. Provider `Yola Çıktım` aksiyonunu kullan.
8. Marker, mesafe ve son güncelleme bilgisini kontrol et.

Beklenen sonuç:

- Acil çağrı provider paneline düşer.
- Uygun olmayan provider'larda görünmez.
- Kabul sonrası canlı takip akışı çalışır.
- Konum ve status güncellemeleri iki cihazda görünür.

Sonuç:

| Platform | Durum | Not |
|---|---|---|
| Android | | |
| iOS | | |

---

## 10. Negatif ve Dayanıklılık Senaryoları

### NEG-01 - Çift Tıklama ve Çift Kayıt Koruması

Checklist:

- [ ] Talep oluşturma, teklif verme, teklif kabul, belge upload ve mesaj gönderme akışları erişilebilir.

Adımlar:

1. Talep oluşturma submit butonuna hızlıca birkaç kez bas.
2. Teklif verme submit butonuna hızlıca birkaç kez bas.
3. Teklif kabul butonuna hızlıca birkaç kez bas.
4. Belge upload aksiyonunu hızlıca tekrar dene.
5. Mesaj gönder butonuna hızlıca birkaç kez bas.
6. DB kayıt sayılarını kontrol et.

Beklenen sonuç:

- Çift talep/teklif/kabul/belge kaydı oluşmaz.
- Butonlar loading sırasında disable olur.
- Mesaj gönderiminde beklenen davranış dışında duplicate oluşmaz.
- Uygulama crash olmaz.

Sonuç:

| Platform | Durum | Not |
|---|---|---|
| Android | | |
| iOS | | |

### NEG-02 - İnternet Kesintisi

Checklist:

- [ ] Cihazlarda internet aç/kapat yapılabiliyor.
- [ ] Aktif oturum var.

Adımlar:

1. Ana sayfadayken interneti kapat ve refresh yap.
2. Talep oluştururken interneti kapat.
3. Teklif verirken interneti kapat.
4. Chat mesajı gönderirken interneti kapat.
5. Belge upload sırasında interneti kapat.
6. İnterneti açıp tekrar dene.

Beklenen sonuç:

- Crash olmaz.
- Her modülde anlaşılır hata görünür.
- Loading state takılı kalmaz.
- İnternet geri geldiğinde tekrar deneme başarılı olur.
- Yarım kalmış bozuk kayıt oluşmaz.

Sonuç:

| Platform | Durum | Not |
|---|---|---|
| Android | | |
| iOS | | |

### NEG-03 - Oturum Süresi ve Güvenli Yönlendirme

Checklist:

- [ ] Giriş yapılmış hesap var.
- [ ] Session/token invalid yapılabilecek test yöntemi var.

Adımlar:

1. Kullanıcı girişliyken token/session invalid hale getir.
2. Ana sayfayı refresh et.
3. Talep detayına veya chat ekranına gitmeyi dene.
4. Uygulamayı kapatıp tekrar aç.

Beklenen sonuç:

- Kullanıcı güvenli şekilde login/welcome ekranına yönlenir.
- Boş veya yetkisiz veri gösterilmez.
- Uygulama crash olmaz.
- Eski route state'i güvenlik açığı yaratmaz.

Sonuç:

| Platform | Durum | Not |
|---|---|---|
| Android | | |
| iOS | | |

### NEG-04 - Küçük Ekran ve Metin Taşması

Checklist:

- [ ] Küçük ekran Android cihaz veya düşük çözünürlüklü emulator hazır.
- [ ] Küçük ekran iPhone hazır.
- [ ] Büyük font/accessibility text size test edilecek.

Adımlar:

1. Sistem font boyutunu büyüt.
2. Login, profil tipi seçim, provider başvuru, ana sayfa, talep detay, teklif kartı, chat ve admin web mobil görünümünü kontrol et.
3. Uzun provider adı, uzun kategori adı ve uzun admin notu içeren kayıtları görüntüle.

Beklenen sonuç:

- Text overflow, overlap veya kesilmiş buton yok.
- Kritik CTA'lar erişilebilir.
- Kartlar ve listeler scroll ile kullanılabilir.
- Uzun metinler layout'u bozmaz.

Sonuç:

| Platform | Durum | Not |
|---|---|---|
| Android | | |
| iOS | | |

---

## Test Kapanış Özeti

| Modül | Android | iOS | Web | Kritik Bulgu | Not |
|---|---|---|---|---|---|
| Auth / Profil tipi | | | | | |
| Başvuru / Belge | | | | | |
| Müşteri ana sayfa | | | | | |
| Provider ana sayfa | | | | | |
| Acil çağrı | | | | | |
| Talep / Teklif | | | | | |
| Chat CRUD | | | | | |
| Push / Deep link | | | | | |
| Admin kategori | | | | | |
| Negatif senaryolar | | | | | |

## Kritik Hata Kaydı

| ID | Senaryo | Platform | Adım | Beklenen | Gerçekleşen | Kanıt |
|---|---|---|---|---|---|---|
| | | | | | | |

