import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../constants/route_paths.dart';
import '../router/app_router.dart';
import '../../features/notifications/domain/notification_platform.dart';
import '../../features/notifications/domain/notification_token.dart';
import '../../features/notifications/data/notification_repository.dart';
import '../../features/notifications/presentation/controllers/notification_providers.dart';
import '../../features/auth/presentation/controllers/auth_providers.dart';
import 'fcm_service.dart';
import 'supabase_provider.dart';

final fcmServiceProvider = Provider<FcmService>((ref) => FcmService());

class FcmInitializer extends ConsumerStatefulWidget {
  const FcmInitializer({super.key, required this.child});

  final Widget child;

  @override
  ConsumerState<FcmInitializer> createState() => _FcmInitializerState();
}

class _FcmInitializerState extends ConsumerState<FcmInitializer> {
  bool _initialized = false;
  String? _pendingToken;

  @override
  void initState() {
    super.initState();
    _initFcm();
  }

  Future<void> _initFcm() async {
    if (_initialized) return;
    _initialized = true;

    try {
      final fcmService = ref.read(fcmServiceProvider);
      final notificationRepo = ref.read(notificationRepositoryProvider);
      final router = ref.read(routerProvider);

      await fcmService.initialize(
        onToken: (token) async {
          _tryRegisterToken(token, notificationRepo);
        },
        onNotificationTap: (data) => _handleNavigation(data, router),
      );
    } catch (e) {
      debugPrint('FCM Initializer: $e');
    }
  }

  void _tryRegisterToken(String token, NotificationRepository repo) {
    final userId = ref.read(supabaseClientProvider).auth.currentUser?.id;
    if (userId == null) {
      _pendingToken = token;
      return;
    }
    _doRegister(token, userId, repo);
  }

  Future<void> _doRegister(
    String token,
    String userId,
    NotificationRepository repo,
  ) async {
    final platform = Platform.isAndroid
        ? NotificationPlatform.android
        : NotificationPlatform.ios;
    final tokenModel = NotificationToken(
      id: '',
      profileId: userId,
      fcmToken: token,
      platform: platform,
    );
    try {
      await repo.registerToken(tokenModel);
      debugPrint('FCM: Token registered for user $userId');
    } catch (e) {
      debugPrint('FCM token registration failed: $e');
    }
  }

  void _handleNavigation(Map<String, dynamic> data, GoRouter router) {
    final type = data['type'] as String?;
    if (type == null) return;

    switch (type) {
      case 'message':
        final convId = data['conversation_id'] as String?;
        if (convId != null) {
          router.push(RoutePaths.chatDetail, extra: convId);
        }
        return;
      case 'offer_created':
      case 'offer_accepted':
        final offerId = data['offer_id'] as String?;
        if (offerId != null) {
          router.push(RoutePaths.offerDetail, extra: offerId);
        }
        return;
      case 'appointment_created':
      case 'appointment_updated':
      case 'provider_en_route':
        final appointmentId = data['appointment_id'] as String?;
        if (appointmentId != null) {
          router.push(RoutePaths.appointmentDetail, extra: appointmentId);
        }
        return;
      case 'emergency_call':
        router.push(RoutePaths.providerEmergencyJobs);
        return;
    }
  }

  @override
  Widget build(BuildContext context) {
    // Listen for auth state changes to register pending token
    ref.listen(authControllerProvider, (prev, next) {
      final userId = next.session?.user.id;
      final pending = _pendingToken;
      if (userId != null && pending != null) {
        _pendingToken = null;
        final repo = ref.read(notificationRepositoryProvider);
        _doRegister(pending, userId, repo);
      }
    });
    return widget.child;
  }
}
