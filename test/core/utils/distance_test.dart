import 'package:flutter_test/flutter_test.dart';
import 'package:servio/core/utils/distance.dart';

void main() {
  group('haversineKm', () {
    test('returns 0 for same point', () {
      final d = haversineKm(
        lat1: 41.0082,
        lon1: 28.9784,
        lat2: 41.0082,
        lon2: 28.9784,
      );
      expect(d, closeTo(0, 0.001));
    });

    test('calculates distance between Kadikoy and Besiktas', () {
      // Kadıköy ~ (40.9919, 29.0276), Beşiktaş ~ (41.0424, 29.0075)
      final d = haversineKm(
        lat1: 40.9919,
        lon1: 29.0276,
        lat2: 41.0424,
        lon2: 29.0075,
      );
      // Approx 5.8 km
      expect(d, greaterThan(5.0));
      expect(d, lessThan(7.0));
    });

    test('calculates long distance', () {
      final d = haversineKm(
        lat1: 41.0082,
        lon1: 28.9784,
        lat2: 39.9334,
        lon2: 32.8597,
      );
      // Istanbul to Ankara ~ 350 km
      expect(d, greaterThan(300));
      expect(d, lessThan(400));
    });
  });
}
