import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../../../core/localization/l10n_extensions.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_radius.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../domain/provider_promotion.dart';
import '../../domain/provider_promotion_status.dart';
import '../controllers/srv_providers.dart';

class ProviderPromotionHistoryScreen extends ConsumerWidget {
  const ProviderPromotionHistoryScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final activeAsync = ref.watch(activePromotionProvider);
    final historyAsync = ref.watch(promotionHistoryProvider);

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: Text(context.l10n.promotionHistoryTitle),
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
      ),
      body: SafeArea(
        child: historyAsync.when(
          data: (history) {
            final active = activeAsync.valueOrNull;

            if ((history.isEmpty) &&
                (active == null ||
                    active.status != ProviderPromotionStatus.active)) {
              return _buildEmpty();
            }

            return ListView(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.md,
                AppSpacing.sm,
                AppSpacing.md,
                AppSpacing.xxl,
              ),
              children: [
                if (active != null &&
                    active.status == ProviderPromotionStatus.active)
                  _ActivePromotionStatusCard(promotion: active),
                if (active != null &&
                    active.status == ProviderPromotionStatus.active)
                  const SizedBox(height: AppSpacing.md),
                if (active != null &&
                    active.status == ProviderPromotionStatus.active &&
                    history.isNotEmpty)
                  Padding(
                    padding: const EdgeInsets.only(
                      left: AppSpacing.xxs,
                      bottom: AppSpacing.sm,
                    ),
                    child: const Text(
                      'Geçmiş',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w700,
                        color: AppColors.text,
                      ),
                    ),
                  ),
                ...history
                    .where(
                        (p) => p.status != ProviderPromotionStatus.active)
                    .map(
                      (promo) => Padding(
                        padding:
                            const EdgeInsets.only(bottom: AppSpacing.sm),
                        child: _PromotionHistoryTile(
                            promotion: promo),
                      ),
                    ),
                if (history
                    .where(
                        (p) => p.status != ProviderPromotionStatus.active)
                    .isEmpty)
                  const Padding(
                    padding: EdgeInsets.symmetric(
                        vertical: AppSpacing.xl),
                    child: Center(
                      child: Text(
                        'Geçmiş öne çıkarma bulunmuyor.',
                        style: TextStyle(color: AppColors.textMuted),
                      ),
                    ),
                  ),
              ],
            );
          },
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (err, _) => Center(
            child: Padding(
              padding: const EdgeInsets.all(AppSpacing.xl),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.error_outline_rounded,
                      size: 48, color: AppColors.error),
                  const SizedBox(height: AppSpacing.md),
                  Text(err.toString(),
                      textAlign: TextAlign.center,
                      style: const TextStyle(color: AppColors.error)),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildEmpty() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.xl),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 80,
              height: 80,
              decoration: BoxDecoration(
                color: AppColors.secondary.withValues(alpha: 0.1),
                shape: BoxShape.circle,
              ),
              child: Icon(Icons.trending_up_rounded,
                  size: 40,
                  color: AppColors.secondary.withValues(alpha: 0.6)),
            ),
            const SizedBox(height: AppSpacing.lg),
            const Text(
              'Henüz öne çıkarma yok',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.w700,
                color: AppColors.text,
              ),
            ),
            const SizedBox(height: AppSpacing.xs),
            const Text(
              'SRV puanlarınızla profilinizi öne çıkarın, daha fazla müşteriye ulaşın.',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 15,
                color: AppColors.textSecondary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ActivePromotionStatusCard extends StatelessWidget {
  const _ActivePromotionStatusCard({required this.promotion});

  final ProviderPromotion promotion;

  @override
  Widget build(BuildContext context) {
    final remaining = promotion.endTime.difference(DateTime.now());
    final totalHours = remaining.inHours;
    final days = remaining.inDays;
    final hours = totalHours % 24;

    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            AppColors.secondary.withValues(alpha: 0.08),
            AppColors.secondary.withValues(alpha: 0.02),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(AppRadius.lg),
        border:
            Border.all(color: AppColors.secondary.withValues(alpha: 0.3)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 32,
                height: 32,
                decoration: BoxDecoration(
                  color: AppColors.secondary.withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(AppRadius.xs),
                ),
                child: const Icon(Icons.auto_awesome_rounded,
                    size: 18, color: AppColors.secondary),
              ),
              const SizedBox(width: AppSpacing.sm),
              const Expanded(
                child: Text(
                  'Aktif Öne Çıkarma',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                    color: AppColors.text,
                  ),
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.sm,
                  vertical: AppSpacing.xxs,
                ),
                decoration: BoxDecoration(
                  color: AppColors.success.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(AppRadius.pill),
                ),
                child: const Text(
                  'Aktif',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: AppColors.success,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.sm),
          Row(
            children: [
              const Icon(Icons.timer_outlined,
                  size: 18, color: AppColors.textSecondary),
              const SizedBox(width: AppSpacing.xxs),
              Text(
                days > 0
                    ? '$days gün $hours saat kaldı'
                    : '$hours saat kaldı',
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: AppColors.text,
                ),
              ),
              const Spacer(),
              Text(
                '${promotion.pointsSpent} SRV',
                style: const TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                  color: AppColors.textSecondary,
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.xs),
          Row(
            children: [
              const Icon(Icons.calendar_today_outlined,
                  size: 14, color: AppColors.textMuted),
              const SizedBox(width: AppSpacing.xxs),
              Text(
                '${DateFormat('d MMM yyyy', 'tr').format(promotion.startTime)} - ${DateFormat('d MMM yyyy', 'tr').format(promotion.endTime)}',
                style: const TextStyle(
                  fontSize: 12,
                  color: AppColors.textMuted,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _PromotionHistoryTile extends StatelessWidget {
  const _PromotionHistoryTile({required this.promotion});

  final ProviderPromotion promotion;

  Color get _statusColor {
    return switch (promotion.status) {
      ProviderPromotionStatus.active => AppColors.success,
      ProviderPromotionStatus.expired => AppColors.textMuted,
      ProviderPromotionStatus.cancelled => AppColors.error,
      ProviderPromotionStatus.underReview => AppColors.warning,
    };
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppRadius.lg),
        border: Border.all(color: AppColors.border.withValues(alpha: 0.7)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                promotion.promotionType == 'profile_boost'
                    ? 'Profil Öne Çıkarma'
                    : promotion.promotionType,
                style: const TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w600,
                  color: AppColors.text,
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.sm,
                  vertical: AppSpacing.xxs,
                ),
                decoration: BoxDecoration(
                  color: _statusColor.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(AppRadius.pill),
                ),
                child: Text(
                  promotion.status.label(context.l10n),
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: _statusColor,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.sm),
          Row(
            children: [
              const Icon(Icons.calendar_today_outlined,
                  size: 14, color: AppColors.textMuted),
              const SizedBox(width: AppSpacing.xxs),
              Text(
                DateFormat('d MMM yyyy', 'tr')
                    .format(promotion.startTime),
                style: const TextStyle(
                  fontSize: 12,
                  color: AppColors.textMuted,
                ),
              ),
              const SizedBox(width: AppSpacing.md),
              const Icon(Icons.monetization_on_outlined,
                  size: 14, color: AppColors.textMuted),
              const SizedBox(width: AppSpacing.xxs),
              Text(
                '${promotion.pointsSpent} SRV',
                style: const TextStyle(
                  fontSize: 12,
                  color: AppColors.textMuted,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
