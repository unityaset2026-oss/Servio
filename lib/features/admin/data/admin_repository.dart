import 'package:supabase_flutter/supabase_flutter.dart';

import '../../jobs/domain/job.dart';
import '../../payments/domain/refund_request.dart';
import '../../payments/domain/transaction.dart';
import '../../profile/domain/profile.dart';
import '../../profile/domain/provider_profile.dart';

class AdminRepository {
  const AdminRepository(this._supabase);

  final SupabaseClient _supabase;

  Future<Map<String, int>> getDashboardStats() async {
    final users = await _supabase.from('profiles').select('id').count();
    final jobs = await _supabase.from('jobs').select('id').count();
    final transactions = await _supabase
        .from('transactions')
        .select('id')
        .count();

    return {
      'users': users.count,
      'jobs': jobs.count,
      'transactions': transactions.count,
    };
  }

  Future<List<Profile>> getUsers() async {
    final response = await _supabase
        .from('profiles')
        .select()
        .order('created_at', ascending: false);
    return response.map(Profile.fromJson).toList();
  }

  Future<List<ProviderProfile>> getPendingProviders() async {
    final response = await _supabase
        .from('provider_profiles')
        .select()
        .eq('is_verified', false)
        .order('created_at', ascending: false);
    return response.map(ProviderProfile.fromJson).toList();
  }

  Future<List<Job>> getJobs() async {
    final response = await _supabase
        .from('jobs')
        .select()
        .order('created_at', ascending: false);
    return response.map(Job.fromJson).toList();
  }

  Future<List<Transaction>> getTransactions() async {
    final response = await _supabase
        .from('transactions')
        .select()
        .order('created_at', ascending: false);
    return response.map(Transaction.fromJson).toList();
  }

  Future<List<RefundRequest>> getRefundRequests() async {
    final response = await _supabase
        .from('refund_requests')
        .select()
        .order('created_at', ascending: false);
    return response.map(RefundRequest.fromJson).toList();
  }
}
