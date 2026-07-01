import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mime/mime.dart';

import '../../../../core/errors/repository_exception.dart';
import '../../../../features/media/data/media_repository.dart';
import '../../../../features/media/domain/media_entity_type.dart';
import '../../data/job_repository.dart';
import '../../domain/job_draft.dart';
import '../../domain/job_step.dart';
import 'job_providers.dart';

class JobCreateState {
  const JobCreateState({
    this.currentStep = JobStep.category,
    this.draft,
    this.isSummaryConfirmed = false,
    this.isSubmitting = false,
    this.isPicking = false,
    this.failure,
  });

  final JobStep currentStep;
  final JobDraft? draft;
  final bool isSummaryConfirmed;
  final bool isSubmitting;
  final bool isPicking;
  final RepositoryException? failure;

  JobCreateState copyWith({
    JobStep? currentStep,
    JobDraft? draft,
    bool? isSummaryConfirmed,
    bool? isSubmitting,
    bool? isPicking,
    RepositoryException? failure,
    bool clearFailure = false,
  }) {
    return JobCreateState(
      currentStep: currentStep ?? this.currentStep,
      draft: draft ?? this.draft,
      isSummaryConfirmed: isSummaryConfirmed ?? this.isSummaryConfirmed,
      isSubmitting: isSubmitting ?? this.isSubmitting,
      isPicking: isPicking ?? this.isPicking,
      failure: clearFailure ? null : (failure ?? this.failure),
    );
  }
}

final jobCreateControllerProvider =
    StateNotifierProvider.autoDispose<JobCreateController, JobCreateState>(
  (ref) {
    return JobCreateController(
      ref.watch(jobRepositoryProvider),
      ref.watch(mediaRepositoryProvider),
    );
  },
);

class JobCreateController extends StateNotifier<JobCreateState> {
  JobCreateController(this._repository, this._mediaRepository)
      : super(const JobCreateState());

  final JobRepository _repository;
  final MediaRepository _mediaRepository;

  void setPicking(bool value) {
    state = state.copyWith(isPicking: value);
  }

  void nextStep() {
    final steps = JobStep.values;
    final currentIndex = steps.indexOf(state.currentStep);
    if (currentIndex < steps.length - 1) {
      state = state.copyWith(currentStep: steps[currentIndex + 1]);
    }
  }

  void previousStep() {
    final steps = JobStep.values;
    final currentIndex = steps.indexOf(state.currentStep);
    if (currentIndex > 0) {
      state = state.copyWith(currentStep: steps[currentIndex - 1]);
    }
  }

  void goToStep(JobStep step) {
    state = state.copyWith(currentStep: step);
  }

  void setSummaryConfirmed(bool value) {
    state = state.copyWith(isSummaryConfirmed: value);
  }

  void updateDraft(JobDraft Function(JobDraft) updater) {
    final current = state.draft ?? const JobDraft();
    state = state.copyWith(
      draft: updater(current),
      isSummaryConfirmed: false, // Reset confirmation when draft changes
    );
  }

  Future<String?> submitJob(String customerId) async {
    final draft = state.draft;
    if (draft == null) return null;
    if (!state.isSummaryConfirmed) return null;

    state = state.copyWith(isSubmitting: true, clearFailure: true);
    String? createdJobId;
    final List<String> uploadedObjectKeys = [];

    try {
      // 1. Create the pending job
      final data = draft.toInsertMap(customerId);
      final createdJob = await _repository.createJobFromMap(data);
      createdJobId = createdJob.id;

      // 2. Upload images if any
      final List<String> publicUrls = [];
      if (draft.imagePaths.isNotEmpty) {
        for (final path in draft.imagePaths) {
          final file = File(path);
          final fileName = path.split('/').last;
          
          // Robust MIME type detection (Finding 5)
          final contentType = lookupMimeType(path) ?? 'image/jpeg';

          final mediaFile = await _mediaRepository.uploadMedia(
            entityType: MediaEntityType.job,
            entityId: createdJobId,
            file: file,
            fileName: fileName,
            contentType: contentType,
          );
          
          publicUrls.add(mediaFile.url);
          uploadedObjectKeys.add(mediaFile.objectKey);
        }

        // 3. Update job with final public URLs
        await _repository.updateJobImages(createdJobId, publicUrls);
      }

      state = state.copyWith(isSubmitting: false);
      return createdJobId;
    } on Exception catch (e) {
      debugPrint('submitJob failed: $e');
      
      // Rollback logic
      try {
        // Delete uploaded R2 objects
        for (final key in uploadedObjectKeys) {
          await _mediaRepository.deleteMedia(key);
        }
        
        // Delete pending job
        if (createdJobId != null) {
          await _repository.deleteJob(createdJobId);
        }
      } catch (rollbackError) {
        debugPrint('Rollback failed: $rollbackError');
      }

      final failure = e is RepositoryException 
          ? e 
          : RepositoryException(RepositoryFailureType.unknown, e.toString(), code: 'unknown');

      state = state.copyWith(isSubmitting: false, failure: failure);
      return null;
    }
  }
}
