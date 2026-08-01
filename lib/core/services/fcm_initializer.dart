import 'dart:async';
import 'dart:io';

import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../config/app_config.dart';
import '../router/app_router.dart';
import '../router/notification_router.dart';
import '../../features/notifications/domain/notification_platform.dart';
import '../../features/notifications/domain/notification_token.dart';
import '../../features/notifications/data/notification_repository.dart';
import '../../features/notifications/presentation/controllers/notification_providers.dart';
import '../../features/notifications/presentation/controllers/notification_settings_providers.dart';
import '../../features/auth/presentation/controllers/auth_providers.dart';
import 'fcm_service.dart';
import 'supabase_provider.dart';
import 'crash_reporting_service.dart';

final fcmServiceProvider = Provider<FcmService>((ref) => FcmService());

final _foregroundNotificationPlugin = FlutterLocalNotificationsPlugin();
bool _foregroundPluginInitialized = false;
bool _notificationPermissionRequestCompleted = false;
bool _notificationPermissionRequestInProgress = false;

Future<void> registerCurrentUserFcmToken({
  required NotificationRepository repo,
  required String token,
  required String? Function() currentUserId,
}) async {
  final userId = currentUserId();
  if (userId == null) {
    debugPrint('FCM: Token pending until auth session is ready');
    return;
  }

  final platform = Platform.isAndroid
      ? NotificationPlatform.android
      : NotificationPlatform.ios;
  final tokenModel = NotificationToken(
    id: '',
    profileId: userId,
    fcmToken: token,
    platform: platform,
  );

  for (var attempt = 1; attempt <= 5; attempt++) {
    try {
      await repo.registerToken(tokenModel);
      debugPrint('FCM: Token registered for user $userId');
      return;
    } catch (e) {
      debugPrint('FCM token registration attempt $attempt failed: $e');
      await Future<void>.delayed(const Duration(seconds: 2));
    }
  }
}

Future<void> requestNotificationPermissionForCurrentUser(WidgetRef ref) async {
  if (_notificationPermissionRequestCompleted ||
      _notificationPermissionRequestInProgress) {
    return;
  }

  _notificationPermissionRequestInProgress = true;

  try {
    String? userId;
    for (var attempt = 1; attempt <= 10; attempt++) {
      userId =
          ref.read(authControllerProvider).session?.user.id ??
          ref.read(supabaseClientProvider).auth.currentUser?.id;
      if (userId != null) break;
      debugPrint('FCM: Waiting for auth session before permission request');
      await Future<void>.delayed(const Duration(seconds: 2));
    }

    if (userId == null) {
      debugPrint('FCM: Permission request skipped, auth session unavailable');
      return;
    }

    final fcmService = ref.read(fcmServiceProvider);
    final settings = await fcmService.getNotificationSettings();
    debugPrint('FCM: Permission status ${settings.authorizationStatus.name}');
    if (Platform.isIOS &&
        settings.authorizationStatus == AuthorizationStatus.denied) {
      debugPrint('FCM: Permission denied, token sync skipped');
      _notificationPermissionRequestCompleted = true;
      return;
    }

    if (Platform.isAndroid) {
      final androidPlugin = _foregroundNotificationPlugin
          .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin
          >();
      await androidPlugin?.requestNotificationsPermission();
    }

    final token = await fcmService.requestPermissionAndGetToken();
    if (token == null) {
      debugPrint('FCM: Token sync incomplete, token unavailable');
      return;
    }

    await registerCurrentUserFcmToken(
      repo: ref.read(notificationRepositoryProvider),
      token: token,
      currentUserId: () =>
          ref.read(authControllerProvider).session?.user.id ??
          ref.read(supabaseClientProvider).auth.currentUser?.id,
    );
    _notificationPermissionRequestCompleted = true;
  } finally {
    _notificationPermissionRequestInProgress = false;
  }
}

class FcmInitializer extends ConsumerStatefulWidget {
  const FcmInitializer({super.key, required this.child});

  final Widget child;

  @override
  ConsumerState<FcmInitializer> createState() => _FcmInitializerState();
}

class _FcmInitializerState extends ConsumerState<FcmInitializer> {
  bool _initialized = false;
  String? _pendingToken;
  Timer? _startupTimer;
  Completer<void>? _startupDelayCompleter;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      unawaited(_initFcm());
    });
  }

  @override
  void dispose() {
    _startupTimer?.cancel();
    final completer = _startupDelayCompleter;
    if (completer != null && !completer.isCompleted) completer.complete();
    super.dispose();
  }

  Future<void> _initFcm() async {
    if (_initialized) return;
    _initialized = true;

    if (!AppConfig.fcmEnabled) {
      debugPrint('FCM: disabled via FCM_ENABLED=false');
      return;
    }

    await _waitForStartupDelay();
    if (!mounted) return;

    // Initialize local notifications for foreground FCM display
    if (!_foregroundPluginInitialized) {
      _foregroundPluginInitialized = true;
      try {
        final androidPlugin = _foregroundNotificationPlugin
            .resolvePlatformSpecificImplementation<
              AndroidFlutterLocalNotificationsPlugin
            >();
        if (androidPlugin != null) {
          await androidPlugin.createNotificationChannel(
            const AndroidNotificationChannel(
              'servio_messages',
              'Servio Messages',
              description: 'New message notifications',
              importance: Importance.high,
            ),
          );
          await androidPlugin.createNotificationChannel(
            const AndroidNotificationChannel(
              'servio_offers',
              'Servio Offers',
              description: 'Offer and appointment notifications',
              importance: Importance.high,
            ),
          );
          await androidPlugin.createNotificationChannel(
            const AndroidNotificationChannel(
              'servio_general',
              'Servio General',
              description: 'General notifications',
              importance: Importance.defaultImportance,
            ),
          );
        }

        await _foregroundNotificationPlugin.initialize(
          const InitializationSettings(
            android: AndroidInitializationSettings('@drawable/ic_notification'),
            iOS: DarwinInitializationSettings(
              requestSoundPermission: false,
              requestBadgePermission: false,
              requestAlertPermission: false,
              defaultPresentAlert: true,
              defaultPresentBadge: true,
              defaultPresentSound: true,
              defaultPresentBanner: true,
              defaultPresentList: true,
            ),
          ),
        );
      } catch (e, stack) {
        debugPrint('Local notifications init failed: $e');
        CrashReportingService.recordNonFatal(
          e,
          stack,
          reason: 'Local notifications init failed',
        );
      }
    }

    if (!mounted) return;

    try {
      final fcmService = ref.read(fcmServiceProvider);
      final notificationRepo = ref.read(notificationRepositoryProvider);
      final router = ref.read(routerProvider);

      await fcmService.initialize(
        onToken: (token) async {
          await _tryRegisterToken(token, notificationRepo);
        },
        onNotificationTap: (data) => _handleNavigation(data, router),
        onForegroundMessage: (message) {
          unawaited(_showForegroundNotification(message));
        },
      );
    } catch (e, stack) {
      debugPrint('FCM Initializer: $e');
      CrashReportingService.recordNonFatal(
        e,
        stack,
        reason: 'FCM initializer failed',
      );
    }
  }

  Future<void> _waitForStartupDelay() {
    final completer = Completer<void>();
    _startupDelayCompleter = completer;
    _startupTimer = Timer(const Duration(milliseconds: 1200), () {
      _startupTimer = null;
      if (!completer.isCompleted) completer.complete();
    });
    return completer.future;
  }

  Future<void> _showForegroundNotification(RemoteMessage message) async {
    final notif = message.notification;
    if (notif == null) return;

    final id = DateTime.now().microsecondsSinceEpoch % 100000;
    try {
      final prefs = await SharedPreferences.getInstance();
      final inAppEnabled = prefs.getBool(notificationInAppEnabledKey) ?? true;
      if (!inAppEnabled || !_isNotificationTypeEnabled(message.data, prefs)) {
        debugPrint('Foreground notification skipped by local settings');
        return;
      }
      final soundEnabled = prefs.getBool(notificationSoundEnabledKey) ?? true;
      final vibrationEnabled =
          prefs.getBool(notificationVibrationEnabledKey) ?? true;

      await _foregroundNotificationPlugin.show(
        id,
        notif.title,
        notif.body,
        NotificationDetails(
          android: AndroidNotificationDetails(
            'servio_general',
            'Servio',
            channelDescription: 'Foreground notifications',
            icon: '@drawable/ic_notification',
            importance: Importance.high,
            priority: Priority.high,
            playSound: soundEnabled,
            enableVibration: vibrationEnabled,
          ),
          iOS: DarwinNotificationDetails(
            presentAlert: true,
            presentBadge: true,
            presentSound: soundEnabled,
            presentBanner: true,
            presentList: true,
          ),
        ),
      );
      debugPrint('Foreground notification shown');
    } catch (e) {
      debugPrint('Foreground notification show failed: $e');
    }
  }

  bool _isNotificationTypeEnabled(
    Map<String, dynamic> data,
    SharedPreferences prefs,
  ) {
    final type = '${data['type'] ?? ''}'.toLowerCase();
    if (type.contains('message') || type.contains('chat')) {
      return prefs.getBool(notificationMessagesEnabledKey) ?? true;
    }
    if (type.contains('campaign') || type.contains('promotion')) {
      return prefs.getBool(notificationCampaignsEnabledKey) ?? true;
    }
    if (type.contains('offer') ||
        type.contains('appointment') ||
        type.contains('job') ||
        type.contains('payment')) {
      return prefs.getBool(notificationOffersEnabledKey) ?? true;
    }
    return true;
  }

  Future<void> _tryRegisterToken(
    String token,
    NotificationRepository repo,
  ) async {
    final userId =
        ref.read(authControllerProvider).session?.user.id ??
        ref.read(supabaseClientProvider).auth.currentUser?.id;
    if (userId == null) {
      _pendingToken = token;
      debugPrint('FCM: Token pending until auth session is ready');
      return;
    }
    await registerCurrentUserFcmToken(
      repo: repo,
      token: token,
      currentUserId: () =>
          ref.read(authControllerProvider).session?.user.id ??
          ref.read(supabaseClientProvider).auth.currentUser?.id,
    );
  }

  void _handleNavigation(Map<String, dynamic> data, GoRouter router) {
    final route = NotificationRouter.routeFromData(data);
    if (route != null) {
      router.push(route.path, extra: route.extra);
    }
  }

  @override
  Widget build(BuildContext context) {
    // Listen for auth state changes to register pending token
    ref.listen(authControllerProvider, (prev, next) {
      final userId = next.session?.user.id;
      final repo = ref.read(notificationRepositoryProvider);
      final pending = _pendingToken;
      if (userId != null && pending != null) {
        _pendingToken = null;
        unawaited(
          registerCurrentUserFcmToken(
            repo: repo,
            token: pending,
            currentUserId: () =>
                ref.read(authControllerProvider).session?.user.id ??
                ref.read(supabaseClientProvider).auth.currentUser?.id,
          ),
        );
      }
    });
    return widget.child;
  }
}
