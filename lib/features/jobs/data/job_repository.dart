import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../core/errors/supabase_error_mapper.dart';
import '../domain/job.dart';
import '../domain/job_status.dart';

class JobRepository {
  const JobRepository(this._supabase);

  final SupabaseClient _supabase;

  Future<Job> createJob(Job job) async {
    return SupabaseErrorMapper.guard('JobRepository.createJob', () async {
      final response = await _supabase
          .from('jobs')
          .insert(job.toJson())
          .select()
          .single();
      return Job.fromJson(response);
    });
  }

  Future<Job?> getJob(String jobId) async {
    return SupabaseErrorMapper.guard('JobRepository.getJob', () async {
      final response = await _supabase
          .from('jobs')
          .select()
          .eq('id', jobId)
          .maybeSingle();
      return response == null ? null : Job.fromJson(response);
    });
  }

  Future<List<Job>> getCustomerJobs(String customerId) async {
    return SupabaseErrorMapper.guard('JobRepository.getCustomerJobs', () async {
      final response = await _supabase
          .from('jobs')
          .select()
          .eq('customer_id', customerId)
          .order('created_at', ascending: false);
      return response.map(Job.fromJson).toList();
    });
  }

  Future<List<Job>> getAvailableJobs({
    required String categoryId,
    String? city,
  }) async {
    return SupabaseErrorMapper.guard(
      'JobRepository.getAvailableJobs',
      () async {
        final query = _supabase
            .from('jobs')
            .select()
            .eq('category_id', categoryId)
            .inFilter('status', ['pending', 'offered']);

        final filteredQuery = city == null ? query : query.eq('city', city);

        final response = await filteredQuery.order(
          'created_at',
          ascending: false,
        );
        return response.map(Job.fromJson).toList();
      },
    );
  }

  Future<Job> updateJob(String jobId, Map<String, dynamic> updates) async {
    return SupabaseErrorMapper.guard('JobRepository.updateJob', () async {
      final response = await _supabase
          .from('jobs')
          .update(updates)
          .eq('id', jobId)
          .select()
          .single();
      return Job.fromJson(response);
    });
  }

  Future<Job> updateJobStatus(String jobId, JobStatus status) {
    return updateJob(jobId, {'status': status.value});
  }
}
