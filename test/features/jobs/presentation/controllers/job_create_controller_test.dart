import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:servio/core/errors/repository_exception.dart';
import 'package:servio/features/jobs/data/job_repository.dart';
import 'package:servio/features/jobs/domain/job.dart';
import 'package:servio/features/jobs/domain/job_step.dart';
import 'package:servio/features/jobs/presentation/controllers/job_create_controller.dart';
import 'package:servio/features/media/data/media_repository.dart';
import 'package:servio/features/media/domain/media_entity_type.dart';
import 'package:servio/features/media/domain/media_file.dart';

class MockJobRepository extends Mock implements JobRepository {}
class MockMediaRepository extends Mock implements MediaRepository {}
class FakeFile extends Fake implements File {}

void main() {
  late JobCreateController controller;
  late MockJobRepository mockRepository;
  late MockMediaRepository mockMediaRepository;

  setUpAll(() {
    registerFallbackValue(MediaEntityType.job);
    registerFallbackValue(FakeFile());
  });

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

    // --- Upload flow tests ---

    test('submitJob uploads images and updates image_urls', () async {
      final job = Job(
        id: 'job-1',
        customerId: 'user-1',
        categoryId: 'cat-1',
        title: 'Test',
      );
      final mediaFile = MediaFile(
        id: 'media-1',
        ownerId: 'user-1',
        entityType: MediaEntityType.job,
        entityId: 'job-1',
        objectKey: 'job-images/user-1/job-1/abc123.jpg',
        url: 'https://r2.example.com/job-images/user-1/job-1/abc123.jpg',
        mimeType: 'image/jpeg',
        sizeBytes: 1024,
      );

      when(() => mockRepository.createJobFromMap(any()))
          .thenAnswer((_) async => job);
      when(() => mockMediaRepository.uploadMedia(
            entityType: MediaEntityType.job,
            entityId: 'job-1',
            file: any(named: 'file'),
            fileName: 'photo.jpg',
            contentType: 'image/jpeg',
          )).thenAnswer((_) async => mediaFile);
      when(() => mockRepository.updateJobImages('job-1', [
        'https://r2.example.com/job-images/user-1/job-1/abc123.jpg',
      ])).thenAnswer((_) async => job.copyWith(imageUrls: [
        'https://r2.example.com/job-images/user-1/job-1/abc123.jpg',
      ]));

      controller.updateDraft((d) => d.copyWith(
            categoryId: 'cat-1',
            title: 'Test',
            imagePaths: ['/tmp/photo.jpg'],
          ));
      controller.setSummaryConfirmed(true);

      final result = await controller.submitJob('user-1');

      expect(result, 'job-1');
      verify(() => mockMediaRepository.uploadMedia(
            entityType: MediaEntityType.job,
            entityId: 'job-1',
            file: any(named: 'file'),
            fileName: 'photo.jpg',
            contentType: 'image/jpeg',
          )).called(1);
      verify(() => mockRepository.updateJobImages('job-1', [
        'https://r2.example.com/job-images/user-1/job-1/abc123.jpg',
      ])).called(1);
    });

    test('submitJob rolls back on upload failure', () async {
      final job = Job(
        id: 'job-1',
        customerId: 'user-1',
        categoryId: 'cat-1',
        title: 'Test',
      );
      const exception = RepositoryException(
        RepositoryFailureType.network,
        'Upload failed',
      );

      when(() => mockRepository.createJobFromMap(any()))
          .thenAnswer((_) async => job);
      when(() => mockMediaRepository.uploadMedia(
            entityType: MediaEntityType.job,
            entityId: 'job-1',
            file: any(named: 'file'),
            fileName: 'photo.jpg',
            contentType: 'image/jpeg',
          )).thenThrow(exception);
      when(() => mockRepository.deleteJob('job-1')).thenAnswer((_) async {});

      controller.updateDraft((d) => d.copyWith(
            categoryId: 'cat-1',
            title: 'Test',
            imagePaths: ['/tmp/photo.jpg'],
          ));
      controller.setSummaryConfirmed(true);

      final result = await controller.submitJob('user-1');

      expect(result, isNull);
      expect(controller.state.failure, exception);
      verify(() => mockRepository.deleteJob('job-1')).called(1);
    });

    test('submitJob cleans up uploaded R2 objects on updateJobImages failure', () async {
      final job = Job(
        id: 'job-1',
        customerId: 'user-1',
        categoryId: 'cat-1',
        title: 'Test',
      );
      final mediaFile = MediaFile(
        id: 'media-1',
        ownerId: 'user-1',
        entityType: MediaEntityType.job,
        entityId: 'job-1',
        objectKey: 'job-images/user-1/job-1/abc123.jpg',
        url: 'https://r2.example.com/job-images/user-1/job-1/abc123.jpg',
        mimeType: 'image/jpeg',
        sizeBytes: 1024,
      );
      const exception = RepositoryException(
        RepositoryFailureType.database,
        'Update failed',
      );

      when(() => mockRepository.createJobFromMap(any()))
          .thenAnswer((_) async => job);
      when(() => mockMediaRepository.uploadMedia(
            entityType: MediaEntityType.job,
            entityId: 'job-1',
            file: any(named: 'file'),
            fileName: 'photo.jpg',
            contentType: 'image/jpeg',
          )).thenAnswer((_) async => mediaFile);
      when(() => mockRepository.updateJobImages('job-1', any()))
          .thenThrow(exception);
      when(() => mockMediaRepository.deleteMedia(
            'job-images/user-1/job-1/abc123.jpg',
          )).thenAnswer((_) async {});
      when(() => mockRepository.deleteJob('job-1')).thenAnswer((_) async {});

      controller.updateDraft((d) => d.copyWith(
            categoryId: 'cat-1',
            title: 'Test',
            imagePaths: ['/tmp/photo.jpg'],
          ));
      controller.setSummaryConfirmed(true);

      final result = await controller.submitJob('user-1');

      expect(result, isNull);
      expect(controller.state.failure, exception);
      verify(() => mockMediaRepository.deleteMedia(
            'job-images/user-1/job-1/abc123.jpg',
          )).called(1);
      verify(() => mockRepository.deleteJob('job-1')).called(1);
    });
  });
}
