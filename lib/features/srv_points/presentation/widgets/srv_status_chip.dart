import 'package:flutter/material.dart';

import '../../../../core/localization/l10n_extensions.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_radius.dart';
import '../../domain/srv_transaction_status.dart';
import '../../domain/srv_transaction_type.dart';

class SrvTransactionStatusChip extends StatelessWidget {
  const SrvTransactionStatusChip({super.key, required this.status});

  final SrvTransactionStatus status;

  @override
  Widget build(BuildContext context) {
    final color = _statusColor(status);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(AppRadius.xs),
      ),
      child: Text(
        status.label(context.l10n),
        style: TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.w600,
          color: color,
        ),
      ),
    );
  }

  Color _statusColor(SrvTransactionStatus s) {
    return switch (s) {
      SrvTransactionStatus.approved => AppColors.tertiary,
      SrvTransactionStatus.pending => AppColors.warning,
      SrvTransactionStatus.underReview => AppColors.secondary,
      SrvTransactionStatus.cancelled => AppColors.textMuted,
      SrvTransactionStatus.refunded => AppColors.error,
    };
  }
}

class SrvTransactionTypeIcon extends StatelessWidget {
  const SrvTransactionTypeIcon({super.key, required this.type});

  final SrvTransactionType type;

  @override
  Widget build(BuildContext context) {
    final icon = _iconForType(type);
    final color = _colorForType(type);

    return Container(
      width: 36,
      height: 36,
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(AppRadius.sm),
      ),
      child: Icon(icon, size: 18, color: color),
    );
  }

  IconData _iconForType(SrvTransactionType t) {
    return switch (t) {
      SrvTransactionType.serviceReward ||
      SrvTransactionType.providerSatisfactionBonus => Icons.verified_rounded,
      SrvTransactionType.providerDissatisfactionPenalty =>
        Icons.gpp_maybe_rounded,
      SrvTransactionType.discountTransferHold ||
      SrvTransactionType.discountTransferRelease ||
      SrvTransactionType.discountTransferRefund => Icons.discount_outlined,
      SrvTransactionType.adSpend => Icons.campaign_outlined,
      SrvTransactionType.campaignBoost => Icons.trending_up_rounded,
      SrvTransactionType.refund => Icons.replay_rounded,
      SrvTransactionType.adminAdjustment => Icons.admin_panel_settings_outlined,
    };
  }

  Color _colorForType(SrvTransactionType t) {
    return switch (t) {
      SrvTransactionType.serviceReward ||
      SrvTransactionType.providerSatisfactionBonus ||
      SrvTransactionType.discountTransferRelease ||
      SrvTransactionType.discountTransferRefund ||
      SrvTransactionType.refund => AppColors.tertiary,
      SrvTransactionType.providerDissatisfactionPenalty => AppColors.error,
      SrvTransactionType.discountTransferHold => AppColors.warning,
      SrvTransactionType.adSpend ||
      SrvTransactionType.campaignBoost => AppColors.secondary,
      SrvTransactionType.adminAdjustment => AppColors.primary,
    };
  }
}
