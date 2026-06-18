import 'package:flutter/material.dart';

import '../../../../core/theme/app_spacing.dart';

class OfferDetailSectionLoading extends StatelessWidget {
  const OfferDetailSectionLoading({super.key});

  @override
  Widget build(BuildContext context) {
    return const Center(
      child: Padding(
        padding: EdgeInsets.symmetric(vertical: AppSpacing.md),
        child: CircularProgressIndicator(strokeWidth: 2),
      ),
    );
  }
}
