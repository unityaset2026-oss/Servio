import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../../core/errors/supabase_error_mapper.dart';
import '../../../../core/services/supabase_provider.dart';
import '../../../../core/utils/distance.dart';
import '../../../appointments/domain/appointment_status.dart';
import '../../data/emergency_repository.dart';
import '../../domain/live_location.dart';
import 'emergency_providers.dart';

/// State for live location tracking.
class LiveTrackingState {
  const LiveTrackingState({
    this.providerLocation,
    this.customerLocation,
    this.distanceKm,
    this.lastUpdate,
    this.errorMessage,
    this.updating = false,
  });

  final LiveLocation? providerLocation;
  final LiveLocation? customerLocation;
  final double? distanceKm;
  final DateTime? lastUpdate;
  final String? errorMessage;
  final bool updating;

  LiveTrackingState copyWith({
    LiveLocation? providerLocation,
    LiveLocation? customerLocation,
    double? distanceKm,
    DateTime? lastUpdate,
    String? errorMessage,
    bool? updating,
    bool clearError = false,
  }) {
    return LiveTrackingState(
      providerLocation: providerLocation ?? this.providerLocation,
      customerLocation: customerLocation ?? this.customerLocation,
      distanceKm: distanceKm ?? this.distanceKm,
      lastUpdate: lastUpdate ?? this.lastUpdate,
      errorMessage:
          clearError ? null : (errorMessage ?? this.errorMessage),
      updating: updating ?? this.updating,
    );
  }
}

class LiveTrackingController extends StateNotifier<LiveTrackingState> {
  LiveTrackingController(this._repository, this._supabase)
      : super(const LiveTrackingState());

  final EmergencyRepository _repository;
  final SupabaseClient _supabase;
  StreamSubscription<List<Map<String, dynamic>>>? _subscription;
  Timer? _updateTimer;

  /// Start tracking locations for a job.
  ///
  /// [customerProfileId] and [providerProfileId] are both `profiles.id`
  /// (auth.uid) — not provider_profiles.id.
  void startTracking({
    required String jobId,
    required String customerProfileId,
    required String providerProfileId,
  }) {
    _subscription?.cancel();
    _updateTimer?.cancel();

    _subscription = _repository.streamLiveLocations(jobId).listen(
      (rows) {
        final now = DateTime.now();
        for (final row in rows) {
          final loc = LiveLocation.fromJson(
            Map<String, dynamic>.from(row),
          );
          // Skip expired records
          if (loc.expiresAt.isBefore(now)) continue;

          if (loc.profileId == providerProfileId) {
            state = state.copyWith(
              providerLocation: loc,
              lastUpdate: loc.createdAt,
            );
          } else if (loc.profileId == customerProfileId) {
            state = state.copyWith(
              customerLocation: loc,
              lastUpdate: loc.createdAt,
            );
          }
        }

        _recalculateDistance();
      },
      onError: (e) {
        state = state.copyWith(errorMessage: 'Canlı konum hatası: $e');
      },
    );
  }

  /// Update the current user's live location for a job.
  Future<void> updateMyLocation({
    required String jobId,
    required String profileId,
    required double latitude,
    required double longitude,
    double? heading,
    double? speed,
    double? accuracy,
  }) async {
    state = state.copyWith(updating: true, clearError: true);
    try {
      final location = LiveLocation(
        id: '',
        jobId: jobId,
        profileId: profileId,
        latitude: latitude,
        longitude: longitude,
        heading: heading,
        speed: speed,
        accuracy: accuracy,
        expiresAt: DateTime.now().add(const Duration(seconds: 90)),
      );

      await _repository.updateLiveLocation(location);
      state = state.copyWith(updating: false);
    } catch (e) {
      state = state.copyWith(
        updating: false,
        errorMessage: 'Konum güncellenemedi: $e',
      );
    }
  }

  /// Start sending periodic location updates. Call on the provider side.
  void startPeriodicUpdates({
    required String jobId,
    required String profileId,
    required Future<({double lat, double lng})> Function() getPosition,
    Duration interval = const Duration(seconds: 10),
  }) {
    _updateTimer?.cancel();
    _updateTimer = Timer.periodic(interval, (_) async {
      try {
        final pos = await getPosition();
        await updateMyLocation(
          jobId: jobId,
          profileId: profileId,
          latitude: pos.lat,
          longitude: pos.lng,
        );
      } catch (_) {
        // Silently ignore periodic update failures.
      }
    });
  }

  /// Mark provider as en route.
  Future<void> markProviderEnRoute(String appointmentId) async {
    return SupabaseErrorMapper.guard(
      'LiveTrackingController.markProviderEnRoute',
      () async {
        await _supabase.rpc(
          'update_appointment_status',
          params: {
            'p_appointment_id': appointmentId,
            'p_status': AppointmentStatus.providerEnRoute.value,
          },
        );
      },
    );
  }

  void _recalculateDistance() {
    if (state.providerLocation == null || state.customerLocation == null) {
      return;
    }

    final d = haversineKm(
      lat1: state.providerLocation!.latitude,
      lon1: state.providerLocation!.longitude,
      lat2: state.customerLocation!.latitude,
      lon2: state.customerLocation!.longitude,
    );
    state = state.copyWith(distanceKm: d);
  }

  void stopTracking() {
    _subscription?.cancel();
    _subscription = null;
    _updateTimer?.cancel();
    _updateTimer = null;
  }

  @override
  void dispose() {
    stopTracking();
    super.dispose();
  }
}

final liveTrackingControllerProvider =
    StateNotifierProvider<LiveTrackingController, LiveTrackingState>(
  (ref) {
    final repository = ref.watch(emergencyRepositoryProvider);
    final supabase = ref.watch(supabaseClientProvider);
    return LiveTrackingController(repository, supabase);
  },
);
