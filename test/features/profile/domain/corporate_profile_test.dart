import 'package:flutter_test/flutter_test.dart';
import 'package:servio/features/profile/domain/corporate_profile.dart';

void main() {
  group('CorporateProfile', () {
    final fullJson = {
      'id': 'corp-1',
      'profile_id': 'prof-1',
      'company_name': 'Test Sirket A.S.',
      'tax_office': 'Ankara Kurumlar',
      'tax_number': '1234567890',
      'sector': 'Teknoloji',
      'authorized_person_name': 'Mehmet Kaya',
      'authorized_person_title': 'Genel Mudur',
      'address': 'Test Address',
      'district': 'Kadikoy',
      'city': 'Istanbul',
      'is_verified': true,
      'created_at': '2026-06-10T12:00:00Z',
      'updated_at': '2026-06-10T12:00:00Z',
    };

    test('fromJson parses full corporate profile', () {
      final cp = CorporateProfile.fromJson(fullJson);

      expect(cp.id, 'corp-1');
      expect(cp.profileId, 'prof-1');
      expect(cp.companyName, 'Test Sirket A.S.');
      expect(cp.taxOffice, 'Ankara Kurumlar');
      expect(cp.taxNumber, '1234567890');
      expect(cp.sector, 'Teknoloji');
      expect(cp.authorizedPersonName, 'Mehmet Kaya');
      expect(cp.authorizedPersonTitle, 'Genel Mudur');
      expect(cp.isVerified, isTrue);
    });

    test('fromJson handles null optional fields', () {
      final minimalJson = {
        'id': 'corp-2',
        'profile_id': 'prof-2',
        'company_name': 'New Company',
      };

      final cp = CorporateProfile.fromJson(minimalJson);

      expect(cp.taxOffice, isNull);
      expect(cp.taxNumber, isNull);
      expect(cp.sector, isNull);
      expect(cp.authorizedPersonName, isNull);
      expect(cp.isVerified, isFalse); // default
    });

    test('fromJson maps snake_case keys', () {
      final cp = CorporateProfile.fromJson(fullJson);

      expect(cp.profileId, 'prof-1');
      expect(cp.companyName, 'Test Sirket A.S.');
      expect(cp.taxOffice, 'Ankara Kurumlar');
      expect(cp.authorizedPersonName, 'Mehmet Kaya');
    });

    test('toJson includes all fields', () {
      final cp = CorporateProfile(
        id: 'corp-1',
        profileId: 'prof-1',
        companyName: 'Test Sirket A.S.',
      );

      final json = cp.toJson();

      expect(json['id'], 'corp-1');
      expect(json['profile_id'], 'prof-1');
      expect(json['company_name'], 'Test Sirket A.S.');
      expect(json['is_verified'], false);
    });
  });
}
