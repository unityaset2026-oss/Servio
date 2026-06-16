import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:servio/core/errors/repository_exception.dart';
import 'package:servio/features/appointments/data/appointment_repository.dart';
import 'package:servio/features/appointments/domain/appointment.dart';
import 'package:servio/features/appointments/presentation/controllers/appointment_create_controller.dart';

class MockAppointmentRepository extends Mock
    implements AppointmentRepository {}

void main() {
  late AppointmentCreateController controller;
  late MockAppointmentRepository mockRepository;

  setUpAll(() {
    registerFallbackValue(DateTime(2026));
  });

  setUp(() {
    mockRepository = MockAppointmentRepository();
    controller = AppointmentCreateController(mockRepository);
  });

  group('AppointmentCreateController', () {
    test('initial state has isSubmitting false and no failure', () {
      expect(controller.state.isSubmitting, isFalse);
      expect(controller.state.failure, isNull);
    });

    test('createAppointmentForOffer sets isSubmitting true then false on success',
        () async {
      final appointment = Appointment(
        id: 'appt-1',
        jobId: 'job-1',
        offerId: 'offer-1',
        customerId: 'cust-1',
        providerId: 'prov-1',
        scheduledAt: DateTime(2026, 6, 15, 14),
      );

      when(
        () => mockRepository.createAppointmentForOffer(
          offerId: any(named: 'offerId'),
          scheduledAt: any(named: 'scheduledAt'),
          address: any(named: 'address'),
          note: any(named: 'note'),
        ),
      ).thenAnswer((_) async => appointment);

      final result = await controller.createAppointmentForOffer(
        offerId: 'offer-1',
        scheduledAt: DateTime(2026, 6, 15, 14),
      );

      expect(result, isNotNull);
      expect(result!.id, 'appt-1');
      expect(controller.state.isSubmitting, isFalse);
    });

    test('createAppointmentForOffer sets failure on error', () async {
      final exception =
          RepositoryException(RepositoryFailureType.database, 'DB error');

      when(
        () => mockRepository.createAppointmentForOffer(
          offerId: any(named: 'offerId'),
          scheduledAt: any(named: 'scheduledAt'),
          address: any(named: 'address'),
          note: any(named: 'note'),
        ),
      ).thenThrow(exception);

      final result = await controller.createAppointmentForOffer(
        offerId: 'offer-1',
        scheduledAt: DateTime(2026, 6, 15, 14),
      );

      expect(result, isNull);
      expect(controller.state.isSubmitting, isFalse);
      expect(controller.state.failure, isNotNull);
      expect(controller.state.failure!.type, RepositoryFailureType.database);
    });

    test('clearFailure resets failure to null', () {
      // Set a failure first
      controller.state = controller.state.copyWith(
        failure:
            RepositoryException(RepositoryFailureType.network, 'Network error'),
      );

      expect(controller.state.failure, isNotNull);

      controller.clearFailure();

      expect(controller.state.failure, isNull);
    });
  });
}
