import 'package:flutter_test/flutter_test.dart';
import 'package:servio/features/notifications/domain/notification_platform.dart';

void main() {
  group('NotificationPlatform', () {
    test('has 2 platforms', () {
      expect(NotificationPlatform.values.length, 2);
      expect(NotificationPlatform.values, [
        NotificationPlatform.ios,
        NotificationPlatform.android,
      ]);
    });
  });
}
