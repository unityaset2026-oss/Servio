import 'package:flutter_test/flutter_test.dart';
import 'package:servio/features/appointments/domain/appointment.dart';
import 'package:servio/features/appointments/domain/appointment_status.dart';

void main() {
  group('Appointment', () {
    final fullJson = {
      'id': 'appt-1',
      'job_id': 'job-1',
      'offer_id': 'offer-1',
      'customer_id': 'cust-1',
      'provider_id': 'prov-1',
      'scheduled_at': '2026-06-15T14:00:00Z',
      'status': 'in_progress',
      'address': 'Test Address',
      'note': 'Test note',
      'created_at': '2026-06-10T12:00:00Z',
      'updated_at': '2026-06-12T12:00:00Z',
    };

    test('fromJson parses full appointment', () {
      final appt = Appointment.fromJson(fullJson);

      expect(appt.id, 'appt-1');
      expect(appt.jobId, 'job-1');
      expect(appt.offerId, 'offer-1');
      expect(appt.customerId, 'cust-1');
      expect(appt.providerId, 'prov-1');
      expect(appt.scheduledAt, DateTime.utc(2026, 6, 15, 14));
      expect(appt.status, AppointmentStatus.inProgress);
      expect(appt.address, 'Test Address');
      expect(appt.note, 'Test note');
    });

    test('fromJson handles null optional fields', () {
      final minimalJson = {
        'id': 'appt-2',
        'job_id': 'job-2',
        'offer_id': 'offer-2',
        'customer_id': 'cust-2',
        'provider_id': 'prov-2',
        'scheduled_at': '2026-06-15T14:00:00Z',
      };

      final appt = Appointment.fromJson(minimalJson);

      expect(appt.status, AppointmentStatus.scheduled);
      expect(appt.address, isNull);
      expect(appt.note, isNull);
      expect(appt.createdAt, isNull);
      expect(appt.updatedAt, isNull);
    });

    test('fromJson maps snake_case keys', () {
      final appt = Appointment.fromJson(fullJson);

      expect(appt.jobId, 'job-1');
      expect(appt.offerId, 'offer-1');
      expect(appt.customerId, 'cust-1');
      expect(appt.scheduledAt, isNotNull);
    });

    test('toJson uses status.value', () {
      final appt = Appointment(
        id: 'appt-1',
        jobId: 'job-1',
        offerId: 'offer-1',
        customerId: 'cust-1',
        providerId: 'prov-1',
        scheduledAt: DateTime(2026, 6, 15, 14),
        status: AppointmentStatus.inProgress,
      );

      final json = appt.toJson();

      expect(json['status'], 'in_progress');
    });
  });
}
