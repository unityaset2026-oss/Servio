import 'package:flutter_test/flutter_test.dart';
import 'package:servio/shared/domain/location_result.dart';

void main() {
  group('LocationResult', () {
    test('creates with required fields', () {
      const result = LocationResult(latitude: 41.0, longitude: 29.0);

      expect(result.latitude, 41.0);
      expect(result.longitude, 29.0);
      expect(result.city, isNull);
      expect(result.district, isNull);
      expect(result.address, isNull);
    });

    test('creates with all fields', () {
      const result = LocationResult(
        latitude: 41.0082,
        longitude: 28.9784,
        city: 'İstanbul',
        district: 'Fatih',
        address: 'Sultanahmet Meydanı',
      );

      expect(result.latitude, 41.0082);
      expect(result.longitude, 28.9784);
      expect(result.city, 'İstanbul');
      expect(result.district, 'Fatih');
      expect(result.address, 'Sultanahmet Meydanı');
    });

    test('formatted returns city / district', () {
      const result = LocationResult(
        latitude: 41.0,
        longitude: 29.0,
        city: 'İstanbul',
        district: 'Kadıköy',
      );

      expect(result.formatted, 'İstanbul / Kadıköy');
    });

    test('formatted returns only city when district is null', () {
      const result = LocationResult(
        latitude: 41.0,
        longitude: 29.0,
        city: 'Ankara',
      );

      expect(result.formatted, 'Ankara');
    });

    test('formatted returns only district when city is null', () {
      const result = LocationResult(
        latitude: 41.0,
        longitude: 29.0,
        district: 'Çankaya',
      );

      expect(result.formatted, 'Çankaya');
    });

    test('formatted returns empty when both are null', () {
      const result = LocationResult(latitude: 41.0, longitude: 29.0);

      expect(result.formatted, '');
    });

    test('fullAddress includes address, city, district', () {
      const result = LocationResult(
        latitude: 41.0,
        longitude: 29.0,
        address: 'Bahariye Cd. No:5',
        city: 'İstanbul',
        district: 'Kadıköy',
      );

      expect(result.fullAddress, 'Bahariye Cd. No:5, İstanbul, Kadıköy');
    });

    test('fullAddress works without address', () {
      const result = LocationResult(
        latitude: 41.0,
        longitude: 29.0,
        city: 'İzmir',
        district: 'Karşıyaka',
      );

      expect(result.fullAddress, 'İzmir, Karşıyaka');
    });

    test('fullAddress works with only city', () {
      const result = LocationResult(
        latitude: 41.0,
        longitude: 29.0,
        city: 'Ankara',
      );

      expect(result.fullAddress, 'Ankara');
    });

    test('fullAddress returns empty when no address parts', () {
      const result = LocationResult(latitude: 41.0, longitude: 29.0);

      expect(result.fullAddress, '');
    });
  });
}
