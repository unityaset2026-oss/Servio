import 'package:flutter_test/flutter_test.dart';
import 'package:servio/features/jobs/domain/job_draft.dart';

void main() {
  group('JobDraft', () {
    test('initial values are empty', () {
      const draft = JobDraft();
      expect(draft.categoryId, isNull);
      expect(draft.title, '');
      expect(draft.imagePaths, isEmpty);
    });

    test('copyWith updates fields', () {
      const draft = JobDraft();
      final updated = draft.copyWith(
        categoryId: 'cat-1',
        title: 'New Title',
        imagePaths: ['path1'],
      );

      expect(updated.categoryId, 'cat-1');
      expect(updated.title, 'New Title');
      expect(updated.imagePaths, ['path1']);
    });

    test('toInsertMap returns correct map structure', () {
      final preferredDate = DateTime(2026, 6, 15);
      final draft = JobDraft(
        categoryId: 'cat-1',
        title: 'Fix Sink',
        description: 'Leaking sink',
        imagePaths: ['img1.jpg'],
        city: 'Istanbul',
        district: 'Kadikoy',
        address: 'Moda',
        latitude: 40.1,
        longitude: 29.1,
        budgetMin: 500,
        budgetMax: 1000,
        preferredDate: preferredDate,
        isUrgent: true,
      );

      final map = draft.toInsertMap('user-123');

      expect(map['customer_id'], 'user-123');
      expect(map['category_id'], 'cat-1');
      expect(map['title'], 'Fix Sink');
      expect(map['description'], 'Leaking sink');
      expect(map['city'], 'Istanbul');
      expect(map['district'], 'Kadikoy');
      expect(map['address'], 'Moda');
      expect(map['latitude'], 40.1);
      expect(map['longitude'], 29.1);
      expect(map['budget_min'], 500.0);
      expect(map['budget_max'], 1000.0);
      expect(map['preferred_date'], '2026-06-15');
      expect(map['is_urgent'], isTrue);
      expect(map['image_urls'], isEmpty);
    });

    test('toInsertMap handles optional fields correctly when null', () {
      const draft = JobDraft(categoryId: 'cat-1', title: 'Minimal');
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

    test('toInsertMap maps imagePaths to empty image_urls (handled separately)', () {
      const draft = JobDraft(
        categoryId: 'cat-1',
        title: 'Title',
        imagePaths: ['/tmp/a.jpg', '/tmp/b.jpg'],
      );

      final map = draft.toInsertMap('user-1');

      expect(map['image_urls'], isEmpty);
    });
  });
}
