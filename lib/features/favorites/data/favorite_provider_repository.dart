import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../core/constants/app_constants.dart';
import '../../../core/errors/supabase_error_mapper.dart';
import '../domain/favorite_provider.dart';

class FavoriteProviderRepository {
  const FavoriteProviderRepository(this._supabase);

  static const _columns = 'id, customer_id, provider_id, created_at';

  final SupabaseClient _supabase;

  Future<void> addFavorite({
    required String customerId,
    required String providerId,
  }) async {
    return SupabaseErrorMapper.guard(
      'FavoriteProviderRepository.addFavorite',
      () async {
        await _supabase.from('favorite_providers').insert({
          'customer_id': customerId,
          'provider_id': providerId,
        });
      },
    );
  }

  Future<void> removeFavorite({
    required String customerId,
    required String providerId,
  }) async {
    return SupabaseErrorMapper.guard(
      'FavoriteProviderRepository.removeFavorite',
      () async {
        await _supabase
            .from('favorite_providers')
            .delete()
            .eq('customer_id', customerId)
            .eq('provider_id', providerId);
      },
    );
  }

  Future<bool> isFavorite({
    required String customerId,
    required String providerId,
  }) async {
    return SupabaseErrorMapper.guard(
      'FavoriteProviderRepository.isFavorite',
      () async {
        final response = await _supabase
            .from('favorite_providers')
            .select('id')
            .eq('customer_id', customerId)
            .eq('provider_id', providerId)
            .maybeSingle();
        return response != null;
      },
    );
  }

  Future<List<FavoriteProvider>> getFavorites(String customerId) async {
    return SupabaseErrorMapper.guard(
      'FavoriteProviderRepository.getFavorites',
      () async {
        final response = await _supabase
            .from('favorite_providers')
            .select(_columns)
            .eq('customer_id', customerId)
            .order('created_at', ascending: false)
            .range(0, AppConstants.maxFavorites - 1);
        return response.map(FavoriteProvider.fromJson).toList();
      },
    );
  }
}
