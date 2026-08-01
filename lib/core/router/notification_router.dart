import '../constants/route_paths.dart';

class NotificationRouter {
  const NotificationRouter._();

  /// Returns (routePath, extra) for a notification data payload.
  /// Returns null for unknown or incomplete types.
  static ({String path, Object? extra})? routeFromData(
    Map<String, dynamic> data,
  ) {
    final type = data['type'] as String?;
    if (type == null) return null;

    switch (type) {
      case 'message':
        final convId = data['conversation_id'] as String?;
        if (convId == null) return null;
        return (path: RoutePaths.chatDetail, extra: convId);
      case 'offer_created':
      case 'offer_accepted':
        final offerId = data['offer_id'] as String?;
        if (offerId == null) return null;
        return (path: RoutePaths.offerDetail, extra: offerId);
      case 'appointment_created':
      case 'appointment_updated':
      case 'provider_en_route':
        final appointmentId = data['appointment_id'] as String?;
        if (appointmentId == null) return null;
        return (path: RoutePaths.appointmentDetail, extra: appointmentId);
      case 'emergency_call':
        return (path: RoutePaths.providerEmergencyJobs, extra: null);
      case 'provider_approved':
      case 'provider_rejected':
      case 'provider_revision_requested':
        return (path: RoutePaths.providerApplicationStatus, extra: null);
      default:
        return null;
    }
  }
}
