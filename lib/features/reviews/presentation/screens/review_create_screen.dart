import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../controllers/review_providers.dart';
import '../widgets/review_form.dart';

class ReviewCreateScreen extends ConsumerWidget {
  const ReviewCreateScreen({
    super.key,
    required this.jobId,
    required this.customerId,
    required this.providerId,
    required this.providerName,
  });

  final String jobId;
  final String customerId;
  final String providerId;
  final String providerName;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final canReviewAsync = ref.watch(
      canReviewProvider((jobId: jobId, userId: customerId)),
    );

    ref.listen<ReviewCreateState>(reviewCreateControllerProvider, (_, next) {
      if (!next.isSubmitting && next.failure == null && next.hasSubmitted) {
        context.pop(true);
      }
    });

    return Scaffold(
      appBar: AppBar(title: const Text('Değerlendirme')),
      body: canReviewAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (_, __) => const Center(child: Text('Kontrol edilemedi.')),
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
                    const Text(
                      'Bu iş için zaten değerlendirme yaptınız.',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 16,
                        color: AppColors.textSecondary,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.lg),
                    OutlinedButton(
                      onPressed: () => context.pop(),
                      child: const Text('Geri Dön'),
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
              customerId: customerId,
              providerId: providerId,
              providerName: providerName,
            ),
          );
        },
      ),
    );
  }
}
