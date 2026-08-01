import 'package:flutter_test/flutter_test.dart';
import 'package:hive/hive.dart';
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

  group('HiveCacheStore', () {
    test('writes and reads a single model', () async {
      await HiveCacheStore.write(
        key: 'cache:test:one',
        toJson: (model) => model.toJson(),
        data: const _CacheModel('1', 'One'),
      );

      final cached = await HiveCacheStore.read<_CacheModel>(
        key: 'cache:test:one',
        fromJson: _CacheModel.fromJson,
        ttl: const Duration(minutes: 1),
      );

      expect(cached, isNotNull);
      expect(cached!.data.id, '1');
      expect(cached.data.label, 'One');
    });

    test('writes and reads a model list', () async {
      await HiveCacheStore.writeList(
        key: 'cache:test:list',
        toJson: (model) => model.toJson(),
        data: const [_CacheModel('1', 'One'), _CacheModel('2', 'Two')],
      );

      final cached = await HiveCacheStore.readList<_CacheModel>(
        key: 'cache:test:list',
        fromJson: _CacheModel.fromJson,
        ttl: const Duration(minutes: 1),
      );

      expect(cached, isNotNull);
      expect(cached!.data.map((item) => item.label), ['One', 'Two']);
    });

    test('clearByPrefix removes only matching keys', () async {
      await HiveCacheStore.write(
        key: 'cache:test:a',
        toJson: (model) => model.toJson(),
        data: const _CacheModel('1', 'One'),
      );
      await HiveCacheStore.write(
        key: 'cache:other:a',
        toJson: (model) => model.toJson(),
        data: const _CacheModel('2', 'Two'),
      );

      await HiveCacheStore.clearByPrefix('cache:test');

      final removed = await HiveCacheStore.read<_CacheModel>(
        key: 'cache:test:a',
        fromJson: _CacheModel.fromJson,
        ttl: const Duration(minutes: 1),
      );
      final kept = await HiveCacheStore.read<_CacheModel>(
        key: 'cache:other:a',
        fromJson: _CacheModel.fromJson,
        ttl: const Duration(minutes: 1),
      );

      expect(removed, isNull);
      expect(kept, isNotNull);
    });
  });
}
