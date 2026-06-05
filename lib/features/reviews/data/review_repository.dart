import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../core/errors/supabase_error_mapper.dart';
import '../domain/review.dart';

class ReviewRepository {
  const ReviewRepository(this._supabase);

  final SupabaseClient _supabase;

  Future<Review> createReview(Review review) async {
    return SupabaseErrorMapper.guard('ReviewRepository.createReview', () async {
      final response = await _supabase
          .from('reviews')
          .insert(review.toJson())
          .select()
          .single();
      return Review.fromJson(response);
    });
  }

  Future<List<Review>> getProviderReviews(String providerId) async {
    return SupabaseErrorMapper.guard(
      'ReviewRepository.getProviderReviews',
      () async {
        final response = await _supabase
            .from('reviews')
            .select()
            .eq('provider_id', providerId)
            .order('created_at', ascending: false);
        return response.map(Review.fromJson).toList();
      },
    );
  }
}
