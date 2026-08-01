import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../domain/notification_item.dart';

class NotificationTile extends StatelessWidget {
  const NotificationTile({
    super.key,
    required this.notification,
    required this.onTap,
  });

  final NotificationItem notification;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      onTap: onTap,
      contentPadding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.md,
        vertical: AppSpacing.xs,
      ),
      leading: CircleAvatar(
        backgroundColor: notification.isRead
            ? AppColors.textMuted.withValues(alpha: 0.1)
            : AppColors.primary.withValues(alpha: 0.1),
        child: Icon(
          _iconForType(),
          color: notification.isRead ? AppColors.textMuted : AppColors.primary,
          size: 20,
        ),
      ),
      title: Text(
        notification.title,
        style: TextStyle(
          fontWeight: notification.isRead ? FontWeight.w400 : FontWeight.w700,
          fontSize: 14,
        ),
      ),
      subtitle: Text(
        notification.body,
        maxLines: 2,
        overflow: TextOverflow.ellipsis,
        style: TextStyle(
          fontSize: 13,
          color: notification.isRead
              ? AppColors.textMuted
              : AppColors.text.withValues(alpha: 0.8),
        ),
      ),
      trailing: notification.createdAt != null
          ? Text(
              _formatTime(notification.createdAt!),
              style: TextStyle(
                fontSize: 11,
                color: notification.isRead
                    ? AppColors.textMuted
                    : AppColors.primary,
              ),
            )
          : null,
    );
  }

  IconData _iconForType() {
    return switch (notification.data?['type']) {
      'message' => Icons.chat_outlined,
      'offer_created' || 'offer_accepted' => Icons.local_offer_outlined,
      'appointment_created' || 'appointment_updated' =>
        Icons.calendar_month_outlined,
      'emergency_call' => Icons.emergency_outlined,
      'provider_en_route' => Icons.directions_car_outlined,
      _ => Icons.notifications_outlined,
    };
  }

  String _formatTime(DateTime dt) {
    final now = DateTime.now();
    final diff = now.difference(dt);
    if (diff.inMinutes < 60) return '${diff.inMinutes}dk';
    if (diff.inHours < 24) return '${diff.inHours}s';
    if (diff.inDays < 7) return '${diff.inDays}g';
    return DateFormat('dd.MM').format(dt);
  }
}
