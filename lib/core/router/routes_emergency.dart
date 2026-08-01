import 'package:go_router/go_router.dart';

import '../constants/route_paths.dart';
import '../../features/appointments/domain/appointment.dart';
import '../../features/emergency/presentation/screens/emergency_request_screen.dart';
import '../../features/emergency/presentation/screens/emergency_location_picker_screen.dart';
import '../../features/emergency/presentation/screens/provider_emergency_jobs_screen.dart';
import '../../features/emergency/presentation/screens/live_tracking_screen.dart';

final List<GoRoute> emergencyRoutes = [
  GoRoute(
    path: RoutePaths.emergencyRequest,
    name: 'emergency-request',
    builder: (context, state) => const EmergencyRequestScreen(),
  ),
  GoRoute(
    path: RoutePaths.emergencyLocationPicker,
    name: 'emergency-location-picker',
    builder: (context, state) => const EmergencyLocationPickerScreen(),
  ),
  GoRoute(
    path: RoutePaths.emergencyLiveTracking,
    name: 'emergency-live-tracking',
    builder: (context, state) {
      final (Appointment appointment, String jobId, String providerId) =
          state.extra as (Appointment, String, String);
      return LiveTrackingScreen(
        appointment: appointment,
        jobId: jobId,
        providerId: providerId,
      );
    },
  ),
  GoRoute(
    path: RoutePaths.providerEmergencyJobs,
    name: 'provider-emergency-jobs',
    builder: (context, state) => const ProviderEmergencyJobsScreen(),
  ),
];
