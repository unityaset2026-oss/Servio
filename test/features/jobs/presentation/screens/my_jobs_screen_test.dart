import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:servio/features/auth/presentation/controllers/auth_providers.dart';
import 'package:servio/features/auth/presentation/controllers/auth_controller.dart';
import 'package:servio/features/auth/domain/auth_session.dart';
import 'package:servio/features/auth/domain/auth_user.dart';
import 'package:servio/features/auth/domain/user_role.dart';
import 'package:servio/features/jobs/data/job_repository.dart';
import 'package:servio/features/jobs/domain/job.dart';
import 'package:servio/features/jobs/presentation/controllers/job_providers.dart';
import 'package:servio/features/jobs/presentation/screens/my_jobs_screen.dart';
import 'package:servio/features/catalog/presentation/widgets/home_job_card.dart';

import 'package:servio/core/data/page_request.dart';
import 'package:servio/features/jobs/domain/job_status.dart';

class MockJobRepository extends Mock implements JobRepository {}
class MockAuthController extends StateNotifier<AuthControllerState> with Mock implements AuthController {
  MockAuthController() : super(const AuthControllerState());
}

void main() {
  late MockJobRepository mockJobRepository;
  late MockAuthController mockAuthController;

  setUpAll(() {
    registerFallbackValue(const PageRequest());
    registerFallbackValue(JobStatus.pending);
  });

  setUp(() {
    mockJobRepository = MockJobRepository();
    mockAuthController = MockAuthController();
    
    // Set up default auth state with session
    mockAuthController.state = AuthControllerState(
      session: AuthSession(
        user: const AuthUser(id: 'user-1', role: UserRole.customer),
        accessToken: '',
      ),
    );
  });

  Widget wrap(Widget widget) => ProviderScope(
    overrides: [
      jobRepositoryProvider.overrideWithValue(mockJobRepository),
      authControllerProvider.overrideWith((ref) => mockAuthController),
    ],
    child: MaterialApp(home: widget),
  );

  group('MyJobsScreen', () {
    testWidgets('shows empty state when no jobs', (tester) async {
      when(() => mockJobRepository.getCustomerJobs(any(), page: any(named: 'page')))
          .thenAnswer((_) async => []);

      await tester.pumpWidget(wrap(const MyJobsScreen()));
      await tester.pump(); // Allow loadCustomerJobs to complete

      expect(find.text('Henüz talebiniz yok'), findsOneWidget);
      expect(find.text('Talep Oluştur'), findsOneWidget);
    });

    testWidgets('shows job list when jobs exist', (tester) async {
      final job = Job(id: 'j-1', customerId: 'user-1', categoryId: 'cat-1', title: 'Expected Job');
      when(() => mockJobRepository.getCustomerJobs(any(), page: any(named: 'page')))
          .thenAnswer((_) async => [job]);

      await tester.pumpWidget(wrap(const MyJobsScreen()));
      await tester.pump(); // Allow loadCustomerJobs to complete
      await tester.pump(); // Re-render with data

      expect(find.byType(HomeJobCard), findsOneWidget);
      expect(find.text('Expected Job'), findsOneWidget);
    });

    testWidgets('shows loading indicator while jobs load', (tester) async {
      when(() => mockJobRepository.getCustomerJobs(any(), page: any(named: 'page')))
          .thenAnswer((_) async {
            await Future.delayed(const Duration(seconds: 1));
            return [];
          });

      await tester.pumpWidget(wrap(const MyJobsScreen()));
      await tester.pump(); // Start timer

      expect(find.byType(CircularProgressIndicator), findsOneWidget);
      
      await tester.pump(const Duration(seconds: 1));
      await tester.pump(); // Finish load
    });
  });
}
