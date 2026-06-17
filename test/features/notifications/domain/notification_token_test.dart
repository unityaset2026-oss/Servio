import 'package:flutter_test/flutter_test.dart';
import 'package:servio/features/notifications/domain/notification_token.dart';
import 'package:servio/features/notifications/domain/notification_platform.dart';

void main() {
  group('NotificationToken', () {
    final fullJson = {
      'id': 'tok-1',
      'profile_id': 'prof-1',
      'fcm_token': 'fcm-token-abc123',
      'platform': 'ios',
      'created_at': '2026-06-10T12:00:00Z',
    };

    test('fromJson parses full notification token', () {
      final token = NotificationToken.fromJson(fullJson);

      expect(token.id, 'tok-1');
      expect(token.profileId, 'prof-1');
      expect(token.fcmToken, 'fcm-token-abc123');
      expect(token.platform, NotificationPlatform.ios);
    });

    test('fromJson handles null createdAt', () {
      final minimalJson = {
        'id': 'tok-2',
        'profile_id': 'prof-2',
        'fcm_token': 'fcm-token-xyz',
        'platform': 'android',
      };

      final token = NotificationToken.fromJson(minimalJson);

      expect(token.platform, NotificationPlatform.android);
      expect(token.createdAt, isNull);
    });

    test('fromJson maps snake_case keys', () {
      final token = NotificationToken.fromJson(fullJson);

      expect(token.profileId, 'prof-1');
      expect(token.fcmToken, 'fcm-token-abc123');
      expect(token.createdAt, isNotNull);
    });

    test('toJson uses platform string value', () {
      final token = NotificationToken(
        id: 'tok-1',
        profileId: 'prof-1',
        fcmToken: 'fcm-token-abc123',
        platform: NotificationPlatform.android,
      );

      final json = token.toJson();

      expect(json['platform'], 'android');
    });
  });
}
