import 'package:flutter/material.dart';

import '../../../../core/localization/l10n_extensions.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_radius.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../domain/offer_status.dart';

class OfferStatusChip extends StatelessWidget {
  const OfferStatusChip({super.key, required this.status});

  final OfferStatus status;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.xs,
        vertical: 4,
      ),
      decoration: BoxDecoration(
        color: _color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(AppRadius.xs),
      ),
      child: Text(
        switch (status) {
          OfferStatus.pending => context.l10n.waitingLabel,
          OfferStatus.accepted => context.l10n.offerAccepted,
          OfferStatus.rejected => context.l10n.offerRejected,
          OfferStatus.cancelled => context.l10n.cancelled,
        },
        style: TextStyle(
          color: _color,
          fontSize: 12,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }

  Color get _color {
    return switch (status) {
      OfferStatus.pending => AppColors.warning,
      OfferStatus.accepted => AppColors.primary,
      OfferStatus.rejected => AppColors.error,
      OfferStatus.cancelled => AppColors.textSecondary,
    };
  }
}
