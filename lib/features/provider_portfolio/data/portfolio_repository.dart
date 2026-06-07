import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../core/data/page_request.dart';
import '../../../core/errors/supabase_error_mapper.dart';
import '../domain/portfolio_item.dart';

class PortfolioRepository {
  const PortfolioRepository(this._supabase);

  static const _portfolioColumns =
      'id, provider_id, image_url, title, description, sort_order, created_at';

  final SupabaseClient _supabase;

  Future<PortfolioItem> createPortfolioItem(PortfolioItem item) async {
    return SupabaseErrorMapper.guard(
      'PortfolioRepository.createPortfolioItem',
      () async {
        final response = await _supabase
            .from('portfolio_items')
            .insert(item.toJson())
            .select(_portfolioColumns)
            .single();
        return PortfolioItem.fromJson(response);
      },
    );
  }

  Future<List<PortfolioItem>> getProviderPortfolio(
    String providerId, {
    PageRequest page = const PageRequest(),
  }) async {
    return SupabaseErrorMapper.guard(
      'PortfolioRepository.getProviderPortfolio',
      () async {
        final response = await _supabase
            .from('portfolio_items')
            .select(_portfolioColumns)
            .eq('provider_id', providerId)
            .order('sort_order', ascending: true)
            .range(page.from, page.to);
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
