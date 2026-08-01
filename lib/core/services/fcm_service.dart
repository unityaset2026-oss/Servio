import 'dart:async';

import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';

import 'crash_reporting_service.dart';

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
      await messaging.setForegroundNotificationPresentationOptions(
        alert: true,
        badge: true,
        sound: true,
      );
      final settings = await messaging.getNotificationSettings();
      if (_isPushAllowed(settings.authorizationStatus)) {
        final token = await _getTokenWithRetry(messaging);
        if (token != null) {
          await onToken(token);
        } else {
          debugPrint('FCM: Token unavailable after retries');
        }
      } else {
        debugPrint('FCM: Permission not granted, token registration deferred');
      }

      _tokenSubscription = messaging.onTokenRefresh.listen((newToken) {
        unawaited(_handleTokenRefresh(newToken, onToken));
      });

      FirebaseMessaging.onBackgroundMessage(fcmBackgroundHandler);
      FirebaseMessaging.onMessage.listen(_handleForegroundMessage);
      FirebaseMessaging.onMessageOpenedApp.listen(_handleNotificationTap);

      final initialMessage = await messaging.getInitialMessage();
      if (initialMessage != null) {
        _handleNotificationTap(initialMessage);
      }
    } catch (e, stack) {
      debugPrint('FCM: Initialization error -- $e');
      CrashReportingService.recordNonFatal(
        e,
        stack,
        reason: 'FCM service initialization failed',
      );
    }
  }

  Future<NotificationSettings> getNotificationSettings() {
    return FirebaseMessaging.instance.getNotificationSettings();
  }

  Future<String?> requestPermissionAndGetToken() async {
    try {
      final messaging = FirebaseMessaging.instance;
      final settings = await messaging.requestPermission(
        alert: true,
        badge: true,
        sound: true,
      );

      if (!_isPushAllowed(settings.authorizationStatus)) {
        debugPrint('FCM: Permission denied');
        return null;
      }

      return _getTokenWithRetry(messaging);
    } catch (e) {
      debugPrint('FCM: Permission/token request failed -- $e');
      return null;
    }
  }

  Future<String?> _getTokenWithRetry(FirebaseMessaging messaging) async {
    const maxAttempts = 15;

    for (var attempt = 1; attempt <= maxAttempts; attempt++) {
      try {
        if (defaultTargetPlatform == TargetPlatform.iOS) {
          final apnsToken = await messaging.getAPNSToken();
          if (apnsToken == null) {
            debugPrint('FCM: APNs token not ready, attempt $attempt');
            await Future<void>.delayed(const Duration(seconds: 2));
            continue;
          }
          debugPrint(
            'FCM: APNs token obtained ${apnsToken.substring(0, 12)}...',
          );
        }

        final token = await messaging.getToken();
        if (token != null && token.isNotEmpty) {
          debugPrint('FCM: Token obtained ${token.substring(0, 12)}...');
          return token;
        }
      } catch (e) {
        debugPrint('FCM: Token fetch attempt $attempt failed -- $e');
      }

      await Future<void>.delayed(const Duration(seconds: 2));
    }

    return null;
  }

  bool _isPushAllowed(AuthorizationStatus status) {
    return status == AuthorizationStatus.authorized ||
        status == AuthorizationStatus.provisional;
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

  Future<void> _handleTokenRefresh(
    String token,
    Future<void> Function(String token) onToken,
  ) async {
    try {
      debugPrint('FCM: Token refreshed');
      await onToken(token);
    } catch (e, stack) {
      debugPrint('FCM: Token refresh registration failed -- $e');
      CrashReportingService.recordNonFatal(
        e,
        stack,
        reason: 'FCM token refresh registration failed',
      );
    }
  }

  void dispose() {
    _tokenSubscription?.cancel();
  }
}
