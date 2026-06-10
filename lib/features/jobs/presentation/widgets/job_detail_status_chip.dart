import 'package:flutter/material.dart';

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
        _label(status),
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

  String _label(JobStatus s) {
    return switch (s) {
      JobStatus.pending => 'Bekliyor',
      JobStatus.offered => 'Teklif var',
      JobStatus.accepted => 'Onaylandı',
      JobStatus.inProgress => 'Devam ediyor',
      JobStatus.completed => 'Tamamlandı',
      JobStatus.cancelled => 'İptal',
    };
  }
}
