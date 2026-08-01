import 'package:flutter_test/flutter_test.dart';
import 'package:servio/features/jobs/domain/job_step.dart';

void main() {
  group('JobStep', () {
    test('JobStep.values has 6 steps', () {
      expect(JobStep.values.length, 6);
    });

    test('JobStep.values are in correct order', () {
      expect(JobStep.values, [
        JobStep.category,
        JobStep.details,
        JobStep.location,
        JobStep.media,
        JobStep.budgetDate,
        JobStep.summaryReview,
      ]);
    });
  });
}
