import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:servio/core/data/page_request.dart';
import 'package:servio/features/jobs/data/job_repository.dart';
import 'package:servio/features/jobs/domain/job.dart';
import 'package:servio/features/jobs/domain/job_status.dart';
import 'package:servio/features/jobs/presentation/controllers/job_providers.dart';

class MockJobRepository extends Mock implements JobRepository {}

void main() {
  late JobController controller;
  late MockJobRepository mockRepository;

  setUpAll(() {
    registerFallbackValue(const PageRequest());
    registerFallbackValue(JobStatus.pending);
    registerFallbackValue(
      Job(id: '', customerId: '', categoryId: '', title: ''),
    );
  });

  setUp(() {
    mockRepository = MockJobRepository();
    controller = JobController(mockRepository);
  });

  final job = Job(id: 'j-1', customerId: 'u-1', categoryId: 'c-1', title: 'T');

  group('JobController', () {
    test('loadCustomerJobs populates data on success', () async {
      when(
        () => mockRepository.getCustomerJobs(any(), page: any(named: 'page')),
      ).thenAnswer((_) async => [job]);

      await controller.loadCustomerJobs('user-1');

      expect(controller.state.data, [job]);
      expect(controller.state.isLoading, isFalse);
    });

    test('loadCustomerJobs sets error on failure', () async {
      when(
        () => mockRepository.getCustomerJobs(any(), page: any(named: 'page')),
      ).thenThrow(Exception('Fail'));

      await controller.loadCustomerJobs('user-1');

      expect(controller.state.error, isNotNull);
      expect(controller.state.isLoading, isFalse);
    });

    test('loadAvailableJobs filters correctly', () async {
      when(
        () => mockRepository.getAvailableJobs(
          providerId: any(named: 'providerId'),
          categoryId: any(named: 'categoryId'),
          city: any(named: 'city'),
          page: any(named: 'page'),
        ),
      ).thenAnswer((_) async => [job]);

      await controller.loadAvailableJobs(
        providerId: 'provider-1',
        categoryId: 'cat-1',
        city: 'Istanbul',
      );

      expect(controller.state.data, [job]);
      verify(
        () => mockRepository.getAvailableJobs(
          providerId: 'provider-1',
          categoryId: 'cat-1',
          city: 'Istanbul',
          page: any(named: 'page'),
        ),
      ).called(1);
    });

    test('createJob inserts and appends to list', () async {
      // ignore: invalid_use_of_protected_member
      controller.state = controller.state.copyWith(data: []);
      when(() => mockRepository.createJob(any())).thenAnswer((_) async => job);

      final result = await controller.createJob(job);

      expect(result, job);
      expect(controller.state.data, [job]);
    });

    test('updateJobStatus updates job in list', () async {
      final updatedJob = job.copyWith(status: JobStatus.accepted);
      // ignore: invalid_use_of_protected_member
      controller.state = controller.state.copyWith(data: [job]);

      when(
        () => mockRepository.updateJobStatus(any(), any()),
      ).thenAnswer((_) async => updatedJob);

      await controller.updateJobStatus('j-1', JobStatus.accepted);

      expect(controller.state.data?.first.status, JobStatus.accepted);
    });
  });
}
