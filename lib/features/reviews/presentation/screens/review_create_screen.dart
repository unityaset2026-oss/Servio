import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/localization/l10n_extensions.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../domain/review.dart';
import '../controllers/review_providers.dart';
import '../widgets/review_form.dart';

class ReviewCreateScreen extends ConsumerWidget {
  const ReviewCreateScreen({
    super.key,
    required this.jobId,
    required this.reviewerId,
    required this.revieweeId,
    required this.targetType,
    required this.revieweeName,
    this.providerId,
    this.appointmentId,
  });

  final String jobId;
  final String reviewerId;
  final String revieweeId;
  final ReviewTargetType targetType;
  final String revieweeName;
  final String? providerId;
  final String? appointmentId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final canReviewAsync = ref.watch(
      canReviewProvider((
        jobId: jobId,
        userId: reviewerId,
        targetType: targetType,
      )),
    );

    return Scaffold(
      appBar: AppBar(title: Text(_title(context))),
      body: canReviewAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (_, _) => Center(child: Text(context.l10n.couldNotCheck)),
        data: (canReview) {
          if (!canReview) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(AppSpacing.xl),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(
                      Icons.info_outline_rounded,
                      size: 48,
                      color: AppColors.textMuted,
                    ),
                    const SizedBox(height: AppSpacing.md),
                    Text(
                      context.l10n.alreadyReviewed,
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        fontSize: 16,
                        color: AppColors.textSecondary,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.lg),
                    OutlinedButton(
                      onPressed: () => context.pop(),
                      child: Text(context.l10n.goBack),
                    ),
                  ],
                ),
              ),
            );
          }

          return SingleChildScrollView(
            padding: const EdgeInsets.all(AppSpacing.lg),
            child: ReviewForm(
              jobId: jobId,
              reviewerId: reviewerId,
              revieweeId: revieweeId,
              targetType: targetType,
              providerId: providerId,
              appointmentId: appointmentId,
              revieweeName: revieweeName,
            ),
          );
        },
      ),
    );
  }

  String _title(BuildContext context) {
    return switch (targetType) {
      ReviewTargetType.provider => context.l10n.reviewProvider,
      ReviewTargetType.customer => context.l10n.reviewCustomer,
    };
  }
}
