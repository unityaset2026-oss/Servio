import 'package:flutter_test/flutter_test.dart';
import 'package:servio/features/profile/domain/corporate_profile_draft.dart';

void main() {
  group('CorporateProfileDraft', () {
    test('creates draft with required fields', () {
      const draft = CorporateProfileDraft(
        userId: 'user-1',
        companyName: 'Test Sirket A.S.',
      );

      expect(draft.userId, 'user-1');
      expect(draft.companyName, 'Test Sirket A.S.');
      expect(draft.taxOffice, isNull);
      expect(draft.taxNumber, isNull);
      expect(draft.sector, isNull);
    });

    test('copyWith preserves unchanged fields', () {
      const draft = CorporateProfileDraft(
        userId: 'user-1',
        companyName: 'Test Sirket',
        taxOffice: 'Ankara',
      );

      final updated = draft.copyWith(companyName: 'Updated Sirket');

      expect(updated.companyName, 'Updated Sirket');
      expect(updated.taxOffice, 'Ankara');
      expect(updated.userId, 'user-1');
    });

    test('copyWith updates multiple fields', () {
      const draft = CorporateProfileDraft(
        userId: 'user-1',
        companyName: 'Test Sirket',
      );

      final updated = draft.copyWith(
        taxOffice: 'Istanbul',
        taxNumber: '1234567890',
        sector: 'Teknoloji',
      );

      expect(updated.taxOffice, 'Istanbul');
      expect(updated.taxNumber, '1234567890');
      expect(updated.sector, 'Teknoloji');
    });
  });
}
