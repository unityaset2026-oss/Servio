import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/cache/metadata_cache_store.dart';
import '../../../../core/data/page_request.dart';
import '../../../../core/config/supabase_config.dart';
import '../../../../core/errors/repository_exception.dart';
import '../../../../core/services/supabase_provider.dart';
import '../../../../core/state/async_controller_state.dart';
import '../../data/catalog_repository.dart';
import '../../domain/category.dart';
import '../../domain/provider_search_result.dart';

final catalogRepositoryProvider = Provider<CatalogRepository>((ref) {
  return CatalogRepository(ref.watch(supabaseClientProvider));
});

final activeCategoriesProvider = FutureProvider<List<Category>>((ref) async {
  if (!SupabaseConfig.hasCredentials) return const <Category>[];

  // Return cached data while refreshing in background
  final cacheEntry = await MetadataCacheStore.read(MetadataCacheStore.keyCategories);
  if (cacheEntry != null && !cacheEntry.isExpired(MetadataCacheStore.ttlCategories)) {
    try {
      final cached = (jsonDecode(cacheEntry.payload) as List)
          .map((e) => Category.fromJson(e as Map<String, dynamic>))
          .toList();
      // Trigger background refresh
      _refreshCategoriesInBackground(ref);
      return cached;
    } catch (_) {
      // Corrupt cache, fall through to network
    }
  }

  return _fetchAndCacheCategories(ref);
});

Future<List<Category>> _fetchAndCacheCategories(Ref ref) async {
  final categories = await ref.watch(catalogRepositoryProvider).getCategories();
  final payload = jsonEncode(categories.map((c) => c.toJson()).toList());
  await MetadataCacheStore.write(
    MetadataCacheStore.keyCategories,
    payload,
    1,
  );
  return categories;
}

void _refreshCategoriesInBackground(Ref ref) {
  // Use Future.microtask to avoid blocking the current build
  Future.microtask(() async {
    try {
      final categories = await ref.read(catalogRepositoryProvider).getCategories();
      final payload = jsonEncode(categories.map((c) => c.toJson()).toList());
      await MetadataCacheStore.write(
        MetadataCacheStore.keyCategories,
        payload,
        1,
      );
      // Invalidate to trigger UI update with fresh data
      ref.invalidate(activeCategoriesProvider);
    } catch (_) {
      // Silently fail — stale cache is better than nothing
    }
  });
}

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

  Future<void> search(ProviderSearchFilters filters) async {
    state = ProviderSearchState(
      isLoading: true,
      filters: filters,
    );

    try {
      final results = await _repository.searchProviders(
        query: filters.query,
        categoryId: filters.categoryId,
        city: filters.city,
        district: filters.district,
        minRating: filters.minRating,
        sortBy: filters.sortBy,
      );
      state = ProviderSearchState(results: results, filters: filters);
    } on RepositoryException catch (e) {
      state = ProviderSearchState(filters: filters, failure: e);
    }
  }
}

final providerSearchControllerProvider =
    StateNotifierProvider.autoDispose<
      ProviderSearchController,
      ProviderSearchState
    >((ref) {
      return ProviderSearchController(ref.watch(catalogRepositoryProvider));
    });
