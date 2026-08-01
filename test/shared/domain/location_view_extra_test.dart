import 'package:flutter_test/flutter_test.dart';
import 'package:servio/shared/domain/location_view_extra.dart';

void main() {
  group('LocationViewExtra', () {
    test('creates with required fields', () {
      const extra = LocationViewExtra(latitude: 41.0, longitude: 29.0);

      expect(extra.latitude, 41.0);
      expect(extra.longitude, 29.0);
      expect(extra.city, isNull);
      expect(extra.district, isNull);
      expect(extra.address, isNull);
    });

    test('creates with all fields', () {
      const extra = LocationViewExtra(
        latitude: 39.9334,
        longitude: 32.8597,
        city: 'Ankara',
        district: 'Çankaya',
        address: 'Tunus Cd. No:10',
      );

      expect(extra.latitude, 39.9334);
      expect(extra.longitude, 32.8597);
      expect(extra.city, 'Ankara');
      expect(extra.district, 'Çankaya');
      expect(extra.address, 'Tunus Cd. No:10');
    });

    test('two instances with same values are equal', () {
      const a = LocationViewExtra(
        latitude: 41.0,
        longitude: 29.0,
        city: 'İstanbul',
      );
      const b = LocationViewExtra(
        latitude: 41.0,
        longitude: 29.0,
        city: 'İstanbul',
      );

      expect(a, equals(b));
    });

    test('two instances with different values are not equal', () {
      const a = LocationViewExtra(latitude: 41.0, longitude: 29.0);
      const b = LocationViewExtra(latitude: 40.0, longitude: 29.0);

      expect(a, isNot(equals(b)));
    });
  });
}
