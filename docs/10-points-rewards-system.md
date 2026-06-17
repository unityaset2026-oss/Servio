# Puan & Ödül Sistemi (Points & Rewards)

> Durum: **Taslak** | Son güncelleme: 2026-06-16

---

## Genel Bakış

Servio'da hem müşterilerin hem hizmet verenlerin platforma bağlılığını artırmak için çift taraflı puan-ödül sistemi. Tamamlanan her işten iki taraf da puan kazanır. Müşteri indirim olarak kullanır, hizmet veren komisyon avantajı elde eder.

---

## Ekonomik Model

- **1 puan = 1 TL**
- Müşteri kazanım oranı: **%5** (iş tutarı üzerinden)
- Hizmet veren kazanım oranı: **%3** (iş tutarı üzerinden)

### Örnek hesaplama (500 TL iş)

| Kalem | Tutar |
|---|---|
| İş tutarı | 500 TL |
| Platform komisyonu (%15) | 75 TL |
| Müşteriye puan (%5) | 25 puan |
| Hizmet verene puan (%3) | 15 puan |
| Platform net karı | 35 TL |

---

## Kullanım Kuralları

### Müşteri (indirim)

- Puanlar sonraki işte indirim olarak kullanılır
- Maksimum indirim: **iş tutarının %30'una kadar**
- Örnek: 800 TL'lik işte en fazla 240 puan indirim

### Hizmet veren (komisyon avantajı)

- Her **200 puan** = 1 işlik **%1 komisyon indirimi**
- Maksimum toplam indirim: **%5** (1000 puan ile %10 komisyona kadar)
- İndirim otomatik uygulanır, ustanın aksiyon alması gerekmez
- Komisyon %15'ten düşer, taban %10'dur

| Puan aralığı | Komisyon oranı |
|---|---|
| 0 - 199 | %15 (standart) |
| 200 - 399 | %14 |
| 400 - 599 | %13 |
| 600 - 799 | %12 |
| 800 - 999 | %11 |
| 1000+ | %10 (taban) |

---

## Kural Tanımları

| Kural | Değer |
|---|---|
| Son kullanma süresi | 12 ay |
| Puan transferi | Yok (kullanıcılar arası transfer yapılamaz) |
| Manuel puan ekleme/çıkarma | Admin panelinden yapılabilir (sebep zorunlu) |
| Puan geçmişi | Kullanıcıya gösterilir |
| İptal/iade durumu | İş iptalinde kazanılan puanlar geri alınır |
| Seviye sistemi | Düz sistem, tier/kademe yok |

---

## İş Akışı

```
İş tamamlandı (appointment → completed)
         │
         ├─→ Müşteri: iş_tutarı × 0.05 puan kazanır (son kullanma: +12 ay)
         └─→ Usta:   iş_tutarı × 0.03 puan kazanır (son kullanma: +12 ay)

Müşteri yeni iş oluştururken:
  "Puan Kullan" → max %30 indirim → puanlar harcama kaydına dönüşür

Usta yeni iş aldığında:
  Sistem bakar → mevcut puanına göre komisyon indirimi → transaction'a yansır

İptal/İade:
  kazanılan puanlar refunded kaydı ile geri alınır
  kullanıldıysa bakiye eksiye düşebilir
```

---

## Veritabanı Tabloları

### `user_points` — Puan hareketleri

| Kolon | Tip | Zorunlu | Açıklama |
|---|---|---|---|
| `id` | `uuid` | PK | |
| `user_id` | `uuid` | FK → profiles | Puan sahibi |
| `job_id` | `uuid` | FK → jobs (nullable) | İlişkili iş |
| `transaction_id` | `uuid` | FK → transactions (nullable) | İlişkili ödeme |
| `type` | `point_transaction_type` | Evet | `earned`, `spent`, `expired`, `refunded`, `manual_add`, `manual_remove` |
| `amount` | `integer` | Evet | Pozitif=kazanç, Negatif=harcama |
| `reason` | `text` | Evet | Açıklama |
| `expires_at` | `timestamptz` | Nullable | Son kullanma (sadece `earned` tipi için) |
| `created_by` | `uuid` | Nullable | Manuel işlemlerde admin ID |
| `created_at` | `timestamptz` | Evet | |

### `user_point_balances` — Güncel bakiye

| Kolon | Tip | Açıklama |
|---|---|---|
| `user_id` | `uuid` PK, FK → profiles | |
| `total_earned` | `integer` | Toplam kazanılan |
| `total_spent` | `integer` | Toplam harcanan |
| `current_balance` | `integer` | Kullanılabilir bakiye |
| `expiring_next_month` | `integer` | Gelecek ay dolacak puan |
| `updated_at` | `timestamptz` | |

---

## UI/UX Gereksinimleri

### Müşteri

- Profil sayfasında puan bakiyesi widget'ı
- Puan geçmişi sayfası (kazanılan, harcanan, süresi dolan)
- İş oluşturma ekranında "Puan Kullan" seçeneği
- "Yakında süresi dolacak puanların var" bildirimi

### Hizmet veren

- Panel/profil sayfasında puan bakiyesi ve mevcut komisyon oranı
- Puan geçmişi sayfası
- "X puan daha kazan, komisyonun %Y'ye düşsün" motivasyon mesajı

### Admin paneli

- Kullanıcı bazında puan bakiyesi görüntüleme ve arama
- Manuel puan ekleme/çıkarma (sebep zorunlu, loglanır)
- Puan ekonomisi raporu (dağıtılan, kullanılan, süresi dolan, maliyet)

---

## Backend Gereksinimleri

| İşlev | Tetikleyici | Tip |
|---|---|---|
| Puan ekleme | `appointments.status → completed` | DB Trigger / Edge Function |
| Puan kullanma (müşteri) | İş oluşturma / ödeme | Edge Function |
| Komisyon indirimi (usta) | `transactions` insert | Edge Function |
| Puan süre sonu | Zamanlanmış görev (günlük) | Cron Edge Function |
| Puan iptal | İade/iptal callback | Edge Function |

---

## Açık Sorular

1. **Hoş geldin bonusu:** Yeni kullanıcılara 50-100 puan hediye edilsin mi?
2. **Değerlendirme bonusu:** Değerlendirme yazana +5 puan verilsin mi?
3. **MVP zamanlaması:** Bu özellik mevcut sprint'te mi yoksa ayrı faz olarak mı?
4. **Puan adı:** "Puan" yeterli mi yoksa "ServioPuan" gibi özel bir isim mi?

---

## Karar Geçmişi

| Tarih | Konu | Karar |
|---|---|---|
| 2026-06-16 | Hedef kitle | Çift taraflı (müşteri + hizmet veren) |
| 2026-06-16 | Kazanım mekaniği | Tamamlanan iş başına |
| 2026-06-16 | Ödül tipi | Müşteri indirim, usta komisyon avantajı |
| 2026-06-16 | Seviye sistemi | Düz sistem, tier yok |
| 2026-06-16 | Puan değeri | 1 puan = 1 TL |
| 2026-06-16 | Son kullanma | 12 ay |
| 2026-06-16 | Puan transferi | Yok |
