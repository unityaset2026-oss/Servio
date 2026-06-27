import 'package:flutter/material.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/router/notification_router.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/services/fcm_initializer.dart';
import '../../../auth/presentation/controllers/auth_providers.dart';
import '../../domain/notification_item.dart';
import '../controllers/notification_providers.dart';
import '../widgets/notification_tile.dart';

class NotificationsScreen extends ConsumerStatefulWidget {
  const NotificationsScreen({super.key});

  @override
  ConsumerState<NotificationsScreen> createState() =>
      _NotificationsScreenState();
}

class _NotificationsScreenState extends ConsumerState<NotificationsScreen> {
  NotificationSettings? _notificationSettings;
  bool _loadingNotificationSettings = true;
  bool _requestingPermission = false;

  @override
  void initState() {
    super.initState();
    _loadNotificationSettings();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final profileId = ref.read(authControllerProvider).session?.user.id;
      if (profileId != null) {
        ref
            .read(notificationControllerProvider.notifier)
            .loadNotifications(profileId);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final profileId = ref.watch(authControllerProvider).session?.user.id ?? '';
    final state = ref.watch(notificationControllerProvider);
    final controller = ref.read(notificationControllerProvider.notifier);
    final shouldShowPermissionPrompt =
        _notificationSettings != null &&
        _notificationSettings!.authorizationStatus !=
            AuthorizationStatus.authorized &&
        _notificationSettings!.authorizationStatus !=
            AuthorizationStatus.provisional;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Bildirimler'),
        backgroundColor: AppColors.background,
        foregroundColor: AppColors.text,
        titleTextStyle: const TextStyle(
          color: AppColors.text,
          fontSize: 18,
          fontWeight: FontWeight.w700,
          height: 1.25,
        ),
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0.5,
        actions: [
          if (state.items.any((n) => !n.isRead))
            TextButton(
              onPressed: () => controller.markAllAsRead(profileId),
              child: const Text('Tümünü okundu yap'),
            ),
        ],
      ),
      body: Column(
        children: [
          if (_loadingNotificationSettings)
            const LinearProgressIndicator(minHeight: 2)
          else if (shouldShowPermissionPrompt)
            _NotificationPermissionCard(
              isLoading: _requestingPermission,
              onPressed: _requestPushPermission,
            ),
          Expanded(
            child: _buildBody(context, ref, state, controller, profileId),
          ),
        ],
      ),
    );
  }

  Widget _buildBody(
    BuildContext context,
    WidgetRef ref,
    NotificationState state,
    NotificationController controller,
    String profileId,
  ) {
    if (state.isLoading && state.items.isEmpty) {
      return const Center(child: CircularProgressIndicator());
    }

    if (state.failure != null && state.items.isEmpty) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text('Bildirimler yüklenemedi'),
            const SizedBox(height: AppSpacing.md),
            ElevatedButton(
              onPressed: () => controller.loadNotifications(profileId),
              child: const Text('Tekrar Dene'),
            ),
          ],
        ),
      );
    }

    if (state.items.isEmpty) {
      return const Center(child: Text('Henüz bildiriminiz yok.'));
    }

    return RefreshIndicator(
      onRefresh: () => controller.refresh(profileId),
      child: ListView.separated(
        padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
        itemCount: state.items.length,
        separatorBuilder: (_, i) => const Divider(height: 1),
        itemBuilder: (context, index) {
          final notif = state.items[index];
          return NotificationTile(
            notification: notif,
            onTap: () => _handleTap(context, ref, notif, profileId),
          );
        },
      ),
    );
  }

  Future<void> _loadNotificationSettings() async {
    final settings = await ref
        .read(fcmServiceProvider)
        .getNotificationSettings();
    if (!mounted) return;
    setState(() {
      _notificationSettings = settings;
      _loadingNotificationSettings = false;
    });
  }

  Future<void> _requestPushPermission() async {
    if (_requestingPermission) return;
    setState(() => _requestingPermission = true);

    try {
      final token = await ref
          .read(fcmServiceProvider)
          .requestPermissionAndGetToken();
      if (!mounted) return;

      if (token == null) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Bildirim izni verilmedi.')),
        );
        return;
      }

      final profileId = ref.read(authControllerProvider).session?.user.id;
      if (profileId != null) {
        await registerCurrentUserFcmToken(
          repo: ref.read(notificationRepositoryProvider),
          token: token,
          currentUserId: () =>
              ref.read(authControllerProvider).session?.user.id,
        );
      }

      await _loadNotificationSettings();
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Bildirimler etkinleştirildi.')),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Bildirimler açılamadı: $e')));
    } finally {
      if (mounted) {
        setState(() => _requestingPermission = false);
      }
    }
  }

  void _handleTap(
    BuildContext context,
    WidgetRef ref,
    NotificationItem notif,
    String profileId,
  ) {
    final controller = ref.read(notificationControllerProvider.notifier);
    controller.markAsRead(notif.id);

    final data = notif.data;
    if (data == null) return;

    final route = NotificationRouter.routeFromData(data);
    if (route != null) {
      context.push(route.path, extra: route.extra);
    }
  }
}

class _NotificationPermissionCard extends StatelessWidget {
  const _NotificationPermissionCard({
    required this.isLoading,
    required this.onPressed,
  });

  final bool isLoading;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.fromLTRB(16, 12, 16, 8),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border.withValues(alpha: 0.6)),
      ),
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: AppColors.primary.withValues(alpha: 0.08),
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Icon(
              Icons.notifications_active_outlined,
              color: AppColors.primary,
              size: 22,
            ),
          ),
          const SizedBox(width: 12),
          const Expanded(
            child: Text(
              'Yeni mesaj ve teklifler için bildirimleri aç.',
              style: TextStyle(
                color: AppColors.text,
                fontSize: 13,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          const SizedBox(width: 12),
          FilledButton(
            onPressed: isLoading ? null : onPressed,
            child: isLoading
                ? const SizedBox(
                    width: 16,
                    height: 16,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Text('Aç'),
          ),
        ],
      ),
    );
  }
}
