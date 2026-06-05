import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../core/errors/supabase_error_mapper.dart';
import '../domain/portfolio_item.dart';

class PortfolioRepository {
  const PortfolioRepository(this._supabase);

  final SupabaseClient _supabase;

  Future<PortfolioItem> createPortfolioItem(PortfolioItem item) async {
    return SupabaseErrorMapper.guard(
      'PortfolioRepository.createPortfolioItem',
      () async {
        final response = await _supabase
            .from('portfolio_items')
            .insert(item.toJson())
            .select()
            .single();
        return PortfolioItem.fromJson(response);
      },
    );
  }

  Future<List<PortfolioItem>> getProviderPortfolio(String providerId) async {
    return SupabaseErrorMapper.guard(
      'PortfolioRepository.getProviderPortfolio',
      () async {
        final response = await _supabase
            .from('portfolio_items')
            .select()
            .eq('provider_id', providerId)
            .order('sort_order', ascending: true);
        return response.map(PortfolioItem.fromJson).toList();
      },
    );
  }

  Future<void> deletePortfolioItem(String itemId) async {
    return SupabaseErrorMapper.guard(
      'PortfolioRepository.deletePortfolioItem',
      () async {
        await _supabase.from('portfolio_items').delete().eq('id', itemId);
      },
    );
  }
}
