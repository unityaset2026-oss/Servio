import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/constants/app_constants.dart';
import '../../../../core/localization/l10n_extensions.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../catalog/presentation/controllers/catalog_providers.dart';
import '../../../profile/presentation/controllers/profile_view_providers.dart';
import '../../../srv_points/presentation/controllers/srv_action_controller.dart';
import '../../../srv_points/presentation/controllers/srv_providers.dart';
import '../../domain/review.dart';
import '../controllers/review_providers.dart';
import 'rating_stars.dart';

class ReviewForm extends ConsumerStatefulWidget {
  const ReviewForm({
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
  ConsumerState<ReviewForm> createState() => _ReviewFormState();
}

class _ReviewFormState extends ConsumerState<ReviewForm> {
  int _rating = 0;
  final _commentController = TextEditingController();

  @override
  void dispose() {
    _commentController.dispose();
    super.dispose();
  }

  bool get _isValid => _rating >= AppConstants.minReviewRating;

  Future<void> _submit() async {
    if (!_isValid) return;

    final messenger = ScaffoldMessenger.of(context);
    final reviewThanks = context.l10n.reviewThanks;
    final reviewSubmitFailed = context.l10n.reviewSubmitFailed;
    final notifier = ref.read(reviewCreateControllerProvider.notifier);
    final success = await notifier.submitReview(
      jobId: widget.jobId,
      reviewerId: widget.reviewerId,
      revieweeId: widget.revieweeId,
      targetType: widget.targetType,
      providerId: widget.providerId,
      rating: _rating,
      comment: _commentController.text,
    );

    if (success && mounted) {
      await _confirmCompletionForProviderReview();
      _invalidateReviewDependents();
      messenger.showSnackBar(SnackBar(content: Text(reviewThanks)));
      if (mounted) Navigator.of(context).pop(true);
    } else if (!success && mounted) {
      final errorState = ref.read(reviewCreateControllerProvider);
      messenger.showSnackBar(
        SnackBar(
          content: Text(errorState.failure?.message ?? reviewSubmitFailed),
        ),
      );
    }
  }

  Future<void> _confirmCompletionForProviderReview() async {
    final appointmentId = widget.appointmentId;
    if (widget.targetType != ReviewTargetType.provider ||
        appointmentId == null ||
        appointmentId.isEmpty) {
      return;
    }

    final result = await ref
        .read(srvPointsActionControllerProvider.notifier)
        .confirmServiceCompletion(
          jobId: widget.jobId,
          appointmentId: appointmentId,
          satisfaction: _satisfactionForRating(_rating),
        );

    if (result != null) {
      ref.invalidate(customerWalletProvider);
      ref.invalidate(providerWalletProvider);
    }
  }

  String _satisfactionForRating(int rating) {
    if (rating >= 4) return 'satisfied';
    if (rating == 3) return 'neutral';
    return 'dissatisfied';
  }

  void _invalidateReviewDependents() {
    ref.invalidate(
      canReviewProvider((
        jobId: widget.jobId,
        userId: widget.reviewerId,
        targetType: widget.targetType,
      )),
    );
    ref.invalidate(
      revieweeReviewsProvider((
        revieweeId: widget.revieweeId,
        targetType: widget.targetType,
      )),
    );
    ref.invalidate(profileViewProvider);
    ref.invalidate(providerSearchControllerProvider);

    final providerId = widget.providerId;
    if (providerId != null) {
      ref.invalidate(publicProviderProfileProvider(providerId));
      ref.invalidate(providerProfileByIdProvider(providerId));
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(reviewCreateControllerProvider);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Text(
          context.l10n.reviewFor(widget.revieweeName),
          style: Theme.of(context).textTheme.titleMedium,
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: AppSpacing.lg),
        Text(
          context.l10n.yourRating,
          style: Theme.of(context).textTheme.bodyMedium,
        ),
        const SizedBox(height: AppSpacing.sm),
        RatingStars(
          rating: _rating,
          size: 36,
          onChanged: (value) {
            setState(() => _rating = value);
          },
        ),
        if (_rating > 0)
          Padding(
            padding: const EdgeInsets.only(top: AppSpacing.xs),
            child: Text(
              _ratingLabel(_rating, context),
              style: Theme.of(
                context,
              ).textTheme.bodySmall?.copyWith(color: Colors.amber.shade700),
            ),
          ),
        const SizedBox(height: AppSpacing.lg),
        TextField(
          controller: _commentController,
          maxLines: 4,
          maxLength: 500,
          decoration: InputDecoration(
            hintText: context.l10n.describeExperience,
            border: const OutlineInputBorder(),
          ),
        ),
        if (state.failure != null)
          Padding(
            padding: const EdgeInsets.only(top: AppSpacing.md),
            child: Text(
              state.failure!.message,
              style: TextStyle(color: Theme.of(context).colorScheme.error),
            ),
          ),
        const SizedBox(height: AppSpacing.lg),
        SizedBox(
          width: double.infinity,
          child: FilledButton(
            onPressed: _isValid && !state.isSubmitting ? _submit : null,
            child: state.isSubmitting
                ? const SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: Colors.white,
                    ),
                  )
                : Text(context.l10n.submitReview),
          ),
        ),
      ],
    );
  }

  String _ratingLabel(int rating, BuildContext context) {
    switch (rating) {
      case 1:
        return context.l10n.ratingPoor;
      case 2:
        return context.l10n.ratingFair;
      case 3:
        return context.l10n.ratingAverage;
      case 4:
        return context.l10n.ratingGood;
      case 5:
        return context.l10n.ratingExcellent;
      default:
        return '';
    }
  }
}
