import 'dart:async';

import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';

class FcmService {
  FcmService();

  StreamSubscription<String>? _tokenSubscription;

  Future<void> initialize({
    required Future<void> Function(String token) onToken,
  }) async {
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
  }

  void _handleNotificationTap(RemoteMessage message) {
    debugPrint('FCM: Notification tap -- ${message.data}');
  }

  void dispose() {
    _tokenSubscription?.cancel();
  }
}
