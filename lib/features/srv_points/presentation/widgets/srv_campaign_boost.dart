import 'package:flutter/material.dart';

import '../../../../core/localization/l10n_extensions.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_radius.dart';
import '../../../../core/theme/app_spacing.dart';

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
            Text(
              context.l10n.boostCampaignTitle,
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: AppSpacing.xs),
            Text(
              context.l10n.boostCampaignDesc,
              style: TextStyle(fontSize: 13, color: AppColors.textSecondary),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: AppSpacing.lg),
            _BoostOption(
              label: context.l10n.oneDay,
              srvCost: 20,
              onTap: () {
                Navigator.pop(context);
                onBoost(1);
              },
            ),
            const SizedBox(height: AppSpacing.sm),
            _BoostOption(
              label: context.l10n.threeDays,
              srvCost: 50,
              onTap: () {
                Navigator.pop(context);
                onBoost(3);
              },
            ),
            const SizedBox(height: AppSpacing.sm),
            _BoostOption(
              label: context.l10n.sevenDays,
              srvCost: 100,
              onTap: () {
                Navigator.pop(context);
                onBoost(7);
              },
            ),
            const SizedBox(height: AppSpacing.md),
            OutlinedButton(
              onPressed: () => Navigator.pop(context),
              child: Text(context.l10n.cancel),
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
