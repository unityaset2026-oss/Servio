import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:servio/features/notifications/data/notification_repository.dart';
import 'package:servio/features/notifications/domain/notification_item.dart';
import 'package:servio/features/notifications/presentation/controllers/notification_providers.dart';

import '../../../../helpers/supabase_mocks.dart';

class MockNotificationRepository extends Mock
    implements NotificationRepository {}

NotificationItem createTestNotification(String id, {bool isRead = false}) {
  return NotificationItem(
    id: id,
    profileId: 'p1',
    title: 'Test',
    body: 'Test body',
    isRead: isRead,
    createdAt: DateTime.now(),
  );
}

void main() {
  late MockNotificationRepository mockRepo;

  setUp(() {
    mockRepo = MockNotificationRepository();
  });

  group('NotificationController', () {
    test('initial state has empty items and loading false', () {
      final controller = NotificationController(mockRepo);
      expect(controller.state.items, isEmpty);
      expect(controller.state.isLoading, false);
      expect(controller.state.isRefreshing, false);
      expect(controller.state.failure, isNull);
    });

    test('loadNotifications sets items on success', () async {
      final notif = createTestNotification('n1');
      when(() => mockRepo.getNotifications('p1'))
          .thenAnswer((_) async => [notif]);

      final controller = NotificationController(mockRepo);
      await controller.loadNotifications('p1');

      expect(controller.state.items, hasLength(1));
      expect(controller.state.items.first.id, 'n1');
      expect(controller.state.isLoading, false);
      expect(controller.state.failure, isNull);
    });

    test('loadNotifications sets failure on error', () async {
      when(() => mockRepo.getNotifications('p1'))
          .thenThrow(Exception('fail'));

      final controller = NotificationController(mockRepo);
      await controller.loadNotifications('p1');

      expect(controller.state.failure, isNotNull);
    });

    test('refresh resets and reloads', () async {
      final notif = createTestNotification('n1');
      when(() => mockRepo.getNotifications('p1'))
          .thenAnswer((_) async => [notif]);

      final controller = NotificationController(mockRepo);
      // Set some initial state
      await controller.loadNotifications('p1');
      // Refresh
      await controller.refresh('p1');

      expect(controller.state.items, hasLength(1));
      expect(controller.state.isRefreshing, false);
    });

    test('markAsRead calls repo and updates local item', () async {
      when(() => mockRepo.markAsRead('n1')).thenAnswer((_) async {});
      final notif = createTestNotification('n1');
      when(() => mockRepo.getNotifications('p1'))
          .thenAnswer((_) async => [notif]);

      final controller = NotificationController(mockRepo);
      await controller.loadNotifications('p1');
      await controller.markAsRead('n1');

      verify(() => mockRepo.markAsRead('n1')).called(1);
      expect(controller.state.items.first.isRead, true);
    });

    test('markAllAsRead calls repo and updates all local items', () async {
      when(() => mockRepo.markAllAsRead('p1')).thenAnswer((_) async {});
      final n1 = createTestNotification('n1', isRead: false);
      final n2 = createTestNotification('n2', isRead: false);
      when(() => mockRepo.getNotifications('p1'))
          .thenAnswer((_) async => [n1, n2]);

      final controller = NotificationController(mockRepo);
      await controller.loadNotifications('p1');
      await controller.markAllAsRead('p1');

      verify(() => mockRepo.markAllAsRead('p1')).called(1);
      expect(controller.state.items.every((n) => n.isRead), true);
    });
  });
}
