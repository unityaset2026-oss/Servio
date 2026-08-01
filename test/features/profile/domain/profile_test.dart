import 'package:flutter_test/flutter_test.dart';
import 'package:servio/features/auth/domain/user_role.dart';
import 'package:servio/features/profile/domain/profile.dart';

void main() {
  group('Profile', () {
    final fullJson = {
      'id': 'prof-1',
      'phone': '5551234567',
      'full_name': 'Ahmet Test',
      'email': 'ahmet@test.com',
      'avatar_url': 'https://example.com/avatar.jpg',
      'role': 'customer',
      'customer_type': 'individual',
      'address': 'Test Address',
      'preferred_category_ids': ['cat-1', 'cat-2'],
      'district': 'Kadikoy',
      'city': 'Istanbul',
      'latitude': 41.0,
      'longitude': 29.0,
      'is_active': true,
      'is_profile_completed': true,
      'created_at': '2026-06-10T12:00:00Z',
      'updated_at': '2026-06-10T12:00:00Z',
    };

    test('fromJson parses full profile', () {
      final profile = Profile.fromJson(fullJson);

      expect(profile.id, 'prof-1');
      expect(profile.phone, '5551234567');
      expect(profile.fullName, 'Ahmet Test');
      expect(profile.email, 'ahmet@test.com');
      expect(profile.role, UserRole.customer);
      expect(profile.preferredCategoryIds, ['cat-1', 'cat-2']);
      expect(profile.isProfileCompleted, isTrue);
    });

    test('fromJson handles null optional fields', () {
      final minimalJson = {
        'id': 'prof-2',
        'full_name': 'New User',
      };

      final profile = Profile.fromJson(minimalJson);

      expect(profile.phone, isNull);
      expect(profile.email, isNull);
      expect(profile.role, UserRole.customer); // default
      expect(profile.preferredCategoryIds, isEmpty);
      expect(profile.isActive, isTrue);
      expect(profile.isProfileCompleted, isFalse);
    });

    test('fromJson maps snake_case keys', () {
      final profile = Profile.fromJson(fullJson);

      expect(profile.fullName, 'Ahmet Test');
      expect(profile.avatarUrl, 'https://example.com/avatar.jpg');
      expect(profile.customerType, 'individual');
    });

    test('toJson uses role.value', () {
      final profile = Profile(
        id: 'prof-1',
        fullName: 'Ahmet Test',
        role: UserRole.provider,
      );

      final json = profile.toJson();

      expect(json['role'], 'provider');
    });
  });
}
