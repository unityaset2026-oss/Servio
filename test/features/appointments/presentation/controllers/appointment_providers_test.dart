import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:servio/core/data/page_request.dart';
import 'package:servio/core/errors/repository_exception.dart';
import 'package:servio/features/appointments/data/appointment_repository.dart';
import 'package:servio/features/appointments/domain/appointment.dart';
import 'package:servio/features/appointments/domain/appointment_status.dart';
import 'package:servio/features/appointments/presentation/controllers/appointment_providers.dart';

class MockAppointmentRepository extends Mock
    implements AppointmentRepository {}

void main() {
  late AppointmentController controller;
  late MockAppointmentRepository mockRepository;

  setUpAll(() {
    registerFallbackValue(PageRequest());
    registerFallbackValue(Appointment(
      id: 'fake',
      jobId: 'fake',
      offerId: 'fake',
      customerId: 'fake',
      providerId: 'fake',
      scheduledAt: DateTime(2026),
    ));
  });

  final testAppointment = Appointment(
    id: 'appt-1',
    jobId: 'job-1',
    offerId: 'offer-1',
    customerId: 'cust-1',
    providerId: 'prov-1',
    scheduledAt: DateTime(2026, 6, 15, 14),
  );

  setUp(() {
    mockRepository = MockAppointmentRepository();
    controller = AppointmentController(mockRepository);
  });

  group('AppointmentController', () {
    test('initial state has isLoading false and no data', () {
      expect(controller.state.isLoading, isFalse);
      expect(controller.state.data, isNull);
      expect(controller.state.error, isNull);
    });

    test('loadCustomerAppointments loads data on success', () async {
      final appointments = [testAppointment];
      when(
        () => mockRepository.getCustomerAppointments(
          any(),
          page: any(named: 'page'),
        ),
      ).thenAnswer((_) async => appointments);

      await controller.loadCustomerAppointments('cust-1');

      expect(controller.state.isLoading, isFalse);
      expect(controller.state.data, appointments);
    });

    test('loadProviderAppointments loads data on success', () async {
      final appointments = [testAppointment];
      when(
        () => mockRepository.getProviderAppointments(
          any(),
          page: any(named: 'page'),
        ),
      ).thenAnswer((_) async => appointments);

      await controller.loadProviderAppointments('prov-1');

      expect(controller.state.isLoading, isFalse);
      expect(controller.state.data, appointments);
    });

    test('loadCustomerAppointments sets error on failure', () async {
      final exception =
          RepositoryException(RepositoryFailureType.network, 'Net error');
      when(
        () => mockRepository.getCustomerAppointments(
          any(),
          page: any(named: 'page'),
        ),
      ).thenThrow(exception);

      await controller.loadCustomerAppointments('cust-1');

      expect(controller.state.isLoading, isFalse);
      expect(controller.state.error, isNotNull);
    });

    test('createAppointment appends to list', () async {
      final newAppt = Appointment(
        id: 'appt-2',
        jobId: 'job-2',
        offerId: 'offer-2',
        customerId: 'cust-1',
        providerId: 'prov-2',
        scheduledAt: DateTime(2026, 6, 16, 14),
      );
      when(() => mockRepository.createAppointment(any()))
          .thenAnswer((_) async => newAppt);

      final result = await controller.createAppointment(newAppt);

      expect(result, isNotNull);
      expect(controller.state.data, isNotNull);
      expect(controller.state.data!.length, 1);
    });

    test('updateStatus updates existing appointment in list', () async {
      // First load an appointment
      when(
        () => mockRepository.getCustomerAppointments(
          any(),
          page: any(named: 'page'),
        ),
      ).thenAnswer((_) async => [testAppointment]);
      await controller.loadCustomerAppointments('cust-1');

      final updatedAppt = Appointment(
        id: 'appt-1',
        jobId: 'job-1',
        offerId: 'offer-1',
        customerId: 'cust-1',
        providerId: 'prov-1',
        scheduledAt: DateTime(2026, 6, 15, 14),
        status: AppointmentStatus.completed,
      );
      when(() => mockRepository.updateStatus('appt-1', AppointmentStatus.completed))
          .thenAnswer((_) async => updatedAppt);

      final result = await controller.updateStatus('appt-1', AppointmentStatus.completed);

      expect(result, isNotNull);
      expect(result!.status, AppointmentStatus.completed);
      expect(controller.state.data, isNotNull);
    });

    test('updateStatus sets error on failure', () async {
      final exception =
          RepositoryException(RepositoryFailureType.database, 'DB error');
      when(() => mockRepository.updateStatus('appt-1', AppointmentStatus.completed))
          .thenThrow(exception);

      final result = await controller.updateStatus('appt-1', AppointmentStatus.completed);

      expect(result, isNull);
      expect(controller.state.error, isNotNull);
    });
  });
}
