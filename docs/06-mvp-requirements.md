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

**Son güncelleme:** 2026-06-20

Durum notu:
- `[x]` kod/test/build seviyesinde doğrulandı veya uygulamada ilgili ekran/akış bağlı.
- `[ ]` gerçek cihaz, staging Supabase, FCM/APNs, Google Maps, Cloudflare R2 veya İyzico
  sandbox ile manuel uçtan uca doğrulama bekliyor.

### Auth Akışı
- [x] Telefon numarası girilebiliyor
- [ ] SMS OTP kodu geliyor ve doğrulanabiliyor (Supabase SMS provider ile manuel test bekliyor)
- [x] E-posta ile kayıt/giriş yapılabiliyor
- [ ] Google/Apple Sign-In çalışıyor (OAuth bootstrap kodu var; provider yapılandırması ve cihaz testi bekliyor)
- [x] KVKK ve Kullanıcı Sözleşmesi onayı alınmadan kayıt tamamlanmıyor
- [x] Rol/tip seçimi yapılabiliyor (Bireysel / Kurumsal / Hizmet Veren)
- [x] Profil oluşturma formu rolüne göre gösteriliyor
- [x] Kurumsal kullanıcı için firma profili formu gösteriliyor
- [x] Avatar yüklenebiliyor
- [x] Çıkış yapılabiliyor
- [ ] Oturum kalıcı (uygulama kapatılıp açılsa da) (gerçek cihaz testi bekliyor)

### Müşteri Akışı (Happy Path)
- [x] Ana ekranda Bireysel/Kurumsal ayrımı net görünüyor
- [x] Kategoriler seçilen akışa göre grid olarak görünüyor
- [x] Kategori seçilip talep oluşturma formu açılabiliyor
- [x] Talep oluşturulabiliyor (başlık, açıklama, lokasyon, fotoğraf/video)
- [x] Taleplerim sayfasında oluşturulan talep görünüyor
- [x] Gelen teklifler görüntülenebiliyor
- [x] Teklif onaylanabiliyor
- [x] Randevu otomatik oluşuyor
- [x] Randevu detayı görüntülenebiliyor
- [x] İş tamamlandıktan sonra değerlendirme yapılabiliyor

### Acil Servis Akışı
- [x] "Acil Servis Çağır" CTA'sı ana ekranda görünür
- [ ] Kullanıcı konumu pin/GPS ile doğrulanır (Google Maps/Geolocator cihaz testi bekliyor)
- [ ] Acil talep varsayılan radius içinde uygun hizmet verenlere bildirilir (staging + FCM testi bekliyor)
- [x] Hizmet veren acil çağrıyı kabul edebilir veya teklif verebilir
- [ ] Kabul sonrası müşteri ve hizmet veren canlı konum/mesafe bilgisini görebilir (iki cihazla manuel test bekliyor)
- [ ] Hizmet veren "yola çıktı" durumuna geçtiğinde push notification gider (FCM/APNs manuel test bekliyor)

### Hizmet Veren Akışı (Happy Path)
- [x] Hizmet veren profili oluşturulabiliyor (kategori, deneyim, çalışma bölgesi)
- [x] Hizmet veren evrakları yüklenebiliyor ve admin onayına düşüyor
- [x] Başvuru sonrası hizmet veren `pending` durum ekranına yönlendiriliyor
- [x] Onay bekleyen hizmet veren teklif veremiyor ve public listelerde görünmüyor
- [x] Admin başvuruyu onaylayabiliyor, reddedebiliyor veya revizyon isteyebiliyor
- [x] Red/revizyon durumunda hizmet veren gerekçeyi görüp başvuruyu güncelleyebiliyor
- [x] Portfolyo eklenebiliyor
- [x] Ana sayfada kendi kategorisindeki açık talepler görünüyor
- [x] Acil çağrılar mesafe önceliğiyle görünüyor
- [x] Talep detayı görüntülenebiliyor
- [x] Teklif verilebiliyor (fiyat, açıklama, süre)
- [x] Teklifim sayfasında verilen teklifler görünüyor
- [ ] Randevu onaylandığında bildirim geliyor (FCM/APNs manuel test bekliyor)
- [x] Randevu detayı görüntülenebiliyor
- [x] İş durumu güncellenebiliyor (başladı/tamamlandı)

### Mesajlaşma
- [x] Sohbet başlatılabiliyor
- [ ] Mesajlar anlık geliyor (Realtime) (iki kullanıcıyla staging testi bekliyor)
- [x] Görsel gönderilebiliyor
- [x] Okundu bilgisi çalışıyor
- [x] Okunmamış mesaj sayısı gösteriliyor

### Bildirim
- [ ] Yeni mesajda push notification geliyor (FCM/APNs manuel test bekliyor)
- [ ] Yeni teklifte push notification geliyor (FCM/APNs manuel test bekliyor)
- [ ] Acil servis çağrısında uygun hizmet verenlere push notification gidiyor (FCM/APNs manuel test bekliyor)
- [ ] Teklif onaylandığında push notification geliyor (FCM/APNs manuel test bekliyor)
- [ ] Hizmet veren yola çıktığında müşteriye push notification geliyor (FCM/APNs manuel test bekliyor)
- [ ] Randevu hatırlatması geliyor (zamanlayıcı/cron akışı bekliyor)
- [x] Bildirim listesi sayfası var
- [x] Bildirime tıklanınca ilgili ekran açılıyor
- [ ] Uygulama kapalıyken bildirim geliyor (gerçek cihaz testi bekliyor)

### Ödeme (İyzico)
- [ ] Hizmet veren alt işletme (sub merchant) kaydı yapılabiliyor (repository/model var; Edge Function + sandbox test bekliyor)
- [ ] Müşteri kartla ödeme yapabiliyor (İyzico sandbox UI/3DS akışı bekliyor)
- [ ] 3D Secure doğrulama çalışıyor (İyzico sandbox callback testi bekliyor)
- [ ] Başarılı ödeme sonrası transaction kaydı oluşuyor (sandbox test bekliyor)
- [ ] İş tamamlanınca hizmet verene ödeme aktarılıyor (payout/split payment testi bekliyor)
- [ ] İade talebi oluşturulabiliyor (admin/customer akışı manuel test bekliyor)
- [x] Ödeme geçmişi görüntülenebiliyor

### Admin Panel
- [x] Admin girişi yapılabiliyor
- [x] Admin panel ayrı URL'de açılıyor (Next.js `admin-web`)
- [x] Admin olmayan kullanıcı web paneline erişemiyor
- [x] Dashboard istatistikleri görünüyor
- [x] Kullanıcı listesi görüntülenebiliyor
- [x] Bireysel/kurumsal kullanıcı ayrımıyla filtreleme yapılabiliyor
- [x] Hizmet veren onay mekanizması çalışıyor
- [x] Hizmet veren evrakları görüntülenip onay/red verilebiliyor
- [x] Talepler yönetilebiliyor
- [x] Kategoriler yönetilebiliyor
- [ ] Komisyon oranları kategori veya kullanıcı bazlı yönetilebiliyor (admin UI/DB kuralı manuel doğrulama bekliyor)
- [x] Ödeme işlemleri görüntülenebiliyor
- [x] İade talepleri yönetilebiliyor
- [ ] Dispute/itiraz talepleri yönetilebiliyor (ayrı dispute workflow doğrulaması bekliyor)
- [ ] Yorum/şikayet moderasyonu yapılabiliyor (moderasyon aksiyonu doğrulaması bekliyor)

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

### Son Otomatik Doğrulama
- [x] `flutter analyze` — 2026-06-20, hata yok
- [x] `flutter test` — 2026-06-20, 643 test geçti
- [x] `admin-web: npm run lint` — 2026-06-20, hata yok
- [x] `admin-web: npm run typecheck` — 2026-06-20, hata yok
- [x] `admin-web: npm run build` — 2026-06-20, production build başarılı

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
