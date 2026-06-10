import 'package:flutter_test/flutter_test.dart';
import 'package:servio/features/profile/domain/profile_setup_metadata.dart';

void main() {
  group('Profile setup metadata', () {
    test('maps service city json', () {
      final city = ServiceCity.fromJson({
        'id': 'city-1',
        'name': 'İstanbul',
        'slug': 'istanbul',
        'plate_code': '34',
        'sort_order': 1,
      });

      expect(city.id, 'city-1');
      expect(city.name, 'İstanbul');
      expect(city.plateCode, '34');
      expect(city.sortOrder, 1);
    });

    test('maps nested service region json', () {
      final region = ServiceRegion.fromJson({
        'id': 'region-1',
        'city_id': 'city-1',
        'district_id': 'district-1',
        'sort_order': 23,
        'cities': {'name': 'İstanbul'},
        'districts': {'name': 'Kadıköy'},
      });

      expect(region.cityName, 'İstanbul');
      expect(region.districtName, 'Kadıköy');
      expect(region.sortOrder, 23);
    });

    test('maps provider document type json', () {
      final documentType = ProviderDocumentType.fromJson({
        'id': 'document-type-1',
        'code': 'identity',
        'title': 'Kimlik / Yetkili Belgesi',
        'description': 'Kimlik kartınızın ön ve arka yüzü',
        'icon': 'credit_card',
        'is_required': true,
        'sort_order': 1,
      });

      expect(documentType.code, 'identity');
      expect(documentType.title, 'Kimlik / Yetkili Belgesi');
      expect(documentType.isRequired, isTrue);
    });
  });
}
