import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/cache/cache_entry.dart';
import '../../../../core/cache/cache_loader.dart';
import '../../../../core/cache/cache_policy.dart';
import '../../../../core/cache/hive_cache_store.dart';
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
  final cacheKey = '${CachePolicy.prefixJobs}:$jobId';
  return CacheLoader.loadWithCache<Job?>(
    ref: ref,
    cacheKey: cacheKey,
    fromJson: Job.fromJson,
    ttl: CachePolicy.ttlJobs,
    fetch: () => ref.watch(jobRepositoryProvider).getJob(jobId),
    onCacheWrite: (job) async {
      if (job == null) return;
      await HiveCacheStore.write(
        key: cacheKey,
        toJson: (j) => j.toJson(),
        data: job,
      );
    },
  );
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
    return _load(
      () => _repository.getCustomerJobs(customerId, page: page),
      '${CachePolicy.prefixJobs}:customer:$customerId',
    );
  }

  Future<void> loadAvailableJobs({
    required String providerId,
    required String categoryId,
    String? city,
    PageRequest page = const PageRequest(),
  }) {
    final cityPart = city ?? 'all';
    return _load(
      () => _repository.getAvailableJobs(
        providerId: providerId,
        categoryId: categoryId,
        city: city,
        page: page,
      ),
      '${CachePolicy.prefixJobs}:available:$categoryId:$cityPart',
    );
  }

  Future<Job?> createJob(Job job) async {
    final result = await _mutate(
      () => _repository.createJob(job),
      append: true,
    );
    if (result != null) {
      await HiveCacheStore.clearByPrefix(CachePolicy.prefixJobs);
    }
    return result;
  }

  Future<Job?> updateJobStatus(String jobId, JobStatus status) async {
    final result = await _mutate(
      () => _repository.updateJobStatus(jobId, status),
    );
    if (result != null) {
      await HiveCacheStore.clearByPrefix(CachePolicy.prefixJobs);
    }
    return result;
  }

  Future<void> _load(
    Future<List<Job>> Function() operation,
    String cacheKey,
  ) async {
    CacheEntry<List<Job>>? cached;
    if (state.data == null) {
      cached = await HiveCacheStore.readList<Job>(
        key: cacheKey,
        fromJson: Job.fromJson,
        ttl: CachePolicy.ttlJobs,
      );
      if (cached != null && !cached.isExpired(CachePolicy.ttlJobs)) {
        state = state.copyWith(data: cached.data);
      }
    }

    if (state.data == null) {
      state = state.copyWith(isLoading: true, clearError: true);
    } else {
      state = state.copyWith(clearError: true);
    }
    try {
      final jobs = await operation();
      state = state.copyWith(isLoading: false, data: jobs);
      await HiveCacheStore.writeList(
        key: cacheKey,
        toJson: (j) => j.toJson(),
        data: jobs,
      );
    } catch (error) {
      if (state.data != null) {
        state = state.copyWith(isLoading: false);
        return;
      }
      if (cached != null) {
        state = state.copyWith(isLoading: false, data: cached.data);
        return;
      }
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
