import 'dart:async';

import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';

/// Background message handler — fires when app is terminated.
/// Must be a top-level function with @pragma('vm:entry-point').
/// The notification payload's `notification` field is auto-displayed
/// by the OS. For data-only messages, the server should always include
/// a `notification` field alongside `data`.
@pragma('vm:entry-point')
Future<void> fcmBackgroundHandler(RemoteMessage message) async {
  debugPrint('FCM: Background message received');
}

class FcmService {
  FcmService();

  StreamSubscription<String>? _tokenSubscription;
  void Function(Map<String, dynamic> data)? _onNotificationTap;
  void Function(RemoteMessage message)? _onForegroundMessage;

  Future<void> initialize({
    required Future<void> Function(String token) onToken,
    void Function(Map<String, dynamic> data)? onNotificationTap,
    void Function(RemoteMessage message)? onForegroundMessage,
  }) async {
    _onNotificationTap = onNotificationTap;
    _onForegroundMessage = onForegroundMessage;
    try {
      final messaging = FirebaseMessaging.instance;

      final settings = await messaging.requestPermission(
        alert: true,
        badge: true,
        sound: true,
      );

      if (settings.authorizationStatus != AuthorizationStatus.authorized &&
          settings.authorizationStatus !=
              AuthorizationStatus.provisional) {
        debugPrint('FCM: Permission denied');
        return;
      }

      final token = await messaging.getToken();
      if (token != null) {
        await onToken(token);
      }

      _tokenSubscription = messaging.onTokenRefresh.listen((newToken) {
        onToken(newToken);
      });

      FirebaseMessaging.onBackgroundMessage(fcmBackgroundHandler);
      FirebaseMessaging.onMessage.listen(_handleForegroundMessage);
      FirebaseMessaging.onMessageOpenedApp.listen(_handleNotificationTap);

      final initialMessage = await messaging.getInitialMessage();
      if (initialMessage != null) {
        _handleNotificationTap(initialMessage);
      }
    } catch (e) {
      debugPrint('FCM: Initialization error -- $e');
    }
  }

  @pragma('vm:entry-point')
  void _handleForegroundMessage(RemoteMessage message) {
    debugPrint('FCM: Foreground -- ${message.notification?.title}');
    _onForegroundMessage?.call(message);
  }

  void _handleNotificationTap(RemoteMessage message) {
    final data = message.data;
    debugPrint('FCM: Notification tap -- $data');
    _onNotificationTap?.call(data);
  }

  void dispose() {
    _tokenSubscription?.cancel();
  }
}
