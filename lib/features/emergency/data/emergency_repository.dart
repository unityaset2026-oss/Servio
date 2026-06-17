import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../core/errors/supabase_error_mapper.dart';
import '../../jobs/domain/job.dart';
import '../domain/live_location.dart';

class EmergencyRepository {
  const EmergencyRepository(this._supabase);

  final SupabaseClient _supabase;

  static const _jobColumns =
      'id, customer_id, category_id, title, description, image_urls, district, '
      'city, address, latitude, longitude, status, preferred_date, budget_min, '
      'budget_max, is_urgent, emergency_radius_km, live_location_enabled, '
      'created_at, updated_at';

  /// Create an emergency job via the RPC.
  Future<Job> createEmergencyJob(Map<String, dynamic> data) async {
    return SupabaseErrorMapper.guard(
      'EmergencyRepository.createEmergencyJob',
      () async {
        final response = await _supabase
            .rpc('create_job', params: {'payload': data})
            .single();
        return Job.fromJson(response);
      },
    );
  }

  /// Get nearby emergency jobs for a provider.
  Future<List<Job>> getNearbyEmergencyJobs({
    required String categoryId,
    required double latitude,
    required double longitude,
    required double maxRadiusKm,
    String? city,
    int limit = 20,
  }) async {
    return SupabaseErrorMapper.guard(
      'EmergencyRepository.getNearbyEmergencyJobs',
      () async {
        var query = _supabase
            .from('jobs')
            .select(_jobColumns)
            .eq('is_urgent', true)
            .eq('category_id', categoryId)
            .eq('status', 'pending');

        if (city != null) {
          query = query.eq('city', city);
        }

        final response = await query
            .order('created_at', ascending: false)
            .limit(limit);

        return response.map(Job.fromJson).toList();
      },
    );
  }

  /// Stream a job's real-time changes (status, etc.).
  SupabaseStreamBuilder streamEmergencyJob(String jobId) {
    return _supabase
        .from('jobs')
        .stream(primaryKey: ['id'])
        .eq('id', jobId);
  }

  /// Accept an emergency call (create offer directly via RPC).
  Future<Map<String, dynamic>> acceptEmergencyCall({
    required String jobId,
    required String providerId,
    required double price,
    String? description,
  }) async {
    return SupabaseErrorMapper.guard(
      'EmergencyRepository.acceptEmergencyCall',
      () async {
        final response = await _supabase.rpc(
          'create_offer',
          params: <String, dynamic>{
            'p_job_id': jobId,
            'p_provider_id': providerId,
            'p_price': price,
            'p_description': description,
          },
        );
        return response as Map<String, dynamic>;
      },
    );
  }

  // ---------------------------------------------------------------------------
  // Live Location
  // ---------------------------------------------------------------------------

  /// Update the user's live location for a job.
  Future<LiveLocation> updateLiveLocation(
    LiveLocation location,
  ) async {
    return SupabaseErrorMapper.guard(
      'EmergencyRepository.updateLiveLocation',
      () async {
        // Upsert: delete previous + insert new to keep the table lean.
        await _supabase
            .from('live_locations')
            .delete()
            .eq('job_id', location.jobId)
            .eq('profile_id', location.profileId);

        final response = await _supabase
            .from('live_locations')
            .insert(location.toJson())
            .select()
            .single();
        return LiveLocation.fromJson(response);
      },
    );
  }

  /// Stream live locations for a job (both customer and provider locations).
  /// Client-side filtering for expired records is done downstream.
  SupabaseStreamBuilder streamLiveLocations(String jobId) {
    return _supabase
        .from('live_locations')
        .stream(primaryKey: ['id'])
        .eq('job_id', jobId);
  }

  /// Get the latest live location for a profile on a job.
  Future<LiveLocation?> getLatestLocation({
    required String jobId,
    required String profileId,
  }) async {
    return SupabaseErrorMapper.guard(
      'EmergencyRepository.getLatestLocation',
      () async {
        final response = await _supabase
            .from('live_locations')
            .select()
            .eq('job_id', jobId)
            .eq('profile_id', profileId)
            .gt('expires_at', 'now()')
            .order('created_at', ascending: false)
            .limit(1)
            .maybeSingle();
        return response == null ? null : LiveLocation.fromJson(response);
      },
    );
  }
}
