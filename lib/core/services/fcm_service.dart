import 'dart:async';

import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';

class FcmService {
  FcmService();

  StreamSubscription<String>? _tokenSubscription;
  void Function(Map<String, dynamic> data)? _onNotificationTap;

  Future<void> initialize({
    required Future<void> Function(String token) onToken,
    void Function(Map<String, dynamic> data)? onNotificationTap,
  }) async {
    _onNotificationTap = onNotificationTap;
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
    final data = message.data;
    debugPrint('FCM: Notification tap -- $data');
    _onNotificationTap?.call(data);
  }

  void dispose() {
    _tokenSubscription?.cancel();
  }
}
