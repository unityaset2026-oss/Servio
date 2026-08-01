import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:hive/hive.dart';
import 'package:servio/core/cache/hive_cache_store.dart';

Future<void> testExecutable(Future<void> Function() testMain) async {
  HiveCacheStore.skipCache = true;

  setUpAll(() async {
    final dir = Directory.systemTemp.createTempSync('servio_test');
    Hive.init(dir.path);
  });

  tearDownAll(() async {
    try {
      await Hive.close();
    } catch (_) {}
  });

  await testMain();
}
