import 'package:flutter_test/flutter_test.dart';
import 'package:servio/features/profile/domain/provider_profile.dart';
import 'package:servio/features/profile/domain/provider_verification_status.dart';

void main() {
  group('ProviderProfile', () {
    final fullJson = {
      'id': 'pp-1',
      'profile_id': 'prof-1',
      'category_id': 'cat-1',
      'title': 'Expert Electrician',
      'description': '10 years experience',
      'experience_years': 10,
      'emergency_service': true,
      'emergency_radius_km': 10.0,
      'is_verified': true,
      'verification_status': 'approved',
      'verification_note': 'All documents valid',
      'verified_at': '2026-06-10T12:00:00Z',
      'verified_by': 'admin-1',
      'avg_rating': 4.5,
      'total_jobs': 50,
      'total_reviews': 30,
      'is_available': true,
      'working_districts': ['Kadikoy', 'Besiktas'],
      'created_at': '2026-06-10T12:00:00Z',
      'updated_at': '2026-06-10T12:00:00Z',
    };

    test('fromJson parses full provider profile', () {
      final pp = ProviderProfile.fromJson(fullJson);

      expect(pp.id, 'pp-1');
      expect(pp.profileId, 'prof-1');
      expect(pp.categoryId, 'cat-1');
      expect(pp.title, 'Expert Electrician');
      expect(pp.description, '10 years experience');
      expect(pp.experienceYears, 10);
      expect(pp.emergencyService, isTrue);
      expect(pp.emergencyRadiusKm, 10.0);
      expect(pp.isVerified, isTrue);
      expect(pp.verificationStatus, ProviderVerificationStatus.approved);
      expect(pp.avgRating, 4.5);
      expect(pp.totalJobs, 50);
      expect(pp.totalReviews, 30);
      expect(pp.workingDistricts, ['Kadikoy', 'Besiktas']);
    });

    test('fromJson handles null optional fields', () {
      final minimalJson = {
        'id': 'pp-2',
        'profile_id': 'prof-2',
        'category_id': 'cat-2',
        'title': 'New Provider',
      };

      final pp = ProviderProfile.fromJson(minimalJson);

      expect(pp.description, isNull);
      expect(pp.experienceYears, 0);
      expect(pp.emergencyService, isFalse);
      expect(pp.verificationStatus, ProviderVerificationStatus.pending);
      expect(pp.isAvailable, isTrue);
    });

    test('fromJson maps snake_case keys', () {
      final pp = ProviderProfile.fromJson(fullJson);

      expect(pp.profileId, 'prof-1');
      expect(pp.categoryId, 'cat-1');
      expect(pp.experienceYears, 10);
      expect(pp.emergencyService, isTrue);
      expect(pp.verificationNote, 'All documents valid');
    });

    test('toJson uses verificationStatus.value', () {
      final pp = ProviderProfile(
        id: 'pp-1',
        profileId: 'prof-1',
        categoryId: 'cat-1',
        title: 'Test',
        verificationStatus: ProviderVerificationStatus.approved,
      );

      final json = pp.toJson();

      expect(json['verification_status'], 'approved');
    });
  });
}
