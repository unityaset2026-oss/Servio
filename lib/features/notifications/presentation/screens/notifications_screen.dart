import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/constants/route_paths.dart';
import '../../../../core/theme/app_colors.dart';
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
      final profileId =
          ref.read(authControllerProvider).session?.user.id;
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

    final type = data['type'] as String?;
    if (type == null) return;

    switch (type) {
      case 'message':
        final convId = data['conversation_id'] as String?;
        if (convId != null) {
          context.push(
            RoutePaths.chatDetail,
            extra: convId,
          );
        }
        return;
      case 'offer_created':
      case 'offer_accepted':
        final offerId = data['offer_id'] as String?;
        if (offerId != null) {
          context.push(RoutePaths.offerDetail, extra: offerId);
        }
        return;
      case 'appointment_created':
      case 'appointment_updated':
      case 'provider_en_route':
        final appointmentId = data['appointment_id'] as String?;
        if (appointmentId != null) {
          context.push(RoutePaths.appointmentDetail, extra: appointmentId);
        }
        return;
      case 'emergency_call':
        final jobId = data['job_id'] as String?;
        if (jobId != null) {
          context.push(RoutePaths.providerEmergencyJobs);
        }
        return;
    }
  }
}
