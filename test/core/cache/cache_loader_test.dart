import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hive/hive.dart';
import 'package:servio/core/cache/cache_loader.dart';
import 'package:servio/core/cache/hive_cache_store.dart';

class _CacheModel {
  const _CacheModel(this.id, this.label);

  final String id;
  final String label;

  factory _CacheModel.fromJson(Map<String, dynamic> json) {
    return _CacheModel(json['id'] as String, json['label'] as String);
  }

  Map<String, dynamic> toJson() => {'id': id, 'label': label};
}

void main() {
  setUp(() async {
    HiveCacheStore.skipCache = false;
    if (!Hive.isBoxOpen(HiveCacheStore.boxName)) {
      await Hive.openBox<String>(HiveCacheStore.boxName);
    }
    await HiveCacheStore.clearAll();
  });

  tearDown(() async {
    await HiveCacheStore.clearAll();
    HiveCacheStore.skipCache = true;
  });

  group('CacheLoader', () {
    test('returns fresh cache without immediate network fetch', () async {
      var fetchCount = 0;
      await HiveCacheStore.write(
        key: 'cache:test:model',
        toJson: (model) => model.toJson(),
        data: const _CacheModel('cached', 'Cached'),
      );

      final provider = FutureProvider<_CacheModel>((ref) {
        return CacheLoader.loadWithCache<_CacheModel>(
          ref: ref,
          cacheKey: 'cache:test:model',
          fromJson: _CacheModel.fromJson,
          ttl: const Duration(minutes: 1),
          fetch: () async {
            fetchCount++;
            return const _CacheModel('fresh', 'Fresh');
          },
          onCacheWrite: (model) => HiveCacheStore.write(
            key: 'cache:test:model',
            toJson: (item) => item.toJson(),
            data: model,
          ),
        );
      });
      final container = ProviderContainer();
      addTearDown(container.dispose);

      final result = await container.read(provider.future);

      expect(result.id, 'cached');
      expect(fetchCount, 0);
    });

    test('returns stale cache when network fetch fails', () async {
      final box = Hive.box<String>(HiveCacheStore.boxName);
      await box.put(
        'cache:test:stale',
        jsonEncode({
          'p': jsonEncode(const _CacheModel('stale', 'Stale').toJson()),
          'f': DateTime.now()
              .subtract(const Duration(hours: 2))
              .millisecondsSinceEpoch,
          'v': 1,
        }),
      );

      final provider = FutureProvider<_CacheModel>((ref) {
        return CacheLoader.loadWithCache<_CacheModel>(
          ref: ref,
          cacheKey: 'cache:test:stale',
          fromJson: _CacheModel.fromJson,
          ttl: const Duration(minutes: 1),
          fetch: () => throw Exception('offline'),
          onCacheWrite: (model) => HiveCacheStore.write(
            key: 'cache:test:stale',
            toJson: (item) => item.toJson(),
            data: model,
          ),
        );
      });
      final container = ProviderContainer();
      addTearDown(container.dispose);

      final result = await container.read(provider.future);

      expect(result.id, 'stale');
    });
  });
}
