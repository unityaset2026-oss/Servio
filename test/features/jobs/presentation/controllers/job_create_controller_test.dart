import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:servio/core/errors/repository_exception.dart';
import 'package:servio/features/jobs/data/job_repository.dart';
import 'package:servio/features/jobs/domain/job.dart';
import 'package:servio/features/jobs/domain/job_step.dart';
import 'package:servio/features/jobs/presentation/controllers/job_create_controller.dart';

import 'package:servio/features/media/data/media_repository.dart';

class MockJobRepository extends Mock implements JobRepository {}
class MockMediaRepository extends Mock implements MediaRepository {}

void main() {
  late JobCreateController controller;
  late MockJobRepository mockRepository;
  late MockMediaRepository mockMediaRepository;

  setUp(() {
    mockRepository = MockJobRepository();
    mockMediaRepository = MockMediaRepository();
    controller = JobCreateController(mockRepository, mockMediaRepository);
  });

  group('JobCreateController', () {
    test('initial state starts at category step', () {
      expect(controller.state.currentStep, JobStep.category);
      expect(controller.state.draft, isNull);
      expect(controller.state.isSubmitting, isFalse);
    });

    test('nextStep advances to next step', () {
      controller.nextStep();
      expect(controller.state.currentStep, JobStep.details);
    });

    test('nextStep at last step stays at last step', () {
      controller.goToStep(JobStep.summaryReview);
      controller.nextStep();
      expect(controller.state.currentStep, JobStep.summaryReview);
    });

    test('previousStep goes back one step', () {
      controller.goToStep(JobStep.details);
      controller.previousStep();
      expect(controller.state.currentStep, JobStep.category);
    });

    test('previousStep at first step stays at first step', () {
      controller.previousStep();
      expect(controller.state.currentStep, JobStep.category);
    });

    test('goToStep jumps to specific step', () {
      controller.goToStep(JobStep.media);
      expect(controller.state.currentStep, JobStep.media);
    });

    test('updateDraft creates draft if null', () {
      controller.updateDraft((d) => d.copyWith(title: 'Test'));
      expect(controller.state.draft?.title, 'Test');
    });

    test('updateDraft updates existing draft', () {
      controller.updateDraft((d) => d.copyWith(title: 'Old'));
      controller.updateDraft((d) => d.copyWith(title: 'New'));
      expect(controller.state.draft?.title, 'New');
    });

    test('submitJob returns null when draft is null', () async {
      final result = await controller.submitJob('user-1');
      expect(result, isNull);
    });

    test('submitJob returns null and does not call repository if not confirmed', () async {
      controller.updateDraft((d) => d.copyWith(categoryId: 'cat-1'));
      // summaryConfirmed is false by default or reset by updateDraft
      
      final result = await controller.submitJob('user-1');
      
      expect(result, isNull);
      verifyNever(() => mockRepository.createJobFromMap(any()));
    });

    test('submitJob returns jobId on success', () async {
      final job = Job(id: 'job-1', customerId: 'user-1', categoryId: 'cat-1', title: 'Test');
      when(() => mockRepository.createJobFromMap(any())).thenAnswer((_) async => job);

      controller.updateDraft((d) => d.copyWith(categoryId: 'cat-1', title: 'Test'));
      controller.setSummaryConfirmed(true);

      final result = await controller.submitJob('user-1');

      expect(result, 'job-1');
      expect(controller.state.isSubmitting, isFalse);
    });

    test('submitJob sets failure on repository error', () async {
      const exception = RepositoryException(RepositoryFailureType.database, 'Error');
      when(() => mockRepository.createJobFromMap(any())).thenThrow(exception);

      controller.updateDraft((d) => d.copyWith(categoryId: 'cat-1'));
      controller.setSummaryConfirmed(true);

      final result = await controller.submitJob('user-1');

      expect(result, isNull);
      expect(controller.state.failure, exception);
      expect(controller.state.isSubmitting, isFalse);
    });

    test('submitJob clears previous failure', () async {
      when(() => mockRepository.createJobFromMap(any())).thenThrow(
        const RepositoryException(RepositoryFailureType.unknown, 'Err'),
      );
      controller.updateDraft((d) => d.copyWith(categoryId: 'cat-1'));
      controller.setSummaryConfirmed(true);
      await controller.submitJob('user-1');
      expect(controller.state.failure, isNotNull);

      final job = Job(id: 'job-2', customerId: 'u-1', categoryId: 'c-1', title: 'T');
      when(() => mockRepository.createJobFromMap(any())).thenAnswer((_) async => job);

      controller.setSummaryConfirmed(true);
      await controller.submitJob('user-1');
      expect(controller.state.failure, isNull);
    });
  });
}
