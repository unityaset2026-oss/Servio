import 'dart:convert';
import 'dart:io';

import 'package:http/http.dart' as http;
import 'package:mime/mime.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../core/config/app_config.dart';
import '../../../core/errors/repository_exception.dart';
import '../../../core/errors/supabase_error_mapper.dart';
import '../../jobs/domain/job.dart';
import '../domain/emergency_voice_analysis.dart';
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
  /// Calls the server-enforced [get_nearby_emergency_jobs] RPC which sources
  /// location, radius, and city from the database (profiles + provider_profiles).
  /// Clients cannot control filtering — the RPC enforces authorisation and uses
  /// only database-stored coordinates.
  Future<List<Job>> getNearbyEmergencyJobs({
    required String providerId,
    required String categoryId,
    int limit = 20,
  }) async {
    return SupabaseErrorMapper.guard(
      'EmergencyRepository.getNearbyEmergencyJobs',
      () async {
        final response = await _supabase.rpc(
          'get_nearby_emergency_jobs',
          params: <String, dynamic>{
            'p_provider_id': providerId,
            'p_category_id': categoryId,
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
    return _supabase.from('jobs').stream(primaryKey: ['id']).eq('id', jobId);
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
  // Voice Analysis
  // ---------------------------------------------------------------------------

  Future<EmergencyVoiceAnalysis> analyzeVoiceRequest({
    required File audioFile,
    String locale = 'tr-TR',
    String? city,
    String? district,
  }) async {
    final session = _supabase.auth.currentSession;
    if (session == null) {
      throw const RepositoryException(
        RepositoryFailureType.permission,
        'Oturum bulunamadı.',
      );
    }

    final token = session.accessToken;
    final functionUrl =
        '${AppConfig.supabaseUrl}/functions/v1/analyze-emergency-voice';

    final contentType = lookupMimeType(audioFile.path) ?? 'audio/m4a';
    final request = http.MultipartRequest('POST', Uri.parse(functionUrl))
      ..headers['Authorization'] = 'Bearer $token'
      ..files.add(await http.MultipartFile.fromPath(
        'audio',
        audioFile.path,
        contentType: http.MediaType.parse(contentType),
      ))
      ..fields['locale'] = locale;

    if (city != null) {
      request.fields['city'] = city;
    }
    if (district != null) {
      request.fields['district'] = district;
    }

    final streamedResponse = await request.send();
    final response = await http.Response.fromStream(streamedResponse);

    if (response.statusCode == 401) {
      throw const RepositoryException(
        RepositoryFailureType.permission,
        'Oturum süreniz dolmuş. Lütfen tekrar giriş yapın.',
      );
    }
    if (response.statusCode == 413) {
      throw const RepositoryException(
        RepositoryFailureType.validation,
        'Ses kaydı çok uzun. Lütfen daha kısa anlatın.',
      );
    }
    if (response.statusCode == 429) {
      throw const RepositoryException(
        RepositoryFailureType.permission,
        'Çok fazla deneme yaptınız. Lütfen biraz bekleyin.',
      );
    }
    if (response.statusCode != 200) {
      throw RepositoryException(
        RepositoryFailureType.unknown,
        _extractErrorMessage(
          response.body,
          fallback: 'Talep analiz edilemedi. Lütfen manuel doldurun.',
        ),
      );
    }

    final json = jsonDecode(response.body) as Map<String, dynamic>;
    return EmergencyVoiceAnalysis.fromJson(json);
  }

  String _extractErrorMessage(String body, {required String fallback}) {
    try {
      final json = jsonDecode(body);
      if (json is Map<String, dynamic>) {
        final error = json['error'];
        if (error is String && error.trim().isNotEmpty) {
          return error.trim();
        }
      }
    } catch (_) {
      // Keep the UI message stable when the function returns a non-JSON error.
    }
    return fallback;
  }

  // ---------------------------------------------------------------------------
  // Live Location
  // ---------------------------------------------------------------------------

  /// Update the user's live location for a job.
  Future<LiveLocation> updateLiveLocation(LiveLocation location) async {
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
  Future<void> markProviderEnRoute(
    String appointmentId,
    String statusValue,
  ) async {
    return SupabaseErrorMapper.guard(
      'EmergencyRepository.markProviderEnRoute',
      () async {
        await _supabase.rpc(
          'update_appointment_status',
          params: {'p_appointment_id': appointmentId, 'p_status': statusValue},
        );
      },
    );
  }
}
