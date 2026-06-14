# Reusable Component Audit Plan

Bu dokuman, Servio tasarim sistemini ve mevcut kod tabanini inceleyerek
hangi component'lerin ortaklasmasi gerektigini tespit etmek icin hazirlandi.
Hedef, gereksiz tekrarları azaltmak, ortak UI dilini korumak ve fazla soyutlama
uretmadan saglam bir component yapisi kurmaktir.

## Amaç

- Mevcut projedeki tekrar eden UI parcalarini bulmak
- Figma tasarimindaki tekrar eden desenlerle kodu eslestirmek
- Gercekten reusable olan component'leri ayristirmak
- Tek kullanımlık ekran parcalarını ayri tutmak
- Ortak component yapisini kararli ve sinirli sekilde kurmak

## Kapsam

Bu calisma iki kaynagi birlikte inceleyecek:

1. **Mevcut proje kodu**
   - `lib/shared/widgets`
   - `lib/core/theme`
   - feature klasorlerindeki UI widget'lar
   - form, card, chip, dialog, sheet, empty state, list item, section header

2. **Figma tasarimi**
   - ekranlar
   - component varyantlari
   - tekrar eden layout bloklari
   - durumlar: empty, loading, error, selected, disabled, success, warning

## Beklenen Cikti

Calismanin sonunda su ciktilar hazir olacak:

- reusable component envanteri
- mevcut tekrarlarin listesi
- ortaklasmasi gereken widget'lar
- feature-spesifik kalmasi gereken widget'lar
- olusturulmasi gereken yeni shared component'ler
- tasarim token / primitive ozetleri
- uygulama sirasi

---

## Inceleme Yontemi

### 1. Kod taramasi

Once projedeki mevcut widget'lar taranacak.

Bakilacak alanlar:

- ortak buton stilleri
- input ve form alanlari
- status chip / badge yapisi
- card yapilari
- section header / title row
- list item / tile yapilari
- empty state ekranlari
- loading ve skeleton state'leri
- modal / dialog / bottom sheet yapilari
- app shell, top bar, sidebar, navigation

### 2. Figma taramasi

Figma'daki component ve ekranlar taranacak.

Bakilacak alanlar:

- birden fazla ekranda tekrar eden bloklar
- ayni ama ufak farkli varyantlar
- mobil ve web arasinda ortak kalabilecek yuzeyler
- sadece belli bir feature'a ait ekran ozelleri

### 3. Eslestirme

Kod ve tasarim birlikte eslestirilecek.

Sorulacak sorular:

- Bu parca en az iki yerde tekrar ediyor mu?
- Bu fark varyant olarak mi, yoksa tamamen farkli component olarak mi kalmali?
- Bu component feature seviyesinde mi kalmali, shared'e mi cikarilmali?
- Figma'da bunun future varyantlari var mi?
- Bu component'i genellemek koda fayda mi saglar, yoksa karmaşa mi uretir?

---

## Karar Kriterleri

Bir parcanin reusable component olmasi icin su sartlardan en az birkaçı
gercekten saglanmali:

- En az iki farkli feature'da tekrar ediyor
- Ayni yerin farkli durumlari var
- Stil ve davranis acisindan stabil
- Data modeli feature bazli degil, genel bir UI primitive'e uyuyor
- Varyantlari kontrol altina alinabiliyor

Reusable olmamasi gereken durumlar:

- Tek ekrana ozgu davranis var
- Icerik yapisi feature'a bagimli
- Component fazla parametre ile sisiyorsa
- Soyutlama yuzunden okunabilirlik dusuyorsa

---

## Kategori Yapisi

Inceleme sonunda component'ler su gruplara ayrilacak:

### 1. Shared Primitive

Basit ve cok temel component'ler.

Ornek:

- text button wrapper
- status chip
- section header
- icon row
- empty state block
- avatar / image wrapper
- surface card

### 2. Shared Composite

Birden fazla primitive'i birlestiren ama hala genel kalan component'ler.

Ornek:

- auth form section
- profile summary header
- list tile with trailing action
- metrics card
- detail info row

### 3. Feature-Specific

Sadece belirli bir feature icin anlamli olan component'ler.

Ornek:

- provider document card
- job media picker block
- appointment status timeline
- refund review action panel

### 4. One-off

Tek bir ekranda kalan, genellemeye degmeyen component'ler.

---

## Cikti Formati

Inceleme sonunda bir tablo cikacak:

| Component | Durum | Neden | Hedef klasor | Oncelik |
|---|---|---|---|---|
| SectionHeader | Shared primitive | Birden fazla ekranda tekrar ediyor | `lib/shared/widgets` | High |
| ProviderDocumentCard | Feature-specific | Belge akışına bagli | `lib/features/profile/...` | Medium |

Her component icin su bilgiler yazilacak:

- mevcut kullanım yerleri
- Figma referansı
- tekrar sayisi
- onerilen klasor
- API yuzeyi
- test ihtiyaci

---

## Uygulama Sirasi

### Adim 1: Kod envanteri cikart

Repo icinde tekrar eden widget'lar bulunur.

Yapilacaklar:

- existing shared widgets listesi
- feature bazli tekrarlar
- UI primitive adaylari

### Adim 2: Figma component haritasi cikart

Figma'da tekrar eden desenler listelenir.

Yapilacaklar:

- ekran bazli component listesi
- varyant ve durumlar
- layout tekrarları

### Adim 3: Eslesme tablosu olustur

Kod ve tasarim birebir karsilastirilir.

Yapilacaklar:

- hangi component ortaklasacak
- hangisi feature-specific kalacak
- hangisi yeni create edilecek

### Adim 4: Mimari karar al

Shared yapinin sınırları belirlenir.

Yapilacaklar:

- shared widget klasoru genisletme karari
- design token ihtiyaci
- theme primitive ihtiyaci
- responsive layout ortaklari

### Adim 5: Uygulama backlog'u yaz

Son kararlar task listesine donusur.

Yapilacaklar:

- ilk olusturulacak shared component'ler
- refactor edilecek mevcut widget'lar
- test eklenecek alanlar
- riskli soyutlamalar

---

## Inceleme Kapsaminda Bakilacak Teknik Dosyalar

### Ortak widget alanlari

- `lib/shared/widgets/`
- `lib/core/theme/`
- `lib/core/constants/`
- `lib/core/validators/`

### Feature UI alanlari

- `lib/features/auth/presentation/widgets/`
- `lib/features/jobs/presentation/widgets/`
- `lib/features/profile/presentation/widgets/`
- `lib/features/provider_portfolio/presentation/widgets/`
- `lib/features/messages/presentation/widgets/`
- `lib/features/payments/presentation/widgets/`

### Web/admin adaylari

- `lib/features/admin/`
- ileride eklenecek `admin-web` app tasarimi

---

## Riskler

### 1. Fazla soyutlama

Risk:
- her seyi shared component'e donusturmek

Onlem:
- en az iki net kullanım olmadan shared'e cikarmama

### 2. Figma ile kodun ayrismasi

Risk:
- tasarimda var ama kodda olmayan pattern'ler

Onlem:
- karar öncesi mismatch listesi cikarilacak

### 3. Feature-specific component'i erken genellemek

Risk:
- gelecekte lazim olur diye gereksiz prop patlamasi

Onlem:
- once yerel, sonra gercek ihtiyaca gore shared

---

## Baslangic Deliverable'lari

Ilk tur sonunda su dosyalar cikabilir:

- component inventory markdown
- reusable primitives listesi
- feature-specific component backlog
- refactor order listesi

---

## Kabul Kriterleri

Bu calisma basarili sayilir eger:

- tekrar eden UI bloklari net sekilde bulunmus olursa
- her biri icin shared / feature-specific karari verilirse
- Figma ve kod arasindaki farklar listelenirse
- uygulama onceligi netlesen bir backlog olusursa
- gereksiz soyutlama yapilmadan yapisal bir plan cikarsa

