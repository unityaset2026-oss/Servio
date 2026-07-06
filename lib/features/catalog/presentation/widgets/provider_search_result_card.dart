import 'package:flutter/material.dart';

import '../../../../core/localization/l10n_extensions.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_radius.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../shared/widgets/phone_call_tile.dart';
import '../../../reviews/presentation/widgets/rating_stars.dart';
import '../../domain/provider_search_result.dart';

class ProviderSearchResultCard extends StatelessWidget {
  const ProviderSearchResultCard({
    super.key,
    required this.result,
    this.onTap,
    this.favoriteIcon,
  });

  final ProviderSearchResult result;
  final VoidCallback? onTap;
  final Widget? favoriteIcon;

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.symmetric(
        horizontal: AppSpacing.md,
        vertical: 6,
      ),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppRadius.lg),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(AppRadius.lg),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.md),
          child: Row(
            children: [
              CircleAvatar(
                radius: 28,
                backgroundImage: result.avatarUrl != null
                    ? NetworkImage(result.avatarUrl!)
                    : null,
                child: result.avatarUrl == null
                    ? Text(
                        (result.fullName ?? 'U')[0].toUpperCase(),
                        style: const TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.w600,
                        ),
                      )
                    : null,
              ),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      result.fullName ?? context.l10n.unnamedProvider,
                      style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    if (result.isBoosted) ...[
                      const SizedBox(height: 2),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 6,
                          vertical: 1,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.warning.withValues(alpha: 0.1),
                          borderRadius: BorderRadius.circular(AppRadius.pill),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(
                              Icons.auto_awesome_rounded,
                              size: 10,
                              color: AppColors.warning,
                            ),
                            const SizedBox(width: 3),
                            Text(
                              context.l10n.featuredLabel,
                              style: const TextStyle(
                                fontSize: 10,
                                fontWeight: FontWeight.w700,
                                color: AppColors.warning,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                    if (result.title != null)
                      Text(
                        result.title!,
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: AppColors.textSecondary,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    const SizedBox(height: AppSpacing.xxs),
                    Row(
                      children: [
                        if (result.categoryName != null) ...[
                          _buildChip(context, result.categoryName!),
                          const SizedBox(width: AppSpacing.xs),
                        ],
                        if (result.city != null) ...[
                          Icon(
                            Icons.location_on_outlined,
                            size: 12,
                            color: AppColors.textMuted,
                          ),
                          const SizedBox(width: 2),
                          Text(
                            result.city!,
                            style: Theme.of(context).textTheme.bodySmall
                                ?.copyWith(
                                  color: AppColors.textMuted,
                                  fontSize: 11,
                                ),
                          ),
                        ],
                      ],
                    ),
                    const SizedBox(height: AppSpacing.xxs),
                    Row(
                      children: [
                        RatingStars(
                          rating: (result.avgRating ?? 0).round(),
                          size: 14,
                        ),
                        const SizedBox(width: AppSpacing.xxs),
                        Text(
                          '(${result.totalReviews ?? 0})',
                          style: Theme.of(context).textTheme.bodySmall,
                        ),
                        const SizedBox(width: AppSpacing.sm),
                        Icon(
                          Icons.work_outline,
                          size: 12,
                          color: AppColors.textMuted,
                        ),
                        const SizedBox(width: 2),
                        Text(
                          '${result.totalJobs ?? 0}',
                          style: Theme.of(context).textTheme.bodySmall,
                        ),
                      ],
                    ),
                    if (result.phone != null &&
                        result.phone!.trim().isNotEmpty) ...[
                      const SizedBox(height: AppSpacing.sm),
                      PhoneCallTile(
                        phone: result.phone,
                        label: context.l10n.providerPhone,
                        compact: true,
                      ),
                    ],
                  ],
                ),
              ),
              ?favoriteIcon,
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildChip(BuildContext context, String label) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
      decoration: BoxDecoration(
        color: AppColors.primary.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(AppRadius.xs),
      ),
      child: Text(
        label,
        style: const TextStyle(fontSize: 10, color: AppColors.primary),
      ),
    );
  }
}
