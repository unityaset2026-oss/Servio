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
      final response = await _supabase
          .from('reviews')
          .insert(review.toJson())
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
}
