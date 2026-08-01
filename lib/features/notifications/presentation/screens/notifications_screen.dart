import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/router/notification_router.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/localization/l10n_extensions.dart';
import '../../../../core/theme/app_spacing.dart';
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
  @override
  void initState() {
    super.initState();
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

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: Text(context.l10n.notifications),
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
              child: Text(context.l10n.markAllAsRead),
            ),
        ],
      ),
      body: _buildBody(context, ref, state, controller, profileId),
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
            Text(context.l10n.notificationsLoadFailed),
            const SizedBox(height: AppSpacing.md),
            ElevatedButton(
              onPressed: () => controller.loadNotifications(profileId),
              child: Text(context.l10n.tryAgain),
            ),
          ],
        ),
      );
    }

    if (state.items.isEmpty) {
      return Center(child: Text(context.l10n.noNotificationsYet));
    }

    return RefreshIndicator(
      onRefresh: () => controller.refresh(profileId),
      child: ListView.separated(
        padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
        itemCount: state.items.length,
        separatorBuilder: (_, _) => const Divider(height: 1),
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
