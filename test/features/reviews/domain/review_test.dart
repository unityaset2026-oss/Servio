import 'package:flutter_test/flutter_test.dart';
import 'package:servio/features/reviews/domain/review.dart';

void main() {
  group('Review', () {
    final fullJson = {
      'id': 'rev-1',
      'job_id': 'job-1',
      'reviewer_id': 'cust-1',
      'reviewee_id': 'provider-user-1',
      'target_type': 'provider',
      'provider_id': 'prov-1',
      'rating': 5,
      'comment': 'Great service!',
      'created_at': '2026-06-10T12:00:00Z',
    };

    test('fromJson parses full review', () {
      final review = Review.fromJson(fullJson);

      expect(review.id, 'rev-1');
      expect(review.jobId, 'job-1');
      expect(review.reviewerId, 'cust-1');
      expect(review.revieweeId, 'provider-user-1');
      expect(review.targetType, ReviewTargetType.provider);
      expect(review.providerId, 'prov-1');
      expect(review.rating, 5);
      expect(review.comment, 'Great service!');
      expect(review.createdAt, DateTime.utc(2026, 6, 10, 12));
    });

    test('fromJson handles null optional fields', () {
      final minimalJson = {
        'id': 'rev-2',
        'job_id': 'job-2',
        'reviewer_id': 'cust-2',
        'reviewee_id': 'provider-user-2',
        'target_type': 'provider',
        'provider_id': 'prov-2',
        'rating': 3,
      };

      final review = Review.fromJson(minimalJson);

      expect(review.comment, isNull);
      expect(review.createdAt, isNull);
    });

    test('fromJson maps snake_case keys', () {
      final review = Review.fromJson(fullJson);

      expect(review.jobId, 'job-1');
      expect(review.reviewerId, 'cust-1');
      expect(review.revieweeId, 'provider-user-1');
      expect(review.providerId, 'prov-1');
    });

    test('toJson includes all fields', () {
      final review = Review(
        id: 'rev-1',
        jobId: 'job-1',
        reviewerId: 'cust-1',
        revieweeId: 'provider-user-1',
        targetType: ReviewTargetType.provider,
        providerId: 'prov-1',
        rating: 4,
      );

      final json = review.toJson();

      expect(json['id'], 'rev-1');
      expect(json['reviewee_id'], 'provider-user-1');
      expect(json['target_type'], 'provider');
      expect(json['rating'], 4);
    });
  });
}
