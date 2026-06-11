import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/errors/repository_exception.dart';
import '../../../../core/state/async_controller_state.dart';
import '../../../auth/presentation/controllers/auth_providers.dart';
import '../../../offers/data/offer_repository.dart';
import '../../../offers/domain/offer.dart';
import '../../../offers/presentation/controllers/offer_providers.dart';
import '../../../profile/presentation/controllers/profile_view_providers.dart';
import '../../data/job_repository.dart';
import '../../domain/job.dart';
import '../controllers/job_providers.dart';

class JobDetailState {
  final Job job;
  final bool isEditing;
  final bool isSaving;
  final bool isDeleting;
  final AsyncControllerState<List<Offer>> offers;
  final RepositoryException? failure;

  JobDetailState({
    required this.job,
    this.isEditing = false,
    this.isSaving = false,
    this.isDeleting = false,
    this.offers = const AsyncControllerState(),
    this.failure,
  });

  JobDetailState copyWith({
    Job? job,
    bool? isEditing,
    bool? isSaving,
    bool? isDeleting,
    AsyncControllerState<List<Offer>>? offers,
    RepositoryException? failure,
    bool clearFailure = false,
  }) {
    return JobDetailState(
      job: job ?? this.job,
      isEditing: isEditing ?? this.isEditing,
      isSaving: isSaving ?? this.isSaving,
      isDeleting: isDeleting ?? this.isDeleting,
      offers: offers ?? this.offers,
      failure: clearFailure ? null : failure ?? this.failure,
    );
  }
}

class JobDetailController extends StateNotifier<JobDetailState> {
  JobDetailController({
    required JobRepository jobRepository,
    required OfferRepository offerRepository,
    required Ref ref,
    required Job initialJob,
  }) : _jobRepository = jobRepository,
       _offerRepository = offerRepository,
       _ref = ref,
       super(JobDetailState(job: initialJob));

  final JobRepository _jobRepository;
  final OfferRepository _offerRepository;
  final Ref _ref;

  Future<void> loadJob() async {
    try {
      final fresh = await _jobRepository.getJob(state.job.id);
      if (fresh != null) {
        state = state.copyWith(job: fresh);
      }
    } catch (e) {
      state = state.copyWith(failure: repositoryExceptionFromObject(e));
    }
  }

  Future<void> loadOffers() async {
    state = state.copyWith(
      offers: state.offers.copyWith(isLoading: true, clearError: true),
    );
    try {
      final offers = await _offerRepository.getOffersForJob(state.job.id);
      state = state.copyWith(
        offers: state.offers.copyWith(isLoading: false, data: offers),
      );
    } catch (e) {
      state = state.copyWith(
        offers: state.offers.copyWith(
          isLoading: false,
          error: repositoryExceptionFromObject(e),
        ),
      );
    }
  }

  void startEdit() {
    state = state.copyWith(isEditing: true);
  }

  void cancelEdit() {
    state = state.copyWith(isEditing: false);
  }

  Future<bool> saveChanges({required String title, String? description}) async {
    state = state.copyWith(isSaving: true, clearFailure: true);
    try {
      final updated = await _jobRepository.updateJob(state.job.id, {
        'title': title.trim(),
        'description': description?.trim().isEmpty ?? true
            ? null
            : description!.trim(),
      });
      state = state.copyWith(job: updated, isEditing: false, isSaving: false);
      return true;
    } catch (e) {
      state = state.copyWith(
        isSaving: false,
        failure: repositoryExceptionFromObject(e),
      );
      return false;
    }
  }

  Future<bool> deleteJob() async {
    state = state.copyWith(isDeleting: true, clearFailure: true);
    try {
      await _jobRepository.deleteJob(state.job.id);
      _invalidateProfileStats();
      _ref.invalidate(jobControllerProvider);
      return true;
    } catch (e) {
      state = state.copyWith(
        isDeleting: false,
        failure: repositoryExceptionFromObject(e),
      );
      return false;
    }
  }

  void _invalidateProfileStats() {
    final auth = _ref.read(authControllerProvider);
    final userId = auth.session?.user.id;
    if (userId != null) {
      _ref.invalidate(profileViewProvider(userId));
    }
  }
}

final jobDetailControllerProvider = StateNotifierProvider.autoDispose
    .family<JobDetailController, JobDetailState, Job>((ref, job) {
      return JobDetailController(
        jobRepository: ref.watch(jobRepositoryProvider),
        offerRepository: ref.watch(offerRepositoryProvider),
        ref: ref,
        initialJob: job,
      );
    });
