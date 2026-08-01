import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/localization/l10n_extensions.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../favorites/presentation/widgets/favorite_toggle_button.dart';
import '../../../reviews/presentation/widgets/rating_stars.dart';
import '../controllers/profile_view_providers.dart';
import '../widgets/public_provider_hero.dart';
import '../widgets/public_provider_stats.dart';
import '../widgets/public_provider_info.dart';
import '../widgets/public_provider_portfolio.dart';
import '../widgets/public_provider_description.dart';
import '../widgets/public_provider_reviews.dart';
import '../widgets/public_provider_contact.dart';

class PublicProviderProfileScreen extends ConsumerWidget {
  const PublicProviderProfileScreen({super.key, required this.providerId});

  final String providerId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final async = ref.watch(publicProviderProfileProvider(providerId));

    return Scaffold(
      appBar: AppBar(
        title: Text(context.l10n.providerProfile),
        actions: [FavoriteToggleButton(providerId: providerId)],
      ),
      body: async.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (_, _) => Center(child: Text(context.l10n.profileLoadFailed)),
        data: (data) {
          if (data.profile == null) {
            return Center(child: Text(context.l10n.providerNotFound));
          }
          return _ProfileContent(data: data, providerId: providerId);
        },
      ),
    );
  }
}

String _getInitials(String fullName) {
  final parts = fullName.trim().split(' ');
  if (parts.isEmpty) return '?';
  final first = parts.first.isNotEmpty ? parts.first[0].toUpperCase() : '';
  final last = parts.length > 1 && parts.last.isNotEmpty
      ? parts.last[0].toUpperCase()
      : '';
  return '$first$last';
}

class _ProfileContent extends ConsumerWidget {
  const _ProfileContent({required this.data, required this.providerId});

  final PublicProviderProfileState data;
  final String providerId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final profile = data.profile!;
    final l10n = context.l10n;
    final initials = _getInitials(data.fullName ?? 'P');
    final itemsByCol = data.itemsByCollection;

    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          PublicProviderHero(
            initials: initials,
            name: data.fullName ?? l10n.unnamed,
            title: profile.title,
            avatarUrl: data.avatarUrl,
            verificationStatus: profile.verificationStatus,
            isAvailable: profile.isAvailable,
          ),
          const SizedBox(height: AppSpacing.lg),
          PublicProviderStats(profile: profile),
          if (profile.avgRating > 0) ...[
            const SizedBox(height: AppSpacing.lg),
            Center(
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  RatingStars(rating: profile.avgRating.round(), size: 18),
                  const SizedBox(width: AppSpacing.xs),
                  Text(
                    '${profile.avgRating.toStringAsFixed(1)} (${l10n.reviewCount(profile.totalReviews)})',
                    style: const TextStyle(
                      fontSize: 13,
                      color: AppColors.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
          ],
          const SizedBox(height: AppSpacing.lg),
          PublicProviderInfo(
            categoryName: data.categoryName,
            phone: data.phone,
            experienceYears: profile.experienceYears,
            city: data.city,
            district: data.district,
            workingDistricts: profile.workingDistricts,
            emergencyService: profile.emergencyService,
            emergencyRadiusKm: profile.emergencyRadiusKm,
          ),
          if (data.collections.isNotEmpty &&
              data.portfolioItems.isNotEmpty) ...[
            const SizedBox(height: AppSpacing.lg),
            PublicProviderPortfolio(
              collections: data.collections,
              itemsByCollection: itemsByCol,
            ),
          ],
          if (profile.description != null &&
              profile.description!.trim().isNotEmpty) ...[
            const SizedBox(height: AppSpacing.lg),
            PublicProviderDescription(description: profile.description!),
          ],
          const SizedBox(height: AppSpacing.lg),
          PublicProviderReviews(reviews: data.reviews),
          const SizedBox(height: AppSpacing.xl),
          PublicProviderContact(
            providerId: providerId,
            profileId: profile.profileId,
            phone: data.phone,
          ),
          const SizedBox(height: AppSpacing.xl),
        ],
      ),
    );
  }
}
