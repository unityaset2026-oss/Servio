import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/errors/repository_exception.dart';
import '../../data/job_repository.dart';
import '../../domain/job_draft.dart';
import '../../domain/talep_step.dart';
import 'job_providers.dart';

class TalepOlusturmaState {
  const TalepOlusturmaState({
    this.currentStep = TalepStep.kategori,
    this.draft,
    this.isSubmitting = false,
    this.failure,
  });

  final TalepStep currentStep;
  final JobDraft? draft;
  final bool isSubmitting;
  final RepositoryException? failure;

  TalepOlusturmaState copyWith({
    TalepStep? currentStep,
    JobDraft? draft,
    bool? isSubmitting,
    RepositoryException? failure,
    bool clearFailure = false,
  }) {
    return TalepOlusturmaState(
      currentStep: currentStep ?? this.currentStep,
      draft: draft ?? this.draft,
      isSubmitting: isSubmitting ?? this.isSubmitting,
      failure: clearFailure ? null : (failure ?? this.failure),
    );
  }
}

final talepOlusturmaControllerProvider =
    StateNotifierProvider.autoDispose<TalepOlusturmaController, TalepOlusturmaState>(
  (ref) {
    return TalepOlusturmaController(ref.watch(jobRepositoryProvider));
  },
);

class TalepOlusturmaController extends StateNotifier<TalepOlusturmaState> {
  TalepOlusturmaController(this._repository)
      : super(const TalepOlusturmaState());

  final JobRepository _repository;

  void nextStep() {
    final steps = TalepStep.values;
    final currentIndex = steps.indexOf(state.currentStep);
    if (currentIndex < steps.length - 1) {
      state = state.copyWith(currentStep: steps[currentIndex + 1]);
    }
  }

  void previousStep() {
    final steps = TalepStep.values;
    final currentIndex = steps.indexOf(state.currentStep);
    if (currentIndex > 0) {
      state = state.copyWith(currentStep: steps[currentIndex - 1]);
    }
  }

  void goToStep(TalepStep step) {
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
