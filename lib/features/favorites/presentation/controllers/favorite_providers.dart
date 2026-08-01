import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/cache/cache_entry.dart';
import '../../../../core/cache/cache_policy.dart';
import '../../../../core/cache/hive_cache_store.dart';
import '../../../../core/errors/repository_exception.dart';
import '../../../../core/services/supabase_provider.dart';
import '../../data/favorite_provider_repository.dart';
import '../../domain/favorite_provider.dart';

final favoriteProviderRepositoryProvider = Provider<FavoriteProviderRepository>(
  (ref) {
    return FavoriteProviderRepository(ref.watch(supabaseClientProvider));
  },
);

class FavoriteListState {
  const FavoriteListState({
    this.favorites = const [],
    this.isLoading = false,
    this.failure,
  });

  final List<FavoriteProvider> favorites;
  final bool isLoading;
  final RepositoryException? failure;
}

class FavoriteListController extends StateNotifier<FavoriteListState> {
  FavoriteListController(this._repository) : super(const FavoriteListState());

  final FavoriteProviderRepository _repository;

  Future<void> loadFavorites(String customerId) async {
    final cacheKey = '${CachePolicy.prefixFavorites}:$customerId';
    final CacheEntry<List<FavoriteProvider>>? cached =
        await HiveCacheStore.readList<FavoriteProvider>(
          key: cacheKey,
          fromJson: FavoriteProvider.fromJson,
          ttl: CachePolicy.ttlFavorites,
        );
    if (cached != null && !cached.isExpired(CachePolicy.ttlFavorites)) {
      state = FavoriteListState(favorites: cached.data);
    }

    if (state.favorites.isEmpty) {
      state = const FavoriteListState(isLoading: true);
    }
    try {
      final favorites = await _repository.getFavorites(customerId);
      state = FavoriteListState(favorites: favorites);
      await HiveCacheStore.writeList(
        key: cacheKey,
        toJson: (f) => f.toJson(),
        data: favorites,
      );
    } on RepositoryException catch (e) {
      if (state.favorites.isNotEmpty) {
        return;
      }
      if (state.favorites.isEmpty && cached != null) {
        state = FavoriteListState(favorites: cached.data);
        return;
      }
      state = FavoriteListState(failure: e);
    }
  }

  Future<void> remove(String customerId, String providerId) async {
    try {
      await _repository.removeFavorite(
        customerId: customerId,
        providerId: providerId,
      );
      await HiveCacheStore.clearByPrefix(CachePolicy.prefixFavorites);
      await loadFavorites(customerId);
    } on RepositoryException catch (e) {
      state = FavoriteListState(failure: e);
    }
  }
}

final favoriteListControllerProvider =
    StateNotifierProvider.autoDispose<
      FavoriteListController,
      FavoriteListState
    >((ref) {
      return FavoriteListController(
        ref.watch(favoriteProviderRepositoryProvider),
      );
    });

final isFavoriteProvider =
    FutureProvider.family<bool, ({String customerId, String providerId})>((
      ref,
      params,
    ) async {
      final repo = ref.watch(favoriteProviderRepositoryProvider);
      return repo.isFavorite(
        customerId: params.customerId,
        providerId: params.providerId,
      );
    });

/// Manages favorite toggle with optimistic updates.
class FavoriteToggleController extends StateNotifier<bool?> {
  FavoriteToggleController(this._repository, this._customerId, this._providerId)
    : super(null);

  final FavoriteProviderRepository _repository;
  final String _customerId;
  final String _providerId;

  Future<void> toggle() async {
    if (state == null) return;
    final wasFavorite = state!;
    state = !wasFavorite; // Optimistic

    try {
      if (wasFavorite) {
        await _repository.removeFavorite(
          customerId: _customerId,
          providerId: _providerId,
        );
      } else {
        await _repository.addFavorite(
          customerId: _customerId,
          providerId: _providerId,
        );
      }
      await HiveCacheStore.clearByPrefix(CachePolicy.prefixFavorites);
    } on RepositoryException {
      if (!mounted) return;
      state = wasFavorite; // Revert on failure
    }
  }

  Future<void> check() async {
    try {
      final isFavorite = await _repository.isFavorite(
        customerId: _customerId,
        providerId: _providerId,
      );
      if (!mounted) return;
      state = isFavorite;
    } on RepositoryException {
      if (!mounted) return;
      state = false;
    }
  }
}

final favoriteToggleControllerProvider = StateNotifierProvider.autoDispose
    .family<
      FavoriteToggleController,
      bool?,
      ({String customerId, String providerId})
    >((ref, params) {
      return FavoriteToggleController(
        ref.watch(favoriteProviderRepositoryProvider),
        params.customerId,
        params.providerId,
      );
    });
