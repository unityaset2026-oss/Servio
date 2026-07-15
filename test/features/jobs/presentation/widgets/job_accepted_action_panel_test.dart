import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:mocktail/mocktail.dart';
import 'package:servio/features/appointments/data/appointment_repository.dart';
import 'package:servio/features/appointments/domain/appointment.dart';
import 'package:servio/features/appointments/presentation/controllers/appointment_providers.dart';
import 'package:servio/features/auth/domain/user_role.dart';
import 'package:servio/features/chat/domain/conversation.dart';
import 'package:servio/features/chat/presentation/controllers/conversation_bootstrap_controller.dart';
import 'package:servio/features/jobs/domain/job.dart';
import 'package:servio/features/jobs/presentation/widgets/job_accepted_action_panel.dart';
import 'package:servio/features/offers/domain/offer.dart';
import 'package:servio/features/offers/domain/offer_provider_info.dart';
import 'package:servio/features/offers/domain/offer_status.dart';
import 'package:servio/features/payments/data/payment_repository.dart';
import 'package:servio/features/payments/presentation/controllers/payment_providers.dart';
import 'package:servio/features/profile/presentation/controllers/profile_setup_controller.dart';
import 'package:servio/l10n/generated/app_localizations.dart';

import '../../../../helpers/test_helpers.dart';

class MockAppointmentRepository extends Mock implements AppointmentRepository {}

class MockPaymentRepository extends Mock implements PaymentRepository {}

class MockConversationBootstrapController
    extends StateNotifier<AsyncValue<Conversation?>>
    with Mock
    implements ConversationBootstrapController {
  MockConversationBootstrapController() : super(const AsyncValue.data(null));
}

void main() {
  setUpAll(() {
    initializeDateFormatting('tr');
  });

  late MockAppointmentRepository mockAppointmentRepo;
  late MockPaymentRepository mockPaymentRepo;
  late MockConversationBootstrapController mockConvoCtrl;

  final testJob = Job(
    id: 'job-1',
    customerId: 'cust-1',
    categoryId: 'cat-1',
    title: 'Test Job',
  );

  final acceptedOffer = Offer(
    id: 'offer-1',
    jobId: 'job-1',
    providerId: 'prov-1',
    price: 500.0,
    status: OfferStatus.accepted,
    providerInfo: const OfferProviderInfo(
      providerId: 'prov-1',
      title: 'Kombi Ustası',
      phone: '5321234567',
    ),
  );

  setUp(() {
    mockAppointmentRepo = MockAppointmentRepository();
    mockPaymentRepo = MockPaymentRepository();
    mockConvoCtrl = MockConversationBootstrapController();

    when(
      () => mockAppointmentRepo.getAppointmentByJobId('job-1'),
    ).thenAnswer((_) async => null);
    when(
      () => mockPaymentRepo.getTransactionByJobId('job-1'),
    ).thenAnswer((_) async => null);
    when(
      () => mockConvoCtrl.openConversation(
        jobId: any(named: 'jobId'),
        providerId: any(named: 'providerId'),
      ),
    ).thenAnswer((_) async => null);
  });

  Widget wrap(Widget widget, {UserRole role = UserRole.customer}) {
    return ProviderScope(
      overrides: [
        appointmentRepositoryProvider.overrideWithValue(mockAppointmentRepo),
        paymentRepositoryProvider.overrideWithValue(mockPaymentRepo),
        profileSetupControllerProvider.overrideWith(
          (ref) => MockProfileSetupController(role: role),
        ),
        conversationBootstrapControllerProvider.overrideWith(
          (ref) => mockConvoCtrl,
        ),
      ],
      child: MaterialApp(
        locale: const Locale('tr'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Scaffold(body: widget),
      ),
    );
  }

  group('JobAcceptedActionPanel', () {
    testWidgets('shows Randevu Planla when no appointment', (tester) async {
      await tester.pumpWidget(
        wrap(JobAcceptedActionPanel(job: testJob, offers: [acceptedOffer])),
      );
      await tester.pumpAndSettle();

      expect(find.text('Teklif Kabul Edildi'), findsOneWidget);
      expect(find.text('Planlanmadı'), findsOneWidget);
      expect(find.text('Randevu Planla'), findsOneWidget);
    });

    testWidgets('shows provider contact after accepted offer for customer', (
      tester,
    ) async {
      await tester.pumpWidget(
        wrap(JobAcceptedActionPanel(job: testJob, offers: [acceptedOffer])),
      );
      await tester.pumpAndSettle();

      expect(find.text('Usta iletişimi'), findsOneWidget);
      expect(find.text('+90 532 123 45 67'), findsOneWidget);
    });

    testWidgets('shows Randevu Detayı when appointment exists', (tester) async {
      final appointment = Appointment(
        id: 'appt-1',
        jobId: 'job-1',
        offerId: 'offer-1',
        customerId: 'cust-1',
        providerId: 'prov-1',
        scheduledAt: DateTime(2026, 6, 15, 14),
      );

      when(
        () => mockAppointmentRepo.getAppointmentByJobId('job-1'),
      ).thenAnswer((_) async => appointment);

      await tester.pumpWidget(
        wrap(JobAcceptedActionPanel(job: testJob, offers: [acceptedOffer])),
      );
      await tester.pumpAndSettle();

      expect(find.text('Planlandı'), findsOneWidget);
      expect(find.text('Randevu Detayı'), findsOneWidget);
      expect(find.text('Randevu Planla'), findsNothing);
    });

    testWidgets('shows provider messaging when provider view', (tester) async {
      await tester.pumpWidget(
        wrap(
          JobAcceptedActionPanel(job: testJob, offers: [acceptedOffer]),
          role: UserRole.provider,
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Teklifiniz Kabul Edildi'), findsOneWidget);
      expect(find.text('Müşteriye Mesaj At'), findsOneWidget);
      expect(
        find.textContaining('Müşteri randevu planlamasını bekliyor'),
        findsOneWidget,
      );
    });

    testWidgets('shows CTA text when no appointment', (tester) async {
      await tester.pumpWidget(
        wrap(JobAcceptedActionPanel(job: testJob, offers: [acceptedOffer])),
      );
      await tester.pumpAndSettle();

      expect(find.textContaining('şimdi randevu planlayarak'), findsOneWidget);
    });

    testWidgets('shows nothing when no accepted offer', (tester) async {
      final pendingOffer = Offer(
        id: 'offer-2',
        jobId: 'job-1',
        providerId: 'prov-1',
        price: 300.0,
        status: OfferStatus.pending,
      );

      await tester.pumpWidget(
        wrap(JobAcceptedActionPanel(job: testJob, offers: [pendingOffer])),
      );
      await tester.pumpAndSettle();

      expect(find.text('Teklif Kabul Edildi'), findsNothing);
    });
  });
}
