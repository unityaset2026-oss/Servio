import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_radius.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../domain/job_status.dart';

class JobDetailStatusHeader extends StatelessWidget {
  const JobDetailStatusHeader({
    super.key,
    required this.status,
    this.showCancel = false,
    this.onCancel,
  });

  final JobStatus status;
  final bool showCancel;
  final VoidCallback? onCancel;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.sm,
            vertical: AppSpacing.xs,
          ),
          decoration: BoxDecoration(
            color: _statusColor(status).withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(AppRadius.pill),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 8,
                height: 8,
                decoration: BoxDecoration(
                  color: _statusColor(status),
                  shape: BoxShape.circle,
                ),
              ),
              const SizedBox(width: AppSpacing.xs),
              Text(
                _statusLabel(status),
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: _statusColor(status),
                ),
              ),
            ],
          ),
        ),
        const Spacer(),
        if (showCancel)
          TextButton(
            onPressed: onCancel,
            child: const Text('İptal'),
          ),
      ],
    );
  }

  static Color _statusColor(JobStatus status) {
    return switch (status) {
      JobStatus.pending => AppColors.warning,
      JobStatus.offered => AppColors.secondary,
      JobStatus.accepted || JobStatus.inProgress => AppColors.primary,
      JobStatus.completed => AppColors.tertiary,
      JobStatus.cancelled => AppColors.error,
    };
  }

  static String _statusLabel(JobStatus status) {
    return switch (status) {
      JobStatus.pending => 'Teklif Bekleniyor',
      JobStatus.offered => 'Teklifler Alındı',
      JobStatus.accepted => 'Onaylandı',
      JobStatus.inProgress => 'Devam Ediyor',
      JobStatus.completed => 'Tamamlandı',
      JobStatus.cancelled => 'İptal Edildi',
    };
  }
}
