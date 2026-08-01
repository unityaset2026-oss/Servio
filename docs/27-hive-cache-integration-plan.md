# 27 — Hive Cache Integration Plan

## 1. Motivasyon

Şu anda tüm business data her ekran açılışında Supabase'den taze çekiliyor. Network yoksa loading spinner takılı kalıyor ya da hata ekranı gösteriliyor. Sadece 4 referans verisi (kategoriler, şehirler, bölgeler, belge tipleri) `MetadataCacheStore` ile `shared_preferences` üzerinde TTL'li cache'leniyor.

**Hedef:** Tüm okuma operasyonlarında `stale-while-revalidate` pattern'i ile önce cache'den anında veriyi gösterip, arkada network'ten tazeleyerek yükleme süresini minimize etmek.

Neden Hive:
- SP UI thread'de çalışır, büyük JSON array'lerde (job list, offer list) takılma yapar
- Hive async + lazy loading ile UI donmaz
- Pure Dart, native dependency yok
- Freezed modellerin `toJson()`/`fromJson()`'u zaten var, TypeAdapter yazmaya gerek yok (JSON string olarak koyacağız)
- Gelecekte offline-first'e geçilirse altyapı hazır olur

---

## 2. Mimari Genel Bakış

```
┌──────────────────────────────────────────────────────┐
│                    UI (ConsumerWidget)                │
│  ref.watch(myProvider) → AsyncValue / ControllerState │
└──────────────────────┬───────────────────────────────┘
                       │
┌──────────────────────▼───────────────────────────────┐
│              Provider (Riverpod)                      │
│  FutureProvider / StateNotifier                       │
│  ┌─────────────────────────────────────────────┐     │
│  │ 1. HiveCacheStore.read(key) → CacheEntry?   │     │
│  │    ↓ fresh ve valid ise → return cache      │     │
│  │    ↓ arkada _refreshInBackground()          │     │
│  │ 2. yoksa → repository.fetch() → Hive yaz   │     │
│  │ 3. hata → cache'te varsa stale göster       │     │
│  └─────────────────────────────────────────────┘     │
└──────────────────────┬───────────────────────────────┘
                       │
┌──────────────────────▼───────────────────────────────┐
│              Repository (Supabase)                    │
│  Sadece network çağrısı, cache bilmez                 │
└──────────────────────────────────────────────────────┘
                       │
┌──────────────────────▼───────────────────────────────┐
│           HiveCacheStore (lib/core/cache/)            │
│  ┌─────────────────────────────────────────────┐     │
│  │ Box<String> → key: "cache:jobs:{userId}"    │     │
│  │ Value: JSON string {"p":...,"f":...,"v":..} │     │
│  │ TTL kontrolü, expire temizliği              │     │
│  └─────────────────────────────────────────────┘     │
└──────────────────────────────────────────────────────┘
```

**Cache repository'de değil, provider'da.** Repository saf data access olarak kalır, cache kararı provider seviyesinde verilir. Bu sayede:
- Repository'ler test edilebilir kalır (mock kolay)
- Her provider kendi cache stratejisini (TTL, key naming) bağımsız belirler
- Chat gibi real-time veriler cache'e girmez

---

## 3. Core Cache Layer — Yeni Dosyalar

### 3.1 `lib/core/cache/hive_cache_store.dart`

Generic, Hive tabanlı cache store. Mevcut `MetadataCacheStore`'un yaptığı her şeyi yapar, ama:
- Generic (`HiveCacheStore<T>`)
- Hive box kullanır (SharedPreferences yerine)
- Herhangi bir model tipini JSON encode/decode ile saklar

```dart
// API tasarımı
class HiveCacheStore<T> {
  const HiveCacheStore._();

  /// Hive box adı (tek box, tüm cache aynı yerde)
  static const _boxName = 'servio_cache';

  /// Key format: "cache:{domain}:{id}"
  /// Örn: "cache:jobs:abc123", "cache:profile:user1"

  static Future<Box<String>> get _box => ...;

  /// Cache'ten T objesi okur, süresi geçmişse null döner
  static Future<CacheEntry<T>?> read<T>(
    String key,
    T Function(Map<String, dynamic>) fromJson,
    Duration ttl,
  );

  /// Cache'e T objesi yazar
  static Future<void> write<T>(
    String key,
    T data,
    T Function(Map<String, dynamic>)? toJson, // freezed model değilse
    {int version = 1},
  );

  /// Birden çok T objesini (liste) okur
  static Future<CacheEntry<List<T>>?> readList<T>(
    String key,
    T Function(Map<String, dynamic>) fromJson,
    Duration ttl,
  );

  /// Birden çok T objesini (liste) yazar
  static Future<void> writeList<T>(
    String key,
    List<T> data,
    T Function(Map<String, dynamic>)? toJson,
    {int version = 1},
  );

  /// Tek bir key siler
  static Future<void> clear(String key);

  /// Prefix ile başlayan tüm key'leri siler (bulk invalidation)
  static Future<void> clearByPrefix(String prefix);

  /// Tüm cache'i siler (logout'ta)
  static Future<void> clearAll();

  /// Süresi geçmiş tüm entry'leri temizler
  static Future<void> cleanExpired();
}
```

### 3.2 `lib/core/cache/cache_entry.dart`

```dart
class CacheEntry<T> {
  final T data;
  final int fetchedAt;   // msSinceEpoch
  final int version;

  bool isExpired(Duration ttl) {
    final age = DateTime.now().millisecondsSinceEpoch - fetchedAt;
    return age > ttl.inMilliseconds;
  }
}
```

### 3.3 `lib/core/cache/cache_policy.dart`

Her veri tipi için TTL ve key prefix tanımları:

```dart
class CachePolicy {
  // Key prefix constants
  static const prefixProfile = 'cache:profile';
  static const prefixJobs = 'cache:jobs';
  static const prefixOffers = 'cache:offers';
  static const prefixReviews = 'cache:reviews';
  static const prefixAppointments = 'cache:appointments';
  static const prefixCategories = 'cache:categories';
  static const prefixCities = 'cache:cities';
  static const prefixRegions = 'cache:regions';
  static const prefixDocTypes = 'cache:doc_types';
  static const prefixFavorites = 'cache:favorites';
  static const prefixNotifications = 'cache:notifications';
  static const prefixCatalog = 'cache:catalog';

  // TTL values
  static const ttlProfile = Duration(minutes: 30);
  static const ttlJobs = Duration(minutes: 5);
  static const ttlOffers = Duration(minutes: 5);
  static const ttlReviews = Duration(minutes: 10);
  static const ttlAppointments = Duration(minutes: 5);
  static const ttlCategories = Duration(hours: 24);
  static const ttlCities = Duration(days: 7);
  static const ttlRegions = Duration(days: 7);
  static const ttlDocTypes = Duration(hours: 24);
  static const ttlFavorites = Duration(minutes: 15);
  static const ttlNotifications = Duration(minutes: 2);
  static const ttlCatalog = Duration(minutes: 30);
  static const ttlProviderProfile = Duration(hours: 1);
  static const ttlPortfolio = Duration(hours: 1);
}
```

### 3.4 `lib/core/cache/cache_loader.dart`

Provider'larda tekrar eden stale-while-revalidate pattern'ini soyutlayan utility:

```dart
class CacheLoader {
  /// FutureProvider için stale-while-revalidate
  /// 1. Cache'ten okur → varsa döner + arkada tazeler
  /// 2. Yoksa network'ten çeker → cache yazar → döner
  /// 3. Network hatasında cache varsa onu döner
  static Future<T> loadWithCache<T>({
    required Ref ref,
    required String cacheKey,
    required T Function(Map<String, dynamic>) fromJson,
    required Duration ttl,
    required Future<T> Function() fetch,
    Future<void> Function(T data)? onCacheWrite,
    bool isList = false,
  });

  /// StateNotifier _load() için cache + fallback
  /// Eğer state'te henüz data yoksa önce cache dener
  static Future<T?> tryLoadFromCache<T>({
    required String cacheKey,
    required T Function(Map<String, dynamic>) fromJson,
    required Duration ttl,
    bool isList = false,
  });
}
```

---

## 4. Provider Entegrasyon Pattern'leri

### 4.1 Pattern A: `FutureProvider` + Stale-While-Revalidate

**Öncesi:**
```dart
final jobByIdProvider = FutureProvider.family<Job?, String>((ref, jobId) async {
  return ref.watch(jobRepositoryProvider).getJob(jobId);
});
```

**Sonrası:**
```dart
final jobByIdProvider = FutureProvider.family<Job?, String>((ref, jobId) async {
  final cacheKey = '${CachePolicy.prefixJobs}:$jobId';

  return CacheLoader.loadWithCache<Job?>(
    ref: ref,
    cacheKey: cacheKey,
    fromJson: Job.fromJson,
    ttl: CachePolicy.ttlJobs,
    fetch: () => ref.watch(jobRepositoryProvider).getJob(jobId),
    isList: false,
  );
});
```

### 4.2 Pattern B: `StateNotifier._load()` + Cache Fallback

**Öncesi:**
```dart
Future<void> _load(Future<List<Job>> Function() operation) async {
  state = state.copyWith(isLoading: true, clearError: true);
  try {
    final jobs = await operation();
    state = state.copyWith(isLoading: false, data: jobs);
  } catch (error) {
    state = state.copyWith(isLoading: false, error: repositoryExceptionFromObject(error));
  }
}
```

**Sonrası:**
```dart
Future<void> _load(Future<List<Job>> Function() operation, String cacheKey) async {
  // 1. Eğer state'te henüz data yoksa, cache'ten dene (anında göster)
  if (state.data == null) {
    final cached = await CacheLoader.tryLoadFromCache<List<Job>>(
      cacheKey: cacheKey,
      fromJson: (json) => Job.fromJson(json as Map<String, dynamic>),
      ttl: CachePolicy.ttlJobs,
      isList: true,
    );
    if (cached != null) {
      state = state.copyWith(data: cached);
      // Veriyi gösterdik, loading state yok — arkada refresh yapılacak
    } else {
      state = state.copyWith(isLoading: true, clearError: true);
    }
  }

  try {
    final jobs = await operation();
    state = state.copyWith(isLoading: false, data: jobs);
    // Başarılı fetch → cache'e yaz
    await HiveCacheStore.writeList(cacheKey, jobs, (j) => j.toJson());
  } catch (error) {
    // Network hatasında cache'te data varsa onu koru
    if (state.data != null) {
      state = state.copyWith(isLoading: false);
      return; // Stale data iyi, error gösterme
    }
    state = state.copyWith(isLoading: false, error: repositoryExceptionFromObject(error));
  }
}
```

### 4.3 Pattern C: Mutation Sonrası Cache Invalidation

```dart
Future<Job?> createJob(Job job) async {
  state = state.copyWith(isLoading: true, clearError: true);
  try {
    final created = await _repository.createJob(job);
    final current = state.data ?? const <Job>[];
    state = state.copyWith(isLoading: false, data: [created, ...current]);

    // Mutation sonrası ilgili cache'i temizle
    await HiveCacheStore.clearByPrefix(cacheKeyPrefix);
    // Ayrıca diğer etkilenen cache'leri de temizle
    await HiveCacheStore.clear('${CachePolicy.prefixJobs}:${created.id}');

    return created;
  } catch (error) { ... }
}
```

### 4.4 Pattern D: Real-Time Stream (Chat) → Cache KULLANILMAZ

Chat mesajları ve emergency job stream'leri Supabase real-time WebSocket ile geliyor. Bunlar cache'e girmez. Chat konuşma listesi (`getMyConversations`) zaten stream provider, cache gereksiz.

### 4.5 Pattern E: Mevcut Metadata Cache → Hive'a Taşı

Mevcut 4 referans verisi cache'i SP'den Hive'a taşınır. `MetadataCacheStore` deprecated olur, silinir.

**Öncesi:**
```dart
final cacheEntry = await MetadataCacheStore.read(MetadataCacheStore.keyCategories);
```

**Sonrası:**
```dart
final cacheEntry = await HiveCacheStore.readList<Category>(
  CachePolicy.prefixCategories,
  Category.fromJson,
  CachePolicy.ttlCategories,
);
```

---

## 5. Hive Initialization

### 5.1 `lib/core/services/hive_service.dart`

```dart
import 'package:hive_flutter/hive_flutter.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final hiveInitializedProvider = FutureProvider<void>((ref) async {
  await Hive.initFlutter();
  await Hive.openBox<String>('servio_cache');
});
```

### 5.2 `main.dart` Entegrasyonu

```dart
void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Hive başlatma (Supabase'den önce, cache her zaman çalışır)
  await Hive.initFlutter();
  await Hive.openBox<String>('servio_cache');

  await Supabase.initialize(...);

  runApp(const ProviderScope(child: MyApp()));
}
```

### 5.3 Logout'ta Cache Temizliği

```dart
// AuthController.signOut() içinde:
Future<void> signOut() async {
  await _repository.signOut();
  await HiveCacheStore.clearAll(); // Tüm cache'i temizle
}
```

---

## 6. Cache Invalidation Stratejisi

| Trigger | Temizlenecek Cache |
|---|---|
| **Job oluşturma / güncelleme** | `cache:jobs:{userId}`, `cache:jobs:{jobId}` |
| **Job silme** | `cache:jobs:{userId}`, `cache:jobs:{jobId}` |
| **Job status değişimi** | `cache:jobs:*` (ilgili user), `cache:offers:{jobId}` |
| **Offer oluşturma** | `cache:offers:{jobId}`, `cache:offers:{providerId}` |
| **Offer kabul/red** | `cache:offers:{jobId}`, `cache:jobs:{customerId}` |
| **Appointment oluşturma** | `cache:appointments:{role}:{userId}` |
| **Appointment status değişimi** | `cache:appointments:*` |
| **Review oluşturma** | `cache:reviews:{revieweeId}`, `cache:profile:{userId}` |
| **Profil güncelleme** | `cache:profile:{userId}`, `cache:providerProfile:{id}` |
| **Favori ekleme/çıkarma** | `cache:favorites:{customerId}` |
| **Portfolio değişikliği** | `cache:portfolio:{providerId}`, `cache:providerProfile:{id}` |
| **Token değişimi / logout** | `clearAll()` |
| **Bildirim okundu** | `cache:notifications:{profileId}` |

**Varsayılan davranış:** Mutation sonrası ilgili prefix'teki tüm key'leri `clearByPrefix` ile temizle. Bir sonraki okumada provider cache'te bulamaz → network'ten taze çeker → yeni cache yazar.

---

## 7. Implementation Phases

### Phase 1 — Foundation (Core Library)

| # | Dosya | İşlem |
|---|---|---|
| 1.1 | `pubspec.yaml` | `hive: ^4.0.0` ve `hive_flutter: ^2.0.0` ekle |
| 1.2 | `lib/core/cache/cache_entry.dart` | **Yeni** — Generic `CacheEntry<T>` |
| 1.3 | `lib/core/cache/cache_policy.dart` | **Yeni** — Key prefix'ler ve TTL sabitleri |
| 1.4 | `lib/core/cache/hive_cache_store.dart` | **Yeni** — Hive tabanlı cache store |
| 1.5 | `lib/core/cache/cache_loader.dart` | **Yeni** — Stale-while-revalidate utility |
| 1.6 | `main.dart` | Hive initialization ekle |
| 1.7 | `AuthController.signOut()` | `HiveCacheStore.clearAll()` ekle |

### Phase 2 — Metadata Cache Migration (SP → Hive)

| # | Dosya | İşlem |
|---|---|---|
| 2.1 | `catalog_providers.dart` | `activeCategoriesProvider` → HiveCacheStore kullansın |
| 2.2 | `profile_setup_metadata_providers.dart` | 3 provider (cities, regions, docTypes) → HiveCacheStore |
| 2.3 | `metadata_cache_store.dart` | **Sil** (artık kullanılmıyor) |

### Phase 3 — High-Impact Screens (En çok okunan / yavaş yüklenen)

| # | Dosya | İşlem |
|---|---|---|
| 3.1 | `job_providers.dart` | `JobController._load()` + `jobByIdProvider` → cache |
| 3.2 | `offer_providers.dart` | `OfferController._load()` + `offerByIdProvider` → cache |
| 3.3 | `profile_view_providers.dart` | `profileViewProvider` → cache |
| 3.4 | `appointment_providers.dart` | `AppointmentController._load()` → cache |
| 3.5 | `review_providers.dart` | `revieweeReviewsProvider` → cache |
| 3.6 | `catalog_providers.dart` | `ProviderSearchController.search()` → cache |

### Phase 4 — Secondary Screens

| # | Dosya | İşlem |
|---|---|---|
| 4.1 | `favorite_providers.dart` | `FavoriteListController.loadFavorites()` → cache |
| 4.2 | `notification_providers.dart` | `NotificationController.loadNotifications()` → cache |
| 4.3 | `customer_home_provider.dart` | `customerHomeDataProvider` → cache |
| 4.4 | `provider_home_provider.dart` | Provider home data → cache |
| 4.5 | `portfolio_providers.dart` | Portfolio list providers → cache |

### Phase 4.5 — Cache Invalidation (Mutation yan etkileri)

Her mutation controller'a `HiveCacheStore.clearByPrefix(...)` çağrısı eklenir:

| # | Controller | Metodlar |
|---|---|---|
| 4.5.1 | `JobController` | `createJob`, `updateJobStatus`, `deleteJob` |
| 4.5.2 | `OfferController` | `updateOfferStatus` |
| 4.5.3 | `OfferCreateController` | Submit sonrası |
| 4.5.4 | `OfferActionController` | Accept/reject sonrası |
| 4.5.5 | `AppointmentController` | `createAppointment`, `updateStatus` |
| 4.5.6 | `ReviewCreateController` | `submitReview` |
| 4.5.7 | `FavoriteToggleController` | `toggle` |
| 4.5.8 | `PortfolioController` | Collection/item CRUD |
| 4.5.9 | `ProfileSetupController` | Profil güncelleme |

---

## 8. Tam Dosya Listesi

### Yeni Dosyalar (5 adet)

```
lib/core/cache/
├── cache_entry.dart          # Generic CacheEntry<T>
├── cache_policy.dart         # Key prefix + TTL sabitleri
├── cache_loader.dart         # Stale-while-revalidate loader utility
└── hive_cache_store.dart     # Hive tabanlı generic cache store
```

### Değişecek Dosyalar

```
pubspec.yaml                                                    # hive, hive_flutter ekle
lib/main.dart                                                   # Hive.initFlutter()
lib/core/cache/metadata_cache_store.dart                        # SİL
lib/features/auth/presentation/controllers/auth_controller.dart # signOut → clearAll

# Phase 2 — Metadata Migration
lib/features/catalog/presentation/controllers/catalog_providers.dart
lib/features/profile/presentation/controllers/profile_setup_metadata_providers.dart

# Phase 3 — High-Impact
lib/features/jobs/presentation/controllers/job_providers.dart
lib/features/jobs/presentation/controllers/job_detail_controller.dart
lib/features/offers/presentation/controllers/offer_providers.dart
lib/features/offers/presentation/controllers/offer_create_controller.dart
lib/features/offers/presentation/controllers/offer_action_controller.dart
lib/features/profile/presentation/controllers/profile_view_providers.dart
lib/features/appointments/presentation/controllers/appointment_providers.dart
lib/features/appointments/presentation/controllers/appointment_create_controller.dart
lib/features/reviews/presentation/controllers/review_providers.dart

# Phase 4 — Secondary
lib/features/favorites/presentation/controllers/favorite_providers.dart
lib/features/notifications/presentation/controllers/notification_providers.dart
lib/features/catalog/presentation/controllers/customer_home_provider.dart
lib/features/catalog/presentation/controllers/provider_home_provider.dart
lib/features/provider_portfolio/presentation/controllers/portfolio_controller.dart
lib/features/provider_portfolio/presentation/controllers/portfolio_providers.dart
lib/features/profile/presentation/controllers/profile_setup_controller.dart
```

### Cache'e GİRMEYECEK Veriler
- **Chat mesajları** — Supabase real-time stream, her an değişir
- **Emergency job stream** — Anlık, milisaniye hassasiyetli
- **Auth session** — Supabase SDK kendi yönetir
- **Payment transactions** — Hassas, her zaman taze olmalı
- **Live locations** — Real-time stream
- **Campaign / promotion** — Admin tarafı, zaten az okunur

---

## 9. Test Stratejisi

### Unit Testler

```
test/core/cache/
├── hive_cache_store_test.dart      # read/write/clear/expire testleri
├── cache_entry_test.dart           # TTL expire lojiği
└── cache_loader_test.dart          # Stale-while-revalidate akış testleri
```

- `HiveCacheStore` testleri `Hive.init()` ile gerçek box kullanarak yapılır (Hive test'te memory backend destekler)
- `CacheLoader.loadWithCache` mock repository ile test edilir:
  - Cache fresh → cache döner, network çağrılmaz
  - Cache expired → network çağrılır, yeni cache yazılır
  - Network error → cache varsa döner, yoksa hata fırlatır
  - Cache corrupt → network'e düşer

### Provider Testleri (Mevcut testlere ek)

- Her provider testinde `HiveCacheStore` mock'lanır (veya `Hive.init()` memory backend)
- Mutation testlerinde cache temizliği doğrulanır
- Mevcut `review_create_controller_test.dart`, `job_provider` testleri güncellenir

---

## 10. Riskler ve Mitigasyon

| Risk | Mitigasyon |
|---|---|
| **Stale data** | TTL'ler kısa tutuldu (5dk iş listeleri, 30dk profil). Kullanıcı kritik ekranlarda pull-to-refresh ile manuel tazeleyebilir |
| **Cache şişmesi** | `cleanExpired()` periyodik çağrılır. Tek box, max boyut yok ama JSON string'ler küçük (bir job listesi ~50KB) |
| **Hive box corruption** | `read()` try-catch ile sarılı, bozuk veride null dönüp network'e düşer. `clearAll()` logout'ta garantili temizlik |
| **Inconsistency (cache + network farklı)** | Mutation anında ilgili cache prefix'i komple temizlenir. Kullanıcı her zaman en kötü ihtimalle bir önceki gerçek veriyi görür |
| **Performans (JSON serialize/deserialize)** | Hive async + lazy loading. Büyük listelerde bile UI thread bloklanmaz. `compute()` isolate kullanımı gerekirse eklenebilir |
| **Migration (SP → Hive)** | Phase 2'de SP cache'den Hive'a geçiş yapılır. İlk açılışta SP'deki eski cache ignore edilir, Hive boşsa network'ten çekilir. Sorunsuz geçiş |

---

## 11. Alternatif Değerlendirme (Neden Drift Değil)

| Kriter | Hive | Drift (SQLite) |
|---|---|---|
| **Setup karmaşıklığı** | `Hive.initFlutter()` + openBox | Migration dosyaları, DAO, codegen |
| **Mevcut codebase'e uyum** | JSON string → freezed modeller hazır | Her model için Table + DAO tanımı gerekir |
| **Schema migration** | Yok (key-value, esnek) | SQL migration dosyaları yönetilmeli |
| **Performans** | Binary, async, lazy loading | SQL index'lerle daha hızlı query |
| **Bu use-case için** | ✅ Yeterli | Overkill |

Drift, relational sorgular (JOIN, WHERE, ORDER BY) gerektiğinde güçlü. Ama bizim cache senaryomuzda her bir key'e bir liste/obje koyup okuyoruz. Karmaşık sorgu yok. O yüzden Hive.

---

## 12. Örnek Akış — Job Listesi Cache

```
1. Kullanıcı "İşlerim" ekranını açar
2. JobController.loadCustomerJobs("user123") çağrılır
3. _load() → state.data null → Hive'dan "cache:jobs:user123" okur
4. Cache'te taze veri var (5dk'dan yeni):
   → state.data = cachedList, isLoading = false
   → UI hemen listeyi gösterir (0ms yükleme)
   → Arkada _refreshCustomerJobsInBackground() tetiklenir
   → Supabase'den taze çeker, Hive'a yazar, ref.invalidate()
5. Cache yok veya expired:
   → state.isLoading = true (spinner)
   → Supabase'den çeker → state.data = freshList, isLoading = false
   → Hive'a yazar
6. Kullanıcı yeni iş oluşturur:
   → createJob() başarılı → HiveCacheStore.clearByPrefix("cache:jobs:user123")
   → UI'da yeni iş anında listeye eklenir (optimistic)
   → Bir sonraki loadCustomerJobs'ta cache miss → taze çekilir
```

---

## 13. Deprecation Path — MetadataCacheStore

| Adım | İşlem |
|---|---|
| **Phase 2'de** | `MetadataCacheStore` kullanan 4 provider Hive'a geçer |
| **Phase 2 sonunda** | `metadata_cache_store.dart` dosyası silinir |
| **Cleanup** | Artık kullanılmayan SP key'leri (`cache_categories`, `cache_cities`, `cache_regions`, `cache_doc_types`) `Hive.initFlutter()` sonrası SP'den temizlenir |
