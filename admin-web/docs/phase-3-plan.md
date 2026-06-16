# Admin Panel — Phase 3 Planı

**Tarih:** 2026-06-16
**Branch:** `feature/admin-web-scaffold`

---

## Genel Bakış

| # | Görev | Süre |
|---|---|---|
| 1 | Job aksiyonları (Tamamlandı / İptal Et) | Orta |
| 2 | Provider tablosu completionRate / missingDocuments | Orta |
| 3 | Toast bildirimleri | Kısa |
| 4 | Tablo pagination | Uzun |
| 5 | Job veri katmanı düzeltmeleri | Orta |

---

## Task 1: Job Aksiyonları

### Mevcut Durum

`src/app/admin/jobs/job-table.tsx:181-184` — butonlar UI-only, `onClick` yok:

```tsx
<button className="flex-1 rounded-full bg-[var(--color-success)] ...">Tamamlandi</button>
<button className="flex-1 rounded-full bg-[var(--color-danger)] ...">Iptal Et</button>
```

- `src/actions/` altında job-actions yok
- `selected` state'inde seçili işin `status` bilgisi var ama buton görünürlüğü statüye bağlı değil

### Yapılacaklar

1. **`src/actions/job-actions.ts`** — 2 server action:
   - `completeJob(id)` → `jobs.update({ status: "completed" })` + `revalidatePath`
   - `cancelJob(id)` → `jobs.update({ status: "cancelled" })` + `revalidatePath`
   - `ActionResult` tipini `@/types/admin`'den import et

2. **`src/app/admin/jobs/job-table.tsx`** — butonlara işlev ekle:
   - `handleComplete()` / `handleCancel()` async handler'ları
   - `processing` state ile loading/disabled
   - `actionError` state ile inline hata gösterimi
   - Buton görünürlüğü: `in_progress` → Tamamlandi göster, `pending`/`in_progress` → Iptal Et göster

3. **Toast entegrasyonu** — başarı/hata toast'ları (Task 3 ile birlikte)

### Dosyalar
- NEW: `src/actions/job-actions.ts`
- EDIT: `src/app/admin/jobs/job-table.tsx`

---

## Task 2: Provider Tablosu completionRate / missingDocuments

### Mevcut Durum

`src/lib/data/providers.ts:16-17` — `getProviders()` sabit değer dönüyor:

```tsx
completionRate: 100,
missingDocuments: 0,
```

Oysa detay sayfası (`[id]/page.tsx`) gerçek `provider_documents` + `provider_document_types` sorgusuyla doğru hesaplıyor. Liste sayfasındaki progress bar şu an her provider için %100 gösteriyor.

### Yapılacaklar

1. **`src/lib/data/providers.ts` — `getProviders()` güncelle:**
   - Provider listesini çektikten sonra, tüm provider_id'ler için tek seferde `provider_documents` + `provider_document_types` sorgula
   - Her provider için `completionRate` ve `missingDocuments` hesapla
   - `mapRow` içine bu değerleri ekle

   ```typescript
   // Yaklaşım: batch document query
   const providerIds = providers.map(p => p.id);

   const { data: docs } = await adminClient
     .from("provider_documents")
     .select("provider_id, document_type_id, status")
     .in("provider_id", providerIds);

   const { data: docTypes } = await adminClient
     .from("provider_document_types")
     .select("*")
     .eq("is_active", true);

   // Her provider için hesapla
   const statsByProvider = new Map();
   for (const pid of providerIds) {
     const providerDocs = docs?.filter(d => d.provider_id === pid) || [];
     const approved = providerDocs.filter(d => d.status === "approved").length;
     const total = docTypes?.length || 1;
     statsByProvider.set(pid, {
       completionRate: Math.round((approved / total) * 100),
       missingDocuments: total - approved,
     });
   }
   ```

### Dosyalar
- EDIT: `src/lib/data/providers.ts`

---

## Task 3: Toast Bildirimleri

### Mevcut Durum

`src/components/ui/toast.tsx` — `ToastProvider` + `useToast()` **zaten hazır** ve `AppProviders` içinde wrap edilmiş. Ama hiçbir yerde kullanılmıyor. Sadece import edilip çağrılması yeterli.

API:
```tsx
const { toast } = useToast();
toast("Islem basarili", "success");   // yeşil, 4sn
toast("Hata olustu", "error");        // kırmızı, 4sn
```

### Yapılacaklar

1. **ProviderActions** — `provider-actions.tsx`:
   - Başarılı onay/red/revizyon sonrası `toast("...", "success")`
   - Hata durumunda `toast(result.error, "error")`
   - Mevcut inline `error` state'i kalabilir, toast ek destek olur

2. **UserTable** — `user-table.tsx`:
   - `handleSetStatus` başarılı → `toast("Kullanici durumu guncellendi", "success")`
   - Hata → `toast(result.error, "error")`

3. **JobTable** — `job-table.tsx` (Task 1 ile):
   - Tamamlandi başarılı → `toast("Is tamamlandi", "success")`
   - Iptal başarılı → `toast("Is iptal edildi", "success")`
   - Hata → `toast(result.error, "error")`

### Dosyalar
- EDIT: `src/app/admin/providers/[id]/provider-actions.tsx`
- EDIT: `src/app/admin/users/user-table.tsx`
- EDIT: `src/app/admin/jobs/job-table.tsx` (Task 1 ile birlikte)

---

## Task 4: Tablo Pagination

### Mevcut Durum

- `DataTable` tüm `rows` array'ini tek seferde render ediyor
- Veri fonksiyonları (`getJobs`, `getProviders`, `getUsers`) hiç `limit()`/`range()` kullanmıyor, tüm veriyi çekiyor
- Hiç pagination bileşeni yok

### Yapılacaklar

#### 4a. Pagination Bileşeni

`src/components/ui/pagination.tsx`:

```tsx
type PaginationProps = {
  currentPage: number;
  totalPages: number;
  onPageChange: (page: number) => void;
};

// Sayfa numaraları + Önceki/Sonraki butonları
// Mevcut sayfa vurgulu, diğerleri soluk
```

#### 4b. Server-side veri fonksiyonlarını güncelle

Her `get*` fonksiyonu `page` + `pageSize` parametresi alsın, `range()` ile sayfalı veri + `count` dönsün:

```typescript
type PaginatedResult<T> = { data: T[]; total: number };

export const getJobs = cache(async (
  page = 1,
  pageSize = 20
): Promise<PaginatedResult<JobItem>> => {
  const from = (page - 1) * pageSize;
  const to = from + pageSize - 1;

  const { data, count } = await adminClient
    .from("jobs")
    .select("...", { count: "exact", head: false })
    .order("created_at", { ascending: false })
    .range(from, to);

  return { data: data.map(mapRow), total: count ?? 0 };
});
```

- `getJobs` → paginated
- `getProviders` → paginated
- `getUsers` → paginated

#### 4c. Sayfaları URL searchParams ile bağla

Her liste sayfası `searchParams`'tan `page` ve `pageSize` okuyup, server-side doğru sayfayı çeksin. Pagination tıklaması `router.push` ile `?page=2` yapsın.

```tsx
// src/app/admin/jobs/page.tsx
export default async function JobsPage({ searchParams }: {
  searchParams: Promise<{ page?: string }>
}) {
  const page = Number((await searchParams).page) || 1;
  const { data: jobs, total } = await getJobs(page);
  const totalPages = Math.ceil(total / 20);

  return (
    <JobTable jobs={jobs}>
      <Pagination currentPage={page} totalPages={totalPages} ... />
    </JobTable>
  );
}
```

#### 4d. DataTable'a pagination prop'u ekle

`DataTable`'a opsiyonel `pagination` slot'u ekle — tablonun altında render edilsin.

### Dosyalar
- NEW: `src/components/ui/pagination.tsx`
- EDIT: `src/components/ui/data-table.tsx`
- EDIT: `src/lib/data/jobs.ts`
- EDIT: `src/lib/data/providers.ts`
- EDIT: `src/lib/data/users.ts`
- EDIT: `src/app/admin/jobs/page.tsx`
- EDIT: `src/app/admin/providers/page.tsx`
- EDIT: `src/app/admin/users/page.tsx`

---

## Task 5: Job Veri Katmanı Düzeltmeleri

### Mevcut Durum

`src/lib/data/jobs.ts:21,31` — `providerName` her satırda `"-"`, `timeline` her zaman `[]`:

```tsx
providerName: "-",
timeline: [],
```

- `jobs` tablosunda `provider_id` kolonu yok, hizmet veren `offers` tablosu üzerinden `provider_profiles.profile_id → profiles.full_name` zinciriyle bulunuyor
- Timeline için ayrı bir `job_status_history` tablosu yok, `offers` ve `jobs` verilerinden sentezlenmesi gerekiyor

Ayrıca `src/app/admin/providers/[id]/page.tsx` — detay sayfası `getProviderById`'in zaten hesapladığı `completionRate` ve `missingDocuments` değerlerini tekrar sorgulayıp üzerine yazıyor (gereksiz çift DB sorgusu).

### Yapılacaklar

1. **`src/lib/data/jobs.ts` — `fetchOffers` + providerName:**
   - Job ID'leri için batch `offers` sorgusu
   - Join zinciri: `offers → provider_profiles!provider_id → profiles!profile_id(full_name)`
   - `mapRow` içinde accepted offer'ı olan job'lar için provider adını doldur
   - Teklif vermiş ama accepted olmayan job'larda son teklif verenin adı gösterilir
   - Hiç teklif yoksa `"-"` kalır

2. **`src/lib/data/jobs.ts` — `buildTimeline`:**
   - Job oluşturulma tarihi → "Musteri is talebi olusturdu"
   - Her offer için: "Hizmet veren teklif verdi: X TL"
   - Accepted/rejected/cancelled offer durumları için ek timeline girişleri
   - Tüm girişler ters kronolojik sırayla (en yeni en üstte)

3. **`src/lib/data/providers.ts` — `getProviderDocuments`:**
   - Provider belge detaylarını (title, code, status, fileUrl) dönen paylaşımlı yardımcı fonksiyon
   - `computeDocStats` aggregate hesaplar için, `getProviderDocuments` detay listesi için

4. **`src/app/admin/providers/[id]/page.tsx` — gereksiz hesaplamayı kaldır:**
   - `completionRate` ve `missingDocuments` için `getProviderById`'in döndüğü değerleri kullan
   - Belge listesini `getProviderDocuments(id)` ile çek
   - Eski inline `provider_documents` + `provider_document_types` sorgusunu kaldır

### Dosyalar
- EDIT: `src/lib/data/jobs.ts`
- EDIT: `src/lib/data/providers.ts`
- EDIT: `src/app/admin/providers/[id]/page.tsx`

---

## Task 4d Eki: DataTable Pagination Slot

`DataTable` bileşenine opsiyonel `pagination: ReactNode` prop'u eklendi. Slot tablonun altında render edilir. Mevcut kullanım yerlerinde pagination DataTable dışında render ediliyordu, isteğe bağlı olarak bu slot üzerinden de geçilebilir.

### Dosyalar
- EDIT: `src/components/ui/data-table.tsx`

---

## Uygulama Sırası

```
Task 1 (Job Actions) → Task 3 (Toast) → Task 2 (Provider Docs) → Task 4 (Pagination) → Task 5 (Job Data Layer)
```

Toast zaten hazır olduğu için Task 1 ve Task 2 sırasında doğal olarak bağlanır. Pagination en büyük değişiklik olduğu için sona bırakıldı. Task 5, job veri katmanındaki sabit değerleri ve provider detay sayfasındaki gereksiz çift sorguyu düzeltir.

---

## Doğrulama

- [ ] `npx tsc --noEmit` — 0 type error
- [ ] `npx eslint .` — 0 lint error
- [ ] Job detay panelinde Tamamlandi → DB'de status "completed" oluyor, sayfa yenileniyor
- [ ] Job detay panelinde Iptal Et → DB'de status "cancelled" oluyor, sayfa yenileniyor
- [ ] Butonlar sadece uygun statüdeki işlerde görünüyor
- [ ] Provider listesinde completionRate gerçek belge sayısına göre hesaplanıyor
- [ ] Provider listesinde missingDocuments doğru gösteriliyor
- [ ] Başarılı işlemlerde yeşil toast, hatalarda kırmızı toast çıkıyor
- [ ] Tablolarda sayfalama butonları görünüyor ve çalışıyor
- [ ] URL'de `?page=2` ile doğru sayfa geliyor
- [ ] Job listesinde providerName `offers` üzerinden gerçek isimle gösteriliyor
- [ ] Job detay panelinde timeline boş değil, teklif ve iş olaylarını gösteriyor
- [ ] Provider detay sayfası `getProviderById` + `getProviderDocuments` kullanıyor, gereksiz ikinci aggregate sorgu yok
- [ ] DataTable opsiyonel `pagination` prop'unu kabul ediyor
