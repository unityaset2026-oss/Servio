import 'package:flutter/material.dart';

import '../../../../core/localization/l10n_extensions.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_radius.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../domain/provider_promotion.dart';
import '../../domain/provider_promotion_status.dart';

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
                child: Text(context.l10n.purchaseButton),
              ),
          ],
        ),
      ),
    );
  }
}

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
                Text(
                  context.l10n.boostActive,
                  style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
                ),
                const SizedBox(height: 2),
                Text(
                  _promotionLabel(promotion.promotionType, context.l10n),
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
                hoursLeft > 0 ? '$hoursLeft s' : context.l10n.timeExpired,
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                  color: hoursLeft > 0 ? AppColors.tertiary : AppColors.error,
                ),
              ),
              Text(
                context.l10n.remainingTime,
                style: TextStyle(fontSize: 11, color: AppColors.textMuted),
              ),
            ],
          ),
        ],
      ),
    );
  }

  String _promotionLabel(String type, AppLocalizations l10n) {
    return switch (type) {
      'featured' => l10n.featuredJobLabel,
      'campaign_boost' => l10n.featuredCampaignLabel,
      _ => type,
    };
  }
}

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
        _promotionLabel(promotion.promotionType, context.l10n),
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
              promotion.status.label(context.l10n),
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

  String _promotionLabel(String type, AppLocalizations l10n) {
    return switch (type) {
      'featured' => l10n.featuredJobLabel,
      'campaign_boost' => l10n.featuredCampaignLabel,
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
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.verified_rounded, size: 12, color: AppColors.secondary),
          const SizedBox(width: 2),
          Text(
            context.l10n.featuredProviderLabel,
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
