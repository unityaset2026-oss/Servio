import 'package:flutter_test/flutter_test.dart';
import 'package:servio/features/appointments/domain/appointment_status.dart';

void main() {
  group('AppointmentStatus', () {
    test('has 4 statuses in correct order', () {
      expect(AppointmentStatus.values.length, 4);
      expect(AppointmentStatus.values, [
        AppointmentStatus.scheduled,
        AppointmentStatus.inProgress,
        AppointmentStatus.completed,
        AppointmentStatus.cancelled,
      ]);
    });

    test('inProgress.value returns "in_progress"', () {
      expect(AppointmentStatus.inProgress.value, 'in_progress');
      expect(AppointmentStatus.scheduled.value, 'scheduled');
      expect(AppointmentStatus.completed.value, 'completed');
      expect(AppointmentStatus.cancelled.value, 'cancelled');
    });

    test('roundtrips via value mapping', () {
      for (final status in AppointmentStatus.values) {
        final val = status.value;
        final roundtrip = AppointmentStatus.values.firstWhere(
          (e) => e.value == val,
        );
        expect(roundtrip, status);
      }
    });
  });
}
