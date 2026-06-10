import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../core/data/page_request.dart';
import '../../../core/errors/supabase_error_mapper.dart';
import '../domain/payout_request.dart';
import '../domain/provider_sub_merchant.dart';
import '../domain/refund_request.dart';
import '../domain/transaction.dart';

class PaymentRepository {
  const PaymentRepository(this._supabase);

  static const _transactionColumns =
      'id, job_id, offer_id, customer_id, provider_id, amount, commission_rate, '
      'commission_amount, provider_amount, payment_id, payment_transaction_id, '
      'sub_merchant_key, sub_merchant_price, sub_merchant_payout_rate, '
      'sub_merchant_payout_amount, payment_status, paid_at, transferred_at, '
      'refunded_at, created_at, updated_at';
  static const _providerSubMerchantColumns =
      'id, provider_id, sub_merchant_key, sub_merchant_status, name, email, '
      'gsm_number, iban, tax_office, tax_number, identity_number, '
      'legal_company_title, address, district, city, created_at, updated_at';
  static const _payoutRequestColumns =
      'id, provider_id, transaction_id, amount, iban, status, iyzico_payout_id, '
      'completed_at, created_at';
  static const _refundRequestColumns =
      'id, transaction_id, job_id, requested_by, reason, amount, status, '
      'admin_note, iyzico_refund_id, processed_at, created_at';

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

  Future<List<Transaction>> getCustomerTransactions(
    String customerId, {
    PageRequest page = const PageRequest(),
  }) async {
    return SupabaseErrorMapper.guard(
      'PaymentRepository.getCustomerTransactions',
      () async {
        final response = await _supabase
            .from('transactions')
            .select(_transactionColumns)
            .eq('customer_id', customerId)
            .order('created_at', ascending: false)
            .range(page.from, page.to);
        return response.map(Transaction.fromJson).toList();
      },
    );
  }

  Future<List<Transaction>> getProviderTransactions(
    String providerId, {
    PageRequest page = const PageRequest(),
  }) async {
    return SupabaseErrorMapper.guard(
      'PaymentRepository.getProviderTransactions',
      () async {
        final response = await _supabase
            .from('transactions')
            .select(_transactionColumns)
            .eq('provider_id', providerId)
            .order('created_at', ascending: false)
            .range(page.from, page.to);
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
            .select(_transactionColumns)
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
            .select(_providerSubMerchantColumns)
            .eq('provider_id', providerId)
            .maybeSingle();
        return response == null ? null : ProviderSubMerchant.fromJson(response);
      },
    );
  }

  Future<List<PayoutRequest>> getPayoutRequests(
    String providerId, {
    PageRequest page = const PageRequest(),
  }) async {
    return SupabaseErrorMapper.guard(
      'PaymentRepository.getPayoutRequests',
      () async {
        final response = await _supabase
            .from('payout_requests')
            .select(_payoutRequestColumns)
            .eq('provider_id', providerId)
            .order('created_at', ascending: false)
            .range(page.from, page.to);
        return response.map(PayoutRequest.fromJson).toList();
      },
    );
  }

  Future<List<RefundRequest>> getRefundRequests(
    String userId, {
    PageRequest page = const PageRequest(),
  }) async {
    return SupabaseErrorMapper.guard(
      'PaymentRepository.getRefundRequests',
      () async {
        final response = await _supabase
            .from('refund_requests')
            .select(_refundRequestColumns)
            .eq('requested_by', userId)
            .order('created_at', ascending: false)
            .range(page.from, page.to);
        return response.map(RefundRequest.fromJson).toList();
      },
    );
  }
}
