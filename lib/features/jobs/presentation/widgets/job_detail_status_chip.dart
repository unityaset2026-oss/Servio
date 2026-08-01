import 'package:flutter/material.dart';

import '../../../../core/localization/l10n_extensions.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_radius.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../domain/job_status.dart';

class JobDetailStatusChip extends StatelessWidget {
  const JobDetailStatusChip({super.key, required this.status});

  final JobStatus status;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.sm,
        vertical: 2,
      ),
      decoration: BoxDecoration(
        color: _bgColor(status).withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(AppRadius.pill),
      ),
      child: Text(
        label(context, status),
        style: TextStyle(
          fontSize: 13,
          fontWeight: FontWeight.w600,
          color: _bgColor(status),
        ),
      ),
    );
  }

  Color _bgColor(JobStatus s) {
    return switch (s) {
      JobStatus.pending => AppColors.warning,
      JobStatus.offered => AppColors.secondary,
      JobStatus.accepted || JobStatus.inProgress => AppColors.primary,
      JobStatus.completed => AppColors.tertiary,
      JobStatus.cancelled => AppColors.error,
    };
  }

  static String label(BuildContext context, JobStatus s) {
    final l10n = context.l10n; // from l10n_extensions
    return switch (s) {
      JobStatus.pending => l10n.pendingShort,
      JobStatus.offered => l10n.hasOfferShort,
      JobStatus.accepted => l10n.acceptedShort,
      JobStatus.inProgress => l10n.inProgressShort,
      JobStatus.completed => l10n.completedShort,
      JobStatus.cancelled => l10n.cancelledShort,
    };
  }
}
