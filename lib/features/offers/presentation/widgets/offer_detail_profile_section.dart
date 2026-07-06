import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/constants/route_paths.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/localization/l10n_extensions.dart';
import '../../../../shared/widgets/app_cached_image.dart';
import '../../../../shared/widgets/phone_call_tile.dart';
import '../../../jobs/domain/job.dart';
import '../../../jobs/presentation/controllers/post_acceptance_controller.dart';
import '../../../jobs/presentation/widgets/job_detail_section.dart';
import '../../../profile/domain/profile.dart';
import '../../../profile/domain/profile_stats.dart';
import '../../../profile/domain/provider_profile.dart';
import '../../../profile/presentation/controllers/profile_view_providers.dart';
import '../../../profile/presentation/widgets/profile_tab_helpers.dart';
import '../../../reviews/domain/review.dart';
import '../../../reviews/presentation/controllers/review_providers.dart';
import '../../../reviews/presentation/widgets/review_list_item.dart';
import '../../domain/offer.dart';
import '../../domain/offer_status.dart';
import 'offer_detail_section_loading.dart';

class OfferDetailProfileSection extends ConsumerWidget {
  const OfferDetailProfileSection({
    super.key,
    required this.offer,
    required this.jobAsync,
    required this.postAcceptanceState,
    required this.providerProfileByIdAsync,
    required this.isUserProvider,
  });

  final Offer offer;
  final AsyncValue<Job?> jobAsync;
  final PostAcceptanceState? postAcceptanceState;
  final AsyncValue<dynamic>? providerProfileByIdAsync;
  final bool isUserProvider;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (isUserProvider) {
      // Logic for Provider: Show Customer Info
      final customerProfile = offer.customerProfile;
      if (customerProfile != null) {
        final customerView = ref.watch(profileViewProvider(customerProfile.id));
        final customerReviews = ref.watch(
          revieweeReviewsProvider((
            revieweeId: customerProfile.id,
            targetType: ReviewTargetType.customer,
          )),
        );
        return GestureDetector(
          onTap: () => context.push(
            RoutePaths.customerPublicProfile,
            extra: customerProfile.id,
          ),
          child: _buildProfileSection(
            context,
            title: context.l10n.customer,
            icon: Icons.account_circle_outlined,
            profile: customerView.valueOrNull?.profile ?? customerProfile,
            phone: offer.status == OfferStatus.accepted
                ? (customerView.valueOrNull?.profile ?? customerProfile).phone
                : null,
            customerStats: customerView.valueOrNull?.customerStats,
            customerReviews: customerReviews,
          ),
        );
      }

      final customerId =
          jobAsync.valueOrNull?.customerId ??
          postAcceptanceState?.appointment?.customerId;

      if (customerId == null) {
        if (jobAsync.isLoading || (postAcceptanceState?.isLoading ?? false)) {
          return const OfferDetailSectionLoading();
        }
        return JobDetailSection(
          icon: Icons.person_off_rounded,
          title: context.l10n.customer,
          children: [
            Text(
              context.l10n.customerInfoNotLoaded,
              style: TextStyle(color: AppColors.textMuted, fontSize: 14),
            ),
          ],
        );
      }

      final customerProfileAsync = ref.watch(profileViewProvider(customerId));
      return customerProfileAsync.when(
        data: (view) => GestureDetector(
          onTap: () =>
              context.push(RoutePaths.customerPublicProfile, extra: customerId),
          child: _buildProfileSection(
            context,
            title: context.l10n.customer,
            icon: Icons.account_circle_outlined,
            profile: view.profile,
            phone: offer.status == OfferStatus.accepted
                ? view.profile?.phone
                : null,
            customerStats: view.customerStats,
            customerReviews: ref.watch(
              revieweeReviewsProvider((
                revieweeId: customerId,
                targetType: ReviewTargetType.customer,
              )),
            ),
          ),
        ),
        loading: () => const OfferDetailSectionLoading(),
        error: (err, _) => JobDetailSection(
          icon: Icons.error_outline_rounded,
          title: context.l10n.customer,
          children: [
            Text(
              context.l10n.profileLoadFailedWithError(err.toString()),
              style: const TextStyle(color: AppColors.error, fontSize: 12),
            ),
          ],
        ),
      );
    } else {
      // Logic for Customer: Show Provider Info
      return providerProfileByIdAsync?.when(
            data: (providerProfile) {
              if (providerProfile == null) return const SizedBox.shrink();
              final profileView = ref.watch(
                profileViewProvider(providerProfile.profileId),
              );
              return profileView.when(
                data: (view) => GestureDetector(
                  onTap: () => context.push(
                    RoutePaths.providerPublicProfile,
                    extra: providerProfile.id,
                  ),
                  child: _buildProfileSection(
                    context,
                    title: context.l10n.providerFallback,
                    icon: Icons.person_outline_rounded,
                    profile: view.profile,
                    phone: view.profile?.phone,
                    providerProfile: view.providerProfile,
                  ),
                ),
                loading: () => const OfferDetailSectionLoading(),
                error: (_, _) => const SizedBox.shrink(),
              );
            },
            loading: () => const OfferDetailSectionLoading(),
            error: (_, _) => const SizedBox.shrink(),
          ) ??
          const SizedBox.shrink();
    }
  }

  Widget _buildProfileSection(
    BuildContext context, {
    required String title,
    required IconData icon,
    required Profile? profile,
    String? phone,
    ProviderProfile? providerProfile,
    ProfileStats? customerStats,
    AsyncValue<List<Review>>? customerReviews,
  }) {
    if (profile == null) {
      return JobDetailSection(
        icon: icon,
        title: title,
        children: [
          Text(
            context.l10n.profileInfoNotFound,
            style: TextStyle(
              color: AppColors.textMuted,
              fontSize: 14,
              fontStyle: FontStyle.italic,
            ),
          ),
        ],
      );
    }

    return JobDetailSection(
      icon: icon,
      title: title,
      children: [
        Row(
          children: [
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: AppColors.primary.withValues(alpha: 0.1),
                shape: BoxShape.circle,
              ),
              child: profile.avatarUrl != null
                  ? AppCachedImage(
                      imageUrl: profile.avatarUrl,
                      width: 40,
                      height: 40,
                      borderRadius: BorderRadius.circular(20),
                      fit: BoxFit.cover,
                    )
                  : Center(
                      child: Text(
                        getInitials(profile.fullName),
                        style: const TextStyle(
                          color: AppColors.primary,
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
            ),
            const SizedBox(width: AppSpacing.md),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    profile.fullName,
                    style: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                      color: AppColors.text,
                    ),
                  ),
                  if (profile.city != null)
                    Text(
                      '${profile.city}${profile.district != null ? ' / ${profile.district}' : ''}',
                      style: const TextStyle(
                        fontSize: 13,
                        color: AppColors.textMuted,
                      ),
                    ),
                ],
              ),
            ),
            if (providerProfile != null) ...[
              const Icon(Icons.star_rounded, color: Colors.orange, size: 18),
              const SizedBox(width: 4),
              Text(
                providerProfile.avgRating.toStringAsFixed(1),
                style: const TextStyle(
                  fontWeight: FontWeight.w600,
                  fontSize: 14,
                ),
              ),
            ] else if (customerStats != null) ...[
              const Icon(Icons.star_rounded, color: Colors.orange, size: 18),
              const SizedBox(width: 4),
              Text(
                customerStats.totalReviews > 0
                    ? '${customerStats.avgRating.toStringAsFixed(1)} (${customerStats.totalReviews})'
                    : context.l10n.newBadge,
                style: const TextStyle(
                  fontWeight: FontWeight.w600,
                  fontSize: 14,
                ),
              ),
            ],
          ],
        ),
        if (phone != null && phone.trim().isNotEmpty) ...[
          const SizedBox(height: AppSpacing.md),
          PhoneCallTile(
            phone: phone,
            label: providerProfile != null
                ? context.l10n.providerPhone
                : context.l10n.customerPhone,
          ),
        ],
        if (customerReviews != null) ...[
          const SizedBox(height: AppSpacing.md),
          customerReviews.when(
            data: (reviews) {
              final visible = reviews.take(3).toList();
              if (visible.isEmpty) {
                return Text(
                  context.l10n.noCustomerReviews,
                  style: TextStyle(fontSize: 13, color: AppColors.textMuted),
                );
              }
              return Column(
                children: [
                  for (final review in visible) ...[
                    ReviewListItem(
                      reviewerName: context.l10n.providerFallback,
                      rating: review.rating,
                      comment: review.comment,
                      createdAt: review.createdAt,
                    ),
                    if (review != visible.last)
                      const SizedBox(height: AppSpacing.sm),
                  ],
                ],
              );
            },
            loading: () => const Padding(
              padding: EdgeInsets.symmetric(vertical: AppSpacing.sm),
              child: LinearProgressIndicator(minHeight: 2),
            ),
            error: (_, _) => Text(
              context.l10n.customerReviewsFailed,
              style: TextStyle(fontSize: 13, color: AppColors.error),
            ),
          ),
        ],
      ],
    );
  }
}
