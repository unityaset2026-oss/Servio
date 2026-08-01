import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:servio/features/notifications/domain/notification_item.dart';
import 'package:servio/features/notifications/presentation/widgets/notification_tile.dart';

void main() {
  group('NotificationTile', () {
    testWidgets('renders title and body', (tester) async {
      final notification = NotificationItem(
        id: 'n1',
        profileId: 'u1',
        title: 'Yeni Teklif',
        body: 'Tesisat tamiri için teklif aldınız.',
        isRead: false,
      );

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: NotificationTile(notification: notification, onTap: () {}),
          ),
        ),
      );

      expect(find.text('Yeni Teklif'), findsOneWidget);
      expect(find.text('Tesisat tamiri için teklif aldınız.'), findsOneWidget);
    });

    testWidgets('calls onTap when tapped', (tester) async {
      var tapped = false;
      final notification = NotificationItem(
        id: 'n1',
        profileId: 'u1',
        title: 'Test',
        body: 'Body',
        isRead: false,
      );

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: NotificationTile(
              notification: notification,
              onTap: () => tapped = true,
            ),
          ),
        ),
      );

      await tester.tap(find.text('Test'));
      expect(tapped, true);
    });

    testWidgets('uses bold weight for unread notification', (tester) async {
      final notification = NotificationItem(
        id: 'n1',
        profileId: 'u1',
        title: 'Unread',
        body: 'Body',
        isRead: false,
      );

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: NotificationTile(notification: notification, onTap: () {}),
          ),
        ),
      );

      final titleText = tester.widget<Text>(find.text('Unread'));
      expect(titleText.style?.fontWeight, FontWeight.w700);
    });

    testWidgets('uses normal weight for read notification', (tester) async {
      final notification = NotificationItem(
        id: 'n1',
        profileId: 'u1',
        title: 'Read',
        body: 'Body',
        isRead: true,
      );

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: NotificationTile(notification: notification, onTap: () {}),
          ),
        ),
      );

      final titleText = tester.widget<Text>(find.text('Read'));
      expect(titleText.style?.fontWeight, FontWeight.w400);
    });

    testWidgets('shows time for notification with createdAt', (tester) async {
      final notification = NotificationItem(
        id: 'n1',
        profileId: 'u1',
        title: 'Test',
        body: 'Body',
        isRead: false,
        createdAt: DateTime.now().subtract(const Duration(minutes: 5)),
      );

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: NotificationTile(notification: notification, onTap: () {}),
          ),
        ),
      );

      expect(find.text('5dk'), findsOneWidget);
    });

    testWidgets('shows hour format for older than 60 minutes', (tester) async {
      final notification = NotificationItem(
        id: 'n1',
        profileId: 'u1',
        title: 'Test',
        body: 'Body',
        isRead: false,
        createdAt: DateTime.now().subtract(const Duration(hours: 3)),
      );

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: NotificationTile(notification: notification, onTap: () {}),
          ),
        ),
      );

      expect(find.text('3s'), findsOneWidget);
    });

    testWidgets('shows day format for older than 24 hours', (tester) async {
      final notification = NotificationItem(
        id: 'n1',
        profileId: 'u1',
        title: 'Test',
        body: 'Body',
        isRead: false,
        createdAt: DateTime.now().subtract(const Duration(days: 3)),
      );

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: NotificationTile(notification: notification, onTap: () {}),
          ),
        ),
      );

      expect(find.text('3g'), findsOneWidget);
    });

    testWidgets('uses default icon for unknown notification type', (
      tester,
    ) async {
      final notification = NotificationItem(
        id: 'n1',
        profileId: 'u1',
        title: 'Test',
        body: 'Body',
        isRead: false,
      );

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: NotificationTile(notification: notification, onTap: () {}),
          ),
        ),
      );

      expect(find.byIcon(Icons.notifications_outlined), findsOneWidget);
    });
  });
}
