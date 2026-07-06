import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../core/data/page_request.dart';
import '../../../core/errors/supabase_error_mapper.dart';
import '../domain/review.dart';

class ReviewRepository {
  const ReviewRepository(this._supabase);

  static const _reviewColumns =
      'id, job_id, reviewer_id, reviewee_id, target_type, provider_id, rating, '
      'comment, created_at, updated_at, hidden_at';

  final SupabaseClient _supabase;

  Future<Review> createReview(Review review) async {
    return SupabaseErrorMapper.guard('ReviewRepository.createReview', () async {
      final payload = review.toJson();
      // Strip empty id so Supabase uses the gen_random_uuid() default.
      // Freezed puts all fields into the JSON, but the DB owns id generation.
      if (payload['id'] is String && (payload['id'] as String).isEmpty) {
        payload.remove('id');
      }
      payload.removeWhere((_, value) => value == null);

      final response = await _supabase
          .from('reviews')
          .insert(payload)
          .select(_reviewColumns)
          .single();
      return Review.fromJson(response);
    });
  }

  Future<List<Review>> getProviderReviews(
    String providerId, {
    PageRequest page = const PageRequest(),
  }) async {
    return SupabaseErrorMapper.guard(
      'ReviewRepository.getProviderReviews',
      () async {
        final response = await _supabase
            .from('reviews')
            .select(_reviewColumns)
            .eq('provider_id', providerId)
            .eq('target_type', ReviewTargetType.provider.value)
            .filter('hidden_at', 'is', null)
            .order('created_at', ascending: false)
            .range(page.from, page.to);
        return response.map(Review.fromJson).toList();
      },
    );
  }

  Future<bool> canReview({
    required String jobId,
    required String userId,
    required ReviewTargetType targetType,
  }) async {
    return SupabaseErrorMapper.guard('ReviewRepository.canReview', () async {
      final job = await _supabase
          .from('jobs')
          .select('id, customer_id, status')
          .eq('id', jobId)
          .eq('status', 'completed')
          .maybeSingle();

      if (job == null) return false;

      final existing = await _supabase
          .from('reviews')
          .select('id')
          .eq('job_id', jobId)
          .eq('reviewer_id', userId)
          .eq('target_type', targetType.value)
          .maybeSingle();

      if (existing != null) return false;

      if (targetType == ReviewTargetType.provider) {
        return job['customer_id'] == userId;
      }

      final providerProfile = await _supabase
          .from('provider_profiles')
          .select('id')
          .eq('profile_id', userId)
          .maybeSingle();

      final providerId = providerProfile?['id'] as String?;
      if (providerId == null) return false;

      final acceptedOffer = await _supabase
          .from('offers')
          .select('id')
          .eq('job_id', jobId)
          .eq('provider_id', providerId)
          .eq('status', 'accepted')
          .maybeSingle();

      return acceptedOffer != null;
    });
  }

  /// Returns the review for a specific job, or null if none exists.
  Future<Review?> getReviewByJob(String jobId) async {
    return getReviewByJobAndTarget(jobId, ReviewTargetType.provider);
  }

  Future<Review?> getReviewByJobAndTarget(
    String jobId,
    ReviewTargetType targetType,
  ) async {
    return SupabaseErrorMapper.guard(
      'ReviewRepository.getReviewByJobAndTarget',
      () async {
        final response = await _supabase
            .from('reviews')
            .select(_reviewColumns)
            .eq('job_id', jobId)
            .eq('target_type', targetType.value)
            .maybeSingle();
        return response == null ? null : Review.fromJson(response);
      },
    );
  }

  Future<List<Review>> getReviewsForReviewee({
    required String revieweeId,
    required ReviewTargetType targetType,
    PageRequest page = const PageRequest(),
  }) async {
    return SupabaseErrorMapper.guard(
      'ReviewRepository.getReviewsForReviewee',
      () async {
        final response = await _supabase
            .from('reviews')
            .select(_reviewColumns)
            .eq('reviewee_id', revieweeId)
            .eq('target_type', targetType.value)
            .filter('hidden_at', 'is', null)
            .order('created_at', ascending: false)
            .range(page.from, page.to);
        return response.map(Review.fromJson).toList();
      },
    );
  }

  /// Returns all reviews written by a specific user.
  Future<List<Review>> getUserReviews(String userId) async {
    return getReviewsWrittenBy(userId);
  }

  Future<List<Review>> getReviewsWrittenBy(String reviewerId) async {
    return SupabaseErrorMapper.guard(
      'ReviewRepository.getReviewsWrittenBy',
      () async {
        final response = await _supabase
            .from('reviews')
            .select(_reviewColumns)
            .eq('reviewer_id', reviewerId)
            .order('created_at', ascending: false)
            .range(0, 99);
        return response.map(Review.fromJson).toList();
      },
    );
  }
}
