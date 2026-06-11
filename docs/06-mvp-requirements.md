# MVP Gereksinimleri ve Doğrulama

## MVP Tanımı

Kullanıcıların telefon/e-posta/social auth ile kayıt olup bireysel veya kurumsal hizmet
talebi oluşturabildiği; hizmet verenlerin teklif verip randevulaşabildiği veya acil
çağrılara yanıt verebildiği; ödeme, mesajlaşma, konum ve push notification içeren
minimum çalışan ürün.

---

## MVP Kapsamı

### Dahil
- Telefon numarası ile kayıt/giriş (SMS OTP)
- E-posta ile kayıt/giriş
- Google Sign-In ve Apple Sign-In
- KVKK ve Kullanıcı Sözleşmesi onay adımları
- Bireysel Kullanıcı, Kurumsal Kullanıcı ve Hizmet Veren rol/tip seçimi
- Profil oluşturma ve düzenleme
- Kurumsal profil oluşturma (firma adı, vergi bilgileri, sektör, yetkili kişi)
- Kategori listesi (bireysel/endüstriyel ayrımı ve alt kategori desteği)
- Talep oluşturma (kategori, başlık, açıklama, lokasyon, fotoğraf/video)
- Acil servis çağrısı (yakındaki hizmet verenlere hızlı bildirim)
- Teklif verme ve onaylama/reddetme
- Randevu oluşturma ve durum takibi
- **İyzico ile ödeme (kart + 3D Secure, escrow/split payment, komisyon)**
- Anlık mesajlaşma (text + görsel)
- Push notification (yeni mesaj, teklif, acil çağrı, randevu, yola çıktı)
- Değerlendirme (yıldız + yorum)
- Basit arama (kategori + lokasyon + yakınlık)
- Harita/pin ile konum seçimi ve acil servis için canlı konum paylaşımı
- Admin web panel (istatistikler, kullanıcı yönetimi, evrak/onay, kategori, ödeme/iade/dispute takibi)

### Hariç (MVP Sonrası)
- Gelişmiş canlı rota optimizasyonu ve filo yönetimi
- Gelişmiş filtreleme ve sıralama
- Çoklu dil desteği
- Abonelik/üyelik paketleri
- Meilisearch veya harici arama altyapısı

---

## MVP Doğrulama Kontrol Listesi

### Auth Akışı
- [ ] Telefon numarası girilebiliyor
- [ ] SMS OTP kodu geliyor ve doğrulanabiliyor
- [ ] E-posta ile kayıt/giriş yapılabiliyor
- [ ] Google/Apple Sign-In çalışıyor
- [ ] KVKK ve Kullanıcı Sözleşmesi onayı alınmadan kayıt tamamlanmıyor
- [ ] Rol/tip seçimi yapılabiliyor (Bireysel / Kurumsal / Hizmet Veren)
- [ ] Profil oluşturma formu rolüne göre gösteriliyor
- [ ] Kurumsal kullanıcı için firma profili formu gösteriliyor
- [ ] Avatar yüklenebiliyor
- [ ] Çıkış yapılabiliyor
- [ ] Oturum kalıcı (uygulama kapatılıp açılsa da)

### Müşteri Akışı (Happy Path)
- [ ] Ana ekranda Bireysel/Kurumsal ayrımı net görünüyor
- [ ] Kategoriler seçilen akışa göre grid olarak görünüyor
- [ ] Kategori seçilip talep oluşturma formu açılabiliyor
- [ ] Talep oluşturulabiliyor (başlık, açıklama, lokasyon, fotoğraf/video)
- [ ] Taleplerim sayfasında oluşturulan talep görünüyor
- [x] Gelen teklifler görüntülenebiliyor
- [x] Teklif onaylanabiliyor
- [ ] Randevu otomatik oluşuyor
- [ ] Randevu detayı görüntülenebiliyor
- [ ] İş tamamlandıktan sonra değerlendirme yapılabiliyor

### Acil Servis Akışı
- [ ] "Acil Servis Çağır" CTA'sı ana ekranda görünür
- [ ] Kullanıcı konumu pin/GPS ile doğrulanır
- [ ] Acil talep varsayılan radius içinde uygun hizmet verenlere bildirilir
- [ ] Hizmet veren acil çağrıyı kabul edebilir veya teklif verebilir
- [ ] Kabul sonrası müşteri ve hizmet veren canlı konum/mesafe bilgisini görebilir
- [ ] Hizmet veren "yola çıktı" durumuna geçtiğinde push notification gider

### Hizmet Veren Akışı (Happy Path)
- [ ] Hizmet veren profili oluşturulabiliyor (kategori, deneyim, çalışma bölgesi)
- [ ] Hizmet veren evrakları yüklenebiliyor ve admin onayına düşüyor
- [ ] Başvuru sonrası hizmet veren `pending` durum ekranına yönlendiriliyor
- [ ] Onay bekleyen hizmet veren teklif veremiyor ve public listelerde görünmüyor
- [ ] Admin başvuruyu onaylayabiliyor, reddedebiliyor veya revizyon isteyebiliyor
- [ ] Red/revizyon durumunda hizmet veren gerekçeyi görüp başvuruyu güncelleyebiliyor
- [ ] Portfolyo eklenebiliyor
- [x] Ana sayfada kendi kategorisindeki açık talepler görünüyor
- [ ] Acil çağrılar mesafe önceliğiyle görünüyor
- [x] Talep detayı görüntülenebiliyor
- [x] Teklif verilebiliyor (fiyat, açıklama, süre)
- [x] Teklifim sayfasında verilen teklifler görünüyor
- [ ] Randevu onaylandığında bildirim geliyor
- [ ] Randevu detayı görüntülenebiliyor
- [ ] İş durumu güncellenebiliyor (başladı/tamamlandı)

### Mesajlaşma
- [ ] Sohbet başlatılabiliyor
- [ ] Mesajlar anlık geliyor (Realtime)
- [ ] Görsel gönderilebiliyor
- [ ] Okundu bilgisi çalışıyor
- [ ] Okunmamış mesaj sayısı gösteriliyor

### Bildirim
- [ ] Yeni mesajda push notification geliyor
- [ ] Yeni teklifte push notification geliyor
- [ ] Acil servis çağrısında uygun hizmet verenlere push notification gidiyor
- [ ] Teklif onaylandığında push notification geliyor
- [ ] Hizmet veren yola çıktığında müşteriye push notification geliyor
- [ ] Randevu hatırlatması geliyor
- [ ] Bildirim listesi sayfası var
- [ ] Bildirime tıklanınca ilgili ekran açılıyor
- [ ] Uygulama kapalıyken bildirim geliyor

### Ödeme (İyzico)
- [ ] Hizmet veren alt işletme (sub merchant) kaydı yapılabiliyor
- [ ] Müşteri kartla ödeme yapabiliyor
- [ ] 3D Secure doğrulama çalışıyor
- [ ] Başarılı ödeme sonrası transaction kaydı oluşuyor
- [ ] İş tamamlanınca hizmet verene ödeme aktarılıyor
- [ ] İade talebi oluşturulabiliyor
- [ ] Ödeme geçmişi görüntülenebiliyor

### Admin Panel
- [ ] Admin girişi yapılabiliyor
- [ ] Admin panel Flutter Web olarak ayrı URL'de açılıyor
- [ ] Admin olmayan kullanıcı web paneline erişemiyor
- [ ] Dashboard istatistikleri görünüyor
- [ ] Kullanıcı listesi görüntülenebiliyor
- [ ] Bireysel/kurumsal kullanıcı ayrımıyla filtreleme yapılabiliyor
- [ ] Hizmet veren onay mekanizması çalışıyor
- [ ] Hizmet veren evrakları görüntülenip onay/red verilebiliyor
- [ ] Talepler yönetilebiliyor
- [ ] Kategoriler yönetilebiliyor
- [ ] Komisyon oranları kategori veya kullanıcı bazlı yönetilebiliyor
- [ ] Ödeme işlemleri görüntülenebiliyor
- [ ] İade talepleri yönetilebiliyor
- [ ] Dispute/itiraz talepleri yönetilebiliyor
- [ ] Yorum/şikayet moderasyonu yapılabiliyor

---

## Hizmet Veren Başvuru ve Onay Akışı

Hizmet veren profil kurulumu tamamlandığında kullanıcı doğrudan aktif pazaryeri
akışına alınmaz. Başvuru admin incelemesine düşer ve bu süre boyunca hesap sınırlı
çalışır.

### Durumlar

| Durum | Anlamı | Uygulama Davranışı |
|---|---|---|
| `pending` | Başvuru alındı, admin incelemesi bekleniyor | Durum ekranı gösterilir; teklif verme, acil çağrı kabulü ve public liste görünürlüğü kapalıdır |
| `approved` | Admin başvuruyu onayladı | Hizmet veren ana sayfası, teklif verme ve public profil görünürlüğü açılır |
| `needs_revision` | Admin eksik/hatalı bilgi için revizyon istedi | Gerekçe gösterilir; kullanıcı profil/evrak adımlarını düzenleyip tekrar gönderebilir |
| `rejected` | Başvuru reddedildi | Red gerekçesi gösterilir; ürün kararına göre yeni başvuru veya destek yönlendirmesi açılır |

### İş Kuralları

- Admin onayı gelmeden hizmet veren hiçbir müşteriye teklif veremez.
- Admin onayı gelmeden hizmet veren acil çağrı havuzuna dahil edilmez.
- Admin onayı gelmeden public hizmet veren listelerinde görünmez.
- Kullanıcı başvuru beklerken profil bilgilerini ve evraklarını güncelleyebilir.
- Her admin kararı kullanıcıya push notification ve uygulama içi bildirim olarak düşmelidir.
- `needs_revision` ve `rejected` kararlarında admin notu kullanıcıya anlaşılır şekilde gösterilir.

### Veri Modeli Notu

Mevcut MVP şemasında `provider_profiles.is_verified` alanı onay bilgisini taşır. Bu alan
geriye dönük uyumluluk için korunabilir; ancak başvuru sürecini yönetmek için ayrıca
`verification_status`, `verification_note`, `verified_at` ve `verified_by` alanları
eklenmelidir.

## Teknik Doğrulama

### Her Faz Sonunda
```bash
flutter analyze    # Sıfır hata
flutter test       # En az happy path testleri
```

### Gerçek Cihaz Testi
- [ ] Android cihazda ana akış testi (farklı ekran boyutları)
- [ ] iOS cihazda ana akış testi
- [ ] İnternet kesintisi senaryosu
- [ ] Token expire senaryosu
- [ ] Hızlı çift tıklama senaryosu

### Veritabanı Doğrulama
- [ ] Supabase Dashboard → Table Editor → Veriler doğru yazılıyor
- [ ] RLS policy'leri çalışıyor (başkasının verisine erişim yok)
- [ ] Cloudflare R2 bucket/prefix yapısı ve signed upload akışı doğru yapılandırılmış

---

## MVP Çıkış Kriterleri

1. **Telefon numarası ile kayıt** → Müşteri/Hizmet Veren seçimi → Profil oluşturma
2. **Bireysel/Kurumsal akış seç** → Kategori seç → Talep oluştur (lokasyon + fotoğraf/video)
3. **Hizmet veren talebi gör** → Teklif ver
4. **Acil servis çağrısı** → Yakındaki hizmet verenlere bildirim gitsin → Kabul sonrası canlı konum çalışsın
5. **Müşteri teklifi onayla** → Escrow ödeme → Randevu oluşsun
6. **Anlık mesajlaşma** çalışsın
7. **İş tamamlanınca** ödeme hizmet verene aktarılsın, değerlendirme yapılabilsin
8. **Push notification** her iki tarafa gelsin
9. **Admin web panelden** kullanıcı, evrak, kategori, talep, ödeme/iade/dispute ve moderasyon yönetilebilsin

---

## Ölçeklenebilirlik Notları (MVP Sonrası)

| Konu | MVP Çözümü | Scale Çözümü |
|---|---|---|
| Arama | PostgreSQL full-text search | Meilisearch |
| Medya Storage | Cloudflare R2 | Cloudflare R2 + lifecycle/thumbnail optimizasyonu |
| Bildirim | Supabase Edge Function | Özel notification service |
| Cache | Yok | Redis |
| CDN | Cloudflare | Cloudflare |
| Monitoring | Supabase Dashboard | Sentry + Custom dashboard |
| Log | Supabase logları | ELK Stack |
