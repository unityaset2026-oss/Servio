import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:mocktail/mocktail.dart';
import 'package:servio/features/appointments/data/appointment_repository.dart';
import 'package:servio/features/appointments/domain/appointment.dart';
import 'package:servio/features/appointments/presentation/controllers/appointment_create_controller.dart';
import 'package:servio/features/appointments/presentation/controllers/appointment_providers.dart';
import 'package:servio/features/appointments/presentation/screens/appointment_create_screen.dart';
import 'package:servio/features/jobs/domain/job.dart';
import 'package:servio/features/offers/domain/offer.dart';

class MockAppointmentRepository extends Mock
    implements AppointmentRepository {}

void main() {
  late MockAppointmentRepository mockRepo;

  setUpAll(() {
    initializeDateFormatting('tr');
  });

  setUp(() {
    mockRepo = MockAppointmentRepository();
  });

  final testJob = Job(
    id: 'job-1',
    customerId: 'cust-1',
    categoryId: 'cat-1',
    title: 'Kombi Bakımı',
    address: 'Kadıköy, İstanbul',
  );

  final testOffer = Offer(
    id: 'offer-1',
    jobId: 'job-1',
    providerId: 'prov-1',
    price: 750.0,
  );

  Widget wrap(Widget widget) {
    final router = GoRouter(
      initialLocation: '/create',
      routes: [
        GoRoute(
          path: '/',
          builder: (_, __) => const Scaffold(body: Center(child: Text('root'))),
          routes: [
            GoRoute(
              path: 'create',
              builder: (_, __) => widget,
            ),
          ],
        ),
      ],
    );
    return ProviderScope(
      overrides: [
        appointmentRepositoryProvider.overrideWithValue(mockRepo),
        appointmentCreateControllerProvider.overrideWith(
          (ref) => AppointmentCreateController(mockRepo),
        ),
      ],
      child: MaterialApp.router(
        routerConfig: router,
      ),
    );
  }

  group('AppointmentCreateScreen', () {
    testWidgets('renders app bar and form sections', (tester) async {
      await tester.pumpWidget(
        wrap(AppointmentCreateScreen(job: testJob, offer: testOffer)),
      );
      await tester.pumpAndSettle();

      expect(find.text('Randevu Planla'), findsOneWidget);
      expect(find.text('Hizmet Veren'), findsOneWidget);
      expect(find.text('Kombi Bakımı'), findsOneWidget);
      expect(find.text('Tarih ve Saat'), findsOneWidget);
      expect(find.text('Adres'), findsOneWidget);
      expect(find.text('Notlar (Opsiyonel)'), findsOneWidget);
      expect(find.text('Randevuyu Kesinleştir'), findsOneWidget);
    });

    testWidgets('pre-fills address from job', (tester) async {
      await tester.pumpWidget(
        wrap(AppointmentCreateScreen(job: testJob, offer: testOffer)),
      );
      await tester.pumpAndSettle();

      final addressField = tester.widget<TextField>(
        find.byWidgetPredicate((w) => w is TextField && w.controller!.text == 'Kadıköy, İstanbul'),
      );
      expect(addressField.controller!.text, 'Kadıköy, İstanbul');
    });

    testWidgets('shows validation error when date and time not selected', (
      tester,
    ) async {
      await tester.pumpWidget(
        wrap(AppointmentCreateScreen(job: testJob, offer: testOffer)),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.text('Randevuyu Kesinleştir'));
      await tester.pumpAndSettle();

      expect(find.text('Lütfen tarih ve saat seçin.'), findsOneWidget);
    });

    testWidgets('opens date picker when tarih button is tapped', (
      tester,
    ) async {
      await tester.pumpWidget(
        wrap(AppointmentCreateScreen(job: testJob, offer: testOffer)),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.text('Tarih Seç'));
      await tester.pumpAndSettle();

      // Material DatePicker dialog should be visible
      expect(find.text('Randevu Tarihi Seçin'), findsOneWidget);
    });

    testWidgets('opens time picker when saat button is tapped', (
      tester,
    ) async {
      await tester.pumpWidget(
        wrap(AppointmentCreateScreen(job: testJob, offer: testOffer)),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.text('Saat Seç'));
      await tester.pumpAndSettle();

      // Material TimePicker dialog should be visible
      expect(find.text('Randevu Saati Seçin'), findsOneWidget);
    });

    testWidgets('shows service provider info from job and offer', (
      tester,
    ) async {
      await tester.pumpWidget(
        wrap(AppointmentCreateScreen(job: testJob, offer: testOffer)),
      );
      await tester.pumpAndSettle();

      // Shows job title
      expect(find.text('Kombi Bakımı'), findsOneWidget);
      // Shows offer price formatted
      expect(find.textContaining('₺'), findsOneWidget);
      expect(find.textContaining('750'), findsOneWidget);
    });

    testWidgets('submit button is disabled when isSubmitting is true', (
      tester,
    ) async {
      // Set up controller state with isSubmitting = true
      final controller = AppointmentCreateController(mockRepo);
      controller.state = controller.state.copyWith(isSubmitting: true);

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            appointmentRepositoryProvider.overrideWithValue(mockRepo),
            appointmentCreateControllerProvider.overrideWith(
              (ref) => controller,
            ),
          ],
          child: MaterialApp.router(
            routerConfig: GoRouter(
              initialLocation: '/create',
              routes: [
                GoRoute(
                  path: '/',
                  builder: (_, __) => const Scaffold(body: Center(child: Text('root'))),
                  routes: [
                    GoRoute(
                      path: 'create',
                      builder: (_, __) => AppointmentCreateScreen(
                        job: testJob,
                        offer: testOffer,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      );
      // Use pump() instead of pumpAndSettle() — the CircularProgressIndicator
      // animates continuously, which would cause pumpAndSettle to time out.
      await tester.pump();

      // Button should be disabled (isSubmitting = true).
      // When submitting, the button text is replaced with a
      // CircularProgressIndicator, so we find by type.
      final button = tester.widget<ElevatedButton>(
        find.byType(ElevatedButton),
      );
      expect(button.onPressed, isNull);
    });

    testWidgets('submits successfully with valid date and time', (
      tester,
    ) async {
      final createdAppointment = Appointment(
        id: 'appt-new',
        jobId: 'job-1',
        offerId: 'offer-1',
        customerId: 'cust-1',
        providerId: 'prov-1',
        scheduledAt: DateTime(2027, 7, 15, 10),
      );

      when(
        () => mockRepo.createAppointmentForOffer(
          offerId: any(named: 'offerId'),
          scheduledAt: any(named: 'scheduledAt'),
          address: any(named: 'address'),
          note: any(named: 'note'),
        ),
      ).thenAnswer((_) async => createdAppointment);

      await tester.pumpWidget(
        wrap(AppointmentCreateScreen(job: testJob, offer: testOffer)),
      );
      await tester.pumpAndSettle();

      // Open date picker and select a future date
      await tester.tap(find.text('Tarih Seç'));
      await tester.pumpAndSettle();

      // Look for a day number cell in the date picker and tap it
      // The Material DatePicker shows a calendar grid
      final day15 = find.text('15');
      if (day15.evaluate().isNotEmpty) {
        await tester.tap(day15.first);
        await tester.pumpAndSettle();
      }

      // Confirm date selection
      final dateOkButton = find.text('OK');
      if (dateOkButton.evaluate().isNotEmpty) {
        await tester.tap(dateOkButton.first);
        await tester.pumpAndSettle();
      }

      // Open time picker and confirm
      await tester.tap(find.text('Saat Seç'));
      await tester.pumpAndSettle();

      final timeOkButton = find.text('OK');
      if (timeOkButton.evaluate().isNotEmpty) {
        await tester.tap(timeOkButton.last);
        await tester.pumpAndSettle();
      }

      // Submit the form
      await tester.tap(find.text('Randevuyu Kesinleştir'));
      await tester.pumpAndSettle();

      // Verify the repository was called
      verify(
        () => mockRepo.createAppointmentForOffer(
          offerId: 'offer-1',
          scheduledAt: any(named: 'scheduledAt'),
          address: any(named: 'address'),
          note: any(named: 'note'),
        ),
      ).called(1);

      expect(find.text('Randevu planlandı.'), findsOneWidget);
    });

    testWidgets('shows error snackbar on submission failure', (tester) async {
      when(
        () => mockRepo.createAppointmentForOffer(
          offerId: any(named: 'offerId'),
          scheduledAt: any(named: 'scheduledAt'),
          address: any(named: 'address'),
          note: any(named: 'note'),
        ),
      ).thenThrow(Exception('DB error'));

      await tester.pumpWidget(
        wrap(AppointmentCreateScreen(job: testJob, offer: testOffer)),
      );
      await tester.pumpAndSettle();

      // Open date picker and select any date
      await tester.tap(find.text('Tarih Seç'));
      await tester.pumpAndSettle();

      // Tap any available day
      final day15 = find.text('15');
      if (day15.evaluate().isNotEmpty) {
        await tester.tap(day15.first);
        await tester.pumpAndSettle();
      }

      final dateOkButton = find.text('OK');
      if (dateOkButton.evaluate().isNotEmpty) {
        await tester.tap(dateOkButton.first);
        await tester.pumpAndSettle();
      }

      // Open time picker
      await tester.tap(find.text('Saat Seç'));
      await tester.pumpAndSettle();

      final timeOkButton = find.text('OK');
      if (timeOkButton.evaluate().isNotEmpty) {
        await tester.tap(timeOkButton.last);
        await tester.pumpAndSettle();
      }

      // Submit
      await tester.tap(find.text('Randevuyu Kesinleştir'));
      await tester.pumpAndSettle();

      // Should show error snackbar
      expect(
        find.descendant(
          of: find.byType(SnackBar),
          matching: find.textContaining('tamamlanamadı'),
        ),
        findsOneWidget,
      );
    });

    testWidgets('shows loading indicator during submission', (tester) async {
      // Use a completer to keep the submission pending
      final completer = Completer<Appointment>();
      when(
        () => mockRepo.createAppointmentForOffer(
          offerId: any(named: 'offerId'),
          scheduledAt: any(named: 'scheduledAt'),
          address: any(named: 'address'),
          note: any(named: 'note'),
        ),
      ).thenAnswer((_) => completer.future);

      await tester.pumpWidget(
        wrap(AppointmentCreateScreen(job: testJob, offer: testOffer)),
      );
      await tester.pumpAndSettle();

      // Open date picker, select date
      await tester.tap(find.text('Tarih Seç'));
      await tester.pumpAndSettle();

      final day15 = find.text('15');
      if (day15.evaluate().isNotEmpty) {
        await tester.tap(day15.first);
        await tester.pumpAndSettle();
      }

      final dateOkButton = find.text('OK');
      if (dateOkButton.evaluate().isNotEmpty) {
        await tester.tap(dateOkButton.first);
        await tester.pumpAndSettle();
      }

      // Open time picker
      await tester.tap(find.text('Saat Seç'));
      await tester.pumpAndSettle();

      final timeOkButton = find.text('OK');
      if (timeOkButton.evaluate().isNotEmpty) {
        await tester.tap(timeOkButton.last);
        await tester.pumpAndSettle();
      }

      // Submit — button should be disabled and show loading indicator
      await tester.tap(find.text('Randevuyu Kesinleştir'));
      await tester.pump();

      expect(find.byType(CircularProgressIndicator), findsOneWidget);

      // Complete the future to clean up
      completer.complete(
        Appointment(
          id: 'appt-new',
          jobId: 'job-1',
          offerId: 'offer-1',
          customerId: 'cust-1',
          providerId: 'prov-1',
          scheduledAt: DateTime(2027, 7, 15, 10),
        ),
      );
      await tester.pumpAndSettle();
    });

    testWidgets('shows address and note text fields', (tester) async {
      await tester.pumpWidget(
        wrap(AppointmentCreateScreen(job: testJob, offer: testOffer)),
      );
      await tester.pumpAndSettle();

      // Should have two AuthTextField widgets (address + note)
      expect(
        find.byWidgetPredicate((w) => w is TextField && w.controller!.text.isEmpty),
        findsOneWidget, // note field is empty
      );
      expect(find.text('Hizmet Adresi'), findsOneWidget);
      expect(find.text('Hizmet Verene Not'), findsOneWidget);
    });
  });
}
