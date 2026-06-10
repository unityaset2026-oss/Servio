import 'package:flutter_test/flutter_test.dart';
import 'package:servio/features/jobs/domain/job_status.dart';

void main() {
  group('JobStatus', () {
    test('JobStatus.values has all lifecycle states', () {
      expect(JobStatus.values.length, 6);
      expect(JobStatus.values, [
        JobStatus.pending,
        JobStatus.offered,
        JobStatus.accepted,
        JobStatus.inProgress,
        JobStatus.completed,
        JobStatus.cancelled,
      ]);
    });

    test('JobStatus.inProgress.value returns "in_progress"', () {
      expect(JobStatus.inProgress.value, 'in_progress');
      expect(JobStatus.pending.value, 'pending');
    });

    test('JobStatus roundtrips (simulated via value mapping)', () {
      for (final status in JobStatus.values) {
        final val = status.value;
        final roundtrip = JobStatus.values.firstWhere((e) => e.value == val);
        expect(roundtrip, status);
      }
    });
  });
}
