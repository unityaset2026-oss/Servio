# Performance Bugfix Plan

Bu plan, admin web ve Flutter uygulamasinda tespit edilen performans risklerini gidermek icin uygulanacak adimlari siralar.

## P0 - Admin DB Yuku

### 1. `computeDocStats()` SQL aggregate'e tasinacak

Mevcut problem:

- `admin-web/src/lib/data/providers.ts` icindeki `computeDocStats()` provider dokumanlarini cekip JS tarafinda her provider icin filtreliyor.
- Bu davranis yaklasik `providerIds.length * docs.length` maliyetine gider.
- Sayfa boyutu kucukken idare eder, ancak hesaplama veritabaninda yapilmasi gereken bir aggregate.

Plan:

- Yeni migration ekle:
  - `supabase/migrations/<timestamp>_provider_document_stats_rpc.sql`
- Yeni RPC:
  - `get_provider_document_stats(p_provider_ids uuid[])`
- SQL icinde:
  - Aktif dokuman tipi sayisi CTE ile hesaplanir.
  - `provider_documents` sadece verilen provider id'leri icin gruplanir.
  - `approved_count`, `missing_documents`, `completion_rate` doner.
- `admin-web/src/lib/data/providers.ts` icindeki `computeDocStats()` bu RPC'yi cagiracak.
- `getProviders()`, `getProviderById()` ve `getDashboardProviders()` ayni helper'i kullanmaya devam edecek.

Dogulama:

- Provider listesinde completion rate eski sonucuyla ayni kalmali.
- `npm run typecheck`
- `npm run lint`
- Supabase local varsa RPC manuel test edilmeli:

```sql
select *
from get_provider_document_stats(array['<provider-id>'::uuid]);
```

Beklenen etki:

- JS tarafindaki O(n*m) filtreleme kalkar.
- Iki ayri sorgu yerine tek aggregate RPC calisir.
- Admin provider listesi buyudukce daha stabil kalir.

### 2. Dashboard sorgu sayisi azaltilacak

Mevcut problem:

- `admin-web/src/lib/data/dashboard.ts` icindeki `getDashboardStats()` tek dashboard render'inda 12 Supabase cagrisi yapiyor.
- Mevcut `get_admin_dashboard_aggregates()` RPC sadece metriklerin bir kismini kapsiyor.
- `React.cache()` sadece request ici dedupe saglar; adminler arasi veya requestler arasi cache saglamaz.

Plan:

- Mevcut `get_admin_dashboard_aggregates()` RPC genisletilecek veya yeni `get_admin_dashboard_snapshot()` RPC yazilacak.
- Tek RPC su alanlari donecek:
  - `totalUsers`
  - `pendingProviders`
  - `activeJobs`
  - `newUsersThisMonth`
  - `completedJobsThisMonth`
  - `todaySummary`
  - `totalCommission`
  - `jobBreakdown`
  - `categoryDistribution`
  - `onboardingFunnel`
- Recent activity icin tercih edilen cozum:
  - `get_admin_recent_activity(p_limit int)` RPC.
  - Jobs, offers ve appointments kayitlari SQL tarafinda `UNION ALL` ile birlestirilir.
  - Sonuc `created_at desc` siralanip limitlenir.
- `getDashboardStats()` once snapshot RPC'yi, sonra recent activity RPC'yi cagirir.
- `getDashboardProviders()` ayri kalabilir, ancak `computeDocStats()` fix'i sonrasi daha hafif olur.

Dogulama:

- Dashboard'daki tum sayilar eski kodla ayni sonuc uretmeli.
- Migration sonrasi gerekiyorsa `admin-web/src/lib/supabase/database.types.ts` guncellenmeli.
- `npm run typecheck`
- `npm run build`

Beklenen etki:

- Dashboard 12 request yerine 1-3 request araligina iner.
- Cok admin'li kullanimda Supabase/PostgREST yuku belirgin azalir.

### 3. Dashboard server cache eklenecek

Mevcut problem:

- `React.cache()` request ici memoization yapar.
- 5-10 dakikalik sunucu cache'i saglamaz.

Plan:

- Next.js 16 icin tercih edilen model:
  - `cacheComponents: true`
  - Data fonksiyonlarinda `"use cache"`
  - `cacheLife()` ve gerekiyorsa `cacheTag()`
- Dashboard snapshot icin onerilen TTL:
  - stale: 60 saniye
  - revalidate: 300 saniye
  - expire: 600 saniye
- Provider approve/reject, job ve category action'larinda dashboard cache invalidate edilmeli.
- Gerekirse `cacheTag("admin-dashboard")` ve ilgili action'larda tag invalidation kullanilmali.

Dogulama:

- Dashboard refresh'lerinde DB sorgusu tekrar tekrar gitmemeli.
- Provider onay/red sonrasi dashboard metrikleri stale kalmamali.
- `npm run build`

## P1 - Gorsel Optimizasyonu

### 4. R2 gorselleri icin resize/variant pipeline kurulacak

Mevcut problem:

- `supabase/functions/r2-public-object/index.ts` R2 objesini aynen stream ediyor.
- `Cache-Control` var, ancak resize, format donusumu, thumbnail veya kalite ayari yok.
- Flutter tarafinda `CachedNetworkImage` ve `MediaCacheManager` var, fakat bu network/disk cache seviyesinde kalir.

Plan A - Onerilen:

- Cloudflare Images veya Cloudflare Image Resizing kullan.
- `MediaUrlResolver` varyant destekleyecek:
  - `thumbnail`
  - `card`
  - `full`
- `AppCachedImage` opsiyonel variant alacak:

```dart
AppCachedImage(
  imageUrl: imageUrl,
  variant: MediaImageVariant.card,
)
```

- Kart/liste gorselleri `thumbnail` veya `card` kullanacak.
- Fullscreen galeri `full` kullanacak.
- R2 proxy yerine transform destekleyen Cloudflare Worker veya Cloudflare Images delivery URL'i tercih edilecek.

Plan B - Daha basit MVP:

- Upload sirasinda `thumb` ve `medium` varyantlari uret.
- `media_files` tablosuna `thumbnail_url` ve `medium_url` kolonlari ekle.
- Mevcut dosyalar icin backfill planla.

Oneri:

- Cloudflare hesabinda Image Resizing/Images aciksa Plan A.
- Degilse MVP icin upload sirasinda `thumb` ve `medium` varyantlari.

Dogulama:

- Liste/kart gorselleri orijinal 5-10 MB dosyayi indirmemeli.
- Android/iOS dusuk baglantida gorsel yukleme suresi dusmeli.
- Eski URL'ler backward compatible kalmali.

## P1 - Flutter Baslangic ve Metadata Cache

### 5. `main.dart` bootstrap akisi degistirilecek

Mevcut problem:

- `lib/main.dart` icinde `runApp()` oncesi su islemler bekleniyor:
  - `SupabaseConfig.initialize()`
  - `initializeDateFormatting('tr_TR')`
  - Kosullu `Firebase.initializeApp()`
- Bu cold start suresini artirabilir.

Plan:

- Yeni bootstrap state olustur:
  - `lib/core/bootstrap/app_bootstrap.dart`
  - `appBootstrapProvider`
- `main.dart` sadece minimum baslangic yapacak:
  - `WidgetsFlutterBinding.ensureInitialized()`
  - `runApp(const ProviderScope(child: ServioApp()))`
- Supabase init auth icin zorunluysa splash arkasinda bekletilecek.
- Firebase init lazy yapilacak:
  - Uygulama acildiktan sonra,
  - Kullanici notification akisina yaklasinca,
  - veya post-frame async task olarak.
- `initializeDateFormatting` de splash/bootstrap arkasina alinabilir.

Dogulama:

- Auth session restore bozulmamali.
- Splash ekrani kontrollu loading/error gostermeli.
- FCM kapaliyken Firebase init hic calismamali.
- `flutter analyze`
- `flutter test`

### 6. Kategori/sehir metadata icin stale-while-revalidate cache

Mevcut durum:

- Riverpod `FutureProvider` app session icinde cache saglar.
- Persistent TTL cache yoktur; app restart sonrasi kategoriler ve sehirler tekrar Supabase'den gelir.
- `shared_preferences` dependency vardir, ancak metadata cache'i icin kullanilmiyor.

Plan:

- Yeni servis ekle:
  - `lib/core/cache/metadata_cache_store.dart`
- `shared_preferences` ile JSON cache tutulur:
  - `categories`
  - `service_cities`
  - `service_regions`
  - `provider_document_types`
- Her cache entry su alanlari tasir:
  - `version`
  - `fetchedAt`
  - `payload`
- Onerilen TTL:
  - Kategoriler: 24 saat
  - Sehirler/ilceler: 7 gun
  - Provider document types: 24 saat
- Repository pattern:
  - Cache varsa once onu dondur.
  - Arka planda Supabase'den yenile.
  - Yeni data gelirse provider invalidate/update et.
- Daha temiz mimari icin Supabase repository'nin ustune cached repository eklenebilir:
  - `CachedCatalogRepository`
  - `CachedProfileSetupMetadataRepository`

Dogulama:

- Offline acilista cache varsa kategori/sehir listesi gorunmeli.
- TTL dolunca data yenilenmeli.
- Supabase hata verirse eski cache kullanilmali.
- Unit test senaryolari:
  - Fresh cache
  - Expired cache
  - Network failure fallback

## P2 - Next Config ve Bundle Gorunurlugu

### 7. `next.config.ts` duzenlenecek

Mevcut problem:

- `admin-web/next.config.ts` pratikte bos.
- Next.js default gzip compression sagladigi icin `compress: true` kritik degil.
- `poweredByHeader: false` anlamli bir hardening adimidir.
- Cache Components kullanilacaksa `cacheComponents: true` eklenmeli.

Hedef config:

```ts
import type { NextConfig } from "next";
import withBundleAnalyzer from "@next/bundle-analyzer";

const nextConfig: NextConfig = {
  poweredByHeader: false,
  cacheComponents: true,
};

export default withBundleAnalyzer({
  enabled: process.env.ANALYZE === "true",
})(nextConfig);
```

Dogulama:

- `npm run typecheck`
- `npm run build`
- `ANALYZE=true npm run build`

### 8. Bundle analiz scriptleri eklenecek

Admin web:

- Dev dependency:
  - `@next/bundle-analyzer`
- Scriptler:

```json
{
  "scripts": {
    "analyze": "ANALYZE=true next build",
    "check": "npm run lint && npm run typecheck && npm run build"
  }
}
```

Flutter:

- Dokuman veya script olarak eklenecek komutlar:

```bash
flutter build apk --release --analyze-size
flutter build appbundle --release --analyze-size
flutter build ios --release --analyze-size
```

- `--tree-shake-icons` release buildlerde cogu senaryoda zaten devrededir; yine de release dokumaninda kontrol maddesi olarak yer alabilir.

Dogulama:

- Web bundle raporu aciliyor mu?
- Flutter analyze size ciktisi olusuyor mu?
- CI varsa rapor artifact olarak saklanabilir.

## Onerilen Uygulama Sirasi

1. `computeDocStats()` RPC fix'i.
2. Dashboard snapshot/recent activity RPC.
3. Dashboard cache.
4. Metadata persistent cache.
5. `main.dart` bootstrap refactor.
6. Image resize/variant pipeline.
7. Next config hardening.
8. Bundle analyzer ve build scriptleri.

## Riskler

- Dashboard cache eklenirken admin aksiyonlarindan sonra invalidation unutulursa eski metrik gosterilir.
- Bootstrap refactor auth redirect davranisini bozabilir; splash/auth testleri sarttir.
- Image pipeline secimi Cloudflare hesabindaki ozelliklere baglidir; once hangi urunun kullanilacagi netlesmelidir.
- Metadata cache'te eski kategori silinirse kullanici eski kategoriyle form gonderebilir; submit sirasinda server hatasi duzgun gosterilmelidir.

## Basari Kriterleri

- Dashboard render basina Supabase cagrisi 12'den en fazla 2-3'e duser.
- Provider doc stats JS tarafinda filtrelenmez, SQL aggregate ile gelir.
- Mobilde kategori/sehir listeleri cold start sonrasi tekrar tekrar Supabase'e gitmez.
- Kart gorselleri orijinal dosya yerine kucuk varyant indirir.
- Su kontroller gecer:
  - `flutter analyze`
  - `flutter test`
  - `npm run lint`
  - `npm run typecheck`
  - `npm run build`
