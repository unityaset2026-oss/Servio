import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:mocktail/mocktail.dart';
import 'package:servio/features/auth/presentation/controllers/auth_controller.dart';
import 'package:servio/features/auth/presentation/controllers/auth_providers.dart';
import 'package:servio/features/jobs/data/job_repository.dart';
import 'package:servio/features/jobs/domain/job_step.dart';
import 'package:servio/features/jobs/presentation/controllers/job_create_controller.dart';
import 'package:servio/features/jobs/presentation/controllers/job_providers.dart';
import 'package:servio/features/jobs/presentation/screens/job_create_screen.dart';

import 'package:servio/features/media/data/media_repository.dart';

class MockJobRepository extends Mock implements JobRepository {}

class MockMediaRepository extends Mock implements MediaRepository {}

class MockAuthController extends StateNotifier<AuthControllerState>
    with Mock
    implements AuthController {
  MockAuthController() : super(const AuthControllerState());
}

void main() {
  late MockJobRepository mockJobRepository;
  late MockMediaRepository mockMediaRepository;
  late MockAuthController mockAuthController;

  setUpAll(() async {
    await initializeDateFormatting('tr');
  });

  setUp(() {
    mockJobRepository = MockJobRepository();
    mockMediaRepository = MockMediaRepository();
    mockAuthController = MockAuthController();
  });

  Widget wrap(Widget widget) => ProviderScope(
    overrides: [
      jobRepositoryProvider.overrideWithValue(mockJobRepository),
      mediaRepositoryProvider.overrideWithValue(mockMediaRepository),
      authControllerProvider.overrideWith((ref) => mockAuthController),
    ],
    child: MaterialApp(home: widget),
  );

  group('JobCreateScreen', () {
    testWidgets('renders first step on initial load', (tester) async {
      await tester.pumpWidget(wrap(const JobCreateScreen()));

      expect(find.text('Kategori Seçimi'), findsOneWidget);
      expect(find.text('Devam Et'), findsOneWidget);
    });

    testWidgets('Next button is disabled when step validation fails', (
      tester,
    ) async {
      await tester.pumpWidget(wrap(const JobCreateScreen()));

      final nextButton = tester.widget<ElevatedButton>(
        find.widgetWithText(ElevatedButton, 'Devam Et'),
      );
      expect(nextButton.enabled, isFalse);
    });

    testWidgets('Next button is disabled when budget validation fails', (
      tester,
    ) async {
      await tester.pumpWidget(wrap(const JobCreateScreen()));
      final container = ProviderScope.containerOf(
        tester.element(find.byType(JobCreateScreen)),
      );

      // Go to budget step
      container
          .read(jobCreateControllerProvider.notifier)
          .goToStep(JobStep.budgetDate);
      await tester.pump();

      // Case 1: Only min budget entered
      container
          .read(jobCreateControllerProvider.notifier)
          .updateDraft((d) => d.copyWith(budgetMin: 100));
      await tester.pump();
      var nextButton = tester.widget<ElevatedButton>(
        find.widgetWithText(ElevatedButton, 'Devam Et'),
      );
      expect(
        nextButton.enabled,
        isFalse,
        reason: 'Disabled when only min budget present',
      );

      // Case 2: Min > Max
      container
          .read(jobCreateControllerProvider.notifier)
          .updateDraft((d) => d.copyWith(budgetMin: 500, budgetMax: 100));
      await tester.pump();
      nextButton = tester.widget<ElevatedButton>(
        find.widgetWithText(ElevatedButton, 'Devam Et'),
      );
      expect(nextButton.enabled, isFalse, reason: 'Disabled when min > max');

      // Case 3: Valid range
      container
          .read(jobCreateControllerProvider.notifier)
          .updateDraft((d) => d.copyWith(budgetMin: 100, budgetMax: 500));
      await tester.pump();
      nextButton = tester.widget<ElevatedButton>(
        find.widgetWithText(ElevatedButton, 'Devam Et'),
      );
      expect(
        nextButton.enabled,
        isFalse,
        reason: 'Disabled when date is missing',
      );

      // Case 4: Valid range and date
      container
          .read(jobCreateControllerProvider.notifier)
          .updateDraft(
            (d) => d.copyWith(
              budgetMin: 100,
              budgetMax: 500,
              preferredDate: DateTime(2026, 6, 15),
            ),
          );
      await tester.pump();
      nextButton = tester.widget<ElevatedButton>(
        find.widgetWithText(ElevatedButton, 'Devam Et'),
      );
      expect(
        nextButton.enabled,
        isTrue,
        reason: 'Enabled when budget and date are valid',
      );
    });

    testWidgets('Back button not visible on first step', (tester) async {
      await tester.pumpWidget(wrap(const JobCreateScreen()));
      expect(find.text('Geri'), findsNothing);
    });

    testWidgets('Back button visible after first step', (tester) async {
      await tester.pumpWidget(wrap(const JobCreateScreen()));

      // Manually advance step via controller to avoid complex interaction mocking
      final container = ProviderScope.containerOf(
        tester.element(find.byType(JobCreateScreen)),
      );
      container
          .read(jobCreateControllerProvider.notifier)
          .goToStep(JobStep.details);

      await tester.pump();

      expect(find.text('Geri'), findsOneWidget);
    });
  });
}
