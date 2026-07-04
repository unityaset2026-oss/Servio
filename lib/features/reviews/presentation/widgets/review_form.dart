import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/constants/app_constants.dart';
import '../../../../core/theme/app_spacing.dart';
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
  });

  final String jobId;
  final String reviewerId;
  final String revieweeId;
  final ReviewTargetType targetType;
  final String revieweeName;
  final String? providerId;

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
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Değerlendirmeniz için teşekkürler!')),
      );
      if (mounted) Navigator.of(context).pop(true);
    } else if (!success && mounted) {
      final errorState = ref.read(reviewCreateControllerProvider);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            errorState.failure?.message ?? 'Değerlendirme gönderilemedi.',
          ),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(reviewCreateControllerProvider);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Text(
          '${widget.revieweeName} için değerlendirmeniz',
          style: Theme.of(context).textTheme.titleMedium,
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: AppSpacing.lg),
        Text('Puanınız', style: Theme.of(context).textTheme.bodyMedium),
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
              _ratingLabel(_rating),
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
          decoration: const InputDecoration(
            hintText: 'Deneyiminizi kısaca anlatın (opsiyonel)',
            border: OutlineInputBorder(),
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
                : const Text('Değerlendir'),
          ),
        ),
      ],
    );
  }

  String _ratingLabel(int rating) {
    switch (rating) {
      case 1:
        return 'Kötü';
      case 2:
        return 'İdare Eder';
      case 3:
        return 'Ortalama';
      case 4:
        return 'İyi';
      case 5:
        return 'Harika';
      default:
        return '';
    }
  }
}
