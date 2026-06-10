import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../core/data/page_request.dart';
import '../../../core/errors/supabase_error_mapper.dart';
import '../domain/job.dart';
import '../domain/job_status.dart';

class JobRepository {
  const JobRepository(this._supabase);

  static const _jobColumns =
      'id, customer_id, category_id, title, description, image_urls, district, '
      'city, address, latitude, longitude, status, preferred_date, budget_min, '
      'budget_max, is_urgent, created_at, updated_at';

  final SupabaseClient _supabase;

  Future<Job> createJob(Job job) async {
    return createJobFromMap(job.toJson());
  }

  Future<Job> createJobFromMap(Map<String, dynamic> data) async {
    return SupabaseErrorMapper.guard('JobRepository.createJob', () async {
      final response = await _supabase
          .from('jobs')
          .insert(data)
          .select(_jobColumns)
          .single();
      return Job.fromJson(response);
    });
  }

  Future<Job?> getJob(String jobId) async {
    return SupabaseErrorMapper.guard('JobRepository.getJob', () async {
      final response = await _supabase
          .from('jobs')
          .select(_jobColumns)
          .eq('id', jobId)
          .maybeSingle();
      return response == null ? null : Job.fromJson(response);
    });
  }

  Future<List<Job>> getCustomerJobs(
    String customerId, {
    PageRequest page = const PageRequest(),
  }) async {
    return SupabaseErrorMapper.guard('JobRepository.getCustomerJobs', () async {
      final response = await _supabase
          .from('jobs')
          .select(_jobColumns)
          .eq('customer_id', customerId)
          .order('created_at', ascending: false)
          .range(page.from, page.to);
      return response.map(Job.fromJson).toList();
    });
  }

  Future<List<Job>> getAvailableJobs({
    required String categoryId,
    String? city,
    PageRequest page = const PageRequest(),
  }) async {
    return SupabaseErrorMapper.guard(
      'JobRepository.getAvailableJobs',
      () async {
        final query = _supabase
            .from('jobs')
            .select(_jobColumns)
            .eq('category_id', categoryId)
            .inFilter('status', ['pending', 'offered']);

        final filteredQuery = city == null ? query : query.eq('city', city);

        final response = await filteredQuery
            .order('created_at', ascending: false)
            .range(page.from, page.to);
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
          .select(_jobColumns)
          .single();
      return Job.fromJson(response);
    });
  }

  Future<Job> updateJobStatus(String jobId, JobStatus status) {
    return updateJob(jobId, {'status': status.value});
  }

  Future<void> deleteJob(String jobId) async {
    return SupabaseErrorMapper.guard('JobRepository.deleteJob', () async {
      await _supabase.from('jobs').delete().eq('id', jobId);
    });
  }
}
