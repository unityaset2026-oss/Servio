import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/localization/l10n_extensions.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_radius.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../profile/presentation/controllers/profile_view_providers.dart';
import '../../../reviews/presentation/widgets/rating_stars.dart';

class FavoriteProviderCard extends ConsumerWidget {
  const FavoriteProviderCard({
    super.key,
    required this.providerId,
    this.onTap,
    this.onRemove,
  });

  final String providerId;
  final VoidCallback? onTap;
  final VoidCallback? onRemove;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final profileAsync = ref.watch(providerProfileByIdProvider(providerId));

    return Card(
      margin: const EdgeInsets.only(bottom: AppSpacing.sm),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppRadius.lg),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(AppRadius.lg),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.md),
          child: profileAsync.when(
            loading: () => const SizedBox(
              height: 60,
              child: Center(child: CircularProgressIndicator(strokeWidth: 2)),
            ),
            error: (_, _) => Text(context.l10n.loadingFailed),
            data: (profile) {
              if (profile == null) {
                return Text(context.l10n.providerNotFoundShort);
              }
              return Row(
                children: [
                  CircleAvatar(
                    radius: 24,
                    child: Text(
                      profile.title.isNotEmpty
                          ? profile.title[0].toUpperCase()
                          : 'P',
                      style: const TextStyle(fontWeight: FontWeight.w600),
                    ),
                  ),
                  const SizedBox(width: AppSpacing.md),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          profile.title,
                          style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Row(
                          children: [
                            RatingStars(
                              rating: profile.avgRating.round(),
                              size: 14,
                            ),
                            const SizedBox(width: AppSpacing.xxs),
                            Text(
                              '(${profile.totalReviews})',
                              style: Theme.of(context).textTheme.bodySmall,
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    onPressed: onRemove,
                    icon: const Icon(
                      Icons.favorite_rounded,
                      color: AppColors.error,
                    ),
                    tooltip: context.l10n.removeFromFavorites,
                  ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}
