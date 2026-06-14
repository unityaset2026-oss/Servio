import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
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
class MockAuthController extends StateNotifier<AuthControllerState> with Mock implements AuthController {
  MockAuthController() : super(const AuthControllerState());
}

void main() {
  late MockJobRepository mockJobRepository;
  late MockMediaRepository mockMediaRepository;
  late MockAuthController mockAuthController;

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

    testWidgets('Next button is disabled when step validation fails', (tester) async {
      await tester.pumpWidget(wrap(const JobCreateScreen()));
      
      final nextButton = tester.widget<ElevatedButton>(
        find.widgetWithText(ElevatedButton, 'Devam Et'),
      );
      expect(nextButton.enabled, isFalse);
    });

    testWidgets('Back button not visible on first step', (tester) async {
      await tester.pumpWidget(wrap(const JobCreateScreen()));
      expect(find.text('Geri'), findsNothing);
    });

    testWidgets('Back button visible after first step', (tester) async {
      await tester.pumpWidget(wrap(const JobCreateScreen()));
      
      // Manually advance step via controller to avoid complex interaction mocking
      final container = ProviderScope.containerOf(tester.element(find.byType(JobCreateScreen)));
      container.read(jobCreateControllerProvider.notifier).goToStep(JobStep.details);
      
      await tester.pump();
      
      expect(find.text('Geri'), findsOneWidget);
    });
  });
}
