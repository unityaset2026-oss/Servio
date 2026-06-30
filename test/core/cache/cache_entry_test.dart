import 'package:flutter_test/flutter_test.dart';
import 'package:servio/core/cache/cache_entry.dart';

void main() {
  group('CacheEntry', () {
    test('isExpired returns false when age is inside ttl', () {
      final entry = CacheEntry(
        data: 'value',
        fetchedAt: DateTime.now()
            .subtract(const Duration(seconds: 10))
            .millisecondsSinceEpoch,
        version: 1,
      );

      expect(entry.isExpired(const Duration(minutes: 1)), isFalse);
    });

    test('isExpired returns true when age is past ttl', () {
      final entry = CacheEntry(
        data: 'value',
        fetchedAt: DateTime.now()
            .subtract(const Duration(minutes: 2))
            .millisecondsSinceEpoch,
        version: 1,
      );

      expect(entry.isExpired(const Duration(minutes: 1)), isTrue);
    });
  });
}
