# Teknik Servis Pazaryeri

Endüstriyel işletmeler, kurumsal müşteriler ve bireysel kullanıcılar ile teknik servis
sağlayıcılarını buluşturan hibrit teknik servis pazaryeri.

> Kaynak şartname: Müşteri tarafından gönderilen `docs/prd.pdf`.

## Teknoloji Stack'i

| Katman | Teknoloji |
|---|---|
| Mobile | Flutter (Riverpod state management) |
| Admin Web | Next.js (`admin-web`, `admin.domain.com` / `panel.domain.com`) |
| Backend (BaaS) | Supabase (Auth, DB, Realtime, Edge Functions) |
| Ödeme | İyzico Pazaryeri Çözümü (Marketplace) |
| Push Notification | Firebase Cloud Messaging |
| Arama | Supabase full-text search (MVP) → Meilisearch (ölçek) |
| Medya Storage | Cloudflare R2 |
| Harita | Google Maps + Geolocator |
| CI/CD | GitHub Actions + Fastlane |

## Roller

- **Bireysel Kullanıcı:** Ev, araç, yol yardım, elektronik, tesisat ve günlük teknik servis talebi oluşturur
- **Kurumsal Kullanıcı:** Fabrika, endüstriyel işletme ve ticari bakım/servis talebi oluşturur
- **Hizmet Veren (Provider):** Gelen taleplere teklif veren veya acil çağrılara yanıtlayan kişi/kurum
- **Admin:** Sistemi yöneten yetkili

## Modüller

1. **Auth:** Telefon OTP, e-posta, Google/Apple Sign-In, rol/tip seçimi, KVKK ve sözleşme onayları
2. **Bireysel/Kurumsal Kategori Yapısı:** Bireysel ve endüstriyel ana akışlar, dinamik kategori/alt kategori yönetimi
3. **Talep-Teklif Döngüsü:** Fotoğraf/video destekli talep oluşturma, teklif verme, onaylama, randevulaşma
4. **Acil Servis:** Yakındaki hizmet verene lokasyon bazlı hızlı çağrı, yol yardım/çekici senaryoları
5. **Ödeme:** İyzico pazaryeri ile escrow, 3D Secure, split payment ve dinamik komisyon
6. **Mesajlaşma:** Anlık güvenli mesajlaşma (Supabase Realtime)
7. **Harita/Konum:** Google Maps/Apple Maps, pin ile konum, mesafe hesabı ve canlı konum paylaşımı
8. **Değerlendirme:** İş sonrası puanlama ve yorum
9. **Admin Web Panel:** Kullanıcı, evrak/onay, kategori, talep, ödeme, iade, dispute ve komisyon yönetimi

## Hedeflenen Süre

Günlük 3-4 saat, haftada 5 gün çalışma ile **18-24 hafta** (90 iş günü).

## Dokümantasyon

| Dosya | İçerik |
|---|---|
| [00-prd-alignment.md](./00-prd-alignment.md) | Müşteri PRD'si ile proje dokümantasyonu uyum notları |
| [01-database-schema.md](./01-database-schema.md) | PostgreSQL veritabanı şeması |
| [02-rls-policies.md](./02-rls-policies.md) | Row Level Security politikaları |
| [03-project-structure.md](./03-project-structure.md) | Flutter proje dizin yapısı |
| [04-setup-guide.md](./04-setup-guide.md) | Kurulum ve yapılandırma rehberi |
| [06-mvp-requirements.md](./06-mvp-requirements.md) | MVP gereksinimleri ve doğrulama |
| [07-edge-functions.md](./07-edge-functions.md) | Supabase Edge Functions |
| [08-api-specifications.md](./08-api-specifications.md) | Servis katmanı API spesifikasyonları |
| [18-app-improvements-manual-test-scenarios.md](./18-app-improvements-manual-test-scenarios.md) | Mobil uygulama manuel regresyon senaryoları |
| [36-shorebird-release-patch-guide.md](./36-shorebird-release-patch-guide.md) | Shorebird Android release, patch, staging ve rollback rehberi |
| [37-admin-panel-user-guide.md](./37-admin-panel-user-guide.md) | Servio admin paneli müşteri kullanım ve operasyon kılavuzu |
| [account-deletion.html](./account-deletion.html) | Kullanıcı hesabı silme bilgilendirme sayfası |
| [prd.pdf](./prd.pdf) | Müşteri tarafından gönderilen teknik ve fonksiyonel şartname |
| [Servio Puan Sistemi SRV.docx](<./Servio Puan Sistemi SRV.docx>) | SRV puan sistemi müşteri gereksinimleri |

## MVP Akışı

```
Kayıt (OTP/E-posta/Social) → KVKK/Sözleşme Onayı → Rol/Tip Seçimi → Profil Oluşturma
                                                          ↓
        Bireysel/Kurumsal: Kategori Seç → Talep veya Acil Çağrı Oluştur → Teklifleri Gör
        Hizmet Veren: Uygun talepleri/acil çağrıları gör → Teklif ver veya çağrıyı kabul et
                                                          ↓
        Escrow ödeme → Randevu/servis süreci → Mesajlaşma/Konum → Tamamlama → Değerlendirme
```
