import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../core/errors/supabase_error_mapper.dart';
import '../../jobs/domain/job.dart';
import '../../payments/domain/refund_request.dart';
import '../../payments/domain/transaction.dart';
import '../../profile/domain/profile.dart';
import '../../profile/domain/provider_profile.dart';

class AdminRepository {
  const AdminRepository(this._supabase);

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

  Future<List<Profile>> getUsers() async {
    return SupabaseErrorMapper.guard('AdminRepository.getUsers', () async {
      final response = await _supabase
          .from('profiles')
          .select()
          .order('created_at', ascending: false);
      return response.map(Profile.fromJson).toList();
    });
  }

  Future<List<ProviderProfile>> getPendingProviders() async {
    return SupabaseErrorMapper.guard(
      'AdminRepository.getPendingProviders',
      () async {
        final response = await _supabase
            .from('provider_profiles')
            .select()
            .eq('is_verified', false)
            .order('created_at', ascending: false);
        return response.map(ProviderProfile.fromJson).toList();
      },
    );
  }

  Future<List<Job>> getJobs() async {
    return SupabaseErrorMapper.guard('AdminRepository.getJobs', () async {
      final response = await _supabase
          .from('jobs')
          .select()
          .order('created_at', ascending: false);
      return response.map(Job.fromJson).toList();
    });
  }

  Future<List<Transaction>> getTransactions() async {
    return SupabaseErrorMapper.guard(
      'AdminRepository.getTransactions',
      () async {
        final response = await _supabase
            .from('transactions')
            .select()
            .order('created_at', ascending: false);
        return response.map(Transaction.fromJson).toList();
      },
    );
  }

  Future<List<RefundRequest>> getRefundRequests() async {
    return SupabaseErrorMapper.guard(
      'AdminRepository.getRefundRequests',
      () async {
        final response = await _supabase
            .from('refund_requests')
            .select()
            .order('created_at', ascending: false);
        return response.map(RefundRequest.fromJson).toList();
      },
    );
  }
}
