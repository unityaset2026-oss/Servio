import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/cache/cache_loader.dart';
import '../../../../core/cache/cache_policy.dart';
import '../../../../core/cache/hive_cache_store.dart';
import '../../../../core/data/page_request.dart';
import '../../../../core/config/supabase_config.dart';
import '../../../../core/errors/repository_exception.dart';
import '../../../../core/services/supabase_provider.dart';
import '../../../../core/state/async_controller_state.dart';
import '../../data/catalog_repository.dart';
import '../../data/nearby_places_repository.dart';
import '../../domain/category.dart';
import '../../domain/provider_search_result.dart';

final catalogRepositoryProvider = Provider<CatalogRepository>((ref) {
  return CatalogRepository(ref.watch(supabaseClientProvider));
});

final nearbyPlacesRepositoryProvider = Provider<NearbyPlacesRepository>((ref) {
  return NearbyPlacesRepository();
});

final activeCategoriesProvider = FutureProvider<List<Category>>((ref) async {
  if (!SupabaseConfig.hasCredentials) return const <Category>[];

  return CacheLoader.loadListWithCache<Category>(
    ref: ref,
    cacheKey: CachePolicy.prefixCategories,
    fromJson: Category.fromJson,
    ttl: CachePolicy.ttlCategories,
    fetch: () => ref.watch(catalogRepositoryProvider).getCategories(),
    onCacheWrite: (data) => HiveCacheStore.writeList(
      key: CachePolicy.prefixCategories,
      toJson: (c) => c.toJson(),
      data: data,
    ),
  );
});

final categoriesProvider = activeCategoriesProvider;

final catalogControllerProvider =
    StateNotifierProvider<
      CatalogController,
      AsyncControllerState<List<Category>>
    >((ref) {
      return CatalogController(ref.watch(catalogRepositoryProvider));
    });

class CatalogController
    extends StateNotifier<AsyncControllerState<List<Category>>> {
  CatalogController(this._repository) : super(const AsyncControllerState());

  final CatalogRepository _repository;

  Future<void> loadCategories({
    bool onlyActive = true,
    PageRequest page = const PageRequest(pageSize: PageRequest.maxPageSize),
  }) async {
    state = state.copyWith(isLoading: true, clearError: true);
    try {
      if (!SupabaseConfig.hasCredentials) {
        state = state.copyWith(isLoading: false, data: const <Category>[]);
        return;
      }

      final categories = await _repository.getCategories(
        onlyActive: onlyActive,
        page: page,
      );
      state = state.copyWith(isLoading: false, data: categories);
    } catch (error) {
      state = state.copyWith(
        isLoading: false,
        error: repositoryExceptionFromObject(error),
      );
    }
  }
}

// --- Provider Search ---

class ProviderSearchFilters {
  const ProviderSearchFilters({
    this.query,
    this.categoryId,
    this.city,
    this.district,
    this.minRating,
    this.sortBy = 'rating',
  });

  final String? query;
  final String? categoryId;
  final String? city;
  final String? district;
  final double? minRating;
  final String sortBy;

  bool get hasActiveFilters =>
      categoryId != null ||
      city != null ||
      district != null ||
      minRating != null;

  ProviderSearchFilters copyWith({
    String? query,
    String? categoryId,
    String? city,
    String? district,
    double? minRating,
    String? sortBy,
    bool clearCategory = false,
    bool clearCity = false,
    bool clearDistrict = false,
    bool clearMinRating = false,
  }) {
    return ProviderSearchFilters(
      query: query ?? this.query,
      categoryId: clearCategory ? null : (categoryId ?? this.categoryId),
      city: clearCity ? null : (city ?? this.city),
      district: clearDistrict ? null : (district ?? this.district),
      minRating: clearMinRating ? null : (minRating ?? this.minRating),
      sortBy: sortBy ?? this.sortBy,
    );
  }
}

class ProviderSearchState {
  const ProviderSearchState({
    this.results = const [],
    this.isLoading = false,
    this.filters = const ProviderSearchFilters(),
    this.failure,
  });

  final List<ProviderSearchResult> results;
  final bool isLoading;
  final ProviderSearchFilters filters;
  final RepositoryException? failure;
}

class ProviderSearchController extends StateNotifier<ProviderSearchState> {
  ProviderSearchController(this._repository)
    : super(const ProviderSearchState());

  final CatalogRepository _repository;
  int _searchRequestId = 0;

  Future<void> search(
    ProviderSearchFilters filters, {
    PageRequest page = const PageRequest(),
  }) async {
    final requestId = ++_searchRequestId;
    state = ProviderSearchState(isLoading: true, filters: filters);

    final cacheKey = _cacheKeyForFilters(filters, page);
    final cached = await HiveCacheStore.readList<ProviderSearchResult>(
      key: cacheKey,
      fromJson: ProviderSearchResult.fromJson,
      ttl: CachePolicy.ttlCatalog,
    );
    if (cached != null && !cached.isExpired(CachePolicy.ttlCatalog)) {
      if (requestId != _searchRequestId) return;
      state = ProviderSearchState(results: cached.data, filters: filters);
    }

    try {
      final results = await _repository.searchProviders(
        query: filters.query,
        categoryId: filters.categoryId,
        city: filters.city,
        district: filters.district,
        minRating: filters.minRating,
        sortBy: filters.sortBy,
        page: page,
      );
      if (requestId != _searchRequestId) return;
      state = ProviderSearchState(results: results, filters: filters);
      await HiveCacheStore.writeList(
        key: cacheKey,
        toJson: (p) => p.toJson(),
        data: results,
      );
    } on RepositoryException catch (e) {
      if (requestId != _searchRequestId) return;
      if (state.results.isNotEmpty) return;
      if (cached != null) {
        state = ProviderSearchState(results: cached.data, filters: filters);
        return;
      }
      state = ProviderSearchState(filters: filters, failure: e);
    }
  }

  String _cacheKeyForFilters(ProviderSearchFilters filters, PageRequest page) {
    return [
      CachePolicy.prefixCatalog,
      'search',
      filters.query?.trim().toLowerCase() ?? '',
      filters.categoryId ?? '',
      filters.city ?? '',
      filters.district ?? '',
      filters.minRating?.toStringAsFixed(1) ?? '',
      filters.sortBy,
      page.from,
      page.effectivePageSize,
    ].join(':');
  }
}

final providerSearchControllerProvider =
    StateNotifierProvider.autoDispose<
      ProviderSearchController,
      ProviderSearchState
    >((ref) {
      return ProviderSearchController(ref.watch(catalogRepositoryProvider));
    });
