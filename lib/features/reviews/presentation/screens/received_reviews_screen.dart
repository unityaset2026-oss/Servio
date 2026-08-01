import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_radius.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../domain/review.dart';
import '../controllers/review_providers.dart';
import '../widgets/rating_stars.dart';
import '../widgets/review_list_item.dart';

class ReceivedReviewsScreen extends ConsumerWidget {
  const ReceivedReviewsScreen({
    super.key,
    required this.revieweeId,
    required this.targetType,
  });

  final String revieweeId;
  final ReviewTargetType targetType;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final params = (revieweeId: revieweeId, targetType: targetType);
    final reviewsAsync = ref.watch(revieweeReviewsProvider(params));

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Değerlendirmelerim'),
        backgroundColor: AppColors.background,
        foregroundColor: AppColors.text,
        iconTheme: const IconThemeData(color: AppColors.text),
        titleTextStyle: const TextStyle(
          color: AppColors.text,
          fontSize: 18,
          fontWeight: FontWeight.w800,
          height: 1.25,
        ),
        surfaceTintColor: Colors.transparent,
        elevation: 0,
      ),
      body: RefreshIndicator(
        onRefresh: () async => ref.refresh(revieweeReviewsProvider(params)),
        child: reviewsAsync.when(
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (_, _) => const _ReviewsMessage(
            icon: Icons.error_outline_rounded,
            title: 'Değerlendirmeler alınamadı',
            message: 'Lütfen bağlantını kontrol edip tekrar dene.',
          ),
          data: (reviews) {
            if (reviews.isEmpty) {
              return const _ReviewsMessage(
                icon: Icons.rate_review_outlined,
                title: 'Henüz değerlendirme yok',
                message:
                    'Tamamlanan işler sonrası yapılan yorumlar burada görünür.',
              );
            }

            final average =
                reviews.fold<int>(0, (sum, review) => sum + review.rating) /
                reviews.length;

            return ListView.separated(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.lg,
                AppSpacing.md,
                AppSpacing.lg,
                AppSpacing.xxl,
              ),
              itemCount: reviews.length + 1,
              separatorBuilder: (_, index) => index == 0
                  ? const SizedBox(height: AppSpacing.md)
                  : const Divider(height: 1),
              itemBuilder: (context, index) {
                if (index == 0) {
                  return _ReviewsSummary(
                    average: average,
                    reviewCount: reviews.length,
                  );
                }

                final review = reviews[index - 1];
                return Container(
                  color: AppColors.surface,
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.md,
                  ),
                  child: ReviewListItem(
                    reviewerName: _fallbackReviewerName(targetType),
                    rating: review.rating,
                    comment: review.comment,
                    createdAt: review.createdAt,
                  ),
                );
              },
            );
          },
        ),
      ),
    );
  }

  String _fallbackReviewerName(ReviewTargetType type) {
    return switch (type) {
      ReviewTargetType.provider => 'Kullanıcı',
      ReviewTargetType.customer => 'Hizmet veren',
    };
  }
}

class _ReviewsSummary extends StatelessWidget {
  const _ReviewsSummary({required this.average, required this.reviewCount});

  final double average;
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
      child: Row(
        children: [
          Container(
            width: 52,
            height: 52,
            decoration: BoxDecoration(
              color: AppColors.warning.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(AppRadius.md),
            ),
            child: const Icon(
              Icons.star_rounded,
              color: AppColors.warning,
              size: 30,
            ),
          ),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  average.toStringAsFixed(1),
                  style: const TextStyle(
                    fontSize: 28,
                    fontWeight: FontWeight.w800,
                    color: AppColors.text,
                    height: 1,
                  ),
                ),
                const SizedBox(height: AppSpacing.xs),
                RatingStars(rating: average.round(), size: 18),
              ],
            ),
          ),
          Text(
            '$reviewCount yorum',
            style: const TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w700,
              color: AppColors.textSecondary,
            ),
          ),
        ],
      ),
    );
  }
}

class _ReviewsMessage extends StatelessWidget {
  const _ReviewsMessage({
    required this.icon,
    required this.title,
    required this.message,
  });

  final IconData icon;
  final String title;
  final String message;

  @override
  Widget build(BuildContext context) {
    return ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.all(AppSpacing.xl),
      children: [
        const SizedBox(height: AppSpacing.xxl),
        Icon(icon, size: 48, color: AppColors.textMuted),
        const SizedBox(height: AppSpacing.md),
        Text(
          title,
          textAlign: TextAlign.center,
          style: const TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w800,
            color: AppColors.text,
          ),
        ),
        const SizedBox(height: AppSpacing.xs),
        Text(
          message,
          textAlign: TextAlign.center,
          style: const TextStyle(fontSize: 14, color: AppColors.textSecondary),
        ),
      ],
    );
  }
}
