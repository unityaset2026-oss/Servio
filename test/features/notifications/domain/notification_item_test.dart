import 'package:flutter_test/flutter_test.dart';
import 'package:servio/features/notifications/domain/notification_item.dart';

void main() {
  group('NotificationItem', () {
    final fullJson = {
      'id': 'notif-1',
      'profile_id': 'prof-1',
      'title': 'New Offer',
      'body': 'You received a new offer for your job',
      'data': {'job_id': 'job-1', 'offer_id': 'offer-1'},
      'is_read': true,
      'created_at': '2026-06-10T12:00:00Z',
    };

    test('fromJson parses full notification', () {
      final notif = NotificationItem.fromJson(fullJson);

      expect(notif.id, 'notif-1');
      expect(notif.profileId, 'prof-1');
      expect(notif.title, 'New Offer');
      expect(notif.body, 'You received a new offer for your job');
      expect(notif.data, {'job_id': 'job-1', 'offer_id': 'offer-1'});
      expect(notif.isRead, isTrue);
    });

    test('fromJson handles null optional fields', () {
      final minimalJson = {
        'id': 'notif-2',
        'profile_id': 'prof-2',
        'title': 'Test',
        'body': 'Test body',
      };

      final notif = NotificationItem.fromJson(minimalJson);

      expect(notif.data, isNull);
      expect(notif.isRead, isFalse);
      expect(notif.createdAt, isNull);
    });

    test('fromJson maps snake_case keys', () {
      final notif = NotificationItem.fromJson(fullJson);

      expect(notif.profileId, 'prof-1');
      expect(notif.isRead, isTrue);
      expect(notif.createdAt, isNotNull);
    });

    test('toJson includes all fields', () {
      final notif = NotificationItem(
        id: 'notif-1',
        profileId: 'prof-1',
        title: 'Test',
        body: 'Body',
      );

      final json = notif.toJson();

      expect(json['id'], 'notif-1');
      expect(json['title'], 'Test');
      expect(json['is_read'], false);
    });
  });
}
