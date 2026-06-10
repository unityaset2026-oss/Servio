import 'package:flutter_test/flutter_test.dart';
import 'package:servio/features/jobs/domain/job_draft.dart';

void main() {
  group('JobDraft', () {
    test('const constructor initializes all fields with defaults', () {
      const draft = JobDraft();
      expect(draft.title, '');
      expect(draft.imagePaths, isEmpty);
      expect(draft.categoryId, isNull);
      expect(draft.categoryName, isNull);
      expect(draft.description, isNull);
      expect(draft.isUrgent, isFalse);
      expect(draft.city, isNull);
      expect(draft.district, isNull);
      expect(draft.address, isNull);
      expect(draft.budgetMin, isNull);
      expect(draft.budgetMax, isNull);
      expect(draft.preferredDate, isNull);
    });

    test('copyWith updates individual fields', () {
      const draft = JobDraft();
      final updated = draft.copyWith(
        categoryId: 'cat-1',
        title: 'Test Job',
        isUrgent: true,
      );

      expect(updated.categoryId, 'cat-1');
      expect(updated.title, 'Test Job');
      expect(updated.isUrgent, isTrue);
      // Preserves defaults
      expect(updated.description, isNull);
    });

    test('copyWith clear-* flags set nullable fields to null', () {
      final draft = JobDraft(
        description: 'Desc',
        city: 'City',
        budgetMin: 100,
      );

      final cleared = draft.copyWith(
        clearDescription: true,
        clearCity: true,
        clearBudgetMin: true,
      );

      expect(cleared.description, isNull);
      expect(cleared.city, isNull);
      expect(cleared.budgetMin, isNull);
    });

    test('copyWith preserves unmentioned fields', () {
      const draft = JobDraft(categoryId: 'cat-1', title: 'Old');
      final updated = draft.copyWith(title: 'New');

      expect(updated.title, 'New');
      expect(updated.categoryId, 'cat-1');
    });

    test('toInsertMap maps non-null fields to snake_case', () {
      final date = DateTime(2026, 6, 10);
      final draft = JobDraft(
        categoryId: 'cat-1',
        title: 'Title',
        isUrgent: true,
        city: 'City',
        budgetMin: 50,
        preferredDate: date,
      );

      final map = draft.toInsertMap('user-123');

      expect(map['customer_id'], 'user-123');
      expect(map['category_id'], 'cat-1');
      expect(map['title'], 'Title');
      expect(map['is_urgent'], isTrue);
      expect(map['city'], 'City');
      expect(map['budget_min'], 50.0);
      expect(map['preferred_date'], '2026-06-10');
    });

    test('toInsertMap omits null fields', () {
      const draft = JobDraft(categoryId: 'cat-1', title: 'Title');
      final map = draft.toInsertMap('user-123');

      expect(map.containsKey('description'), isFalse);
      expect(map.containsKey('city'), isFalse);
      expect(map.containsKey('budget_min'), isFalse);
    });

    test('toInsertMap includes customerId parameter', () {
      const draft = JobDraft(categoryId: 'cat-1');
      final map = draft.toInsertMap('user-456');
      expect(map['customer_id'], 'user-456');
    });

    test('toInsertMap maps imagePaths to image_urls', () {
      const draft = JobDraft(
        categoryId: 'cat-1',
        imagePaths: ['/tmp/a.jpg', '/tmp/b.jpg'],
      );
      final map = draft.toInsertMap('user-123');
      expect(map['image_urls'], ['/tmp/a.jpg', '/tmp/b.jpg']);
    });
  });
}
