import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:geolocator/geolocator.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';

import '../../../../core/localization/l10n_extensions.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_radius.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../appointments/domain/appointment.dart';
import '../../../appointments/domain/appointment_status.dart';
import '../../../auth/presentation/controllers/auth_providers.dart';
import '../../../auth/domain/user_role.dart';
import '../../../profile/presentation/controllers/profile_setup_controller.dart';
import '../../../profile/presentation/controllers/profile_view_providers.dart';
import '../controllers/live_tracking_controller.dart';

class LiveTrackingScreen extends ConsumerStatefulWidget {
  const LiveTrackingScreen({
    super.key,
    required this.appointment,
    required this.jobId,
    required this.providerId,
  });

  /// The appointment.
  final Appointment appointment;

  /// The job ID.
  final String jobId;

  /// The provider_profiles.id.
  final String providerId;

  @override
  ConsumerState<LiveTrackingScreen> createState() => _LiveTrackingScreenState();
}

class _LiveTrackingScreenState extends ConsumerState<LiveTrackingScreen> {
  bool _isProvider = false;
  String? _myProfileId;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _initialize();
    });
  }

  void _initialize() {
    final role = ref.read(profileSetupControllerProvider).selectedRole;
    _isProvider = role == UserRole.provider;
    _myProfileId = ref.read(authControllerProvider).session?.user.id;
    if (_myProfileId == null) return;

    final customerProfileId = widget.appointment.customerId;
    // Resolve provider's profile_id from provider_profiles.id.
    final providerProfileAsync = ref.read(
      providerProfileByIdProvider(widget.providerId),
    );

    providerProfileAsync.whenData((providerProfile) {
      if (providerProfile == null) return;
      final providerProfileId = providerProfile.profileId;

      ref
          .read(liveTrackingControllerProvider.notifier)
          .startTracking(
            jobId: widget.jobId,
            customerProfileId: customerProfileId,
            providerProfileId: providerProfileId,
          );

      // Provider starts periodic GPS updates.
      if (_isProvider) {
        ref
            .read(liveTrackingControllerProvider.notifier)
            .startPeriodicUpdates(
              jobId: widget.jobId,
              profileId: _myProfileId!,
              getPosition: _getCurrentPosition,
            );
      }
    });
  }

  Future<({double lat, double lng})> _getCurrentPosition() async {
    final l10n = context.l10n;
    final serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) {
      throw Exception(l10n.locationServiceOff);
    }

    LocationPermission permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
    }
    if (permission == LocationPermission.denied ||
        permission == LocationPermission.deniedForever) {
      throw Exception(l10n.locationPermissionDenied);
    }

    final position = await Geolocator.getCurrentPosition(
      locationSettings: const LocationSettings(accuracy: LocationAccuracy.high),
    );
    return (lat: position.latitude, lng: position.longitude);
  }

  @override
  void dispose() {
    ref.read(liveTrackingControllerProvider.notifier).stopTracking();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final trackingState = ref.watch(liveTrackingControllerProvider);
    final status = widget.appointment.status;

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.liveTrackingTitle),
        backgroundColor: AppColors.secondary,
        foregroundColor: AppColors.surface,
      ),
      body: Column(
        children: [
          _StatusHeader(status: status),
          Expanded(
            child: _TrackingBody(state: trackingState, theme: theme),
          ),
          _TrackingFooter(
            distanceKm: trackingState.distanceKm,
            lastUpdate: trackingState.lastUpdate,
            updating: trackingState.updating,
            errorMessage: trackingState.errorMessage,
            status: status,
            isProvider: _isProvider,
            onMarkEnRoute: () {
              ref
                  .read(liveTrackingControllerProvider.notifier)
                  .markProviderEnRoute(widget.appointment.id);
            },
          ),
        ],
      ),
    );
  }
}

class _StatusHeader extends StatelessWidget {
  const _StatusHeader({required this.status});

  final AppointmentStatus status;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.md,
        vertical: AppSpacing.sm,
      ),
      color: AppColors.surfaceVariant,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          _StatusChip(
            label: l10n.plannedStatus,
            active: status == AppointmentStatus.scheduled,
          ),
          const Icon(
            Icons.chevron_right_rounded,
            size: 18,
            color: AppColors.textMuted,
          ),
          _StatusChip(
            label: l10n.enRouteStatus,
            active: status == AppointmentStatus.providerEnRoute,
          ),
          const Icon(
            Icons.chevron_right_rounded,
            size: 18,
            color: AppColors.textMuted,
          ),
          _StatusChip(
            label: l10n.startedStatus,
            active: status == AppointmentStatus.inProgress,
          ),
          const Icon(
            Icons.chevron_right_rounded,
            size: 18,
            color: AppColors.textMuted,
          ),
          _StatusChip(
            label: l10n.completedStatus,
            active: status == AppointmentStatus.completed,
          ),
        ],
      ),
    );
  }
}

class _StatusChip extends StatelessWidget {
  const _StatusChip({required this.label, required this.active});

  final String label;
  final bool active;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: active ? AppColors.secondary : AppColors.surface,
        borderRadius: BorderRadius.circular(AppRadius.sm),
        border: Border.all(
          color: active ? AppColors.secondary : AppColors.border,
        ),
      ),
      child: Text(
        label,
        style: TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w600,
          color: active ? AppColors.surface : AppColors.textMuted,
        ),
      ),
    );
  }
}

class _TrackingBody extends StatelessWidget {
  const _TrackingBody({required this.state, required this.theme});

  final LiveTrackingState state;
  final ThemeData theme;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final providerLoc = state.providerLocation;
    final customerLoc = state.customerLocation;

    // Build marker set.
    final markers = <Marker>{};
    if (providerLoc != null) {
      markers.add(
        Marker(
          markerId: const MarkerId('provider'),
          position: LatLng(providerLoc.latitude, providerLoc.longitude),
          icon: BitmapDescriptor.defaultMarkerWithHue(
            BitmapDescriptor.hueOrange,
          ),
          infoWindow: InfoWindow(title: l10n.craftsmanLabel),
        ),
      );
    }
    if (customerLoc != null) {
      markers.add(
        Marker(
          markerId: const MarkerId('customer'),
          position: LatLng(customerLoc.latitude, customerLoc.longitude),
          icon: BitmapDescriptor.defaultMarkerWithHue(
            BitmapDescriptor.hueViolet,
          ),
          infoWindow: InfoWindow(title: l10n.customerLabel),
        ),
      );
    }

    // Determine initial camera position.
    LatLng initialPos;
    if (providerLoc != null && customerLoc != null) {
      initialPos = LatLng(
        (providerLoc.latitude + customerLoc.latitude) / 2,
        (providerLoc.longitude + customerLoc.longitude) / 2,
      );
    } else if (providerLoc != null) {
      initialPos = LatLng(providerLoc.latitude, providerLoc.longitude);
    } else if (customerLoc != null) {
      initialPos = LatLng(customerLoc.latitude, customerLoc.longitude);
    } else {
      initialPos = const LatLng(41.0082, 28.9784); // Default Istanbul
    }

    if (providerLoc == null && customerLoc == null) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(
              Icons.location_searching_rounded,
              size: 48,
              color: AppColors.textMuted,
            ),
            const SizedBox(height: AppSpacing.md),
            Text(
              l10n.waitingForLocation,
              style: theme.textTheme.bodyLarge?.copyWith(
                color: AppColors.textMuted,
              ),
            ),
          ],
        ),
      );
    }

    return GoogleMap(
      initialCameraPosition: CameraPosition(target: initialPos, zoom: 14),
      markers: markers,
      zoomControlsEnabled: false,
      myLocationEnabled: true,
      myLocationButtonEnabled: false,
    );
  }
}

class _TrackingFooter extends StatelessWidget {
  const _TrackingFooter({
    required this.distanceKm,
    required this.lastUpdate,
    required this.updating,
    required this.errorMessage,
    required this.status,
    required this.isProvider,
    required this.onMarkEnRoute,
  });

  final double? distanceKm;
  final DateTime? lastUpdate;
  final bool updating;
  final String? errorMessage;
  final AppointmentStatus status;
  final bool isProvider;
  final VoidCallback onMarkEnRoute;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);

    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.md),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (distanceKm != null) ...[
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.near_me_rounded, color: AppColors.secondary),
                  const SizedBox(width: AppSpacing.xs),
                  Text(
                    l10n.estimatedDistance(distanceKm!.toStringAsFixed(1)),
                    style: theme.textTheme.titleMedium?.copyWith(
                      color: AppColors.secondary,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.xs),
            ],
            if (lastUpdate != null)
              Text(
                l10n.lastUpdateLabel(_formatTime(lastUpdate!)),
                textAlign: TextAlign.center,
                style: theme.textTheme.labelSmall?.copyWith(
                  color: AppColors.textMuted,
                ),
              ),
            if (updating)
              const Padding(
                padding: EdgeInsets.only(top: AppSpacing.xs),
                child: LinearProgressIndicator(),
              ),
            if (errorMessage != null) ...[
              const SizedBox(height: AppSpacing.sm),
              Text(
                errorMessage!,
                textAlign: TextAlign.center,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: AppColors.error,
                ),
              ),
            ],
            const SizedBox(height: AppSpacing.md),
            // Provider action: mark en route
            if (isProvider && status == AppointmentStatus.scheduled)
              FilledButton.icon(
                onPressed: onMarkEnRoute,
                icon: const Icon(Icons.directions_car_rounded),
                label: Text(l10n.onTheWay),
                style: FilledButton.styleFrom(
                  backgroundColor: AppColors.secondary,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                ),
              ),
          ],
        ),
      ),
    );
  }

  String _formatTime(DateTime dt) {
    return '${dt.hour.toString().padLeft(2, '0')}:'
        '${dt.minute.toString().padLeft(2, '0')}:'
        '${dt.second.toString().padLeft(2, '0')}';
  }
}
