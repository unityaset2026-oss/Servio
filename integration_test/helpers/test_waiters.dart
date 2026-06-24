import 'package:flutter_test/flutter_test.dart';

class TestWaiters {
  const TestWaiters._();

  static Future<bool> waitForText(
    WidgetTester tester,
    String text, {
    Duration timeout = const Duration(seconds: 10),
    Duration pollInterval = const Duration(milliseconds: 300),
  }) async {
    final end = DateTime.now().add(timeout);
    while (DateTime.now().isBefore(end)) {
      try {
        expect(find.text(text), findsOneWidget);
        return true;
      } catch (_) {
        await tester.pump(pollInterval);
      }
    }
    return false;
  }

  static Future<bool> waitForWidget(
    WidgetTester tester,
    Finder finder, {
    Duration timeout = const Duration(seconds: 10),
    Duration pollInterval = const Duration(milliseconds: 300),
  }) async {
    final end = DateTime.now().add(timeout);
    while (DateTime.now().isBefore(end)) {
      try {
        expect(finder, findsOneWidget);
        return true;
      } catch (_) {
        await tester.pump(pollInterval);
      }
    }
    return false;
  }

  static Future<bool> waitForUnreadBadge(
    WidgetTester tester,
    int expectedCount, {
    Duration timeout = const Duration(seconds: 10),
    Duration pollInterval = const Duration(milliseconds: 300),
  }) async {
    final badgeText = expectedCount.toString();
    final end = DateTime.now().add(timeout);
    while (DateTime.now().isBefore(end)) {
      try {
        expect(find.text(badgeText), findsWidgets);
        return true;
      } catch (_) {
        await tester.pump(pollInterval);
      }
    }
    return false;
  }

  static Future<void> pumpWithTimeout(
    WidgetTester tester, {
    Duration timeout = const Duration(seconds: 5),
    Duration interval = const Duration(milliseconds: 100),
  }) async {
    final end = DateTime.now().add(timeout);
    while (DateTime.now().isBefore(end)) {
      await tester.pump(interval);
      final pendingFrameCount = tester.binding.transientCallbackCount;
      if (pendingFrameCount == 0) break;
    }
  }
}
