import 'package:flutter_test/flutter_test.dart';
import 'package:servio/features/auth/domain/user_role.dart';
import 'package:servio/features/profile/domain/profile_draft.dart';

void main() {
  group('ProfileDraft', () {
    test('creates draft with required fields and defaults', () {
      const draft = ProfileDraft(userId: 'user-1', fullName: 'Ahmet');

      expect(draft.userId, 'user-1');
      expect(draft.fullName, 'Ahmet');
      expect(draft.phone, isNull);
      expect(draft.email, isNull);
      expect(draft.customerType, 'individual');
      expect(draft.role, UserRole.customer);
      expect(draft.preferredCategories, isEmpty);
    });

    test('copyWith preserves unchanged fields', () {
      const draft = ProfileDraft(
        userId: 'user-1',
        fullName: 'Ahmet',
        city: 'Istanbul',
      );

      final updated = draft.copyWith(fullName: 'Mehmet');

      expect(updated.userId, 'user-1');
      expect(updated.fullName, 'Mehmet');
      expect(updated.city, 'Istanbul');
    });

    test('copyWith updates multiple fields', () {
      const draft = ProfileDraft(
        userId: 'user-1',
        fullName: 'Ahmet',
      );

      final updated = draft.copyWith(
        phone: '5551234567',
        city: 'Ankara',
        role: UserRole.provider,
      );

      expect(updated.phone, '5551234567');
      expect(updated.city, 'Ankara');
      expect(updated.role, UserRole.provider);
    });

    test('preferredCategories can be set', () {
      const draft = ProfileDraft(
        userId: 'user-1',
        fullName: 'Ahmet',
        preferredCategories: ['cat-1', 'cat-2'],
      );

      expect(draft.preferredCategories, ['cat-1', 'cat-2']);
    });
  });
}
