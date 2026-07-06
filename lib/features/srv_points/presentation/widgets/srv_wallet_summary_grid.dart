import 'package:flutter/material.dart';

import '../../../../core/localization/l10n_extensions.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_radius.dart';
import '../../../../core/theme/app_spacing.dart';

class SummaryItem {
  const SummaryItem({
    required this.label,
    required this.value,
  });

  final String label;
  final int value;
}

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
    final spentTitle = spentLabel ?? context.l10n.walletSummarySpent;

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
                  label: context.l10n.walletSummaryTotal,
                  value: '$totalPoints',
                  color: AppColors.primary,
                ),
                _SummaryTile(
                  icon: Icons.check_circle_outline_rounded,
                  label: context.l10n.walletSummaryAvailable,
                  value: '$availablePoints',
                  color: AppColors.tertiary,
                ),
                _SummaryTile(
                  icon: Icons.hourglass_empty_rounded,
                  label: context.l10n.walletSummaryPending,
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
