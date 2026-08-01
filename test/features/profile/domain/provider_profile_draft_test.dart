import 'package:flutter_test/flutter_test.dart';
import 'package:servio/features/profile/domain/provider_profile_draft.dart';

void main() {
  group('ProviderProfileDraft', () {
    test('creates draft with required fields and defaults', () {
      const draft = ProviderProfileDraft(
        userId: 'user-1',
        fullName: 'Ahmet Test',
        title: 'Expert Electrician',
        city: 'Istanbul',
        district: 'Kadikoy',
      );

      expect(draft.userId, 'user-1');
      expect(draft.fullName, 'Ahmet Test');
      expect(draft.title, 'Expert Electrician');
      expect(draft.city, 'Istanbul');
      expect(draft.district, 'Kadikoy');
      expect(draft.experienceYears, 0);
      expect(draft.emergencyService, isFalse);
      expect(draft.workingDistricts, isEmpty);
      expect(draft.description, isNull);
    });

    test('copyWith preserves unchanged fields', () {
      const draft = ProviderProfileDraft(
        userId: 'user-1',
        fullName: 'Ahmet Test',
        title: 'Expert Electrician',
        city: 'Istanbul',
        district: 'Kadikoy',
        description: '10 years exp',
      );

      final updated = draft.copyWith(title: 'Master Electrician');

      expect(updated.title, 'Master Electrician');
      expect(updated.description, '10 years exp');
      expect(updated.city, 'Istanbul');
    });

    test('copyWith updates multiple fields', () {
      const draft = ProviderProfileDraft(
        userId: 'user-1',
        fullName: 'Ahmet Test',
        title: 'Expert',
        city: 'Istanbul',
        district: 'Kadikoy',
      );

      final updated = draft.copyWith(
        experienceYears: 10,
        emergencyService: true,
        emergencyRadius: 20.0,
        iban: 'TR330006100519786457841326',
      );

      expect(updated.experienceYears, 10);
      expect(updated.emergencyService, isTrue);
      expect(updated.emergencyRadius, 20.0);
      expect(updated.iban, 'TR330006100519786457841326');
    });

    test('workingDistricts can be set', () {
      const draft = ProviderProfileDraft(
        userId: 'user-1',
        fullName: 'Ahmet Test',
        title: 'Expert',
        city: 'Istanbul',
        district: 'Kadikoy',
        workingDistricts: ['Kadikoy', 'Besiktas'],
      );

      expect(draft.workingDistricts, ['Kadikoy', 'Besiktas']);
    });
  });
}
