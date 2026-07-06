import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/services/supabase_provider.dart';
import '../../../auth/presentation/controllers/auth_providers.dart';
import '../../data/srv_points_repository.dart';
import '../../data/campaign_repository.dart';
import '../../data/promotion_repository.dart';
import '../../domain/srv_wallet.dart';
import '../../domain/srv_transaction.dart';
import '../../domain/srv_transaction_filter.dart';
import '../../domain/srv_discount_request.dart';
import '../../domain/srv_loyalty_reward.dart';
import '../../domain/campaign.dart';
import '../../domain/provider_promotion.dart';

// ── Repositories ────────────────────────────────────────────────────────────

final srvPointsRepositoryProvider = Provider<SrvPointsRepository>((ref) {
  return SrvPointsRepository(ref.watch(supabaseClientProvider));
});

final campaignRepositoryProvider = Provider<CampaignRepository>((ref) {
  return CampaignRepository(ref.watch(supabaseClientProvider));
});

final promotionRepositoryProvider = Provider<PromotionRepository>((ref) {
  return PromotionRepository(ref.watch(supabaseClientProvider));
});

// ── Provider ID resolution ──────────────────────────────────────────────────

final currentProviderIdProvider = FutureProvider.autoDispose<String?>((
  ref,
) async {
  final userId = ref.watch(currentUserIdProvider);
  if (userId == null) return null;
  try {
    final response = await ref
        .watch(supabaseClientProvider)
        .from('provider_profiles')
        .select('id')
        .eq('profile_id', userId)
        .maybeSingle();
    return response?['id'] as String?;
  } catch (_) {
    return null;
  }
});

final currentProviderCategoryIdProvider = FutureProvider.autoDispose<String?>((
  ref,
) async {
  final userId = ref.watch(currentUserIdProvider);
  if (userId == null) return null;
  try {
    final response = await ref
        .watch(supabaseClientProvider)
        .from('provider_profiles')
        .select('category_id')
        .eq('profile_id', userId)
        .maybeSingle();
    return response?['category_id'] as String?;
  } catch (_) {
    return null;
  }
});

// ── Wallet ──────────────────────────────────────────────────────────────────

final customerWalletProvider = FutureProvider.autoDispose<SrvWallet?>((ref) {
  final userId = ref.watch(currentUserIdProvider);
  if (userId == null) return null;
  return ref.watch(srvPointsRepositoryProvider).getCustomerWallet(userId);
});

final providerWalletProvider = FutureProvider.autoDispose<SrvWallet?>((ref) {
  final providerId = ref.watch(currentProviderIdProvider).valueOrNull;
  if (providerId == null) return null;
  return ref.watch(srvPointsRepositoryProvider).getProviderWallet(providerId);
});

// ── Transactions ────────────────────────────────────────────────────────────

final customerTransactionsProvider = FutureProvider.autoDispose
    .family<List<SrvTransaction>, SrvTransactionFilter?>((ref, filter) {
      final userId = ref.watch(currentUserIdProvider);
      if (userId == null) return [];
      return ref
          .watch(srvPointsRepositoryProvider)
          .getTransactionsForProfile(userId, filter: filter);
    });

final providerTransactionsProvider = FutureProvider.autoDispose
    .family<List<SrvTransaction>, SrvTransactionFilter?>((ref, filter) {
      final providerId = ref.watch(currentProviderIdProvider).valueOrNull;
      if (providerId == null) return [];
      return ref
          .watch(srvPointsRepositoryProvider)
          .getTransactionsForProvider(providerId, filter: filter);
    });

// ── Discount Requests ──────────────────────────────────────────────────────

final incomingDiscountRequestsProvider =
    FutureProvider.autoDispose<List<SrvDiscountRequest>>((ref) {
      final userId = ref.watch(currentUserIdProvider);
      if (userId == null) return [];
      return ref
          .watch(srvPointsRepositoryProvider)
          .getCustomerDiscountRequests(userId);
    });

final providerIncomingTransfersProvider =
    FutureProvider.autoDispose<List<SrvDiscountRequest>>((ref) {
      final providerId = ref.watch(currentProviderIdProvider).valueOrNull;
      if (providerId == null) return [];
      return ref
          .watch(srvPointsRepositoryProvider)
          .getIncomingDiscountRequests(providerId);
    });

// ── Loyalty ─────────────────────────────────────────────────────────────────

final customerLoyaltyRewardsProvider =
    FutureProvider.autoDispose<List<SrvLoyaltyReward>>((ref) {
      final userId = ref.watch(currentUserIdProvider);
      if (userId == null) return [];
      return ref
          .watch(srvPointsRepositoryProvider)
          .getCustomerLoyaltyRewards(userId);
    });

final loyaltyForProviderProvider = FutureProvider.autoDispose
    .family<SrvLoyaltyReward?, String>((ref, providerId) {
      final userId = ref.watch(currentUserIdProvider);
      if (userId == null) return null;
      return ref
          .watch(srvPointsRepositoryProvider)
          .getLoyaltyRewardForProvider(
            customerId: userId,
            providerId: providerId,
          );
    });

// ── Campaigns ───────────────────────────────────────────────────────────────

class CampaignFilters {
  const CampaignFilters({
    this.categoryId,
    this.city,
    this.districts = const [],
    this.boostedOnly = false,
  });

  final String? categoryId;
  final String? city;
  final List<String> districts;
  final bool boostedOnly;

  CampaignFilters copyWith({
    String? categoryId,
    String? city,
    List<String>? districts,
    bool? boostedOnly,
    bool clearCategory = false,
    bool clearCity = false,
    bool clearDistricts = false,
  }) {
    return CampaignFilters(
      categoryId: clearCategory ? null : (categoryId ?? this.categoryId),
      city: clearCity ? null : (city ?? this.city),
      districts: clearDistricts ? const [] : (districts ?? this.districts),
      boostedOnly: boostedOnly ?? this.boostedOnly,
    );
  }
}

final campaignFiltersProvider = StateProvider.autoDispose<CampaignFilters>(
  (ref) => const CampaignFilters(),
);

final activeCampaignsProvider = FutureProvider.autoDispose<List<Campaign>>((
  ref,
) {
  final filters = ref.watch(campaignFiltersProvider);
  return ref
      .watch(campaignRepositoryProvider)
      .getActiveCampaigns(
        categoryId: filters.categoryId,
        city: filters.city,
        districts: filters.districts,
        boostedOnly: filters.boostedOnly,
      );
});

final campaignDetailProvider = FutureProvider.autoDispose
    .family<Campaign?, String>((ref, campaignId) {
      return ref.watch(campaignRepositoryProvider).getCampaign(campaignId);
    });

final providerCampaignsProvider = FutureProvider.autoDispose<List<Campaign>>((
  ref,
) {
  final providerId = ref.watch(currentProviderIdProvider).valueOrNull;
  if (providerId == null) return [];
  return ref.watch(campaignRepositoryProvider).getProviderCampaigns(providerId);
});

// ── Promotions ──────────────────────────────────────────────────────────────

final activePromotionProvider = FutureProvider.autoDispose<ProviderPromotion?>((
  ref,
) {
  final providerId = ref.watch(currentProviderIdProvider).valueOrNull;
  if (providerId == null) return null;
  return ref.watch(promotionRepositoryProvider).getActivePromotion(providerId);
});

final promotionHistoryProvider =
    FutureProvider.autoDispose<List<ProviderPromotion>>((ref) {
      final providerId = ref.watch(currentProviderIdProvider).valueOrNull;
      if (providerId == null) return [];
      return ref
          .watch(promotionRepositoryProvider)
          .getPromotionHistory(providerId);
    });
