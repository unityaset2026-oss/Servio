import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../core/data/page_request.dart';
import '../../../core/errors/supabase_error_mapper.dart';
import '../domain/srv_wallet.dart';
import '../domain/srv_transaction.dart';
import '../domain/srv_discount_request.dart';
import '../domain/srv_loyalty_reward.dart';
import '../domain/srv_transaction_filter.dart';

class SrvPointsRepository {
  const SrvPointsRepository(this._supabase);

  static const _walletColumns =
      'id, profile_id, provider_id, role, total_points, available_points, '
      'pending_points, spent_points, frozen_points, updated_at';

  static const _txColumns =
      'id, job_id, appointment_id, offer_id, from_profile_id, to_profile_id, '
      'from_provider_id, to_provider_id, transaction_type, points_amount, '
      'status, risk_flag, risk_reason, admin_note, created_by, created_at, '
      'confirmed_at';

  static const _discountColumns =
      'id, job_id, offer_id, customer_id, provider_id, points_amount, '
      'discount_rate, status, hold_transaction_id, created_at, responded_at, '
      'released_at';

  static const _discountWithDetailsColumns =
      '$_discountColumns, '
      'customer:profiles!srv_discount_requests_customer_id_fkey(full_name), '
      'job:jobs!srv_discount_requests_job_id_fkey(title), '
      'offer:offers!srv_discount_requests_offer_id_fkey(price)';

  static const _loyaltyColumns =
      'id, customer_id, provider_id, completed_count, reward_available, '
      'reward_used_at, cycle_started_at, updated_at';

  final SupabaseClient _supabase;

  // ── Wallet ────────────────────────────────────────────────────────────────

  Future<SrvWallet?> getCustomerWallet(String profileId) async {
    return SupabaseErrorMapper.guard(
      'SrvPointsRepository.getCustomerWallet',
      () async {
        final response = await _supabase
            .from('srv_points_wallets')
            .select(_walletColumns)
            .eq('profile_id', profileId)
            .eq('role', 'customer')
            .maybeSingle();
        return response == null ? null : SrvWallet.fromJson(response);
      },
    );
  }

  Future<SrvWallet?> getProviderWallet(String providerId) async {
    return SupabaseErrorMapper.guard(
      'SrvPointsRepository.getProviderWallet',
      () async {
        final response = await _supabase
            .from('srv_points_wallets')
            .select(_walletColumns)
            .eq('provider_id', providerId)
            .eq('role', 'provider')
            .maybeSingle();
        return response == null ? null : SrvWallet.fromJson(response);
      },
    );
  }

  Future<SrvWallet> getOrCreateCustomerWallet(String profileId) async {
    final existing = await getCustomerWallet(profileId);
    if (existing != null) return existing;

    return SupabaseErrorMapper.guard(
      'SrvPointsRepository.getOrCreateCustomerWallet',
      () async {
        final response = await _supabase
            .from('srv_points_wallets')
            .insert({'profile_id': profileId, 'role': 'customer'})
            .select(_walletColumns)
            .single();
        return SrvWallet.fromJson(response);
      },
    );
  }

  // ── Transactions ──────────────────────────────────────────────────────────

  Future<List<SrvTransaction>> getTransactionsForProfile(
    String profileId, {
    SrvTransactionFilter? filter,
    PageRequest page = const PageRequest(),
  }) async {
    return SupabaseErrorMapper.guard(
      'SrvPointsRepository.getTransactionsForProfile',
      () async {
        var query = _supabase
            .from('srv_points_transactions')
            .select(_txColumns);

        final typeList = filter?.customerTypeList();
        if (typeList != null && typeList.isNotEmpty) {
          query = query.inFilter('transaction_type', typeList);
        }

        final statusFilter = filter?.statusFilter();
        if (statusFilter != null) {
          query = query.eq('status', statusFilter);
        }

        final response = await query
            .or('from_profile_id.eq.$profileId,to_profile_id.eq.$profileId')
            .order('created_at', ascending: false)
            .range(page.from, page.to);
        return response.map(SrvTransaction.fromJson).toList();
      },
    );
  }

  Future<List<SrvTransaction>> getTransactionsForProvider(
    String providerId, {
    SrvTransactionFilter? filter,
    PageRequest page = const PageRequest(),
  }) async {
    return SupabaseErrorMapper.guard(
      'SrvPointsRepository.getTransactionsForProvider',
      () async {
        var query = _supabase
            .from('srv_points_transactions')
            .select(_txColumns);

        final typeList = filter?.providerTypeList();
        if (typeList != null && typeList.isNotEmpty) {
          query = query.inFilter('transaction_type', typeList);
        }

        final statusFilter = filter?.statusFilter();
        if (statusFilter != null) {
          query = query.eq('status', statusFilter);
        }

        final response = await query
            .or(
              'from_provider_id.eq.$providerId,'
              'to_provider_id.eq.$providerId',
            )
            .order('created_at', ascending: false)
            .range(page.from, page.to);
        return response.map(SrvTransaction.fromJson).toList();
      },
    );
  }

  // ── RPC Calls ─────────────────────────────────────────────────────────────

  Future<Map<String, dynamic>> confirmServiceCompletion({
    required String jobId,
    required String appointmentId,
    required String satisfaction,
  }) async {
    return SupabaseErrorMapper.guard(
      'SrvPointsRepository.confirmServiceCompletion',
      () async {
        final response = await _supabase.rpc(
          'confirm_service_completion',
          params: {
            'p_job_id': jobId,
            'p_appointment_id': appointmentId,
            'p_satisfaction': satisfaction,
          },
        );
        return Map<String, dynamic>.from(response);
      },
    );
  }

  Future<Map<String, dynamic>> requestSrvDiscount({
    required String offerId,
    int pointsAmount = 40,
  }) async {
    return SupabaseErrorMapper.guard(
      'SrvPointsRepository.requestSrvDiscount',
      () async {
        final response = await _supabase.rpc(
          'request_srv_discount',
          params: {'p_offer_id': offerId, 'p_points_amount': pointsAmount},
        );
        return Map<String, dynamic>.from(response);
      },
    );
  }

  Future<Map<String, dynamic>> respondSrvDiscountRequest({
    required String discountRequestId,
    required bool accept,
  }) async {
    return SupabaseErrorMapper.guard(
      'SrvPointsRepository.respondSrvDiscountRequest',
      () async {
        final response = await _supabase.rpc(
          'respond_srv_discount_request',
          params: {
            'p_discount_request_id': discountRequestId,
            'p_accept': accept,
          },
        );
        return Map<String, dynamic>.from(response);
      },
    );
  }

  Future<Map<String, dynamic>> purchaseProviderPromotion({
    required String promotionType,
    String? campaignId,
    int days = 1,
  }) async {
    return SupabaseErrorMapper.guard(
      'SrvPointsRepository.purchaseProviderPromotion',
      () async {
        final response = await _supabase.rpc(
          'purchase_provider_promotion',
          params: {
            'p_promotion_type': promotionType,
            'p_campaign_id': campaignId,
            'p_days': days,
          },
        );
        return Map<String, dynamic>.from(response);
      },
    );
  }

  // ── Discount Requests ─────────────────────────────────────────────────────

  Future<List<SrvDiscountRequest>> getIncomingDiscountRequests(
    String providerId, {
    PageRequest page = const PageRequest(),
  }) async {
    return SupabaseErrorMapper.guard(
      'SrvPointsRepository.getIncomingDiscountRequests',
      () async {
        final response = await _supabase
            .from('srv_discount_requests')
            .select(_discountWithDetailsColumns)
            .eq('provider_id', providerId)
            .order('created_at', ascending: false)
            .range(page.from, page.to);
        return response.map(_discountRequestFromJson).toList();
      },
    );
  }

  Future<List<SrvDiscountRequest>> getCustomerDiscountRequests(
    String customerId, {
    PageRequest page = const PageRequest(),
  }) async {
    return SupabaseErrorMapper.guard(
      'SrvPointsRepository.getCustomerDiscountRequests',
      () async {
        final response = await _supabase
            .from('srv_discount_requests')
            .select(_discountColumns)
            .eq('customer_id', customerId)
            .order('created_at', ascending: false)
            .range(page.from, page.to);
        return response.map(SrvDiscountRequest.fromJson).toList();
      },
    );
  }

  SrvDiscountRequest _discountRequestFromJson(Map<String, dynamic> json) {
    final normalized = Map<String, dynamic>.from(json);
    final customer = normalized.remove('customer');
    if (customer is Map<String, dynamic>) {
      normalized['customer_name'] = customer['full_name'];
    }

    final job = normalized.remove('job');
    if (job is Map<String, dynamic>) {
      normalized['job_title'] = job['title'];
    }

    final offer = normalized.remove('offer');
    if (offer is Map<String, dynamic>) {
      normalized['offer_price'] = offer['price'];
    }

    return SrvDiscountRequest.fromJson(normalized);
  }

  Future<SrvDiscountRequest?> getDiscountRequestForJob(String jobId) async {
    return SupabaseErrorMapper.guard(
      'SrvPointsRepository.getDiscountRequestForJob',
      () async {
        final response = await _supabase
            .from('srv_discount_requests')
            .select(_discountColumns)
            .eq('job_id', jobId)
            .eq('status', 'accepted')
            .maybeSingle();
        return response == null ? null : SrvDiscountRequest.fromJson(response);
      },
    );
  }

  // ── Loyalty Rewards ───────────────────────────────────────────────────────

  Future<List<SrvLoyaltyReward>> getCustomerLoyaltyRewards(
    String customerId, {
    PageRequest page = const PageRequest(),
  }) async {
    return SupabaseErrorMapper.guard(
      'SrvPointsRepository.getCustomerLoyaltyRewards',
      () async {
        final response = await _supabase
            .from('srv_loyalty_rewards')
            .select(_loyaltyColumns)
            .eq('customer_id', customerId)
            .order('updated_at', ascending: false)
            .range(page.from, page.to);
        return response.map(SrvLoyaltyReward.fromJson).toList();
      },
    );
  }

  Future<SrvLoyaltyReward?> getLoyaltyRewardForProvider({
    required String customerId,
    required String providerId,
  }) async {
    return SupabaseErrorMapper.guard(
      'SrvPointsRepository.getLoyaltyRewardForProvider',
      () async {
        final response = await _supabase
            .from('srv_loyalty_rewards')
            .select(_loyaltyColumns)
            .eq('customer_id', customerId)
            .eq('provider_id', providerId)
            .maybeSingle();
        return response == null ? null : SrvLoyaltyReward.fromJson(response);
      },
    );
  }

  // ── Loyalty Reward Apply ──────────────────────────────────────────────────

  Future<Map<String, dynamic>> applySrvLoyaltyReward({
    required String offerId,
  }) async {
    return SupabaseErrorMapper.guard(
      'SrvPointsRepository.applySrvLoyaltyReward',
      () async {
        final response = await _supabase.rpc(
          'apply_srv_loyalty_reward',
          params: {'p_offer_id': offerId},
        );
        return Map<String, dynamic>.from(response);
      },
    );
  }

  // ── Admin ─────────────────────────────────────────────────────────────────

  Future<List<SrvTransaction>> getAllTransactions({
    String? statusFilter,
    bool? riskFlag,
    PageRequest page = const PageRequest(),
  }) async {
    return SupabaseErrorMapper.guard(
      'SrvPointsRepository.getAllTransactions',
      () async {
        var query = _supabase
            .from('srv_points_transactions')
            .select(_txColumns);

        if (statusFilter != null) {
          query = query.eq('status', statusFilter);
        }
        if (riskFlag != null) {
          query = query.eq('risk_flag', riskFlag);
        }

        final response = await query
            .order('created_at', ascending: false)
            .range(page.from, page.to);
        return response.map(SrvTransaction.fromJson).toList();
      },
    );
  }

  Future<Map<String, dynamic>> adminApproveTransaction(
    String transactionId, {
    String? adminNote,
  }) async {
    return SupabaseErrorMapper.guard(
      'SrvPointsRepository.adminApproveTransaction',
      () async {
        final response = await _supabase.rpc(
          'admin_approve_srv_transaction',
          params: {
            'p_transaction_id': transactionId,
            'p_admin_note': adminNote,
          },
        );
        return Map<String, dynamic>.from(response);
      },
    );
  }

  Future<Map<String, dynamic>> adminCancelTransaction(
    String transactionId, {
    String? adminNote,
  }) async {
    return SupabaseErrorMapper.guard(
      'SrvPointsRepository.adminCancelTransaction',
      () async {
        final response = await _supabase.rpc(
          'admin_cancel_srv_transaction',
          params: {
            'p_transaction_id': transactionId,
            'p_admin_note': adminNote,
          },
        );
        return Map<String, dynamic>.from(response);
      },
    );
  }
}
