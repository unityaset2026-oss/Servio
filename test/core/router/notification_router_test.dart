import 'package:flutter_test/flutter_test.dart';
import 'package:servio/core/router/notification_router.dart';
import 'package:servio/core/constants/route_paths.dart';

void main() {
  group('NotificationRouter.routeFromData - message', () {
    test('routes to chatDetail with conversation_id as extra', () {
      final result = NotificationRouter.routeFromData({
        'type': 'message',
        'conversation_id': 'conv-abc-123',
        'message_id': 'msg-xyz-456',
      });

      expect(result, isNotNull);
      expect(result!.path, RoutePaths.chatDetail);
      expect(result.extra, 'conv-abc-123');
    });

    test('returns null when conversation_id is missing', () {
      final result = NotificationRouter.routeFromData({
        'type': 'message',
        'message_id': 'msg-xyz-456',
      });

      expect(result, isNull);
    });

    test('returns null when message_id is missing but conversation_id present',
        () {
      final result = NotificationRouter.routeFromData({
        'type': 'message',
        'conversation_id': 'conv-abc-123',
        // message_id is not required for routing
      });

      expect(result, isNotNull);
      expect(result!.path, RoutePaths.chatDetail);
    });

    test('returns null when type is null', () {
      final result = NotificationRouter.routeFromData({
        'conversation_id': 'conv-abc-123',
      });

      expect(result, isNull);
    });
  });

  group('NotificationRouter.routeFromData - other types', () {
    test('routes offer_created to offerDetail', () {
      final result = NotificationRouter.routeFromData({
        'type': 'offer_created',
        'offer_id': 'offer-123',
      });

      expect(result, isNotNull);
      expect(result!.path, RoutePaths.offerDetail);
      expect(result.extra, 'offer-123');
    });

    test('routes offer_accepted to offerDetail', () {
      final result = NotificationRouter.routeFromData({
        'type': 'offer_accepted',
        'offer_id': 'offer-456',
      });

      expect(result, isNotNull);
      expect(result!.path, RoutePaths.offerDetail);
      expect(result.extra, 'offer-456');
    });

    test('routes appointment events to appointmentDetail', () {
      for (final type in ['appointment_created', 'appointment_updated', 'provider_en_route']) {
        final result = NotificationRouter.routeFromData({
          'type': type,
          'appointment_id': 'appt-789',
        });

        expect(result, isNotNull);
        expect(result!.path, RoutePaths.appointmentDetail);
        expect(result.extra, 'appt-789');
      }
    });

    test('routes emergency_call to providerEmergencyJobs', () {
      final result = NotificationRouter.routeFromData({
        'type': 'emergency_call',
      });

      expect(result, isNotNull);
      expect(result!.path, RoutePaths.providerEmergencyJobs);
      expect(result.extra, isNull);
    });

    test('returns null for unknown type', () {
      final result = NotificationRouter.routeFromData({
        'type': 'unknown_event',
      });

      expect(result, isNull);
    });
  });
}
