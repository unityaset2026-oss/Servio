import 'dart:convert';

import 'package:hive/hive.dart';

import '../utils/non_blocking_error_logger.dart';
import 'cache_entry.dart';
import 'cache_policy.dart';

class HiveCacheStore {
  const HiveCacheStore._();

  static const boxName = 'servio_cache';

  static bool _initFailed = false;

  /// Set to true in tests where cache isolation is needed.
  static bool skipCache = false;

  static Future<Box<String>?> get _box async {
    if (_initFailed || skipCache) return null;
    try {
      if (Hive.isBoxOpen(boxName)) return Hive.box(boxName);
      return await Hive.openBox<String>(boxName);
    } catch (error) {
      _initFailed = true;
      logNonBlockingError('HiveCacheStore: open box failed', error);
      return null;
    }
  }

  static Future<CacheEntry<T>?> read<T>({
    required String key,
    required T Function(Map<String, dynamic>) fromJson,
    required Duration ttl,
  }) async {
    try {
      final box = await _box;
      if (box == null) return null;
      final raw = box.get(key);
      if (raw == null) return null;

      final envelope = jsonDecode(raw) as Map<String, dynamic>;
      final payload =
          jsonDecode(envelope['p'] as String) as Map<String, dynamic>;
      final fetchedAt = envelope['f'] as int;
      final version = envelope['v'] as int;

      return CacheEntry(
        data: fromJson(payload),
        fetchedAt: fetchedAt,
        version: version,
      );
    } catch (error) {
      logNonBlockingError('HiveCacheStore: read failed for $key', error);
      return null;
    }
  }

  static Future<void> write<T>({
    required String key,
    required Map<String, dynamic> Function(T) toJson,
    required T data,
    int version = 1,
  }) async {
    try {
      final box = await _box;
      if (box == null) return;
      final envelope = jsonEncode({
        'p': jsonEncode(toJson(data)),
        'f': DateTime.now().millisecondsSinceEpoch,
        'v': version,
      });
      await box.put(key, envelope);
    } catch (error) {
      logNonBlockingError('HiveCacheStore: write failed for $key', error);
    }
  }

  static Future<CacheEntry<List<T>>?> readList<T>({
    required String key,
    required T Function(Map<String, dynamic>) fromJson,
    required Duration ttl,
  }) async {
    try {
      final box = await _box;
      if (box == null) return null;
      final raw = box.get(key);
      if (raw == null) return null;

      final envelope = jsonDecode(raw) as Map<String, dynamic>;
      final payloadList = jsonDecode(envelope['p'] as String) as List;
      final fetchedAt = envelope['f'] as int;
      final version = envelope['v'] as int;

      final data = <T>[];
      for (final item in payloadList) {
        if (item is! Map<String, dynamic>) continue;
        try {
          data.add(fromJson(item));
        } catch (_) {
          // Skip stale cache rows that no longer match the current model.
        }
      }

      return CacheEntry(data: data, fetchedAt: fetchedAt, version: version);
    } catch (error) {
      logNonBlockingError('HiveCacheStore: read list failed for $key', error);
      return null;
    }
  }

  static Future<void> writeList<T>({
    required String key,
    required Map<String, dynamic> Function(T) toJson,
    required List<T> data,
    int version = 1,
  }) async {
    try {
      final box = await _box;
      if (box == null) return;
      final payloadList = jsonEncode(data.map((item) => toJson(item)).toList());
      final envelope = jsonEncode({
        'p': payloadList,
        'f': DateTime.now().millisecondsSinceEpoch,
        'v': version,
      });
      await box.put(key, envelope);
    } catch (error) {
      logNonBlockingError('HiveCacheStore: write list failed for $key', error);
    }
  }

  static Future<void> clear(String key) async {
    try {
      final box = await _box;
      if (box == null) return;
      await box.delete(key);
    } catch (error) {
      logNonBlockingError('HiveCacheStore: clear failed for $key', error);
    }
  }

  static Future<void> clearByPrefix(String prefix) async {
    try {
      final box = await _box;
      if (box == null) return;
      final keysToDelete = box.keys.where((k) => k.startsWith(prefix)).toList();
      await box.deleteAll(keysToDelete);
    } catch (error) {
      logNonBlockingError(
        'HiveCacheStore: clear by prefix failed for $prefix',
        error,
      );
    }
  }

  static Future<void> clearAll() async {
    try {
      final box = await _box;
      if (box == null) return;
      await box.clear();
    } catch (error) {
      logNonBlockingError('HiveCacheStore: clear all failed', error);
    }
  }

  static Future<void> cleanExpired() async {
    try {
      final box = await _box;
      if (box == null) return;
      final keysToDelete = <String>[];
      final now = DateTime.now().millisecondsSinceEpoch;

      for (final key in box.keys) {
        final raw = box.get(key);
        if (raw == null) continue;
        try {
          final envelope = jsonDecode(raw) as Map<String, dynamic>;
          final fetchedAt = envelope['f'] as int;
          final age = now - fetchedAt;
          final ttl = _ttlForPrefix(key);
          if (ttl != null && age > ttl.inMilliseconds) {
            keysToDelete.add(key);
          }
        } catch (error) {
          logNonBlockingError(
            'HiveCacheStore: invalid cached envelope for $key',
            error,
          );
          keysToDelete.add(key);
        }
      }

      if (keysToDelete.isNotEmpty) {
        await box.deleteAll(keysToDelete);
      }
    } catch (error) {
      logNonBlockingError('HiveCacheStore: clean expired failed', error);
    }
  }

  static Duration? _ttlForPrefix(String key) {
    if (key.startsWith(CachePolicy.prefixProfile)) {
      return const Duration(minutes: 30);
    }
    if (key.startsWith(CachePolicy.prefixJobs)) {
      return const Duration(minutes: 5);
    }
    if (key.startsWith(CachePolicy.prefixOffers)) {
      return const Duration(minutes: 5);
    }
    if (key.startsWith(CachePolicy.prefixReviews)) {
      return const Duration(minutes: 10);
    }
    if (key.startsWith(CachePolicy.prefixAppointments)) {
      return const Duration(minutes: 5);
    }
    if (key.startsWith(CachePolicy.prefixCategories)) {
      return const Duration(hours: 24);
    }
    if (key.startsWith(CachePolicy.prefixCities)) {
      return const Duration(days: 7);
    }
    if (key.startsWith(CachePolicy.prefixRegions)) {
      return const Duration(days: 7);
    }
    if (key.startsWith(CachePolicy.prefixDocTypes)) {
      return const Duration(hours: 24);
    }
    if (key.startsWith(CachePolicy.prefixFavorites)) {
      return const Duration(minutes: 15);
    }
    if (key.startsWith(CachePolicy.prefixNotifications)) {
      return const Duration(minutes: 2);
    }
    if (key.startsWith(CachePolicy.prefixCatalog)) {
      return const Duration(minutes: 30);
    }
    if (key.startsWith(CachePolicy.prefixProviderProfile)) {
      return const Duration(hours: 1);
    }
    if (key.startsWith(CachePolicy.prefixPortfolio)) {
      return const Duration(hours: 1);
    }
    return null;
  }
}
