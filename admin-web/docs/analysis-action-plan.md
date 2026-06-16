# Admin Panel — Analiz Aksiyon Planı

**Tarih:** 2026-06-16
**Branch:** `feature/admin-web-scaffold`

---

## Mevcut Durum

| Alan | Puan | Bulgu |
|---|---|---|
| Kalite | 5/10 | 38 `Record<string, unknown>` cast'i, sessiz mock fallback, ErrorBoundary kullanılmıyor |
| Güvenlik | 8/10 | Service role key server-only, auth guard var, API route middleware eksik |
| Performans | 7/10 | `cache()`/`React.memo` yok, bazı büyük bileşenler |
| Mimari | 4/10 | Üçlü veri çekme tekrarı, `ActionResult` duplike, barrel file yok |

---

## Öncelik Sıralı Aksiyonlar

### P0 — Production öncesi zorunlu

#### 1. Shared Data Layer Oluştur

**Sorun:** Her entity için Supabase sorgusu 3 yerde tekrar ediyor:
- `src/app/admin/<entity>/page.tsx` (SSR)
- `src/app/api/admin/<entity>/route.ts` (REST)
- `src/features/<entity>/queries.ts` (fetch wrapper, kullanılmıyor)

**Yapılacak:** `src/lib/data/` altında her entity için tek bir sorgu fonksiyonu yaz. Hem page hem API route buradan çağırsın. `React.cache()` ile request başına tek sorgu garanti et.

```typescript
// src/lib/data/users.ts
import { cache } from "react";
import { getSupabaseAdminClient } from "@/lib/supabase/server";

export const getUsers = cache(async () => {
  const client = await getSupabaseAdminClient();
  if (!client) throw new Error("Supabase bağlantısı kurulamadı");
  const { data, error } = await client.from("profiles").select("*");
  if (error) throw error;
  return data;
});
```

**Etkilenen dosyalar:**
- `src/app/admin/users/page.tsx`
- `src/app/admin/jobs/page.tsx`
- `src/app/admin/providers/page.tsx`
- `src/app/admin/transactions/page.tsx`
- `src/app/admin/refunds/page.tsx`
- `src/app/api/admin/users/route.ts` — silinebilir veya shared layer'a yönlendir
- `src/app/api/admin/jobs/route.ts`
- `src/app/api/admin/providers/route.ts`
- `src/app/api/admin/transactions/route.ts`
- `src/app/api/admin/refunds/route.ts`
- `src/features/users/queries.ts` — silinebilir
- `src/features/jobs/queries.ts`
- `src/features/provider-review/queries.ts`
- `src/features/transactions/queries.ts`
- `src/features/refunds/queries.ts`
- `src/features/dashboard/queries.ts`

---

#### 2. Mock Data Fallback'i Kaldır

**Sorun:** Her veri yolu, Supabase hatasında sessizce mock data dönüyor. Production'da gerçek hatayı gizler.

**Yapılacak:**
- Tüm page ve API route'lardan `let items = mockItems` pattern'ini kaldır
- Hata durumunda Next.js `error.tsx` boundary'sine fırlat
- `getSupabaseAdminClient()` null dönerse `error.tsx` route'u tetiklensin
- Mock data dosyalarını `src/features/*/mock-data.ts` sadece `dev` ortamında tut, production build'den çıkar

**Etkilenen dosyalar:**
- `src/app/admin/users/page.tsx`
- `src/app/admin/jobs/page.tsx`
- `src/app/admin/providers/page.tsx`
- `src/app/admin/transactions/page.tsx`
- `src/app/admin/refunds/page.tsx`
- `src/app/admin/providers/[id]/page.tsx`
- `src/app/admin/page.tsx`
- 6 API route dosyası

---

### P1 — Kısa vadede yapılmalı

#### 3. `Record<string, unknown>` Cast'lerini Temizle

**Sorun:** `database.types.ts` generate edilmiş ama 38 yerde `as unknown as Record<string, unknown>` ile bypass ediliyor.

**Yapılacak:** Join'li sorgularda Supabase'in döndüğü tipi doğru şekilde kullan. `database.types.ts`'teki `provider_profiles.Row` gibi tipleri import et.

**Etkilenen dosyalar:** 13 dosya (tüm page.tsx ve route.ts dosyaları)

---

#### 4. `ActionResult` Tipini Birleştir

**Sorun:** `user-actions.ts` ve `provider-actions.ts` aynı tipi ayrı ayrı tanımlıyor.

**Yapılacak:** `src/types/actions.ts` oluştur, ortak tipi buraya taşı:

```typescript
// src/types/actions.ts
export type ActionResult =
  | { success: true }
  | { success: false; error: string };
```

---

### P2 — İyileştirme

#### 5. ErrorBoundary Kullanımı

**Yapılacak:** `src/components/ui/error-boundary.tsx` zaten yazılmış. Büyük client component'lere wrap et:
- `JobTable`
- `ProviderTable`
- `UserTable`
- `TransactionTable`
- `RefundTable`

---

#### 6. `React.cache()` ile Sorgu Deduplikasyonu

**Yapılacak:** Shared data layer (P0-1) içinde tüm `getSupabaseAdminClient()` çağrılarını `React.cache()` ile sarmala. Aynı request içinde aynı sorgu tekrar çağrılırsa cache'den gelsin.

---

### P3 — Temizlik

#### 7. Barrel File Ekle

**Yapılacak:** Aşağıdaki dizinlere `index.ts` barrel file ekle:
- `src/components/ui/index.ts`
- `src/components/providers/index.ts`
- `src/components/layout/index.ts`
- `src/lib/supabase/index.ts`

---

## Tahmini Efor

| Öncelik | Aksiyon | Tahmin |
|---|---|---|
| P0 | Shared data layer | 2-3 saat |
| P0 | Mock data fallback kaldırma | 1 saat |
| P1 | Type cast temizliği | 1-2 saat |
| P1 | ActionResult birleştirme | 15 dakika |
| P2 | ErrorBoundary wrap | 30 dakika |
| P2 | React.cache() | 30 dakika |
| P3 | Barrel file | 15 dakika |

---

## Doğrulama Kriterleri

- [ ] `npx tsc --noEmit` — 0 type error
- [ ] `npx eslint .` — 0 lint error
- [ ] `npm run build` — başarılı
- [ ] Supabase hatasında mock data yerine error boundary gösteriliyor
- [ ] Aynı entity için page ve API route aynı shared function'ı kullanıyor
- [ ] `Record<string, unknown>` cast'i kalmamış
- [ ] `ActionResult` tek yerden import ediliyor
