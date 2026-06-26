import 'package:flutter_test/flutter_test.dart';
import 'package:servio/features/notifications/domain/notification_type.dart';

void main() {
  group('NotificationType', () {
    test('has correct number of notification types', () {
      expect(NotificationType.values.length, 19);
      expect(NotificationType.values.sublist(0, 6), [
        NotificationType.message,
        NotificationType.offer,
        NotificationType.offerAccepted,
        NotificationType.appointment,
        NotificationType.payment,
        NotificationType.system,
      ]);
    });

    test('name returns correct string values', () {
      expect(NotificationType.message.name, 'message');
      expect(NotificationType.offer.name, 'offer');
      expect(NotificationType.offerAccepted.name, 'offerAccepted');
      expect(NotificationType.system.name, 'system');
    });
  });
}
