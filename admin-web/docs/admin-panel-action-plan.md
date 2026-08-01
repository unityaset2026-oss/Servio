# Admin Panel Action Plan

**Tarih:** 2026-07-02  
**Kapsam:** `admin-web` Next.js admin paneli, Supabase admin veri katmani, server actions, admin RPC'leri

---

## Bu Branch'te Tamamlananlar

- Finans aggregate sorgularinda sessiz `0` fallback'i kaldirildi.
- Transaction status mapping'i DB status setiyle (`paid`, `transferred`, `refunded`, `partially_refunded`) esitlendi.
- Provider red/revizyon aksiyonlarinda server-side admin note zorunlu hale getirildi.
- SRV admin aksiyonlarinda admin note modal tarafinda ve server action seviyesinde zorunlu hale getirildi.
- Job complete/cancel ve user active/suspend aksiyonlari dogrudan tablo update yerine admin RPC'lere tasindi.
- `admin_set_job_status` ve `admin_set_user_status` RPC migration'i eklendi.
- Tum admin list API route'lari `page`/`pageSize` parsing ve max limit validasyonunda ortak hale getirildi.
- Merkezi `admin_audit_logs` tablosu, `admin_record_audit_log` RPC'si ve admin action audit helper'i eklendi.
- Job, user, provider, category, review ve SRV admin mutation aksiyonlari audit kaydi uretir hale getirildi.
- Audit kayitlarini listeleyen `/admin/audit` UI ekrani, detay modal'i ve `/api/admin/audit` endpoint'i eklendi.
- Production kodundaki `mock-data.ts` tip importlari `types/admin-domain.ts` altina tasindi.
- SRV data layer'daki explicit `any` cast'i minimal typed Supabase client arayuzuyle kaldirildi.

---

## Amaç

Admin panelin production kullanimi icin kritik risklerini kapatmak:

- Kritik operasyonlari transaction-safe hale getirmek
- Finans ve SRV verilerinde sessiz hata maskelemeyi kaldirmak
- Admin aksiyonlarinda audit izini guclendirmek
- API, tip ve pagination davranislarini standardize etmek
- Bakim maliyeti yuksek client component'leri sadeleştirmek

---

## P0 - Production Oncesi Zorunlu

### 1. Kritik mutation aksiyonlarini domain-safe RPC'lere tasi

**Sorun:** Bazi admin aksiyonlari tablolari dogrudan update ediyor. Bu, mobil uygulamadaki is akisi yan etkilerini atlayabilir.

**Etkilenen dosyalar:**

- `admin-web/src/actions/job-actions.ts`
- `admin-web/src/actions/user-actions.ts`
- `admin-web/src/actions/provider-actions.ts`
- `supabase/migrations/*`

**Yapilacaklar:**

- `completeJob()` ve `cancelJob()` icin dogrudan `jobs.status` update yerine admin RPC ekle.
- RPC icinde status gecis validasyonu, ilgili offer/appointment etkileri, notification ve gerekiyorsa SRV/payment yan etkileri ele alinsin.
- `setUserStatus()` icin `admin_set_user_status` RPC veya server-side function olustur.
- Kullanici askiya alma aksiyonunda auth session/token etkisi netlestirilsin.
- Provider approve/reject/revision aksiyonlari icin belge eksigi ve status gecis kurallari server tarafinda valide edilsin.

**Kabul kriterleri:**

- Admin panelden gecersiz status gecisi yapilamaz.
- Kritik mutation aksiyonlari audit/admin note izi birakir.
- Aksiyon sonrasi ilgili dashboard/list/detail sayfalari dogru revalidate edilir.

---

### 2. Finans aggregate hatalarinda sessiz fallback'i kaldir

**Sorun:** Finans aggregate fonksiyonlari hata veya baglanti yokken sifir deger donduruyor. Bu, production'da veri hatasini gercek metrik gibi gosterebilir.

**Etkilenen dosyalar:**

- `admin-web/src/lib/data/transactions.ts`
- `admin-web/src/lib/data/refunds.ts`
- `admin-web/src/app/admin/transactions/page.tsx`
- `admin-web/src/app/admin/refunds/page.tsx`

**Yapilacaklar:**

- `getTransactionAggregates()` ve `getRefundAggregates()` hata durumunda `throw new Error(...)` yapsin.
- Sayfalar mevcut `admin/error.tsx` boundary akisi ile hata gostersin.
- UI'da "0" yalnizca gercek sorgu sonucu oldugunda gosterilsin.

**Kabul kriterleri:**

- Supabase query hatasinda finans kartlari sahte sifir deger gostermez.
- `npm run typecheck` ve `npm run lint` temiz gecer.

---

### 3. Transaction status mapping'i DB ile esitle

**Sorun:** Transaction tablo mapping'i `success` beklerken aggregate `paid` sayiyor. DB enum degeriyle UI mapping tutarsiz olabilir.

**Etkilenen dosyalar:**

- `admin-web/src/lib/data/transactions.ts`
- `admin-web/src/features/transactions/mock-data.ts`
- Gerekirse `lib/features/payments/domain/transaction_status.dart`

**Yapilacaklar:**

- DB'deki gercek `payment_status` degerleri dogrulanir.
- `mapStatus()` ve aggregate filtreleri ayni status setini kullanacak sekilde duzeltilir.
- Bilinmeyen status icin default `pending` yerine gorunur fallback veya explicit error karari verilir.

**Kabul kriterleri:**

- Paid/successful transaction satirlari tabloda dogru rozetle gorunur.
- Aggregate `successfulCount` tablo status mantigi ile tutarlidir.

---

## P1 - Kisa Vadede Yapilmali

### 4. SRV data layer'da `any` cast'ini kaldir

**Sorun:** `srv_points_*`, `campaigns`, `provider_promotions` tipleri generated Supabase type ile tam eslesmedigi icin admin data layer `any` kullaniyor.

**Etkilenen dosyalar:**

- `admin-web/src/lib/data/srv.ts`
- `admin-web/src/lib/supabase/database.types.ts`

**Yapilacaklar:**

- Supabase type generation guncellenir.
- SRV tablo ve RPC tipleri `database.types.ts` icine dahil edilir.
- `getDb()` icindeki `client as any` kaldirilir.
- Join sonuc tipleri icin local typed row interface'leri eklenir.

**Kabul kriterleri:**

- `admin-web/src/lib/data/srv.ts` icinde `no-explicit-any` ignore kalmaz.
- `npm run typecheck` temiz gecer.

---

### 5. API pagination ve filtre davranisini standardize et

**Sorun:** Bazi API route'lar `page` query parametresi okuyor, bazilari her zaman ilk sayfayi donuyor.

**Etkilenen dosyalar:**

- `admin-web/src/app/api/admin/users/route.ts`
- `admin-web/src/app/api/admin/providers/route.ts`
- `admin-web/src/app/api/admin/jobs/route.ts`
- Diger `admin-web/src/app/api/admin/**/route.ts` dosyalari

**Yapilacaklar:**

- Tum list API'leri `page`, `pageSize` ve desteklenen filtreleri ayni pattern ile okusun.
- `pageSize` icin max limit eklensin.
- Gecersiz query parametrelerinde kontrollu 400 response donulsun.

**Kabul kriterleri:**

- Tum admin list API'leri ayni response formatini kullanir: `{ data, total }`.
- UI pagination ile API pagination davranisi tutarlidir.

---

### 6. Admin note validasyonunu server-side zorunlu hale getir

**Sorun:** Red/revizyon, SRV freeze/unfreeze/remove gibi aksiyonlarda not bazen bos veya `null` gidebiliyor.

**Etkilenen dosyalar:**

- `admin-web/src/actions/provider-actions.ts`
- `admin-web/src/actions/srv-actions.ts`
- `admin-web/src/lib/data/srv.ts`
- `supabase/migrations/*admin*`

**Yapilacaklar:**

- Red ve revizyon icin note trim edilip bos ise hata donulsun.
- SRV freeze/unfreeze/campaign remove/promotion cancel aksiyonlarinda admin note modal tarafinda istenir.
- RPC seviyesinde note gerekip gerekmedigi netlestirilir; gerekiyorsa DB tarafinda da validate edilir.

**Kabul kriterleri:**

- Kritik admin aksiyonlari notsuz tamamlanamaz.
- Admin notu ilgili transaction/campaign/promotion kaydinda veya audit tablosunda gorunur.

---

### 7. Audit log stratejisini tamamla

**Sorun:** UI metni "Tum aksiyonlar kayit altina alinir" diyor, ancak tum admin aksiyonlari icin merkezi audit log gorunmuyor.

**Etkilenen alanlar:**

- Provider karar aksiyonlari
- Job status aksiyonlari
- User status aksiyonlari
- Category create/update
- Review hide/restore
- SRV admin aksiyonlari

**Yapilacaklar:**

- `admin_audit_logs` tablosu veya mevcut audit yapisi netlestirilir. **Tamamlandi:** Merkezi tablo/RPC eklendi.
- Her admin server action icin actor, target_type, target_id, action, before/after, note, created_at kaydedilir. **Tamamlandi:** Kritik mutation aksiyonlari audit helper uzerinden kayit uretir.
- Service role ile calisan aksiyonlarda actor admin session'dan alinmalidir. **Tamamlandi:** Actor bilgisi admin access state uzerinden alinir.
- Audit log kayitlari admin panelden goruntulenir. **Tamamlandi:** `/admin/audit` liste ekrani ve detay modal'i eklendi.

**Kabul kriterleri:**

- Her kritik admin aksiyonu geriye donuk izlenebilir.
- Audit kaydi olmayan kritik mutation kalmaz.

---

## P2 - Bakim ve Kalite Iyilestirmeleri

### 8. `mock-data` tip bagimliliklarini gercek admin domain tiplerine tasi

**Sorun:** Mock dosyalari artik fiilen type source olarak kullaniliyor.

**Etkilenen dosyalar:**

- `admin-web/src/features/*/mock-data.ts`
- `admin-web/src/lib/data/*`
- `admin-web/src/app/admin/**/*table.tsx`

**Yapilacaklar:**

- Ortak admin entity tipleri `admin-web/src/types/admin-domain.ts` veya entity bazli `src/lib/data/*` export'lari altinda toplanir.
- Mock dosyalari sadece test/dev fixture olarak kalir veya silinir.

**Kabul kriterleri:**

- Production kodu `mock-data.ts` import etmez.
- Typecheck temiz gecer.

---

### 9. Buyuk client component'leri parcala

**Sorun:** Bazi tablolar 200-360 satir bandinda ve form/modal/action mantigini ayni dosyada tasiyor.

**Oncelikli dosyalar:**

- `admin-web/src/app/admin/categories/category-table.tsx`
- `admin-web/src/app/admin/reviews/review-moderation-table.tsx`
- `admin-web/src/app/admin/users/user-table.tsx`
- `admin-web/src/app/admin/srv/wallets/wallet-table.tsx`

**Yapilacaklar:**

- Modal/form/action button bolumleri alt component'lere ayrilir.
- Tablo column definition'lari sade tutulur.
- Ortak confirm/action modal pattern'i cikarilir.

**Kabul kriterleri:**

- Her client component okunabilir parcalara ayrilir.
- Davranis degisikligi olmadan lint/typecheck temiz gecer.

---

### 10. UI metin ve tasarim tutarliligini iyilestir

**Sorun:** Admin web metinlerinde ASCII karakter kullanimi yaygin. Proje kuralina gore UI string'leri Turkce olmali; admin web icin de tutarli karar verilmeli.

**Yapilacaklar:**

- UI string politikasi netlestirilir: Turkce karakterli metin mi, ASCII-only mi?
- Karar sonrasi nav, rozet, buton, bos durum ve hata metinleri standartlastirilir.
- Finans/SRV gibi kritik ekranlarda belirsiz label'lar netlestirilir.

**Kabul kriterleri:**

- UI string'leri tutarli dil ve yazim kullanir.
- Kritik aksiyon butonlari kullaniciya ne yapacagini net anlatir.

---

## Test ve Dogrulama Plani

Her faz sonunda:

```bash
cd admin-web
npm run lint
npm run typecheck
npm run build
```

Mobil veya shared backend etkisi varsa:

```bash
flutter analyze
flutter test
```

Supabase/RPC degisikligi varsa:

```bash
supabase db push
```

Manuel smoke test:

- Admin olmayan kullanici `/admin` ve `/api/admin/*` erisimi alamaz.
- Admin dashboard gercek metrikleri yukler.
- Provider approve/reject/revision mobilde dogru status ve bildirim uretir.
- Job complete/cancel ilgili is akisi yan etkilerini bozmadan calisir.
- User suspend sonrasi kullanici uygulamada beklenen sekilde kisitlanir.
- Finans hatasinda sahte sifir veri gosterilmez.
- SRV suspicious transaction approve/cancel wallet bakiyesini dogru etkiler.
- SRV wallet freeze/unfreeze admin note ile audit izi birakir.

---

## Onerilen Uygulama Sirasi

1. Finans aggregate fallback ve transaction status mapping duzelt.
2. Job ve user mutation aksiyonlarini RPC/server domain action'a tasi.
3. Provider action validasyonlarini guclendir.
4. SRV admin note ve type iyilestirmelerini yap.
5. API pagination standardizasyonunu tamamla.
6. Audit log kapsamini kapat.
7. Mock type bagimliliklarini temizle.
8. Buyuk client component'leri parcalara ayir.
