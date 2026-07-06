import 'package:flutter_test/flutter_test.dart';
import 'package:servio/features/reviews/domain/review_create_args.dart';
import 'package:servio/features/reviews/domain/review.dart';

void main() {
  group('ReviewCreateArgs', () {
    test('creates with all required fields', () {
      const args = ReviewCreateArgs(
        jobId: 'job-1',
        reviewerId: 'cust-1',
        revieweeId: 'prov-1',
        targetType: ReviewTargetType.provider,
        revieweeName: 'Ali Usta',
      );

      expect(args.jobId, 'job-1');
      expect(args.reviewerId, 'cust-1');
      expect(args.revieweeId, 'prov-1');
      expect(args.targetType, ReviewTargetType.provider);
      expect(args.revieweeName, 'Ali Usta');
      expect(args.providerId, isNull);
    });

    test('creates with optional providerId and appointmentId', () {
      const args = ReviewCreateArgs(
        jobId: 'job-2',
        reviewerId: 'cust-2',
        revieweeId: 'prov-2',
        targetType: ReviewTargetType.customer,
        revieweeName: 'Mehmet',
        providerId: 'prov-2',
        appointmentId: 'appt-2',
      );

      expect(args.providerId, 'prov-2');
      expect(args.appointmentId, 'appt-2');
    });

    test('targetType can be provider', () {
      const args = ReviewCreateArgs(
        jobId: 'j1',
        reviewerId: 'r1',
        revieweeId: 'rv1',
        targetType: ReviewTargetType.provider,
        revieweeName: 'Test',
      );

      expect(args.targetType, ReviewTargetType.provider);
    });

    test('targetType can be customer', () {
      const args = ReviewCreateArgs(
        jobId: 'j1',
        reviewerId: 'r1',
        revieweeId: 'rv1',
        targetType: ReviewTargetType.customer,
        revieweeName: 'Test',
      );

      expect(args.targetType, ReviewTargetType.customer);
    });
  });
}
