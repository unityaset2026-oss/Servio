import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../core/errors/supabase_error_mapper.dart';
import '../domain/payout_request.dart';
import '../domain/provider_sub_merchant.dart';
import '../domain/refund_request.dart';
import '../domain/transaction.dart';

class PaymentRepository {
  const PaymentRepository(this._supabase);

  final SupabaseClient _supabase;

  Future<Map<String, dynamic>> initThreeDsPayment({
    required Map<String, dynamic> payload,
  }) async {
    return SupabaseErrorMapper.guard(
      'PaymentRepository.initThreeDsPayment',
      () async {
        final response = await _supabase.functions.invoke(
          'iyzico-init-3ds',
          body: payload,
        );
        return Map<String, dynamic>.from(response.data as Map);
      },
    );
  }

  Future<Map<String, dynamic>> createSubMerchant({
    required Map<String, dynamic> payload,
  }) async {
    return SupabaseErrorMapper.guard(
      'PaymentRepository.createSubMerchant',
      () async {
        final response = await _supabase.functions.invoke(
          'iyzico-create-sub-merchant',
          body: payload,
        );
        return Map<String, dynamic>.from(response.data as Map);
      },
    );
  }

  Future<List<Transaction>> getCustomerTransactions(String customerId) async {
    return SupabaseErrorMapper.guard(
      'PaymentRepository.getCustomerTransactions',
      () async {
        final response = await _supabase
            .from('transactions')
            .select()
            .eq('customer_id', customerId)
            .order('created_at', ascending: false);
        return response.map(Transaction.fromJson).toList();
      },
    );
  }

  Future<List<Transaction>> getProviderTransactions(String providerId) async {
    return SupabaseErrorMapper.guard(
      'PaymentRepository.getProviderTransactions',
      () async {
        final response = await _supabase
            .from('transactions')
            .select()
            .eq('provider_id', providerId)
            .order('created_at', ascending: false);
        return response.map(Transaction.fromJson).toList();
      },
    );
  }

  Future<Transaction?> getTransactionByJobId(String jobId) async {
    return SupabaseErrorMapper.guard(
      'PaymentRepository.getTransactionByJobId',
      () async {
        final response = await _supabase
            .from('transactions')
            .select()
            .eq('job_id', jobId)
            .maybeSingle();
        return response == null ? null : Transaction.fromJson(response);
      },
    );
  }

  Future<ProviderSubMerchant?> getProviderSubMerchant(String providerId) async {
    return SupabaseErrorMapper.guard(
      'PaymentRepository.getProviderSubMerchant',
      () async {
        final response = await _supabase
            .from('provider_sub_merchants')
            .select()
            .eq('provider_id', providerId)
            .maybeSingle();
        return response == null ? null : ProviderSubMerchant.fromJson(response);
      },
    );
  }

  Future<List<PayoutRequest>> getPayoutRequests(String providerId) async {
    return SupabaseErrorMapper.guard(
      'PaymentRepository.getPayoutRequests',
      () async {
        final response = await _supabase
            .from('payout_requests')
            .select()
            .eq('provider_id', providerId)
            .order('created_at', ascending: false);
        return response.map(PayoutRequest.fromJson).toList();
      },
    );
  }

  Future<List<RefundRequest>> getRefundRequests(String userId) async {
    return SupabaseErrorMapper.guard(
      'PaymentRepository.getRefundRequests',
      () async {
        final response = await _supabase
            .from('refund_requests')
            .select()
            .eq('requested_by', userId)
            .order('created_at', ascending: false);
        return response.map(RefundRequest.fromJson).toList();
      },
    );
  }
}
