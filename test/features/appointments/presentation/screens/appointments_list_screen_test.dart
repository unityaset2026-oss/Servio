import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:mocktail/mocktail.dart';
import 'package:servio/core/errors/repository_exception.dart';
import 'package:servio/features/appointments/data/appointment_repository.dart';
import 'package:servio/features/appointments/domain/appointment.dart';
import 'package:servio/features/appointments/presentation/controllers/appointment_providers.dart';
import 'package:servio/features/appointments/presentation/screens/appointments_list_screen.dart';
import 'package:servio/features/appointments/presentation/widgets/appointment_card.dart';
import 'package:servio/features/auth/domain/user_role.dart';
import 'package:servio/features/auth/presentation/controllers/auth_providers.dart';
import 'package:servio/features/profile/presentation/controllers/profile_setup_controller.dart';
import 'package:servio/core/data/page_request.dart';

import '../../../../helpers/test_helpers.dart';

class MockAppointmentRepository extends Mock
    implements AppointmentRepository {}

void main() {
  late MockAppointmentRepository mockRepo;

  setUpAll(() {
    initializeDateFormatting('tr');
    registerFallbackValue(const PageRequest());
  });

  setUp(() {
    mockRepo = MockAppointmentRepository();
  });

  Widget wrap(Widget widget, {
    UserRole role = UserRole.customer,
    String? providerProfileId,
  }) {
    return ProviderScope(
      overrides: [
        appointmentRepositoryProvider.overrideWithValue(mockRepo),
        authControllerProvider.overrideWith(
          (ref) => MockAuthController(role: role),
        ),
        profileSetupControllerProvider.overrideWith(
          (ref) => MockProfileSetupController(
            role: role,
            providerProfileId: providerProfileId,
          ),
        ),
      ],
      child: MaterialApp(home: widget),
    );
  }

  final testAppointment = Appointment(
    id: 'appt-1',
    jobId: 'job-1',
    offerId: 'offer-1',
    customerId: 'cust-1',
    providerId: 'prov-1',
    scheduledAt: DateTime(2026, 6, 15, 14),
  );

  group('AppointmentsListScreen', () {
    testWidgets('shows loading indicator initially', (tester) async {
      when(
        () => mockRepo.getCustomerAppointments(any(), page: any(named: 'page')),
      ).thenAnswer((_) async {
        await Future<void>.delayed(const Duration(seconds: 1));
        return [];
      });

      await tester.pumpWidget(wrap(const AppointmentsListScreen()));
      await tester.pump();

      expect(find.byType(CircularProgressIndicator), findsOneWidget);

      // Finish the async operation to clean up timers
      await tester.pump(const Duration(seconds: 1));
      await tester.pump();
    });

    testWidgets('shows empty state when no appointments', (tester) async {
      when(
        () => mockRepo.getCustomerAppointments(any(), page: any(named: 'page')),
      ).thenAnswer((_) async => []);

      await tester.pumpWidget(wrap(const AppointmentsListScreen()));
      await tester.pumpAndSettle();

      expect(find.text('Henüz bir randevunuz bulunmuyor.'), findsOneWidget);
    });

    testWidgets('shows error state with retry button', (tester) async {
      final exception = RepositoryException(
        RepositoryFailureType.network,
        'Network error',
      );
      when(
        () => mockRepo.getCustomerAppointments(any(), page: any(named: 'page')),
      ).thenThrow(exception);

      await tester.pumpWidget(wrap(const AppointmentsListScreen()));
      await tester.pumpAndSettle();

      expect(find.text('Network error'), findsOneWidget);
      expect(find.text('Tekrar Dene'), findsOneWidget);
    });

    testWidgets('renders AppointmentCard for customer appointments', (
      tester,
    ) async {
      when(
        () => mockRepo.getCustomerAppointments(any(), page: any(named: 'page')),
      ).thenAnswer((_) async => [testAppointment]);

      when(
        () => mockRepo.getProviderAppointments(any(), page: any(named: 'page')),
      ).thenAnswer((_) async => [testAppointment]);

      await tester.pumpWidget(wrap(const AppointmentsListScreen()));
      await tester.pumpAndSettle();

      expect(find.byType(AppointmentCard), findsOneWidget);
    });

    testWidgets('renders AppointmentCard for provider appointments', (
      tester,
    ) async {
      when(
        () => mockRepo.getProviderAppointments(any(), page: any(named: 'page')),
      ).thenAnswer((_) async => [testAppointment]);

      await tester.pumpWidget(
        wrap(
          const AppointmentsListScreen(),
          role: UserRole.provider,
          providerProfileId: 'prov-1',
        ),
      );
      await tester.pumpAndSettle();

      expect(find.byType(AppointmentCard), findsOneWidget);
      expect(find.text('Müşteri'), findsWidgets);
    });

    testWidgets('supports pull to refresh', (tester) async {
      when(
        () => mockRepo.getCustomerAppointments(any(), page: any(named: 'page')),
      ).thenAnswer((_) async => [testAppointment]);

      await tester.pumpWidget(wrap(const AppointmentsListScreen()));
      await tester.pumpAndSettle();

      // Drag down to trigger refresh
      await tester.fling(
        find.byType(ListView),
        const Offset(0, 200),
        1000,
      );

      await tester.pumpAndSettle();

      verify(
        () => mockRepo.getCustomerAppointments(
          any(),
          page: any(named: 'page'),
        ),
      ).called(2);
    });
  });
}
