import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../core/data/page_request.dart';
import '../../../core/errors/supabase_error_mapper.dart';
import '../../jobs/domain/job.dart';
import '../../payments/domain/refund_request.dart';
import '../../payments/domain/transaction.dart';
import '../../profile/domain/profile.dart';
import '../../profile/domain/provider_profile.dart';

class AdminRepository {
  const AdminRepository(this._supabase);

  static const _profileColumns =
      'id, phone, full_name, avatar_url, role, district, city, latitude, '
      'longitude, is_active, is_profile_completed, created_at, updated_at';
  static const _providerProfileColumns =
      'id, profile_id, category_id, title, description, experience_years, '
      'is_verified, avg_rating, total_jobs, total_reviews, is_available, '
      'working_districts, created_at, updated_at';
  static const _jobColumns =
      'id, customer_id, category_id, title, description, image_urls, district, '
      'city, address, latitude, longitude, status, preferred_date, budget_min, '
      'budget_max, is_urgent, created_at, updated_at';
  static const _transactionColumns =
      'id, job_id, offer_id, customer_id, provider_id, amount, commission_rate, '
      'commission_amount, provider_amount, payment_id, payment_transaction_id, '
      'sub_merchant_key, sub_merchant_price, sub_merchant_payout_rate, '
      'sub_merchant_payout_amount, payment_status, paid_at, transferred_at, '
      'refunded_at, created_at, updated_at';
  static const _refundRequestColumns =
      'id, transaction_id, job_id, requested_by, reason, amount, status, '
      'admin_note, iyzico_refund_id, processed_at, created_at';

  final SupabaseClient _supabase;

  Future<Map<String, int>> getDashboardStats() async {
    return SupabaseErrorMapper.guard(
      'AdminRepository.getDashboardStats',
      () async {
        final results = await Future.wait([
          _supabase.from('profiles').select('id').count(),
          _supabase.from('jobs').select('id').count(),
          _supabase.from('transactions').select('id').count(),
        ]);

        return {
          'users': results[0].count,
          'jobs': results[1].count,
          'transactions': results[2].count,
        };
      },
    );
  }

  Future<List<Profile>> getUsers({
    PageRequest page = const PageRequest(),
  }) async {
    return SupabaseErrorMapper.guard('AdminRepository.getUsers', () async {
      final response = await _supabase
          .from('profiles')
          .select(_profileColumns)
          .order('created_at', ascending: false)
          .range(page.from, page.to);
      return response.map(Profile.fromJson).toList();
    });
  }

  Future<List<ProviderProfile>> getPendingProviders({
    PageRequest page = const PageRequest(),
  }) async {
    return SupabaseErrorMapper.guard(
      'AdminRepository.getPendingProviders',
      () async {
        final response = await _supabase
            .from('provider_profiles')
            .select(_providerProfileColumns)
            .eq('is_verified', false)
            .order('created_at', ascending: false)
            .range(page.from, page.to);
        return response.map(ProviderProfile.fromJson).toList();
      },
    );
  }

  Future<List<Job>> getJobs({PageRequest page = const PageRequest()}) async {
    return SupabaseErrorMapper.guard('AdminRepository.getJobs', () async {
      final response = await _supabase
          .from('jobs')
          .select(_jobColumns)
          .order('created_at', ascending: false)
          .range(page.from, page.to);
      return response.map(Job.fromJson).toList();
    });
  }

  Future<List<Transaction>> getTransactions({
    PageRequest page = const PageRequest(),
  }) async {
    return SupabaseErrorMapper.guard(
      'AdminRepository.getTransactions',
      () async {
        final response = await _supabase
            .from('transactions')
            .select(_transactionColumns)
            .order('created_at', ascending: false)
            .range(page.from, page.to);
        return response.map(Transaction.fromJson).toList();
      },
    );
  }

  Future<List<RefundRequest>> getRefundRequests({
    PageRequest page = const PageRequest(),
  }) async {
    return SupabaseErrorMapper.guard(
      'AdminRepository.getRefundRequests',
      () async {
        final response = await _supabase
            .from('refund_requests')
            .select(_refundRequestColumns)
            .order('created_at', ascending: false)
            .range(page.from, page.to);
        return response.map(RefundRequest.fromJson).toList();
      },
    );
  }
}
