import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../utils/non_blocking_error_logger.dart';
import 'hive_cache_store.dart';

class CacheLoader {
  const CacheLoader._();

  static const _backgroundRefreshMinAge = Duration(seconds: 30);

  static Future<T> loadWithCache<T>({
    required Ref ref,
    required String cacheKey,
    required T Function(Map<String, dynamic>) fromJson,
    required Duration ttl,
    required Future<T> Function() fetch,
    required Future<void> Function(T data) onCacheWrite,
  }) async {
    final cached = await HiveCacheStore.read<T>(
      key: cacheKey,
      fromJson: fromJson,
      ttl: ttl,
    );

    if (cached != null && !cached.isExpired(ttl)) {
      if (cached.age >= _backgroundRefreshMinAge) {
        _refreshInBackground(ref, fetch, (data) => onCacheWrite(data));
      }
      return cached.data;
    }

    try {
      final data = await fetch();
      await onCacheWrite(data);
      return data;
    } catch (_) {
      if (cached != null) return cached.data;
      rethrow;
    }
  }

  static Future<List<T>> loadListWithCache<T>({
    required Ref ref,
    required String cacheKey,
    required T Function(Map<String, dynamic>) fromJson,
    required Duration ttl,
    required Future<List<T>> Function() fetch,
    required Future<void> Function(List<T> data) onCacheWrite,
  }) async {
    final cached = await HiveCacheStore.readList<T>(
      key: cacheKey,
      fromJson: fromJson,
      ttl: ttl,
    );

    if (cached != null && !cached.isExpired(ttl)) {
      if (cached.age >= _backgroundRefreshMinAge) {
        _refreshListInBackground(ref, fetch, (data) => onCacheWrite(data));
      }
      return cached.data;
    }

    try {
      final data = await fetch();
      await onCacheWrite(data);
      return data;
    } catch (_) {
      if (cached != null) return cached.data;
      rethrow;
    }
  }

  static Future<T?> tryLoadFromCache<T>({
    required String cacheKey,
    required T Function(Map<String, dynamic>) fromJson,
    required Duration ttl,
  }) async {
    final cached = await HiveCacheStore.read<T>(
      key: cacheKey,
      fromJson: fromJson,
      ttl: ttl,
    );
    if (cached == null || cached.isExpired(ttl)) return null;
    return cached.data;
  }

  static Future<List<T>?> tryLoadListFromCache<T>({
    required String cacheKey,
    required T Function(Map<String, dynamic>) fromJson,
    required Duration ttl,
  }) async {
    final cached = await HiveCacheStore.readList<T>(
      key: cacheKey,
      fromJson: fromJson,
      ttl: ttl,
    );
    if (cached == null || cached.isExpired(ttl)) return null;
    return cached.data;
  }

  static void _refreshInBackground<T>(
    Ref ref,
    Future<T> Function() fetch,
    Future<void> Function(T data) onCacheWrite,
  ) {
    Future.microtask(() async {
      try {
        final data = await fetch();
        await onCacheWrite(data);
        ref.invalidateSelf();
      } catch (error) {
        logNonBlockingError('CacheLoader: background refresh failed', error);
      }
    });
  }

  static void _refreshListInBackground<T>(
    Ref ref,
    Future<List<T>> Function() fetch,
    Future<void> Function(List<T> data) onCacheWrite,
  ) {
    Future.microtask(() async {
      try {
        final data = await fetch();
        await onCacheWrite(data);
        ref.invalidateSelf();
      } catch (error) {
        logNonBlockingError(
          'CacheLoader: background list refresh failed',
          error,
        );
      }
    });
  }
}
