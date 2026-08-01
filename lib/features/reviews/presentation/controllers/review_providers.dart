import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/cache/cache_loader.dart';
import '../../../../core/cache/cache_policy.dart';
import '../../../../core/cache/hive_cache_store.dart';
import '../../../../core/errors/repository_exception.dart';
import '../../../../core/services/supabase_provider.dart';
import '../../data/review_repository.dart';
import '../../domain/review.dart';

final reviewRepositoryProvider = Provider<ReviewRepository>((ref) {
  return ReviewRepository(ref.watch(supabaseClientProvider));
});

class ReviewCreateState {
  const ReviewCreateState({
    this.isSubmitting = false,
    this.failure,
    this.hasSubmitted = false,
  });

  final bool isSubmitting;
  final RepositoryException? failure;
  final bool hasSubmitted;

  ReviewCreateState copyWith({
    bool? isSubmitting,
    RepositoryException? failure,
    bool? hasSubmitted,
    bool clearFailure = false,
  }) {
    return ReviewCreateState(
      isSubmitting: isSubmitting ?? this.isSubmitting,
      failure: clearFailure ? null : (failure ?? this.failure),
      hasSubmitted: hasSubmitted ?? this.hasSubmitted,
    );
  }
}

class ReviewCreateController extends StateNotifier<ReviewCreateState> {
  ReviewCreateController(this._repository) : super(const ReviewCreateState());

  final ReviewRepository _repository;

  Future<bool> submitReview({
    required String jobId,
    required String reviewerId,
    required String revieweeId,
    required ReviewTargetType targetType,
    required int rating,
    String? providerId,
    String? comment,
  }) async {
    state = state.copyWith(isSubmitting: true, clearFailure: true);

    final trimmedComment = (comment != null && comment.trim().isNotEmpty)
        ? comment.trim()
        : null;

    final review = Review(
      id: '',
      jobId: jobId,
      reviewerId: reviewerId,
      revieweeId: revieweeId,
      targetType: targetType,
      providerId: providerId,
      rating: rating,
      comment: trimmedComment,
    );

    try {
      await _repository.createReview(review);
      state = state.copyWith(isSubmitting: false, hasSubmitted: true);
      await HiveCacheStore.clearByPrefix(CachePolicy.prefixReviews);
      await HiveCacheStore.clearByPrefix(CachePolicy.prefixProfile);
      await HiveCacheStore.clearByPrefix(CachePolicy.prefixProviderProfile);
      await HiveCacheStore.clearByPrefix(CachePolicy.prefixCatalog);
      return true;
    } on RepositoryException catch (e) {
      state = state.copyWith(isSubmitting: false, failure: e);
      return false;
    }
  }

  void clearFailure() {
    state = state.copyWith(clearFailure: true);
  }
}

final reviewCreateControllerProvider =
    StateNotifierProvider.autoDispose<
      ReviewCreateController,
      ReviewCreateState
    >((ref) {
      return ReviewCreateController(ref.watch(reviewRepositoryProvider));
    });

/// Eligible review check provider: watches whether the current user can
/// review a specific job.
final canReviewProvider =
    FutureProvider.family<
      bool,
      ({String jobId, String userId, ReviewTargetType targetType})
    >((ref, params) async {
      final repository = ref.watch(reviewRepositoryProvider);
      return repository.canReview(
        jobId: params.jobId,
        userId: params.userId,
        targetType: params.targetType,
      );
    });

final revieweeReviewsProvider =
    FutureProvider.family<
      List<Review>,
      ({String revieweeId, ReviewTargetType targetType})
    >((ref, params) async {
      final cacheKey =
          '${CachePolicy.prefixReviews}:${params.targetType.name}:${params.revieweeId}';
      final repository = ref.watch(reviewRepositoryProvider);
      return CacheLoader.loadListWithCache<Review>(
        ref: ref,
        cacheKey: cacheKey,
        fromJson: Review.fromJson,
        ttl: CachePolicy.ttlReviews,
        fetch: () => repository.getReviewsForReviewee(
          revieweeId: params.revieweeId,
          targetType: params.targetType,
        ),
        onCacheWrite: (reviews) => HiveCacheStore.writeList(
          key: cacheKey,
          toJson: (r) => r.toJson(),
          data: reviews,
        ),
      );
    });
