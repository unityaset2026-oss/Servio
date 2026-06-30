import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_radius.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../domain/srv_transaction.dart';
import '../../domain/srv_transaction_type.dart';
import '../../domain/srv_transaction_status.dart';
import '../../domain/srv_loyalty_reward.dart';
import '../../domain/srv_discount_request.dart';
import '../../domain/provider_promotion.dart';
import '../../domain/provider_promotion_status.dart';
import '../../domain/campaign.dart';
import '../../domain/campaign_status.dart';

// ─────────────────────────────────────────────────────────────────────────────
// SrvBalanceCard
// ─────────────────────────────────────────────────────────────────────────────

class SrvBalanceCard extends StatelessWidget {
  const SrvBalanceCard({super.key, required this.balance, required this.label});

  final int balance;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.lg),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(AppRadius.lg),
        gradient: const LinearGradient(
          colors: [AppColors.primary, Color(0xFF283C58)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        boxShadow: const [
          BoxShadow(
            color: AppColors.shadow,
            blurRadius: 12,
            offset: Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            '$balance',
            style: const TextStyle(
              fontSize: 40,
              fontWeight: FontWeight.w800,
              color: Colors.white,
              height: 1.1,
            ),
          ),
          const SizedBox(height: AppSpacing.xxs),
          Text(
            label,
            style: TextStyle(
              fontSize: 14,
              color: Colors.white.withValues(alpha: 0.8),
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// SrvWalletSummaryGrid
// ─────────────────────────────────────────────────────────────────────────────

class SrvWalletSummaryGrid extends StatelessWidget {
  const SrvWalletSummaryGrid({
    super.key,
    required this.totalPoints,
    required this.availablePoints,
    required this.pendingPoints,
    required this.spentPoints,
    this.spentLabel,
    this.extraItem,
  });

  final int totalPoints;
  final int availablePoints;
  final int pendingPoints;
  final int spentPoints;
  final String? spentLabel;
  final SummaryItem? extraItem;

  @override
  Widget build(BuildContext context) {
    final spentTitle = spentLabel ?? 'Harcanan';

    return LayoutBuilder(
      builder: (context, constraints) {
        final tileWidth = (constraints.maxWidth - AppSpacing.sm) / 2;
        final tileHeight = constraints.maxWidth < 360 ? 110.0 : 102.0;

        return Column(
          children: [
            GridView.count(
              crossAxisCount: 2,
              mainAxisSpacing: AppSpacing.sm,
              crossAxisSpacing: AppSpacing.sm,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              childAspectRatio: tileWidth / tileHeight,
              children: [
                _SummaryTile(
                  icon: Icons.stacked_bar_chart_rounded,
                  label: 'Toplam',
                  value: '$totalPoints',
                  color: AppColors.primary,
                ),
                _SummaryTile(
                  icon: Icons.check_circle_outline_rounded,
                  label: 'Kullanılabilir',
                  value: '$availablePoints',
                  color: AppColors.tertiary,
                ),
                _SummaryTile(
                  icon: Icons.hourglass_empty_rounded,
                  label: 'Bekleyen',
                  value: '$pendingPoints',
                  color: AppColors.warning,
                ),
                _SummaryTile(
                  icon: Icons.send_outlined,
                  label: spentTitle,
                  value: '$spentPoints',
                  color: AppColors.textMuted,
                ),
              ],
            ),
            if (extraItem != null) ...[
              const SizedBox(height: AppSpacing.sm),
              _SummaryTile(
                icon: Icons.lock_outline_rounded,
                label: extraItem!.label,
                value: '${extraItem!.value}',
                color: AppColors.error,
              ),
            ],
          ],
        );
      },
    );
  }
}

class SummaryItem {
  const SummaryItem({
    required this.label,
    required this.value,
  });

  final String label;
  final int value;
}

class _SummaryTile extends StatelessWidget {
  const _SummaryTile({
    required this.icon,
    required this.label,
    required this.value,
    required this.color,
  });

  final IconData icon;
  final String label;
  final String value;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.sm),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppRadius.md),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, size: 20, color: color),
          const SizedBox(height: AppSpacing.xxs),
          Text(
            value,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: value.length > 5 ? 16 : 18,
              fontWeight: FontWeight.w700,
              color: color,
            ),
          ),
          Text(
            label,
            textAlign: TextAlign.center,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(fontSize: 12, color: AppColors.textMuted),
          ),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// SrvTransactionTile
// ─────────────────────────────────────────────────────────────────────────────

class SrvTransactionTile extends StatelessWidget {
  const SrvTransactionTile({super.key, required this.transaction});

  final SrvTransaction transaction;

  @override
  Widget build(BuildContext context) {
    final isEarning = _isEarning(transaction.transactionType);
    final isPending =
        transaction.status == SrvTransactionStatus.pending ||
        transaction.status == SrvTransactionStatus.underReview;

    final prefix = isEarning ? '+' : '-';
    final amountColor = isPending
        ? AppColors.textMuted
        : isEarning
        ? AppColors.tertiary
        : AppColors.error;

    final dateStr = transaction.createdAt != null
        ? _formatDate(transaction.createdAt!)
        : '';

    return ListTile(
      leading: SrvTransactionTypeIcon(type: transaction.transactionType),
      title: Text(
        transaction.transactionType.label,
        style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w500),
      ),
      subtitle: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          if (dateStr.isNotEmpty)
            Text(
              dateStr,
              style: const TextStyle(fontSize: 12, color: AppColors.textMuted),
            ),
        ],
      ),
      trailing: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.end,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            '$prefix${transaction.pointsAmount} SRV',
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w600,
              color: amountColor,
            ),
          ),
          const SizedBox(height: 2),
          SrvTransactionStatusChip(status: transaction.status),
        ],
      ),
      contentPadding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.md,
        vertical: AppSpacing.xxs,
      ),
    );
  }

  bool _isEarning(SrvTransactionType type) {
    return switch (type) {
      SrvTransactionType.serviceReward ||
      SrvTransactionType.providerSatisfactionBonus ||
      SrvTransactionType.discountTransferRelease ||
      SrvTransactionType.discountTransferRefund ||
      SrvTransactionType.adminAdjustment => true,
      _ => false,
    };
  }

  String _formatDate(DateTime date) {
    return '${date.day.toString().padLeft(2, '0')}.'
        '${date.month.toString().padLeft(2, '0')}.'
        '${date.year} '
        '${date.hour.toString().padLeft(2, '0')}:'
        '${date.minute.toString().padLeft(2, '0')}';
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// SrvTransactionStatusChip
// ─────────────────────────────────────────────────────────────────────────────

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
        status.label,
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

// ─────────────────────────────────────────────────────────────────────────────
// SrvTransactionTypeIcon
// ─────────────────────────────────────────────────────────────────────────────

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

// ─────────────────────────────────────────────────────────────────────────────
// SrvLoyaltyProgressCard
// ─────────────────────────────────────────────────────────────────────────────

class SrvLoyaltyProgressCard extends StatelessWidget {
  const SrvLoyaltyProgressCard({super.key, required this.reward, this.onTap});

  final SrvLoyaltyReward reward;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final completed = reward.completedCount.clamp(0, 5);
    final progress = completed / 5;
    final hasReward = reward.rewardAvailable && reward.rewardUsedAt == null;

    return Card(
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppRadius.md),
        side: BorderSide(
          color: hasReward ? AppColors.tertiary : AppColors.border,
          width: hasReward ? 1.5 : 1,
        ),
      ),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppRadius.md),
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.md),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      'Hizmet Veren #${_shortId(reward.providerId)}',
                      style: const TextStyle(
                        fontWeight: FontWeight.w600,
                        fontSize: 14,
                      ),
                    ),
                  ),
                  if (hasReward)
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppSpacing.xs,
                        vertical: 2,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.tertiary.withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(AppRadius.pill),
                      ),
                      child: const Text(
                        'Ödül Hazır',
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                          color: AppColors.tertiary,
                        ),
                      ),
                    ),
                ],
              ),
              const SizedBox(height: AppSpacing.sm),
              Row(
                children: [
                  Expanded(
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(AppRadius.pill),
                      child: LinearProgressIndicator(
                        value: progress,
                        minHeight: 8,
                        backgroundColor: AppColors.surfaceVariant,
                        valueColor: AlwaysStoppedAnimation<Color>(
                          hasReward ? AppColors.tertiary : AppColors.primary,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: AppSpacing.sm),
                  Text(
                    '$completed/5',
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: hasReward
                          ? AppColors.tertiary
                          : AppColors.textMuted,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.xs),
              Text(
                'Tamamlanan hizmet: $completed/5',
                style: const TextStyle(
                  fontSize: 12,
                  color: AppColors.textMuted,
                ),
              ),
              if (hasReward)
                Padding(
                  padding: const EdgeInsets.only(top: AppSpacing.sm),
                  child: Row(
                    children: [
                      const Icon(
                        Icons.discount_outlined,
                        size: 16,
                        color: AppColors.tertiary,
                      ),
                      const SizedBox(width: AppSpacing.xxs),
                      const Expanded(
                        child: Text(
                          '6. hizmette %10 indirim kazanacaksınız.',
                          style: TextStyle(
                            fontSize: 12,
                            color: AppColors.tertiary,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  String _shortId(String id) {
    return id.length > 6 ? id.substring(0, 6) : id;
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// SrvDisclosureBanner
// ─────────────────────────────────────────────────────────────────────────────

class SrvDisclosureBanner extends StatelessWidget {
  const SrvDisclosureBanner({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.sm),
      decoration: BoxDecoration(
        color: AppColors.infoBg,
        borderRadius: BorderRadius.circular(AppRadius.sm),
        border: Border.all(color: AppColors.infoBorder),
      ),
      child: const Row(
        children: [
          Icon(Icons.info_outline_rounded, size: 18, color: AppColors.primary),
          SizedBox(width: AppSpacing.sm),
          Expanded(
            child: Text(
              'SRV Puan nakde çevrilemez, yalnızca Servio içinde '
              'indirim ve avantajlar için kullanılır.',
              style: TextStyle(
                fontSize: 12,
                color: AppColors.primary,
                height: 1.4,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// SrvEmptyState
// ─────────────────────────────────────────────────────────────────────────────

class SrvEmptyState extends StatelessWidget {
  const SrvEmptyState({super.key, required this.icon, required this.text});

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 56, color: AppColors.textMuted.withValues(alpha: 0.5)),
        const SizedBox(height: AppSpacing.md),
        Text(
          text,
          style: const TextStyle(fontSize: 15, color: AppColors.textMuted),
          textAlign: TextAlign.center,
        ),
      ],
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// SrvInfoNotice
// ─────────────────────────────────────────────────────────────────────────────

class SrvInfoNotice extends StatelessWidget {
  const SrvInfoNotice({super.key, required this.icon, required this.message});

  final IconData icon;
  final String message;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.sm),
      decoration: BoxDecoration(
        color: AppColors.infoBg,
        borderRadius: BorderRadius.circular(AppRadius.sm),
        border: Border.all(color: AppColors.infoBorder),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 18, color: AppColors.primary),
          const SizedBox(width: AppSpacing.sm),
          Expanded(
            child: Text(
              message,
              style: const TextStyle(
                fontSize: 13,
                color: AppColors.primary,
                height: 1.4,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// SrvNonCashDisclosure
// ─────────────────────────────────────────────────────────────────────────────

class SrvNonCashDisclosure extends StatelessWidget {
  const SrvNonCashDisclosure({super.key});

  @override
  Widget build(BuildContext context) {
    return const Text(
      'SRV Puan nakde çevrilemez, yalnızca Servio içinde indirim ve '
      'avantajlar için kullanılır.',
      style: TextStyle(
        fontSize: 11,
        color: AppColors.textMuted,
        fontStyle: FontStyle.italic,
      ),
      textAlign: TextAlign.center,
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// SatisfactionChoiceCard
// ─────────────────────────────────────────────────────────────────────────────

class SatisfactionChoiceCard extends StatelessWidget {
  const SatisfactionChoiceCard({
    super.key,
    required this.title,
    required this.description,
    required this.icon,
    required this.color,
    required this.srvImpact,
    required this.isSelected,
    required this.onTap,
  });

  final String title;
  final String description;
  final IconData icon;
  final Color color;
  final String srvImpact;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppRadius.md),
        side: BorderSide(
          color: isSelected ? color : AppColors.border,
          width: isSelected ? 2 : 1,
        ),
      ),
      color: isSelected ? color.withValues(alpha: 0.05) : AppColors.surface,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppRadius.md),
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.md),
          child: Row(
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(AppRadius.sm),
                ),
                child: Icon(icon, color: color, size: 24),
              ),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w600,
                        color: isSelected ? color : AppColors.text,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      description,
                      style: const TextStyle(
                        fontSize: 12,
                        color: AppColors.textMuted,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      srvImpact,
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w500,
                        color: color,
                      ),
                    ),
                  ],
                ),
              ),
              Container(
                width: 24,
                height: 24,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: isSelected ? color : AppColors.border,
                    width: isSelected ? 6 : 2,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// SrvEarnedResultCard
// ─────────────────────────────────────────────────────────────────────────────

class SrvEarnedResultCard extends StatelessWidget {
  const SrvEarnedResultCard({
    super.key,
    required this.pointsEarned,
    this.bonusApplied = 0,
  });

  final int pointsEarned;
  final int bonusApplied;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.lg),
      decoration: BoxDecoration(
        color: AppColors.tertiarySwatch.last,
        borderRadius: BorderRadius.circular(AppRadius.lg),
        border: Border.all(color: AppColors.tertiary.withValues(alpha: 0.3)),
      ),
      child: Column(
        children: [
          const Icon(
            Icons.verified_rounded,
            size: 40,
            color: AppColors.tertiary,
          ),
          const SizedBox(height: AppSpacing.sm),
          Text(
            '+$pointsEarned SRV',
            style: const TextStyle(
              fontSize: 28,
              fontWeight: FontWeight.w800,
              color: AppColors.tertiary,
            ),
          ),
          const SizedBox(height: AppSpacing.xxs),
          const Text(
            'Kazanılan Puan',
            style: TextStyle(
              fontSize: 14,
              color: AppColors.tertiary,
              fontWeight: FontWeight.w500,
            ),
          ),
          if (bonusApplied > 0) ...[
            const SizedBox(height: AppSpacing.sm),
            Container(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.sm,
                vertical: AppSpacing.xxs,
              ),
              decoration: BoxDecoration(
                color: AppColors.tertiary.withValues(alpha: 0.15),
                borderRadius: BorderRadius.circular(AppRadius.pill),
              ),
              child: Text(
                '+$bonusApplied Bonus',
                style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: AppColors.tertiary,
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// SrvHoldNotice
// ─────────────────────────────────────────────────────────────────────────────

class SrvHoldNotice extends StatelessWidget {
  const SrvHoldNotice({super.key});

  @override
  Widget build(BuildContext context) {
    return const SrvInfoNotice(
      icon: Icons.hourglass_bottom_rounded,
      message:
          'SRV puanlarınız hizmet veren onayına kadar bekletilmektedir. '
          'Hizmet veren onayladıktan sonra kullanılabilir bakiyenize '
          'eklenecektir.',
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// SrvDiscountOptionCard
// ─────────────────────────────────────────────────────────────────────────────

class SrvDiscountOptionCard extends StatelessWidget {
  const SrvDiscountOptionCard({
    super.key,
    required this.pointsRequired,
    required this.discountRate,
    this.isEnabled = true,
    this.onRequest,
  });

  final int pointsRequired;
  final double discountRate;
  final bool isEnabled;
  final VoidCallback? onRequest;

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppRadius.md),
        side: BorderSide(
          color: isEnabled ? AppColors.tertiary : AppColors.border,
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.md),
        child: Row(
          children: [
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: AppColors.tertiary.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(AppRadius.sm),
              ),
              child: const Icon(
                Icons.discount_outlined,
                color: AppColors.tertiary,
                size: 20,
              ),
            ),
            const SizedBox(width: AppSpacing.sm),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '$pointsRequired SRV ile %${discountRate.toInt()} indirim talep et',
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    'Hizmet veren onayına bağlıdır.',
                    style: const TextStyle(
                      fontSize: 12,
                      color: AppColors.textMuted,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: AppSpacing.sm),
            ElevatedButton(
              onPressed: isEnabled ? onRequest : null,
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.tertiary,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(AppRadius.sm),
                ),
                padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
              ),
              child: const Text('Talep Et'),
            ),
          ],
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// SrvDiscountRequestStatusCard
// ─────────────────────────────────────────────────────────────────────────────

class SrvDiscountRequestStatusCard extends StatelessWidget {
  const SrvDiscountRequestStatusCard({super.key, required this.request});

  final SrvDiscountRequest request;

  @override
  Widget build(BuildContext context) {
    final statusColor = _statusColorFor(request.status);

    return Card(
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppRadius.md),
        side: BorderSide(color: AppColors.border),
      ),
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.md),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.xs,
                    vertical: 2,
                  ),
                  decoration: BoxDecoration(
                    color: statusColor.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(AppRadius.pill),
                  ),
                  child: Text(
                    _statusLabel(request.status),
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: statusColor,
                    ),
                  ),
                ),
                const Spacer(),
                Text(
                  '${request.pointsAmount} SRV',
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.sm),
            Text(
              '%${request.discountRate.toInt()} indirim talebi',
              style: const TextStyle(
                fontSize: 13,
                color: AppColors.textSecondary,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Color _statusColorFor(String status) {
    return switch (status) {
      'accepted' => AppColors.tertiary,
      'rejected' => AppColors.error,
      'released' => AppColors.primary,
      _ => AppColors.warning,
    };
  }

  String _statusLabel(String status) {
    return switch (status) {
      'pending' => 'Bekliyor',
      'accepted' => 'Onaylandı',
      'rejected' => 'Reddedildi',
      'released' => 'Aktarıldı',
      _ => status,
    };
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// SrvIncomingTransferTile
// ─────────────────────────────────────────────────────────────────────────────

class SrvIncomingTransferTile extends ConsumerWidget {
  const SrvIncomingTransferTile({
    super.key,
    required this.request,
    required this.onAccept,
    required this.onReject,
  });

  final SrvDiscountRequest request;
  final VoidCallback onAccept;
  final VoidCallback onReject;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Card(
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppRadius.md),
        side: BorderSide(color: AppColors.border),
      ),
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.md),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Icon(
                  Icons.discount_outlined,
                  size: 20,
                  color: AppColors.warning,
                ),
                const SizedBox(width: AppSpacing.xs),
                Expanded(
                  child: Text(
                    'İndirim Talebi',
                    style: const TextStyle(
                      fontWeight: FontWeight.w600,
                      fontSize: 14,
                    ),
                  ),
                ),
                Text(
                  '${request.pointsAmount} SRV',
                  style: const TextStyle(
                    fontWeight: FontWeight.w700,
                    fontSize: 14,
                    color: AppColors.warning,
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.xs),
            Text(
              'Müşteri %${request.discountRate.toInt()} indirim istiyor.',
              style: const TextStyle(
                fontSize: 13,
                color: AppColors.textSecondary,
              ),
            ),
            const SizedBox(height: AppSpacing.sm),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: onReject,
                    style: OutlinedButton.styleFrom(
                      foregroundColor: AppColors.error,
                      side: const BorderSide(color: AppColors.error),
                    ),
                    child: const Text('Reddet'),
                  ),
                ),
                const SizedBox(width: AppSpacing.sm),
                Expanded(
                  child: ElevatedButton(
                    onPressed: onAccept,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.tertiary,
                      foregroundColor: Colors.white,
                    ),
                    child: const Text('Kabul Et'),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// ProviderPromotionPackageCard
// ─────────────────────────────────────────────────────────────────────────────

class ProviderPromotionPackageCard extends StatelessWidget {
  const ProviderPromotionPackageCard({
    super.key,
    required this.title,
    required this.description,
    required this.pointsCost,
    required this.duration,
    this.isActive = false,
    this.onPurchase,
  });

  final String title;
  final String description;
  final int pointsCost;
  final String duration;
  final bool isActive;
  final VoidCallback? onPurchase;

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppRadius.md),
        side: BorderSide(
          color: isActive ? AppColors.tertiary : AppColors.border,
          width: isActive ? 2 : 1,
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.md),
        child: Row(
          children: [
            Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                color: AppColors.secondary.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(AppRadius.sm),
              ),
              child: const Icon(
                Icons.campaign_outlined,
                color: AppColors.secondary,
                size: 22,
              ),
            ),
            const SizedBox(width: AppSpacing.sm),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    description,
                    style: const TextStyle(
                      fontSize: 12,
                      color: AppColors.textSecondary,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      Icon(
                        Icons.star_rounded,
                        size: 14,
                        color: AppColors.secondary,
                      ),
                      const SizedBox(width: 2),
                      Text(
                        '$pointsCost SRV = $duration',
                        style: const TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: AppColors.secondary,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            if (!isActive && onPurchase != null)
              ElevatedButton(
                onPressed: onPurchase,
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.secondary,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(AppRadius.sm),
                  ),
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.md,
                  ),
                ),
                child: const Text('Satın Al'),
              ),
          ],
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// ActivePromotionStatusCard
// ─────────────────────────────────────────────────────────────────────────────

class ActivePromotionStatusCard extends StatelessWidget {
  const ActivePromotionStatusCard({super.key, required this.promotion});

  final ProviderPromotion promotion;

  @override
  Widget build(BuildContext context) {
    final remaining = promotion.endTime.difference(DateTime.now());
    final hoursLeft = remaining.inHours;

    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: AppColors.primary.withValues(alpha: 0.05),
        borderRadius: BorderRadius.circular(AppRadius.md),
        border: Border.all(color: AppColors.primary.withValues(alpha: 0.2)),
      ),
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: AppColors.primary.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(AppRadius.sm),
            ),
            child: const Icon(
              Icons.trending_up_rounded,
              size: 20,
              color: AppColors.primary,
            ),
          ),
          const SizedBox(width: AppSpacing.sm),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Öne Çıkarma Aktif',
                  style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
                ),
                const SizedBox(height: 2),
                Text(
                  _promotionLabel(promotion.promotionType),
                  style: const TextStyle(
                    fontSize: 12,
                    color: AppColors.textSecondary,
                  ),
                ),
              ],
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                hoursLeft > 0 ? '$hoursLeft s' : 'Süresi doldu',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                  color: hoursLeft > 0 ? AppColors.tertiary : AppColors.error,
                ),
              ),
              const Text(
                'kalan süre',
                style: TextStyle(fontSize: 11, color: AppColors.textMuted),
              ),
            ],
          ),
        ],
      ),
    );
  }

  String _promotionLabel(String type) {
    return switch (type) {
      'featured' => 'Öne Çıkan İlan',
      'campaign_boost' => 'Kampanya Öne Çıkarma',
      _ => type,
    };
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// PromotionHistoryTile
// ─────────────────────────────────────────────────────────────────────────────

class PromotionHistoryTile extends StatelessWidget {
  const PromotionHistoryTile({super.key, required this.promotion});

  final ProviderPromotion promotion;

  @override
  Widget build(BuildContext context) {
    final isExpired = promotion.endTime.isBefore(DateTime.now());

    return ListTile(
      leading: Container(
        width: 36,
        height: 36,
        decoration: BoxDecoration(
          color: AppColors.textMuted.withValues(alpha: 0.1),
          borderRadius: BorderRadius.circular(AppRadius.sm),
        ),
        child: Icon(
          isExpired ? Icons.history_rounded : Icons.trending_up_rounded,
          size: 18,
          color: isExpired ? AppColors.textMuted : AppColors.secondary,
        ),
      ),
      title: Text(
        _promotionLabel(promotion.promotionType),
        style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w500),
      ),
      subtitle: Text(
        _formatRange(promotion.startTime, promotion.endTime),
        style: const TextStyle(fontSize: 12, color: AppColors.textMuted),
      ),
      trailing: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.end,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            '-${promotion.pointsSpent} SRV',
            style: const TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: AppColors.error,
            ),
          ),
          const SizedBox(height: 2),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 1),
            decoration: BoxDecoration(
              color: _statusColor(promotion.status).withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(AppRadius.xs),
            ),
            child: Text(
              promotion.status.label,
              style: TextStyle(
                fontSize: 10,
                fontWeight: FontWeight.w600,
                color: _statusColor(promotion.status),
              ),
            ),
          ),
        ],
      ),
    );
  }

  String _promotionLabel(String type) {
    return switch (type) {
      'featured' => 'Öne Çıkan İlan',
      'campaign_boost' => 'Kampanya Öne Çıkarma',
      _ => type,
    };
  }

  String _formatDate(DateTime date) {
    return '${date.day.toString().padLeft(2, '0')}.'
        '${date.month.toString().padLeft(2, '0')}.'
        '${date.year}';
  }

  String _formatRange(DateTime start, DateTime end) {
    return '${_formatDate(start)} - ${_formatDate(end)}';
  }

  Color _statusColor(ProviderPromotionStatus s) {
    return switch (s) {
      ProviderPromotionStatus.active => AppColors.tertiary,
      ProviderPromotionStatus.expired => AppColors.textMuted,
      ProviderPromotionStatus.cancelled => AppColors.error,
      ProviderPromotionStatus.underReview => AppColors.warning,
    };
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// FeaturedProviderBadge
// ─────────────────────────────────────────────────────────────────────────────

class FeaturedProviderBadge extends StatelessWidget {
  const FeaturedProviderBadge({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.xs,
        vertical: 2,
      ),
      decoration: BoxDecoration(
        color: AppColors.secondary.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(AppRadius.pill),
        border: Border.all(color: AppColors.secondary.withValues(alpha: 0.3)),
      ),
      child: const Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.verified_rounded, size: 12, color: AppColors.secondary),
          SizedBox(width: 2),
          Text(
            'Öne Çıkan Hizmet Veren',
            style: TextStyle(
              fontSize: 10,
              fontWeight: FontWeight.w700,
              color: AppColors.secondary,
            ),
          ),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// SrvSpendConfirmationDialog
// ─────────────────────────────────────────────────────────────────────────────

class SrvSpendConfirmationDialog extends StatelessWidget {
  const SrvSpendConfirmationDialog({
    super.key,
    required this.title,
    required this.pointsToSpend,
    required this.description,
    required this.onConfirm,
    required this.onCancel,
  });

  final String title;
  final int pointsToSpend;
  final String description;
  final VoidCallback onConfirm;
  final VoidCallback onCancel;

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppRadius.lg),
      ),
      title: Text(title),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            '-$pointsToSpend SRV',
            style: const TextStyle(
              fontSize: 28,
              fontWeight: FontWeight.w800,
              color: AppColors.error,
            ),
          ),
          const SizedBox(height: AppSpacing.sm),
          Text(
            description,
            style: const TextStyle(
              fontSize: 14,
              color: AppColors.textSecondary,
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
      actions: [
        TextButton(onPressed: onCancel, child: const Text('İptal')),
        FilledButton(
          onPressed: onConfirm,
          style: FilledButton.styleFrom(
            backgroundColor: AppColors.error,
            foregroundColor: Colors.white,
          ),
          child: const Text('Onayla'),
        ),
      ],
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// CampaignCard
// ─────────────────────────────────────────────────────────────────────────────

class CampaignCard extends StatelessWidget {
  const CampaignCard({super.key, required this.campaign, this.onTap});

  final Campaign campaign;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppRadius.md),
        side: BorderSide(color: AppColors.border),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (campaign.imageUrl != null)
              AspectRatio(
                aspectRatio: 16 / 9,
                child: Image.network(
                  campaign.imageUrl!,
                  fit: BoxFit.cover,
                  errorBuilder: (_, _, _) => Container(
                    color: AppColors.surfaceVariant,
                    child: const Icon(
                      Icons.campaign_outlined,
                      color: AppColors.textMuted,
                      size: 32,
                    ),
                  ),
                ),
              ),
            Padding(
              padding: const EdgeInsets.all(AppSpacing.sm),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: AppSpacing.xs,
                          vertical: 2,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.secondary.withValues(alpha: 0.1),
                          borderRadius: BorderRadius.circular(AppRadius.pill),
                        ),
                        child: Text(
                          '%${campaign.discountRate.toInt()} indirim',
                          style: const TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                            color: AppColors.secondary,
                          ),
                        ),
                      ),
                      const SizedBox(width: AppSpacing.xs),
                      if (campaign.isBoosted) const CampaignBoostBanner(),
                      const Spacer(),
                      CampaignStatusChip(status: campaign.status),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.xs),
                  Text(
                    campaign.title,
                    style: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  if (campaign.description != null) ...[
                    const SizedBox(height: AppSpacing.xxs),
                    Text(
                      campaign.description!,
                      style: const TextStyle(
                        fontSize: 12,
                        color: AppColors.textSecondary,
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                  const SizedBox(height: AppSpacing.xs),
                  Row(
                    children: [
                      if (campaign.city != null) ...[
                        const Icon(
                          Icons.location_on_outlined,
                          size: 14,
                          color: AppColors.textMuted,
                        ),
                        const SizedBox(width: 2),
                        Text(
                          campaign.city!,
                          style: const TextStyle(
                            fontSize: 11,
                            color: AppColors.textMuted,
                          ),
                        ),
                        const SizedBox(width: AppSpacing.sm),
                      ],
                      const Icon(
                        Icons.calendar_today_outlined,
                        size: 13,
                        color: AppColors.textMuted,
                      ),
                      const SizedBox(width: 2),
                      Text(
                        _formatDate(campaign.endDate),
                        style: const TextStyle(
                          fontSize: 11,
                          color: AppColors.textMuted,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  String _formatDate(DateTime date) {
    return '${date.day.toString().padLeft(2, '0')}.'
        '${date.month.toString().padLeft(2, '0')}.'
        '${date.year}';
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// CampaignForm
// ─────────────────────────────────────────────────────────────────────────────

class CampaignForm extends StatefulWidget {
  const CampaignForm({super.key, required this.onSubmit, this.initialCampaign});

  final void Function({
    required String title,
    String? description,
    required double discountRate,
    required DateTime startDate,
    required DateTime endDate,
    String? categoryId,
    String? city,
    List<String>? districts,
    String? imageUrl,
    String? terms,
  })
  onSubmit;
  final Campaign? initialCampaign;

  @override
  State<CampaignForm> createState() => _CampaignFormState();
}

class _CampaignFormState extends State<CampaignForm> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _titleCtrl;
  late final TextEditingController _descriptionCtrl;
  late final TextEditingController _discountRateCtrl;
  late final TextEditingController _cityCtrl;
  late final TextEditingController _termsCtrl;
  late DateTime _startDate;
  late DateTime _endDate;

  @override
  void initState() {
    super.initState();
    final c = widget.initialCampaign;
    _titleCtrl = TextEditingController(text: c?.title ?? '');
    _descriptionCtrl = TextEditingController(text: c?.description ?? '');
    _discountRateCtrl = TextEditingController(
      text: c != null ? '${c.discountRate}' : '',
    );
    _cityCtrl = TextEditingController(text: c?.city ?? '');
    _termsCtrl = TextEditingController(text: c?.terms ?? '');
    _startDate = c?.startDate ?? DateTime.now();
    _endDate = c?.endDate ?? DateTime.now().add(const Duration(days: 30));
  }

  @override
  void dispose() {
    _titleCtrl.dispose();
    _descriptionCtrl.dispose();
    _discountRateCtrl.dispose();
    _cityCtrl.dispose();
    _termsCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Form(
      key: _formKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          TextFormField(
            controller: _titleCtrl,
            decoration: const InputDecoration(
              labelText: 'Kampanya Başlığı',
              hintText: 'Örn: Yaz İndirimi',
            ),
            validator: (v) =>
                (v == null || v.trim().isEmpty) ? 'Başlık zorunludur' : null,
          ),
          const SizedBox(height: AppSpacing.md),
          TextFormField(
            controller: _descriptionCtrl,
            decoration: const InputDecoration(
              labelText: 'Açıklama',
              hintText: 'Kampanya detaylarını yazın',
            ),
            maxLines: 3,
          ),
          const SizedBox(height: AppSpacing.md),
          TextFormField(
            controller: _discountRateCtrl,
            decoration: const InputDecoration(
              labelText: 'İndirim Oranı (%)',
              hintText: 'Örn: 10',
              suffixText: '%',
            ),
            keyboardType: TextInputType.number,
            validator: (v) {
              if (v == null || v.trim().isEmpty) {
                return 'İndirim oranı zorunludur';
              }
              final rate = double.tryParse(v);
              if (rate == null || rate <= 0 || rate > 100) {
                return 'Geçerli bir oran girin (1-100)';
              }
              return null;
            },
          ),
          const SizedBox(height: AppSpacing.md),
          Row(
            children: [
              Expanded(
                child: _DateField(
                  label: 'Başlangıç',
                  date: _startDate,
                  onChanged: (d) => setState(() => _startDate = d),
                ),
              ),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: _DateField(
                  label: 'Bitiş',
                  date: _endDate,
                  onChanged: (d) => setState(() => _endDate = d),
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.md),
          TextFormField(
            controller: _cityCtrl,
            decoration: const InputDecoration(
              labelText: 'Şehir',
              hintText: 'Örn: İstanbul',
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          TextFormField(
            controller: _termsCtrl,
            decoration: const InputDecoration(
              labelText: 'Şartlar ve Koşullar',
              hintText: 'Kampanya şartlarını yazın',
            ),
            maxLines: 4,
          ),
          const SizedBox(height: AppSpacing.lg),
          SizedBox(
            height: 48,
            child: ElevatedButton(
              onPressed: _submit,
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primary,
                foregroundColor: Colors.white,
              ),
              child: const Text(
                'Kampanya Oluştur',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _submit() {
    if (!_formKey.currentState!.validate()) return;

    widget.onSubmit(
      title: _titleCtrl.text.trim(),
      description: _descriptionCtrl.text.trim().isEmpty
          ? null
          : _descriptionCtrl.text.trim(),
      discountRate: double.parse(_discountRateCtrl.text.trim()),
      startDate: _startDate,
      endDate: _endDate,
      city: _cityCtrl.text.trim().isEmpty ? null : _cityCtrl.text.trim(),
      terms: _termsCtrl.text.trim().isEmpty ? null : _termsCtrl.text.trim(),
    );
  }
}

class _DateField extends StatelessWidget {
  const _DateField({
    required this.label,
    required this.date,
    required this.onChanged,
  });

  final String label;
  final DateTime date;
  final ValueChanged<DateTime> onChanged;

  @override
  Widget build(BuildContext context) {
    final dateStr =
        '${date.day.toString().padLeft(2, '0')}.'
        '${date.month.toString().padLeft(2, '0')}.'
        '${date.year}';

    return InkWell(
      onTap: () async {
        final picked = await showDatePicker(
          context: context,
          initialDate: date,
          firstDate: DateTime.now().subtract(const Duration(days: 30)),
          lastDate: DateTime.now().add(const Duration(days: 365)),
        );
        if (picked != null) {
          onChanged(picked);
        }
      },
      child: InputDecorator(
        decoration: InputDecoration(
          labelText: label,
          border: const OutlineInputBorder(),
        ),
        child: Text(dateStr, style: const TextStyle(fontSize: 14)),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// CampaignStatusChip
// ─────────────────────────────────────────────────────────────────────────────

class CampaignStatusChip extends StatelessWidget {
  const CampaignStatusChip({super.key, required this.status});

  final CampaignStatus status;

  @override
  Widget build(BuildContext context) {
    final color = _statusColor(status);
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.xs,
        vertical: 2,
      ),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(AppRadius.pill),
      ),
      child: Text(
        status.label,
        style: TextStyle(
          fontSize: 10,
          fontWeight: FontWeight.w600,
          color: color,
        ),
      ),
    );
  }

  Color _statusColor(CampaignStatus s) {
    return switch (s) {
      CampaignStatus.draft => AppColors.textMuted,
      CampaignStatus.pendingReview => AppColors.warning,
      CampaignStatus.active => AppColors.tertiary,
      CampaignStatus.rejected => AppColors.error,
      CampaignStatus.paused => AppColors.secondary,
      CampaignStatus.expired => AppColors.textMuted,
      CampaignStatus.removed => AppColors.error,
    };
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// CampaignBoostBanner
// ─────────────────────────────────────────────────────────────────────────────

class CampaignBoostBanner extends StatelessWidget {
  const CampaignBoostBanner({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.xs,
        vertical: 2,
      ),
      decoration: BoxDecoration(
        color: AppColors.warning.withValues(alpha: 0.15),
        borderRadius: BorderRadius.circular(AppRadius.pill),
      ),
      child: const Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.trending_up_rounded, size: 12, color: AppColors.warning),
          SizedBox(width: 2),
          Text(
            'Öne Çıkarıldı',
            style: TextStyle(
              fontSize: 10,
              fontWeight: FontWeight.w700,
              color: AppColors.warning,
            ),
          ),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// CampaignBoostActionSheet
// ─────────────────────────────────────────────────────────────────────────────

class CampaignBoostActionSheet extends StatelessWidget {
  const CampaignBoostActionSheet({
    super.key,
    required this.campaignId,
    required this.onBoost,
  });

  final String campaignId;
  final void Function(int days) onBoost;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Center(
              child: Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: AppColors.surfaceVariant,
                  borderRadius: BorderRadius.circular(AppRadius.pill),
                ),
              ),
            ),
            const SizedBox(height: AppSpacing.lg),
            const Text(
              'Kampanyayı Öne Çıkar',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: AppSpacing.xs),
            const Text(
              'Kampanyanızı öne çıkararak daha fazla kullanıcıya ulaşın.',
              style: TextStyle(fontSize: 13, color: AppColors.textSecondary),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: AppSpacing.lg),
            _BoostOption(
              label: '1 Gün',
              srvCost: 20,
              onTap: () {
                Navigator.pop(context);
                onBoost(1);
              },
            ),
            const SizedBox(height: AppSpacing.sm),
            _BoostOption(
              label: '3 Gün',
              srvCost: 50,
              onTap: () {
                Navigator.pop(context);
                onBoost(3);
              },
            ),
            const SizedBox(height: AppSpacing.sm),
            _BoostOption(
              label: '7 Gün',
              srvCost: 100,
              onTap: () {
                Navigator.pop(context);
                onBoost(7);
              },
            ),
            const SizedBox(height: AppSpacing.md),
            OutlinedButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('İptal'),
            ),
          ],
        ),
      ),
    );
  }
}

class _BoostOption extends StatelessWidget {
  const _BoostOption({
    required this.label,
    required this.srvCost,
    required this.onTap,
  });

  final String label;
  final int srvCost;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 56,
      child: ElevatedButton(
        onPressed: onTap,
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.surface,
          foregroundColor: AppColors.text,
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppRadius.md),
            side: const BorderSide(color: AppColors.border),
          ),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              label,
              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
            ),
            Row(
              children: [
                const Icon(
                  Icons.star_rounded,
                  size: 16,
                  color: AppColors.secondary,
                ),
                const SizedBox(width: 2),
                Text(
                  '$srvCost SRV',
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: AppColors.secondary,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// CampaignTermsSection
// ─────────────────────────────────────────────────────────────────────────────

class CampaignTermsSection extends StatefulWidget {
  const CampaignTermsSection({super.key, required this.terms});

  final String terms;

  @override
  State<CampaignTermsSection> createState() => _CampaignTermsSectionState();
}

class _CampaignTermsSectionState extends State<CampaignTermsSection> {
  bool _expanded = false;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: AppColors.surfaceVariant,
        borderRadius: BorderRadius.circular(AppRadius.md),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          InkWell(
            onTap: () => setState(() => _expanded = !_expanded),
            child: Row(
              children: [
                const Icon(
                  Icons.description_outlined,
                  size: 18,
                  color: AppColors.textSecondary,
                ),
                const SizedBox(width: AppSpacing.xs),
                const Expanded(
                  child: Text(
                    'Şartlar ve Koşullar',
                    style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
                  ),
                ),
                Icon(
                  _expanded ? Icons.expand_less : Icons.expand_more,
                  color: AppColors.textMuted,
                ),
              ],
            ),
          ),
          if (_expanded) ...[
            const SizedBox(height: AppSpacing.sm),
            Text(
              widget.terms,
              style: const TextStyle(
                fontSize: 13,
                color: AppColors.textSecondary,
                height: 1.5,
              ),
            ),
          ],
        ],
      ),
    );
  }
}
