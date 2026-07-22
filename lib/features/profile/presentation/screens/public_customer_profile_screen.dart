import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/localization/l10n_extensions.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_radius.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../shared/widgets/app_cached_image.dart';
import '../../../reviews/domain/review.dart';
import '../../../reviews/presentation/controllers/review_providers.dart';
import '../../../reviews/presentation/widgets/rating_stars.dart';
import '../../../reviews/presentation/widgets/review_list_item.dart';
import '../controllers/profile_view_providers.dart';
import '../widgets/profile_tab_helpers.dart';

class PublicCustomerProfileScreen extends ConsumerWidget {
  const PublicCustomerProfileScreen({super.key, required this.customerId});

  final String customerId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final profileAsync = ref.watch(profileViewProvider(customerId));
    final reviewsAsync = ref.watch(
      revieweeReviewsProvider((
        revieweeId: customerId,
        targetType: ReviewTargetType.customer,
      )),
    );

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: Text(context.l10n.customerProfileTitle),
        backgroundColor: AppColors.background,
        foregroundColor: AppColors.text,
        titleTextStyle: const TextStyle(
          color: AppColors.text,
          fontSize: 18,
          fontWeight: FontWeight.w800,
          height: 1.25,
        ),
        iconTheme: const IconThemeData(color: AppColors.text),
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0.5,
      ),
      body: profileAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (_, _) => Center(child: Text(context.l10n.profileLoadFailed)),
        data: (view) {
          final profile = view.profile;
          if (profile == null) {
            return Center(child: Text(context.l10n.profileInfoNotFound));
          }

          final stats = view.customerStats;
          return RefreshIndicator(
            onRefresh: () async {
              ref.invalidate(profileViewProvider(customerId));
              ref.invalidate(
                revieweeReviewsProvider((
                  revieweeId: customerId,
                  targetType: ReviewTargetType.customer,
                )),
              );
            },
            child: ListView(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.lg,
                AppSpacing.md,
                AppSpacing.lg,
                AppSpacing.xxl,
              ),
              children: [
                _Header(
                  fullName: profile.fullName,
                  avatarUrl: profile.avatarUrl,
                  location: _location(profile.city, profile.district),
                  rating: stats.avgRating,
                  reviewCount: stats.totalReviews,
                ),
                const SizedBox(height: AppSpacing.lg),
                _StatsGrid(
                  totalJobs: stats.totalJobs,
                  completedJobs: stats.completedJobs,
                  activeJobs: stats.activeJobs,
                ),
                const SizedBox(height: AppSpacing.lg),
                _ReviewsSection(reviewsAsync: reviewsAsync),
              ],
            ),
          );
        },
      ),
    );
  }

  String? _location(String? city, String? district) {
    if (city == null && district == null) return null;
    if (city == null) return district;
    if (district == null) return city;
    return '$city / $district';
  }
}

class _Header extends StatelessWidget {
  const _Header({
    required this.fullName,
    required this.avatarUrl,
    required this.location,
    required this.rating,
    required this.reviewCount,
  });

  final String fullName;
  final String? avatarUrl;
  final String? location;
  final double rating;
  final int reviewCount;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.lg),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppRadius.lg),
        border: Border.all(color: AppColors.border.withValues(alpha: 0.55)),
      ),
      child: Column(
        children: [
          Container(
            width: 86,
            height: 86,
            decoration: BoxDecoration(
              color: AppColors.primary.withValues(alpha: 0.08),
              shape: BoxShape.circle,
            ),
            clipBehavior: Clip.antiAlias,
            child: avatarUrl != null
                ? AppCachedImage(
                    imageUrl: avatarUrl!,
                    fit: BoxFit.cover,
                    isCircular: true,
                  )
                : Center(
                    child: Text(
                      getInitials(fullName),
                      style: const TextStyle(
                        fontSize: 28,
                        fontWeight: FontWeight.w800,
                        color: AppColors.primary,
                      ),
                    ),
                  ),
          ),
          const SizedBox(height: AppSpacing.md),
          Text(
            fullName,
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.w800,
              color: AppColors.text,
            ),
          ),
          if (location != null) ...[
            const SizedBox(height: AppSpacing.xs),
            Text(
              location!,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w500,
                color: AppColors.textMuted,
              ),
            ),
          ],
          const SizedBox(height: AppSpacing.md),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              RatingStars(rating: rating.round(), size: 18),
              const SizedBox(width: AppSpacing.xs),
              Text(
                reviewCount > 0
                    ? '${rating.toStringAsFixed(1)} (${context.l10n.reviewCount(reviewCount)})'
                    : context.l10n.noneYet,
                style: const TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                  color: AppColors.textSecondary,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _StatsGrid extends StatelessWidget {
  const _StatsGrid({
    required this.totalJobs,
    required this.completedJobs,
    required this.activeJobs,
  });

  final int totalJobs;
  final int completedJobs;
  final int activeJobs;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: _StatTile(
            icon: Icons.receipt_long_rounded,
            value: '$totalJobs',
            label: context.l10n.requests,
            color: AppColors.primary,
          ),
        ),
        const SizedBox(width: AppSpacing.sm),
        Expanded(
          child: _StatTile(
            icon: Icons.check_circle_rounded,
            value: '$completedJobs',
            label: context.l10n.completed,
            color: AppColors.tertiary,
          ),
        ),
        const SizedBox(width: AppSpacing.sm),
        Expanded(
          child: _StatTile(
            icon: Icons.pending_actions_rounded,
            value: '$activeJobs',
            label: context.l10n.active,
            color: AppColors.warning,
          ),
        ),
      ],
    );
  }
}

class _StatTile extends StatelessWidget {
  const _StatTile({
    required this.icon,
    required this.value,
    required this.label,
    required this.color,
  });

  final IconData icon;
  final String value;
  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppRadius.md),
        border: Border.all(color: AppColors.border.withValues(alpha: 0.55)),
      ),
      child: Column(
        children: [
          Icon(icon, color: color, size: 22),
          const SizedBox(height: AppSpacing.xs),
          Text(
            value,
            style: const TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.w800,
              color: AppColors.text,
            ),
          ),
          Text(
            label,
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: AppColors.textMuted,
            ),
          ),
        ],
      ),
    );
  }
}

class _ReviewsSection extends StatelessWidget {
  const _ReviewsSection({required this.reviewsAsync});

  final AsyncValue<List<Review>> reviewsAsync;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.lg),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppRadius.lg),
        border: Border.all(color: AppColors.border.withValues(alpha: 0.55)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(
                Icons.rate_review_rounded,
                color: AppColors.primary,
                size: 20,
              ),
              const SizedBox(width: AppSpacing.xs),
              Text(
                context.l10n.review,
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w800,
                  color: AppColors.text,
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.md),
          reviewsAsync.when(
            loading: () => const LinearProgressIndicator(minHeight: 2),
            error: (_, _) => Text(
              context.l10n.customerReviewsFailed,
              style: const TextStyle(fontSize: 13, color: AppColors.error),
            ),
            data: (reviews) {
              if (reviews.isEmpty) {
                return Text(
                  context.l10n.noCustomerReviews,
                  style: const TextStyle(
                    fontSize: 13,
                    color: AppColors.textMuted,
                  ),
                );
              }
              return Column(
                children: [
                  for (final review in reviews) ...[
                    ReviewListItem(
                      reviewerName: context.l10n.providerFallback,
                      rating: review.rating,
                      comment: review.comment,
                      createdAt: review.createdAt,
                    ),
                    if (review != reviews.last) const Divider(height: 20),
                  ],
                ],
              );
            },
          ),
        ],
      ),
    );
  }
}
