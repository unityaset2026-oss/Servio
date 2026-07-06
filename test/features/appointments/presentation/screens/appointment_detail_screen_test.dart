import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:mocktail/mocktail.dart';
import 'package:servio/features/appointments/data/appointment_repository.dart';
import 'package:servio/features/appointments/domain/appointment.dart';
import 'package:servio/features/appointments/domain/appointment_status.dart';
import 'package:servio/features/appointments/presentation/controllers/appointment_detail_controller.dart';
import 'package:servio/features/appointments/presentation/controllers/appointment_providers.dart';
import 'package:servio/features/appointments/presentation/screens/appointment_detail_screen.dart';
import 'package:servio/features/auth/domain/user_role.dart';
import 'package:servio/features/profile/presentation/controllers/profile_setup_controller.dart';
import 'package:servio/l10n/generated/app_localizations.dart';

import '../../../../helpers/test_helpers.dart';

class MockAppointmentRepository extends Mock implements AppointmentRepository {}

void main() {
  late MockAppointmentRepository mockRepo;

  setUpAll(() {
    initializeDateFormatting('tr');
  });

  setUp(() {
    mockRepo = MockAppointmentRepository();
  });

  Widget wrap(Widget widget, {UserRole role = UserRole.customer}) {
    return ProviderScope(
      overrides: [
        appointmentRepositoryProvider.overrideWithValue(mockRepo),
        appointmentDetailControllerProvider.overrideWith(
          (ref) => AppointmentDetailController(mockRepo),
        ),
        profileSetupControllerProvider.overrideWith(
          (ref) => MockProfileSetupController(role: role),
        ),
      ],
      child: MaterialApp(
        locale: const Locale('tr'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: widget,
      ),
    );
  }

  final testAppointment = Appointment(
    id: 'appt-1',
    jobId: 'job-1',
    offerId: 'offer-1',
    customerId: 'cust-1',
    providerId: 'prov-1',
    scheduledAt: DateTime(2026, 6, 15, 14),
    address: 'Kadıköy, İstanbul',
    note: 'Kapı zili çalışmıyor',
  );

  group('AppointmentDetailScreen', () {
    testWidgets('renders status header with scheduled status', (tester) async {
      await tester.pumpWidget(
        wrap(AppointmentDetailScreen(appointment: testAppointment)),
      );
      await tester.pumpAndSettle();

      expect(find.text('Randevu Durumu'), findsOneWidget);
      expect(find.text('Planlandı'), findsOneWidget);
    });

    testWidgets('renders date and time', (tester) async {
      await tester.pumpWidget(
        wrap(AppointmentDetailScreen(appointment: testAppointment)),
      );
      await tester.pumpAndSettle();

      expect(find.text('Zaman'), findsOneWidget);
      expect(find.textContaining('2026'), findsOneWidget);
    });

    testWidgets('renders address when provided', (tester) async {
      await tester.pumpWidget(
        wrap(AppointmentDetailScreen(appointment: testAppointment)),
      );
      await tester.pumpAndSettle();

      expect(find.text('Konum'), findsOneWidget);
      expect(find.text('Kadıköy, İstanbul'), findsOneWidget);
    });

    testWidgets('renders note when provided', (tester) async {
      await tester.pumpWidget(
        wrap(AppointmentDetailScreen(appointment: testAppointment)),
      );
      await tester.pumpAndSettle();

      expect(find.text('Müşteri Notu'), findsOneWidget);
      expect(find.text('Kapı zili çalışmıyor'), findsOneWidget);
    });

    testWidgets('shows start button for provider on scheduled status', (
      tester,
    ) async {
      await tester.pumpWidget(
        wrap(
          AppointmentDetailScreen(appointment: testAppointment),
          role: UserRole.provider,
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Yola Çıktım'), findsOneWidget);
    });

    testWidgets('hides actions for terminal status', (tester) async {
      final completedAppt = Appointment(
        id: 'appt-2',
        jobId: 'job-2',
        offerId: 'offer-2',
        customerId: 'cust-1',
        providerId: 'prov-1',
        scheduledAt: DateTime(2026, 6, 15, 14),
        status: AppointmentStatus.completed,
      );

      await tester.pumpWidget(
        wrap(
          AppointmentDetailScreen(appointment: completedAppt),
          role: UserRole.provider,
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('İşe Başla / Yoldayım'), findsNothing);
      expect(find.text('İşi Tamamla'), findsNothing);
      expect(find.text('Randevuyu İptal Et'), findsNothing);
      expect(find.text('Hizmeti Doğrula'), findsNothing);
    });

    testWidgets('shows cancel button for customer on scheduled status', (
      tester,
    ) async {
      await tester.pumpWidget(
        wrap(AppointmentDetailScreen(appointment: testAppointment)),
      );
      await tester.pumpAndSettle();

      expect(find.text('Randevuyu İptal Et'), findsOneWidget);
    });

    testWidgets('shows inProgress status label for inProgress status', (
      tester,
    ) async {
      final inProgressAppt = Appointment(
        id: 'appt-3',
        jobId: 'job-3',
        offerId: 'offer-3',
        customerId: 'cust-1',
        providerId: 'prov-1',
        scheduledAt: DateTime(2026, 6, 15, 14),
        status: AppointmentStatus.inProgress,
      );

      await tester.pumpWidget(
        wrap(
          AppointmentDetailScreen(appointment: inProgressAppt),
          role: UserRole.provider,
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Devam Ediyor'), findsOneWidget);
      expect(find.text('İşi Tamamla'), findsOneWidget);
    });

    testWidgets('shows confirm dialog on cancel tap', (tester) async {
      await tester.pumpWidget(
        wrap(AppointmentDetailScreen(appointment: testAppointment)),
      );
      await tester.pumpAndSettle();

      await tester.ensureVisible(find.text('Randevuyu İptal Et'));
      await tester.tap(find.text('Randevuyu İptal Et'));
      await tester.pumpAndSettle();

      expect(find.text('Randevuyu İptal Et'), findsWidgets);
      expect(find.text('Vazgeç'), findsOneWidget);
    });
  });
}
