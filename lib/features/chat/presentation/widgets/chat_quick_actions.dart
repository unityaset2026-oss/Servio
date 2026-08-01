import 'package:flutter/material.dart';

import '../../../../core/localization/l10n_extensions.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_radius.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../domain/conversation_summary.dart';

class ChatQuickActionsBar extends StatelessWidget {
  const ChatQuickActionsBar({
    super.key,
    required this.isProvider,
    required this.summary,
    required this.onJobDetail,
    required this.onOffersView,
    required this.onOfferDetail,
    required this.onShareLocation,
    required this.onViewLocation,
    required this.onAppointmentStatus,
  });

  final bool isProvider;
  final ConversationSummary? summary;
  final VoidCallback onJobDetail;
  final VoidCallback onOffersView;
  final VoidCallback onOfferDetail;
  final VoidCallback onShareLocation;
  final VoidCallback onViewLocation;
  final VoidCallback onAppointmentStatus;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Container(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.md,
        AppSpacing.sm,
        AppSpacing.md,
        AppSpacing.xs,
      ),
      decoration: BoxDecoration(
        border: Border(
          top: BorderSide(color: AppColors.border.withValues(alpha: 0.35)),
        ),
      ),
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: Row(
          children: [
            if (isProvider)
              ChatQuickActionChip(
                label: l10n.quickOfferChip,
                icon: Icons.receipt_long_rounded,
                onPressed: onOfferDetail,
              )
            else
              ChatQuickActionChip(
                label: l10n.quickOffersChip,
                icon: Icons.receipt_long_rounded,
                onPressed: onOffersView,
              ),
            const SizedBox(width: AppSpacing.xs),
            ChatQuickActionChip(
              label: l10n.quickLocationChip,
              icon: Icons.location_on_rounded,
              onPressed: onShareLocation,
            ),
            if (summary?.jobLatitude != null &&
                summary?.jobLongitude != null) ...[
              const SizedBox(width: AppSpacing.xs),
              ChatQuickActionChip(
                label: l10n.quickMapChip,
                icon: Icons.map_rounded,
                onPressed: onViewLocation,
              ),
            ],
            const SizedBox(width: AppSpacing.xs),
            ChatQuickActionChip(
              label: l10n.quickAppointmentChip,
              icon: Icons.calendar_today_rounded,
              onPressed: onAppointmentStatus,
            ),
          ],
        ),
      ),
    );
  }
}

class ChatQuickActionChip extends StatelessWidget {
  const ChatQuickActionChip({
    super.key,
    required this.label,
    this.icon,
    required this.onPressed,
  });

  final String label;
  final IconData? icon;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.background,
      borderRadius: BorderRadius.circular(AppRadius.pill),
      child: InkWell(
        onTap: onPressed,
        borderRadius: BorderRadius.circular(AppRadius.pill),
        child: Container(
          padding: const EdgeInsets.fromLTRB(12, 8, 14, 8),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(AppRadius.pill),
            border: Border.all(color: AppColors.border.withValues(alpha: 0.9)),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (icon != null) ...[
                Icon(icon, size: 16, color: AppColors.primary),
                const SizedBox(width: 6),
              ],
              Text(
                label,
                style: const TextStyle(
                  color: AppColors.textSecondary,
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                  height: 1.2,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
