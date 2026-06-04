# Gün Gün Geliştirme Planı

Günlük 3-4 saat, haftada 5 gün çalışma ile **18-24 hafta** (90 iş günü).

---

## FAZ 0: KURULUM (1-2 Hafta — 10 gün)

| Gün | Görev | Süre |
|---|---|---|
| 1 | Flutter projesi oluştur, GitHub repo, Supabase projesi aç, Cloudflare R2 bucket oluştur, Firebase projesi oluştur | 3h |
| 2 | Supabase schema (tüm tablolar), migration, RLS policy'lerini yaz | 3h |
| 3 | Flutter'a supabase_flutter, firebase_messaging, riverpod, go_router, freezed paketlerini ekle, klasör yapısını kur | 3h |
| 4 | Auth service: Telefon doğrulama (SMS OTP), e-posta ve social auth temel akışı | 3h |
| 5 | Login screen + OTP verify screen + KVKK/Sözleşme + Role/Type select screen UI | 3h |
| 6 | Auth provider (Riverpod), auth state yönetimi, go_router entegrasyonu | 3h |
| 7 | Profil oluşturma (bireysel, kurumsal, hizmet veren formları), R2 signed upload ile avatar yükleme | 3h |
| 8 | RLS policy testleri, auth flow uçtan uca test | 3h |
| 9 | Tampon gün (gecikme/bug) | 3h |
| 10 | Tampon gün | 3h |

### FAZ 0 Çıktıları
- [x] Flutter projesi çalışıyor
- [x] Supabase bağlantısı kuruldu
- [x] SMS OTP/e-posta/social auth temel akışı çalışıyor
- [x] KVKK ve sözleşme onayı kayıt akışında alınıyor
- [x] Rol/tip seçimi (bireysel/kurumsal/hizmet veren) yapılabiliyor
- [x] Profil oluşturma ve avatar yükleme çalışıyor
- [x] RLS policy'leri aktif ve test edildi

---

## FAZ 1: TEMEL İSKELET (2-3 Hafta — 10 gün)

| Gün | Görev | Süre |
|---|---|---|
| 11 | Kategori modeli + bireysel/endüstriyel seed data, category_service | 3h |
| 12 | Ana sayfa: bireysel/kurumsal ayrımı, kategori grid view, arama çubuğu | 3h |
| 13 | Hizmet veren profil sayfası: detaylar, portfolyo, yorumlar sekmesi | 3h |
| 14 | Hizmet veren profil düzenleme: form, kategori seçimi, çalışma bölgeleri | 3h |
| 15 | Portfolyo ekleme/düzenleme: R2 fotoğraf upload (multi-pick), sıralama | 3h |
| 16 | Müşteri profil sayfası: bilgiler, geçmiş talepler özeti | 3h |
| 17 | Bottom navigation + rol bazlı yönlendirme tamamlama | 3h |
| 18 | Tampon gün | 3h |
| 19 | Tampon gün | 3h |
| 20 | FAZ 1 test ve review | 3h |

### FAZ 1 Çıktıları
- [x] Bireysel/kurumsal kategori akışları listeleniyor
- [x] Hizmet veren profili görüntülenebiliyor
- [x] Portfolyo eklenip düzenlenebiliyor
- [x] Rol bazlı navigasyon çalışıyor

---

## FAZ 2: TALEP — TEKLIF — ÖDEME DÖNGÜSÜ (4-5 Hafta — 20 gün)

| Gün | Görev | Süre |
|---|---|---|
| 21 | Talep oluşturma formu: kategori, başlık, açıklama, lokasyon picker, fotoğraf/video, tarih | 3h |
| 22 | Google Maps/Geolocator entegrasyonu, pin ile adres seçimi ve mesafe hesabı | 3h |
| 23 | job_service: oluşturma, listeleme, filtreleme (status bazlı) | 3h |
| 24 | Müşteri: Taleplerim sayfası (aktif/geçmiş tab), talep detay | 3h |
| 25 | Hizmet veren: Açık talepler listesi (lokasyon + kategori + bireysel/kurumsal filtresi otomatik) | 3h |
| 26 | Hizmet veren: Talep detay + Teklif verme formu (fiyat, açıklama, süre) | 3h |
| 27 | offer_service: oluşturma, listeleme, durum güncelleme | 3h |
| 28 | Müşteri: Gelen teklifler listesi, teklif detay | 3h |
| 29 | Teklif onaylama/reddetme akışı — state machine (pending → accepted → appointment created) | 3h |
| 30 | Randevu oluşturma: teklif onayı → otomatik appointment, takvim seçimi | 3h |
| 31 | Randevu listeleme: her iki rol için yaklaşan/geçmiş randevular | 3h |
| 32 | Randevu durum güncelleme: işe başladı/tamamlandı/iptal | 3h |
| 33 | İptal akışları: müşteri iptal, hizmet veren iptal, kurallar | 3h |
| 34 | İyzico alt işletme ve hizmet veren evrak/onboarding kaydı: provider_sub_merchants + provider_documents + Edge Function | 3h |
| 35 | Ödeme sayfası: kart bilgileri formu, 3D Secure WebView, ödeme sonuç ekranı | 3h |
| 36 | İyzico Edge Functions: ödeme oluşturma, 3DS callback, hizmet verene aktarım, iade | 3h |
| 37 | Teklif onayı → ödeme zorunluluğu: randevu öncesi ödeme akışı, transaction kaydı | 3h |
| 38 | Tampon gün | 3h |
| 39 | FAZ 2 test (tüm durum geçişleri + ödeme uçtan uca) | 3h |

### Job Status State Machine

```
pending ──→ offered ──→ accepted ──→ in_progress ──→ completed
   │                      │                │
   └────→ cancelled ←─────┘                │
   └────────────────────────────────────────┘
```

### FAZ 2 Çıktıları
- [x] Talep oluşturulabiliyor (kategori, lokasyon, fotoğraf/video)
- [x] Hizmet veren talepleri görebiliyor
- [x] Teklif verilebiliyor
- [x] Müşteri teklifi onaylayabiliyor
- [x] Randevu otomatik oluşuyor
- [x] Randevu durumu güncellenebiliyor
- [x] İptal akışları çalışıyor
- [x] Hizmet veren alt işletme ve evrak/onboarding kaydı yapılabiliyor
- [x] Kartla ödeme + 3D Secure çalışıyor
- [x] İş tamamlanınca hizmet verene ödeme aktarılıyor

---

## FAZ 3: MESAJLAŞMA & BILDIRIM (2-3 Hafta — 11 gün)

| Gün | Görev | Süre |
|---|---|---|
| 40 | conversations + messages tabloları, RLS policy'leri, message_service | 3h |
| 41 | Sohbet listesi: son mesaj önizleme, okunmamış sayısı, online göstergesi | 3h |
| 42 | Sohbet ekranı: mesaj baloncukları, R2 görsel paylaşım, otomatik scroll | 3h |
| 43 | Supabase Realtime stream entegrasyonu — anlık mesaj akışı | 3h |
| 44 | Yazıyor göstergesi (broadcast), okundu bilgisi, online/offline (presence) | 3h |
| 45 | Firebase Cloud Messaging kurulumu: iOS (APNs) + Android (FCM) | 3h |
| 46 | notification_service: token kaydı, Supabase Edge Function — yeni mesaj/teklif/acil çağrı push gönder | 3h |
| 47 | Bildirim listesi sayfası, badge sayacı, tıklanınca ilgili ekrana yönlendirme | 3h |
| 48 | Edge case: uygulama kapalıyken bildirim, background handler, bildirim izni | 3h |
| 49 | Tampon gün | 3h |
| 50 | FAZ 3 test (mesajlaşma + push uçtan uca) | 3h |

### FAZ 3 Çıktıları
- [x] Anlık mesajlaşma çalışıyor
- [x] Mesaj okundu bilgisi geliyor
- [x] Görsel paylaşılabiliyor
- [x] Push notification her iki tarafa gidiyor
- [x] Uygulama kapalıyken bildirim geliyor

---

## FAZ 4: ARAMA, DEGERLENDIRME, PORTFOLYO (3-4 Hafta — 12 gün)

| Gün | Görev | Süre |
|---|---|---|
| 51 | Gelişmiş arama sayfası: kategori, lokasyon (il/ilçe), fiyat aralığı, puan filtresi | 3h |
| 52 | PostgreSQL full-text search sorguları + Supabase'de optimize | 3h |
| 53 | Hizmet veren listesi: kart tasarımı, puan, iş sayısı, "müsait" rozeti | 3h |
| 54 | Sıralama seçenekleri: puana göre, iş sayısına göre, yakınlığa göre | 3h |
| 55 | Değerlendirme formu: yıldız + yorum, iş tamamlandıktan sonra tetikleme | 3h |
| 56 | review_service: oluşturma, ortalama hesaplama, provider profilinde gösterim | 3h |
| 57 | Hizmet veren profilinde yorumlar listesi, cevap yazma özelliği | 3h |
| 58 | Portfolyo geliştirme: detay sayfası, full-screen galeri, kategori etiketleri | 3h |
| 59 | Müşteri: "Favori ustalarım" — bookmark özelliği | 3h |
| 60 | Acil servis talebi: yakın sağlayıcı bulma, 5 km radius, hızlı kabul/teklif akışı | 3h |
| 61 | Tampon gün | 3h |
| 62 | FAZ 4 test | 3h |

### FAZ 4 Çıktıları
- [x] Gelişmiş arama çalışıyor
- [x] Full-text search aktif
- [x] Değerlendirme yapılabiliyor
- [x] Portfolyo detay sayfası var
- [x] Favori hizmet veren eklenebiliyor
- [x] Acil talep oluşturulabiliyor ve yakındaki hizmet verenlere bildirim gidiyor

---

## FAZ 5: ADMIN PANEL (3-4 Hafta — 13 gün)

| Gün | Görev | Süre |
|---|---|---|
| 63 | Admin panel iskeleti: Flutter web build, admin guard, basit dashboard layout | 3h |
| 64 | Dashboard: toplam kullanıcı, talep, teklif, randevu, ödeme istatistik kartları | 3h |
| 65 | Dashboard: çizgi grafik (günlük talep sayısı), pasta grafik (kategori dağılımı) | 3h |
| 66 | Kullanıcı yönetimi: listeleme, filtreleme, detay sayfası, hesap dondurma | 3h |
| 67 | Hizmet veren onay mekanizması: başvuru listesi, evrak inceleme, onay/red | 3h |
| 68 | Talep yönetimi: tüm talepler listesi, filtreleme, müdahale araçları | 3h |
| 69 | Teklif yönetimi: şüpheli teklif tespiti, manuel müdahale | 3h |
| 70 | Ödeme yönetimi: işlem listesi, manuel aktarım, iade onay/red, escrow durum takibi | 3h |
| 71 | Dispute ve değerlendirme moderasyonu: itiraz yönetimi, uygunsuz yorum silme | 3h |
| 72 | Kategori yönetimi: CRUD, sıralama, ikon atama, alt kategori | 3h |
| 73 | Komisyon raporlaması: aylık/katagori bazlı gelir, CSV export | 3h |
| 74 | Sistem ayarları: kategori/kullanıcı bazlı komisyon oranı, bildirim şablonları, acil servis ücreti | 3h |
| 75 | Tampon gün | 3h |
| 76 | FAZ 5 test | 3h |

### FAZ 5 Çıktıları
- [x] Admin paneli Flutter Web olarak çalışıyor
- [x] Dashboard istatistikleri görüntüleniyor
- [x] Kullanıcı/hizmet veren yönetimi yapılabiliyor
- [x] Kategori CRUD çalışıyor
- [x] Dispute ve dinamik komisyon yönetimi yapılabiliyor
- [x] Raporlama ve CSV export var

---

## FAZ 6: ENTEGRASYON, TEST, HATA AYIKLAMA (2-3 Hafta — 9 gün)

| Gün | Görev | Süre |
|---|---|---|
| 77 | Tüm akışların uçtan uca testi (bireysel/kurumsal happy path + acil servis + ödeme) | 3h |
| 78 | Edge case testleri: internet kesintisi, token expire, hızlı çift tıklama | 3h |
| 79 | Supabase RLS policy'lerinin penetrasyon testi | 3h |
| 80 | Performans: lazy loading, pagination, resim cache, memory leak kontrolü | 3h |
| 81 | Gerçek Android cihaz testi (farklı ekran boyutları) | 3h |
| 82 | Gerçek iOS cihaz testi | 3h |
| 83 | Bildirim testi: arka planda, uygulama kapalıyken, teklif/acil çağrı/yola çıktı senaryoları | 3h |
| 84 | Ödeme testi: sandbox kartlar, 3DS, iade, transfer, edge case'ler | 3h |
| 85 | Tampon gün (genel bug fix) | 3h |

### FAZ 6 Çıktıları
- [x] Happy path testleri başarılı
- [x] Edge case'ler ele alındı
- [x] RLS penetration testi temiz
- [x] Performans optimizasyonu yapıldı
- [x] Android + iOS cihaz testleri tamam
- [x] Müşteri UAT bulguları kapatıldı

---

## FAZ 7: UI/UX PARLATMA VE YAYINA HAZIRLIK (2-3 Hafta — 10 gün)

| Gün | Görev | Süre |
|---|---|---|
| 86 | Loading/empty/error state'leri tüm ekranlara ekle | 3h |
| 87 | Animasyonlar: sayfa geçişleri, liste animasyonları, buton feedback | 3h |
| 88 | App icon + splash screen | 3h |
| 89 | Onboarding flow (3 adım tanıtım) | 3h |
| 90 | Tema: renk paleti, font, tutarlı spacing uygula | 3h |
| 91 | Responsive düzeltmeleri (tablet desteği) | 3h |
| 92 | Google Play Store hazırlık: ekran görüntüleri, açıklama, gizlilik politikası, hesap/ücret kontrolü | 3h |
| 93 | Apple App Store hazırlık: ekran görüntüleri, açıklama, gizlilik politikası, hesap/APNs kontrolü | 3h |
| 94 | Beta/UAT paketi, müşteri kabul testi, kritik bug fix | 3h |
| 95 | Yayına alma: Google Play internal testing + TestFlight, mağaza rejection düzeltme süreci | 3h |

### FAZ 7 Çıktıları
- [x] Tüm ekranlarda loading/empty/error state'leri var
- [x] Animasyonlar ve geçişler akıcı
- [x] App icon ve splash screen hazır
- [x] Onboarding flow tamam
- [x] Tema tutarlı
- [x] Store listing'leri hazır
- [x] Beta/UAT sürümü müşteriye sunuldu ve kabul notları kapatıldı
- [x] Internal testing + TestFlight'te

---

## Her Günlük Çalışma Rutini

```
İlk 30 dk:    Bugün ne yapacağını Claude Code'a prompt olarak yaz
              (şema, servis fonksiyonu, UI ekranı — net tarif et)

2-2.5 saat:   Claude Code ile kod üret
              - Tablo/RLS → Supabase SQL Editor'a yapıştır
              - Servis/Provider → Flutter projesine ekle
              - UI → Ekranı oluştur, çalıştır, gör

Son 30 dk:    Üretilen kodu review et, çalıştır, test et
              Çalışan kodu commit'le
              Yarının planını not al
```

---

## Faz Başına Süre Özeti

| Faz | Açıklama | Gün | Toplam Saat |
|---|---|---|---|
| 0 | Kurulum | 10 | 30 |
| 1 | Temel İskelet | 10 | 30 |
| 2 | Talep-Teklif-Ödeme Döngüsü | 20 | 60 |
| 3 | Mesajlaşma & Bildirim | 11 | 33 |
| 4 | Arama, Değerlendirme, Portfolyo | 12 | 36 |
| 5 | Admin Panel | 13 | 39 |
| 6 | Entegrasyon, Test, Hata Ayıklama | 9 | 27 |
| 7 | UI/UX Parlatma ve Yayına Hazırlık | 10 | 30 |
| **Toplam** | | **95** | **285** |
