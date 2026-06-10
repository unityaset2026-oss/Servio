import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/errors/repository_exception.dart';
import '../../data/job_repository.dart';
import '../../domain/job_draft.dart';
import '../../domain/job_step.dart';
import 'job_providers.dart';

class JobCreateState {
  const JobCreateState({
    this.currentStep = JobStep.category,
    this.draft,
    this.isSubmitting = false,
    this.failure,
  });

  final JobStep currentStep;
  final JobDraft? draft;
  final bool isSubmitting;
  final RepositoryException? failure;

  JobCreateState copyWith({
    JobStep? currentStep,
    JobDraft? draft,
    bool? isSubmitting,
    RepositoryException? failure,
    bool clearFailure = false,
  }) {
    return JobCreateState(
      currentStep: currentStep ?? this.currentStep,
      draft: draft ?? this.draft,
      isSubmitting: isSubmitting ?? this.isSubmitting,
      failure: clearFailure ? null : (failure ?? this.failure),
    );
  }
}

final jobCreateControllerProvider =
    StateNotifierProvider.autoDispose<JobCreateController, JobCreateState>(
  (ref) {
    return JobCreateController(ref.watch(jobRepositoryProvider));
  },
);

class JobCreateController extends StateNotifier<JobCreateState> {
  JobCreateController(this._repository)
      : super(const JobCreateState());

  final JobRepository _repository;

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

  void updateDraft(JobDraft Function(JobDraft) updater) {
    final current = state.draft ?? const JobDraft();
    state = state.copyWith(draft: updater(current));
  }

  Future<String?> submitJob(String customerId) async {
    final draft = state.draft;
    if (draft == null) return null;

    state = state.copyWith(isSubmitting: true, clearFailure: true);
    try {
      final data = draft.toInsertMap(customerId);
      debugPrint('submitJob: customerId=$customerId data=$data');
      final created = await _repository.createJobFromMap(data);
      state = state.copyWith(isSubmitting: false);
      return created.id;
    } on RepositoryException catch (e) {
      debugPrint('submitJob failed: code=${e.code} message=${e.message}');
      state = state.copyWith(isSubmitting: false, failure: e);
      return null;
    }
  }
}
