import 'dart:convert';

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
      'budget_max, is_urgent, emergency_radius_km, live_location_enabled, '
      'campaign_id, created_at, updated_at';

  final SupabaseClient _supabase;

  Future<Job> createJob(Job job) async {
    return createJobFromMap(job.toJson());
  }

  Future<Job> createJobFromMap(Map<String, dynamic> data) async {
    return SupabaseErrorMapper.guard('JobRepository.createJob', () async {
      final response = await _supabase
          .rpc('create_job', params: {'payload': data})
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

  Future<List<Job>> getProviderActiveJobs(
    String providerId, {
    PageRequest page = const PageRequest(pageSize: 5),
  }) async {
    return SupabaseErrorMapper.guard(
      'JobRepository.getProviderActiveJobs',
      () async {
        final response = await _supabase
            .from('jobs')
            .select('$_jobColumns, offers!inner(id, status, provider_id)')
            .inFilter('status', ['accepted', 'in_progress'])
            .eq('offers.provider_id', providerId)
            .eq('offers.status', 'accepted')
            .order('created_at', ascending: false)
            .range(page.from, page.to);

        return response.map((row) {
          final normalized = Map<String, dynamic>.from(row);
          normalized.remove('offers');
          return Job.fromJson(normalized);
        }).toList();
      },
    );
  }

  Future<List<Job>> getAvailableJobs({
    String? providerId,
    required String categoryId,
    String? city,
    List<String>? districts,
    bool urgentOnly = false,
    double? budgetMin,
    double? budgetMax,
    PageRequest page = const PageRequest(),
  }) async {
    return SupabaseErrorMapper.guard(
      'JobRepository.getAvailableJobs',
      () async {
        if (providerId != null) {
          try {
            return await _getRankedAvailableJobs(
              providerId: providerId,
              categoryId: categoryId,
              city: city,
              districts: districts,
              urgentOnly: urgentOnly,
              budgetMin: budgetMin,
              budgetMax: budgetMax,
              page: page,
            );
          } on PostgrestException catch (error) {
            if (error.code != 'PGRST202') rethrow;
          }
        }

        var query = _supabase
            .from('jobs')
            .select(_jobColumns)
            .eq('category_id', categoryId)
            .inFilter('status', ['pending', 'offered']);

        if (city != null) {
          query = query.eq('city', city);
        }

        if (districts != null && districts.isNotEmpty) {
          query = query.inFilter('district', districts);
        }

        if (urgentOnly) {
          query = query.eq('is_urgent', true);
        }

        if (budgetMin != null) {
          query = query.gte('budget_max', budgetMin);
        }
        if (budgetMax != null) {
          query = query.lte('budget_min', budgetMax);
        }

        final response = await query
            .order('created_at', ascending: false)
            .range(page.from, page.to);
        return response.map(Job.fromJson).toList();
      },
    );
  }

  Future<List<Job>> getNearbyAvailableJobs({
    required String providerId,
    required String categoryId,
    int limit = 20,
  }) async {
    return SupabaseErrorMapper.guard(
      'JobRepository.getNearbyAvailableJobs',
      () async {
        try {
          return await _getRankedAvailableJobs(
            providerId: providerId,
            categoryId: categoryId,
            page: PageRequest(pageSize: limit),
          );
        } on PostgrestException catch (error) {
          if (error.code != 'PGRST202') rethrow;
        }

        dynamic response;
        try {
          response = await _supabase.rpc(
            'get_nearby_available_jobs',
            params: <String, dynamic>{
              'p_provider_id': providerId,
              'p_category_id': categoryId,
              'p_limit': limit,
            },
          );
        } on PostgrestException catch (error) {
          if (error.code != 'PGRST202') rethrow;
          return _getNearbyAvailableJobsFallback(
            providerId: providerId,
            categoryId: categoryId,
            limit: limit,
          );
        }

        if (response == null) return <Job>[];

        List<dynamic> list;
        if (response is String) {
          list = json.decode(response) as List<dynamic>;
        } else if (response is List) {
          list = response;
        } else {
          return <Job>[];
        }

        return list
            .map((e) => Job.fromJson(Map<String, dynamic>.from(e)))
            .toList();
      },
    );
  }

  Future<List<Job>> _getRankedAvailableJobs({
    required String providerId,
    required String categoryId,
    String? city,
    List<String>? districts,
    bool urgentOnly = false,
    double? budgetMin,
    double? budgetMax,
    PageRequest page = const PageRequest(),
  }) async {
    final response = await _supabase.rpc(
      'get_ranked_available_jobs',
      params: <String, dynamic>{
        'p_provider_id': providerId,
        'p_category_id': categoryId,
        'p_city': city,
        'p_districts': districts,
        'p_urgent_only': urgentOnly,
        'p_budget_min': budgetMin,
        'p_budget_max': budgetMax,
        'p_limit': page.effectivePageSize,
        'p_offset': page.from,
      },
    );

    return _decodeJobRows(response).map(Job.fromJson).toList();
  }

  Future<List<Job>> _getNearbyAvailableJobsFallback({
    required String providerId,
    required String categoryId,
    required int limit,
  }) async {
    final provider = await _supabase
        .from('provider_profiles')
        .select(
          'category_id, profile:profiles!provider_profiles_profile_id_fkey(city)',
        )
        .eq('id', providerId)
        .maybeSingle();

    if (provider == null || provider['category_id'] != categoryId) {
      return <Job>[];
    }

    final profile = provider['profile'] as Map<String, dynamic>?;
    final city = profile?['city'] as String?;
    var query = _supabase
        .from('jobs')
        .select(_jobColumns)
        .eq('category_id', categoryId)
        .inFilter('status', ['pending', 'offered']);

    if (city != null && city.trim().isNotEmpty) {
      query = query.eq('city', city.trim());
    }

    final response = await query
        .order('created_at', ascending: false)
        .limit(limit.clamp(1, 50));

    return response.map(Job.fromJson).toList();
  }

  List<Map<String, dynamic>> _decodeJobRows(dynamic response) {
    if (response == null) return const [];

    final List<dynamic> list;
    if (response is String) {
      list = json.decode(response) as List<dynamic>;
    } else if (response is List) {
      list = response;
    } else {
      return const [];
    }

    return list.map((e) => Map<String, dynamic>.from(e as Map)).toList();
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

  Future<Job> updateJobImages(String jobId, List<String> imageUrls) async {
    return updateJob(jobId, {'image_urls': imageUrls});
  }

  Future<void> deleteJob(String jobId) async {
    return SupabaseErrorMapper.guard('JobRepository.deleteJob', () async {
      await _supabase.from('jobs').delete().eq('id', jobId);
    });
  }
}
