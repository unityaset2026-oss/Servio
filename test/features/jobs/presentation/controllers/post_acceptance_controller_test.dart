import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:servio/core/errors/repository_exception.dart';
import 'package:servio/features/appointments/data/appointment_repository.dart';
import 'package:servio/features/appointments/domain/appointment.dart';
import 'package:servio/features/jobs/presentation/controllers/post_acceptance_controller.dart';
import 'package:servio/features/offers/domain/offer.dart';
import 'package:servio/features/payments/data/payment_repository.dart';
import 'package:servio/features/payments/domain/transaction.dart';
import 'package:servio/features/payments/domain/transaction_status.dart';

class MockAppointmentRepository extends Mock
    implements AppointmentRepository {}
class MockPaymentRepository extends Mock implements PaymentRepository {}

void main() {
  late PostAcceptanceController controller;
  late MockAppointmentRepository mockAppointmentRepo;
  late MockPaymentRepository mockPaymentRepo;

  final testOffer = Offer(
    id: 'offer-1',
    jobId: 'job-1',
    providerId: 'prov-1',
    price: 500.0,
  );

  final testAppointment = Appointment(
    id: 'appt-1',
    jobId: 'job-1',
    offerId: 'offer-1',
    customerId: 'cust-1',
    providerId: 'prov-1',
    scheduledAt: DateTime(2026, 6, 15, 14),
  );

  final testTransaction = Transaction(
    id: 'tx-1',
    jobId: 'job-1',
    offerId: 'offer-1',
    customerId: 'cust-1',
    providerId: 'prov-1',
    amount: 500.0,
    commissionAmount: 75.0,
    providerAmount: 425.0,
  );

  setUp(() {
    mockAppointmentRepo = MockAppointmentRepository();
    mockPaymentRepo = MockPaymentRepository();
  });

  group('PostAcceptanceController', () {
    test('creates controller with accepted offer and loads data', () async {
      when(() => mockAppointmentRepo.getAppointmentByJobId('job-1'))
          .thenAnswer((_) async => testAppointment);
      when(() => mockPaymentRepo.getTransactionByJobId('job-1'))
          .thenAnswer((_) async => testTransaction);

      controller = PostAcceptanceController(
        jobId: 'job-1',
        acceptedOffer: testOffer,
        appointmentRepository: mockAppointmentRepo,
        paymentRepository: mockPaymentRepo,
      );

      // Wait for async init to complete
      await Future<void>.delayed(Duration.zero);

      expect(controller.state.acceptedOffer, testOffer);
      expect(controller.state.appointment, testAppointment);
      expect(controller.state.transaction, testTransaction);
      expect(controller.state.action.isLoading, isFalse);
    });

    test('handles error from appointment repository', () async {
      final exception =
          RepositoryException(RepositoryFailureType.database, 'DB error');
      when(() => mockAppointmentRepo.getAppointmentByJobId('job-1'))
          .thenThrow(exception);
      when(() => mockPaymentRepo.getTransactionByJobId('job-1'))
          .thenAnswer((_) async => testTransaction);

      controller = PostAcceptanceController(
        jobId: 'job-1',
        acceptedOffer: testOffer,
        appointmentRepository: mockAppointmentRepo,
        paymentRepository: mockPaymentRepo,
      );

      await Future<void>.delayed(Duration.zero);

      expect(controller.state.action.error, isNotNull);
    });

    test('refresh reloads data', () async {
      when(() => mockAppointmentRepo.getAppointmentByJobId('job-1'))
          .thenAnswer((_) async => testAppointment);
      when(() => mockPaymentRepo.getTransactionByJobId('job-1'))
          .thenAnswer((_) async => testTransaction);

      controller = PostAcceptanceController(
        jobId: 'job-1',
        acceptedOffer: testOffer,
        appointmentRepository: mockAppointmentRepo,
        paymentRepository: mockPaymentRepo,
      );

      await Future<void>.delayed(Duration.zero);

      // Change mock response for second call
      final updatedTransaction = Transaction(
        id: 'tx-1',
        jobId: 'job-1',
        offerId: 'offer-1',
        customerId: 'cust-1',
        providerId: 'prov-1',
        amount: 500.0,
        commissionAmount: 75.0,
        providerAmount: 425.0,
        paymentStatus: TransactionStatus.paid,
      );
      when(() => mockPaymentRepo.getTransactionByJobId('job-1'))
          .thenAnswer((_) async => updatedTransaction);

      await controller.refresh();
      await Future<void>.delayed(Duration.zero);

      expect(controller.state.transaction!.paymentStatus, TransactionStatus.paid);
    });
  });
}
