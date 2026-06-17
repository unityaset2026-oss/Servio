import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:servio/core/errors/repository_exception.dart';
import 'package:servio/features/appointments/data/appointment_repository.dart';
import 'package:servio/features/appointments/domain/appointment.dart';
import 'package:servio/features/appointments/domain/appointment_status.dart';
import 'package:servio/features/appointments/presentation/controllers/appointment_detail_controller.dart';

class MockAppointmentRepository extends Mock
    implements AppointmentRepository {}

void main() {
  late AppointmentDetailController controller;
  late MockAppointmentRepository mockRepository;

  setUp(() {
    mockRepository = MockAppointmentRepository();
    controller = AppointmentDetailController(mockRepository);
  });

  group('AppointmentDetailController', () {
    test('initial state has isUpdating false and no failure', () {
      expect(controller.state.isUpdating, isFalse);
      expect(controller.state.failure, isNull);
    });

    test('updateStatus returns updated appointment on success', () async {
      final updatedAppt = Appointment(
        id: 'appt-1',
        jobId: 'job-1',
        offerId: 'offer-1',
        customerId: 'cust-1',
        providerId: 'prov-1',
        scheduledAt: DateTime(2026, 6, 15, 14),
        status: AppointmentStatus.inProgress,
      );

      when(
        () => mockRepository.updateStatus(
          'appt-1',
          AppointmentStatus.inProgress,
        ),
      ).thenAnswer((_) async => updatedAppt);

      final result = await controller.updateStatus(
        'appt-1',
        AppointmentStatus.inProgress,
      );

      expect(result, isNotNull);
      expect(result!.status, AppointmentStatus.inProgress);
      expect(controller.state.isUpdating, isFalse);
    });

    test('updateStatus sets failure on error', () async {
      final exception = RepositoryException(
        RepositoryFailureType.database,
        'DB error',
      );

      when(
        () => mockRepository.updateStatus(
          'appt-1',
          AppointmentStatus.completed,
        ),
      ).thenThrow(exception);

      final result = await controller.updateStatus(
        'appt-1',
        AppointmentStatus.completed,
      );

      expect(result, isNull);
      expect(controller.state.isUpdating, isFalse);
      expect(controller.state.failure, isNotNull);
      expect(controller.state.failure!.type, RepositoryFailureType.database);
    });

    test('updateStatus sets isUpdating true during operation', () async {
      when(
        () => mockRepository.updateStatus(
          'appt-1',
          AppointmentStatus.completed,
        ),
      ).thenAnswer(
        (_) async => Appointment(
          id: 'appt-1',
          jobId: 'job-1',
          offerId: 'offer-1',
          customerId: 'cust-1',
          providerId: 'prov-1',
          scheduledAt: DateTime(2026, 6, 15, 14),
          status: AppointmentStatus.completed,
        ),
      );

      final future = controller.updateStatus(
        'appt-1',
        AppointmentStatus.completed,
      );

      // After calling, state should be updating
      expect(controller.state.isUpdating, isTrue);

      await future;

      // After completion, should be not updating
      expect(controller.state.isUpdating, isFalse);
    });
  });
}
