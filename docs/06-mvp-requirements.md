# MVP Gereksinimleri ve Doğrulama

## MVP Tanımı

Kullanıcıların telefon numarası ile kayıt olup hizmet talebi oluşturabildiği, hizmet verenlerin teklif verip randevulaşabildiği, anlık mesajlaşma ve push notification içeren minimum çalışan ürün.

---

## MVP Kapsamı

### Dahil
- Telefon numarası ile kayıt/giriş (SMS OTP)
- Müşteri ve Hizmet Veren rol seçimi
- Profil oluşturma ve düzenleme
- Kategori listesi (15 teknik servis kategorisi)
- Talep oluşturma (kategori, başlık, açıklama, lokasyon, fotoğraf)
- Teklif verme ve onaylama/reddetme
- Randevu oluşturma ve durum takibi
- **İyzico ile ödeme (kart + 3D Secure, %15 komisyon)**
- Anlık mesajlaşma (text + görsel)
- Push notification (yeni mesaj, teklif, randevu)
- Değerlendirme (yıldız + yorum)
- Basit arama (kategori + lokasyon)
- Admin web panel (istatistikler, kullanıcı yönetimi, hizmet veren onayı, ödeme/iade takibi)

### Hariç (MVP Sonrası)
- Canlı konum takibi
- Gelişmiş filtreleme ve sıralama
- Çoklu dil desteği
- Abonelik/üyelik paketleri

---

## MVP Doğrulama Kontrol Listesi

### Auth Akışı
- [ ] Telefon numarası girilebiliyor
- [ ] SMS OTP kodu geliyor ve doğrulanabiliyor
- [ ] Rol seçimi yapılabiliyor (Müşteri / Hizmet Veren)
- [ ] Profil oluşturma formu rolüne göre gösteriliyor
- [ ] Avatar yüklenebiliyor
- [ ] Çıkış yapılabiliyor
- [ ] Oturum kalıcı (uygulama kapatılıp açılsa da)

### Müşteri Akışı (Happy Path)
- [ ] Kategoriler ana sayfada grid olarak görünüyor
- [ ] Kategori seçilip talep oluşturma formu açılabiliyor
- [ ] Talep oluşturulabiliyor (başlık, açıklama, lokasyon, fotoğraf)
- [ ] Taleplerim sayfasında oluşturulan talep görünüyor
- [ ] Gelen teklifler görüntülenebiliyor
- [ ] Teklif onaylanabiliyor
- [ ] Randevu otomatik oluşuyor
- [ ] Randevu detayı görüntülenebiliyor
- [ ] İş tamamlandıktan sonra değerlendirme yapılabiliyor

### Hizmet Veren Akışı (Happy Path)
- [ ] Hizmet veren profili oluşturulabiliyor (kategori, deneyim, çalışma bölgesi)
- [ ] Portfolyo eklenebiliyor
- [ ] Ana sayfada kendi kategorisindeki açık talepler görünüyor
- [ ] Talep detayı görüntülenebiliyor
- [ ] Teklif verilebiliyor (fiyat, açıklama, süre)
- [ ] Teklifim sayfasında verilen teklifler görünüyor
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
- [ ] Teklif onaylandığında push notification geliyor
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
- [ ] Hizmet veren onay mekanizması çalışıyor
- [ ] Talepler yönetilebiliyor
- [ ] Kategoriler yönetilebiliyor
- [ ] Ödeme işlemleri görüntülenebiliyor
- [ ] İade talepleri yönetilebiliyor
- [ ] Yorum/şikayet moderasyonu yapılabiliyor

---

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
2. **Kategori seç** → Talep oluştur (lokasyon + fotoğraf)
3. **Hizmet veren talebi gör** → Teklif ver
4. **Müşteri teklifi onayla** → Randevu oluşsun
5. **Anlık mesajlaşma** çalışsın
6. **İş tamamlanınca** ödeme hizmet verene aktarılsın, değerlendirme yapılabilsin
7. **Push notification** her iki tarafa gelsin
8. **Admin web panelden** kullanıcı, talep, ödeme/iade ve moderasyon yönetilebilsin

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
