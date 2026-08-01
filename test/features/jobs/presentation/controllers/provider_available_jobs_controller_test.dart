import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:servio/core/data/page_request.dart';
import 'package:servio/core/errors/repository_exception.dart';
import 'package:servio/features/jobs/data/job_repository.dart';
import 'package:servio/features/jobs/domain/job.dart';
import 'package:servio/features/jobs/presentation/controllers/provider_available_jobs_controller.dart';

class MockJobRepository extends Mock implements JobRepository {}

void main() {
  setUpAll(() {
    registerFallbackValue(const PageRequest());
  });

  late ProviderAvailableJobsController controller;
  late MockJobRepository mockRepository;

  setUp(() {
    mockRepository = MockJobRepository();
    controller = ProviderAvailableJobsController(jobRepository: mockRepository);
  });

  final tJobs = [
    Job(id: 'job-1', customerId: 'c-1', categoryId: 'cat-1', title: 'Job 1'),
  ];

  group('ProviderAvailableJobsController', () {
    test('initial state is correct', () {
      expect(controller.state.isLoading, isFalse);
      expect(controller.state.data, isNull);
    });

    test('loadAvailableJobs success', () async {
      when(
        () => mockRepository.getAvailableJobs(
          providerId: any(named: 'providerId'),
          categoryId: any(named: 'categoryId'),
          city: any(named: 'city'),
          districts: any(named: 'districts'),
          urgentOnly: any(named: 'urgentOnly'),
          page: any(named: 'page'),
        ),
      ).thenAnswer((_) async => tJobs);

      await controller.loadAvailableJobs(
        providerId: 'provider-1',
        categoryId: 'cat-1',
      );

      expect(controller.state.data, tJobs);
      expect(controller.state.isLoading, isFalse);
      verify(
        () => mockRepository.getAvailableJobs(
          providerId: 'provider-1',
          categoryId: 'cat-1',
          city: null,
          districts: null,
          urgentOnly: false,
        ),
      ).called(1);
    });

    test('loadAvailableJobs failure', () async {
      when(
        () => mockRepository.getAvailableJobs(
          providerId: any(named: 'providerId'),
          categoryId: any(named: 'categoryId'),
          city: any(named: 'city'),
          districts: any(named: 'districts'),
          urgentOnly: any(named: 'urgentOnly'),
          page: any(named: 'page'),
        ),
      ).thenThrow(
        const RepositoryException(RepositoryFailureType.database, 'Err'),
      );

      await controller.loadAvailableJobs(
        providerId: 'provider-1',
        categoryId: 'cat-1',
      );

      expect(controller.state.error, isNotNull);
      expect(controller.state.isLoading, isFalse);
    });

    test('refresh calls loadAvailableJobs', () async {
      when(
        () => mockRepository.getAvailableJobs(
          providerId: any(named: 'providerId'),
          categoryId: any(named: 'categoryId'),
          city: any(named: 'city'),
          districts: any(named: 'districts'),
          urgentOnly: any(named: 'urgentOnly'),
          page: any(named: 'page'),
        ),
      ).thenAnswer((_) async => tJobs);

      await controller.refresh(providerId: 'provider-1', categoryId: 'cat-1');

      verify(
        () => mockRepository.getAvailableJobs(
          providerId: 'provider-1',
          categoryId: 'cat-1',
        ),
      ).called(1);
    });
  });
}
