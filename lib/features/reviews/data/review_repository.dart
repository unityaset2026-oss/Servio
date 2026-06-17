import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../core/data/page_request.dart';
import '../../../core/errors/supabase_error_mapper.dart';
import '../domain/review.dart';

class ReviewRepository {
  const ReviewRepository(this._supabase);

  static const _reviewColumns =
      'id, job_id, reviewer_id, provider_id, rating, comment, created_at';

  final SupabaseClient _supabase;

  Future<Review> createReview(Review review) async {
    return SupabaseErrorMapper.guard('ReviewRepository.createReview', () async {
      final payload = review.toJson();
      // Strip empty id so Supabase uses the gen_random_uuid() default.
      // Freezed puts all fields into the JSON, but the DB owns id generation.
      if (payload['id'] is String && (payload['id'] as String).isEmpty) {
        payload.remove('id');
      }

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
            .order('created_at', ascending: false)
            .range(page.from, page.to);
        return response.map(Review.fromJson).toList();
      },
    );
  }

  /// Returns true if the user can review the given job.
  ///
  /// A review is allowed only if:
  /// - the job belongs to the user (customer_id)
  /// - the job status is 'completed'
  /// - no review already exists for this job
  Future<bool> canReview(String jobId, String userId) async {
    return SupabaseErrorMapper.guard('ReviewRepository.canReview', () async {
      final response = await _supabase
          .from('jobs')
          .select('id, status')
          .eq('id', jobId)
          .eq('customer_id', userId)
          .eq('status', 'completed')
          .maybeSingle();

      if (response == null) return false;

      final existing = await _supabase
          .from('reviews')
          .select('id')
          .eq('job_id', jobId)
          .maybeSingle();

      return existing == null;
    });
  }

  /// Returns the review for a specific job, or null if none exists.
  Future<Review?> getReviewByJob(String jobId) async {
    return SupabaseErrorMapper.guard(
      'ReviewRepository.getReviewByJob',
      () async {
        final response = await _supabase
            .from('reviews')
            .select(_reviewColumns)
            .eq('job_id', jobId)
            .maybeSingle();
        return response == null ? null : Review.fromJson(response);
      },
    );
  }

  /// Returns all reviews written by a specific user.
  Future<List<Review>> getUserReviews(String userId) async {
    return SupabaseErrorMapper.guard(
      'ReviewRepository.getUserReviews',
      () async {
        final response = await _supabase
            .from('reviews')
            .select(_reviewColumns)
            .eq('reviewer_id', userId)
            .order('created_at', ascending: false)
            .range(0, 99);
        return response.map(Review.fromJson).toList();
      },
    );
  }
}
