import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/data/page_request.dart';
import '../../../../core/services/supabase_provider.dart';
import '../../../../core/state/async_controller_state.dart';
import '../../data/job_repository.dart';
import '../../domain/job.dart';
import '../../domain/job_status.dart';

final jobRepositoryProvider = Provider<JobRepository>((ref) {
  return JobRepository(ref.watch(supabaseClientProvider));
});

final jobByIdProvider = FutureProvider.family<Job?, String>((ref, jobId) async {
  return ref.watch(jobRepositoryProvider).getJob(jobId);
});

final jobControllerProvider =
    StateNotifierProvider<JobController, AsyncControllerState<List<Job>>>((
      ref,
    ) {
      return JobController(ref.watch(jobRepositoryProvider));
    });

class JobController extends StateNotifier<AsyncControllerState<List<Job>>> {
  JobController(this._repository) : super(const AsyncControllerState());

  final JobRepository _repository;

  Future<void> loadCustomerJobs(
    String customerId, {
    PageRequest page = const PageRequest(),
  }) {
    return _load(() => _repository.getCustomerJobs(customerId, page: page));
  }

  Future<void> loadAvailableJobs({
    required String categoryId,
    String? city,
    PageRequest page = const PageRequest(),
  }) {
    return _load(
      () => _repository.getAvailableJobs(
        categoryId: categoryId,
        city: city,
        page: page,
      ),
    );
  }

  Future<Job?> createJob(Job job) async {
    return _mutate(() => _repository.createJob(job), append: true);
  }

  Future<Job?> updateJobStatus(String jobId, JobStatus status) async {
    return _mutate(() => _repository.updateJobStatus(jobId, status));
  }

  Future<void> _load(Future<List<Job>> Function() operation) async {
    state = state.copyWith(isLoading: true, clearError: true);
    try {
      final jobs = await operation();
      state = state.copyWith(isLoading: false, data: jobs);
    } catch (error) {
      state = state.copyWith(
        isLoading: false,
        error: repositoryExceptionFromObject(error),
      );
    }
  }

  Future<Job?> _mutate(
    Future<Job> Function() operation, {
    bool append = false,
  }) async {
    state = state.copyWith(isLoading: true, clearError: true);
    try {
      final job = await operation();
      final current = state.data ?? const <Job>[];
      final next = append
          ? [job, ...current]
          : current.map((item) => item.id == job.id ? job : item).toList();
      state = state.copyWith(isLoading: false, data: next);
      return job;
    } catch (error) {
      state = state.copyWith(
        isLoading: false,
        error: repositoryExceptionFromObject(error),
      );
      return null;
    }
  }
}
