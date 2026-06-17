import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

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
    ref.listen<ReviewCreateState>(reviewCreateControllerProvider, (_, next) {
      if (!next.isSubmitting && next.failure == null && next.hasSubmitted) {
        context.pop(true);
      }
    });

    return Scaffold(
      appBar: AppBar(title: const Text('Değerlendirme')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: ReviewForm(
          jobId: jobId,
          customerId: customerId,
          providerId: providerId,
          providerName: providerName,
        ),
      ),
    );
  }
}
