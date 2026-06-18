import 'package:flutter_test/flutter_test.dart';
import 'package:servio/core/utils/distance.dart';

void main() {
  group('haversineKm', () {
    test('returns zero for same coordinates', () {
      final d = haversineKm(
        lat1: 41.0082,
        lon1: 28.9784,
        lat2: 41.0082,
        lon2: 28.9784,
      );
      expect(d, closeTo(0.0, 0.001));
    });

    test('calculates known distance accurately', () {
      // Istanbul (Taksim) to Istanbul (Kadikoy): ~5.5 km
      final d = haversineKm(
        lat1: 41.0369,
        lon1: 28.9853,
        lat2: 40.9910,
        lon2: 29.0281,
      );
      expect(d, greaterThan(5.0));
      expect(d, lessThan(7.0));
    });

    test('calculates long distance correctly', () {
      // Istanbul to Ankara: ~350 km
      final d = haversineKm(
        lat1: 41.0082,
        lon1: 28.9784,
        lat2: 39.9334,
        lon2: 32.8597,
      );
      expect(d, greaterThan(340));
      expect(d, lessThan(360));
    });

    test('is symmetric', () {
      final d1 = haversineKm(
        lat1: 41.0082,
        lon1: 28.9784,
        lat2: 40.9910,
        lon2: 29.0281,
      );
      final d2 = haversineKm(
        lat1: 40.9910,
        lon1: 29.0281,
        lat2: 41.0082,
        lon2: 28.9784,
      );
      expect(d1, closeTo(d2, 0.001));
    });

    test('handles negative coordinates', () {
      final d = haversineKm(
        lat1: -0.1807,
        lon1: -78.4678,
        lat2: -12.0464,
        lon2: -77.0428,
      );
      expect(d, greaterThan(1200));
      expect(d, lessThan(1400));
    });
  });
}
