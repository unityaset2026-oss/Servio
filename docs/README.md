# Teknik Servis Pazaryeri

Hizmet arayanlar ile hizmet veren profesyonelleri buluşturan cross-platform (Flutter) mobil uygulama.

## Teknoloji Stack'i

| Katman | Teknoloji |
|---|---|
| Mobile | Flutter (Riverpod state management) |
| Admin Web | Flutter Web (`admin.domain.com` / `panel.domain.com`) |
| Backend (BaaS) | Supabase (Auth, DB, Realtime, Edge Functions) |
| Ödeme | İyzico Pazaryeri Çözümü (Marketplace) |
| Push Notification | Firebase Cloud Messaging |
| Arama | Supabase full-text search (MVP) → Meilisearch (ölçek) |
| Medya Storage | Cloudflare R2 |
| Harita | Google Maps + Geolocator |
| CI/CD | GitHub Actions + Fastlane |

## Roller

- **Müşteri (Customer):** Hizmet talep eden kullanıcı
- **Hizmet Veren (Provider):** Teknik servis hizmeti sunan profesyonel
- **Admin:** Sistemi yöneten yetkili

## Modüller

1. **Auth:** Telefon numarası ile kayıt/giriş (SMS OTP), rol seçimi
2. **Talep-Teklif Döngüsü:** İş talebi oluşturma, teklif verme, onaylama, randevulaşma
3. **Ödeme:** İyzico pazaryeri ile tahsilat ve hizmet verene otomatik aktarım (%15 komisyon)
4. **Mesajlaşma:** Anlık mesajlaşma (Supabase Realtime)
5. **Arama & Keşif:** Kategori, lokasyon, puan bazlı hizmet veren arama
6. **Değerlendirme:** İş sonrası puanlama ve yorum
7. **Admin Web Panel:** Kullanıcı, hizmet veren, talep, kategori, ödeme, iade ve moderasyon yönetimi

## Hedeflenen Süre

Günlük 3-4 saat, haftada 5 gün çalışma ile **18-24 hafta** (90 iş günü).

## Dokümantasyon

| Dosya | İçerik |
|---|---|
| [01-database-schema.md](./01-database-schema.md) | PostgreSQL veritabanı şeması |
| [02-rls-policies.md](./02-rls-policies.md) | Row Level Security politikaları |
| [03-project-structure.md](./03-project-structure.md) | Flutter proje dizin yapısı |
| [04-setup-guide.md](./04-setup-guide.md) | Kurulum ve yapılandırma rehberi |
| [05-development-plan.md](./05-development-plan.md) | Gün gün geliştirme planı (7 faz) |
| [06-mvp-requirements.md](./06-mvp-requirements.md) | MVP gereksinimleri ve doğrulama |
| [07-edge-functions.md](./07-edge-functions.md) | Supabase Edge Functions |
| [08-api-specifications.md](./08-api-specifications.md) | Servis katmanı API spesifikasyonları |
| [09-iyzico-payment.md](./09-iyzico-payment.md) | İyzico pazaryeri ödeme entegrasyonu |

## MVP Akışı

```
Kayıt (Telefon OTP) → Rol Seçimi → Profil Oluşturma
                                       ↓
            Müşteri: Kategori Seç → Talep Oluştur → Teklifleri Gör → Onayla → Randevu
            Hizmet Veren: Talepleri Gör → Teklif Ver → Randevuyu Gör → İşi Tamamla
                                       ↓
            Mesajlaşma (her iki taraf) → Değerlendirme → Push Notification
```
