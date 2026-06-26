import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../core/data/page_request.dart';
import '../../../core/errors/supabase_error_mapper.dart';
import '../domain/provider_promotion.dart';
import '../domain/provider_promotion_status.dart';

class PromotionRepository {
  const PromotionRepository(this._supabase);

  static const _promotionColumns =
      'id, provider_id, promotion_type, campaign_id, points_spent, '
      'start_time, end_time, status, created_at';

  final SupabaseClient _supabase;

  // ── Provider Reads ────────────────────────────────────────────────────────

  Future<ProviderPromotion?> getActivePromotion(String providerId) async {
    return SupabaseErrorMapper.guard(
      'PromotionRepository.getActivePromotion',
      () async {
        final response = await _supabase
            .from('provider_promotions')
            .select(_promotionColumns)
            .eq('provider_id', providerId)
            .eq('status', 'active')
            .maybeSingle();
        return response == null ? null : ProviderPromotion.fromJson(response);
      },
    );
  }

  Future<List<ProviderPromotion>> getPromotionHistory(
    String providerId, {
    PageRequest page = const PageRequest(),
  }) async {
    return SupabaseErrorMapper.guard(
      'PromotionRepository.getPromotionHistory',
      () async {
        final response = await _supabase
            .from('provider_promotions')
            .select(_promotionColumns)
            .eq('provider_id', providerId)
            .order('created_at', ascending: false)
            .range(page.from, page.to);
        return response.map(ProviderPromotion.fromJson).toList();
      },
    );
  }

  // ── Admin ─────────────────────────────────────────────────────────────────

  Future<List<ProviderPromotion>> getAllPromotions({
    String? statusFilter,
    PageRequest page = const PageRequest(),
  }) async {
    return SupabaseErrorMapper.guard(
      'PromotionRepository.getAllPromotions',
      () async {
        var query = _supabase
            .from('provider_promotions')
            .select(_promotionColumns);

        if (statusFilter != null) {
          query = query.eq('status', statusFilter);
        }

        final response = await query
            .order('created_at', ascending: false)
            .range(page.from, page.to);
        return response.map(ProviderPromotion.fromJson).toList();
      },
    );
  }

  Future<ProviderPromotion> adminUpdatePromotionStatus(
    String promotionId,
    ProviderPromotionStatus status,
  ) async {
    return SupabaseErrorMapper.guard(
      'PromotionRepository.adminUpdatePromotionStatus',
      () async {
        final response = await _supabase
            .from('provider_promotions')
            .update({'status': status.value})
            .eq('id', promotionId)
            .select(_promotionColumns)
            .single();
        return ProviderPromotion.fromJson(response);
      },
    );
  }
}
