import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../core/errors/supabase_error_mapper.dart';
import '../../jobs/domain/job.dart';
import '../domain/live_location.dart';

class EmergencyRepository {
  const EmergencyRepository(this._supabase);

  final SupabaseClient _supabase;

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
  ///
  /// Calls the server-enforced [get_nearby_emergency_jobs] RPC which performs
  /// Haversine distance filtering inside PostgreSQL. Clients cannot bypass the
  /// radius limit because the filter is SECURITY DEFINER.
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
        final response = await _supabase.rpc(
          'get_nearby_emergency_jobs',
          params: <String, dynamic>{
            'p_category_id': categoryId,
            'p_latitude': latitude,
            'p_longitude': longitude,
            'p_max_radius_km': maxRadiusKm,
            'p_city': city,
            'p_limit': limit,
          },
        );

        if (response == null) return <Job>[];

        final list = (response as List<dynamic>)
            .map((e) => Job.fromJson(Map<String, dynamic>.from(e)))
            .toList();
        return list;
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

  /// Atomically accept an emergency call.
  ///
  /// Calls [accept_emergency_call] RPC which locks the job row with FOR UPDATE,
  /// creates an accepted offer, and sets job status to 'accepted' in a single
  /// transaction. Only the first provider to call this wins — all others get a
  /// PostgreSQL-level race condition error.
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
          'accept_emergency_call',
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

  /// Mark provider as en route for an appointment.
  Future<void> markProviderEnRoute(String appointmentId, String statusValue) async {
    return SupabaseErrorMapper.guard(
      'EmergencyRepository.markProviderEnRoute',
      () async {
        await _supabase.rpc(
          'update_appointment_status',
          params: {
            'p_appointment_id': appointmentId,
            'p_status': statusValue,
          },
        );
      },
    );
  }
}
