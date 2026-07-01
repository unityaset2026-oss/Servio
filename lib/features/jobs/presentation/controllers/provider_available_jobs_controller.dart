import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/data/page_request.dart';
import '../../../../core/state/async_controller_state.dart';
import '../../data/job_repository.dart';
import '../../domain/job.dart';
import 'job_providers.dart';

class ProviderAvailableJobsController
    extends StateNotifier<AsyncControllerState<List<Job>>> {
  ProviderAvailableJobsController({required JobRepository jobRepository})
    : _jobRepository = jobRepository,
      super(const AsyncControllerState());

  final JobRepository _jobRepository;

  Future<void> loadAvailableJobs({
    required String providerId,
    required String categoryId,
    String? city,
    List<String>? districts,
    bool urgentOnly = false,
    PageRequest page = const PageRequest(),
  }) async {
    state = state.copyWith(isLoading: true, clearError: true);
    try {
      final jobs = await _jobRepository.getAvailableJobs(
        providerId: providerId,
        categoryId: categoryId,
        city: city,
        districts: districts,
        urgentOnly: urgentOnly,
        page: page,
      );
      state = state.copyWith(isLoading: false, data: jobs);
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        error: repositoryExceptionFromObject(e),
      );
    }
  }

  Future<void> refresh({
    required String providerId,
    required String categoryId,
    String? city,
    List<String>? districts,
    bool urgentOnly = false,
  }) {
    return loadAvailableJobs(
      providerId: providerId,
      categoryId: categoryId,
      city: city,
      districts: districts,
      urgentOnly: urgentOnly,
    );
  }

  Future<void> loadNearbyAvailableJobs({
    required String providerId,
    required String categoryId,
  }) async {
    state = state.copyWith(isLoading: true, clearError: true);
    try {
      final jobs = await _jobRepository.getNearbyAvailableJobs(
        providerId: providerId,
        categoryId: categoryId,
        limit: 50,
      );
      state = state.copyWith(isLoading: false, data: jobs);
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        error: repositoryExceptionFromObject(e),
      );
    }
  }
}

final providerAvailableJobsControllerProvider =
    StateNotifierProvider.autoDispose<
      ProviderAvailableJobsController,
      AsyncControllerState<List<Job>>
    >((ref) {
      return ProviderAvailableJobsController(
        jobRepository: ref.watch(jobRepositoryProvider),
      );
    });
