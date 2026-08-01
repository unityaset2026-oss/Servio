import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../../../core/localization/l10n_extensions.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_radius.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../domain/appointment.dart';
import '../../domain/appointment_status.dart';

class AppointmentCard extends StatelessWidget {
  const AppointmentCard({
    super.key,
    required this.appointment,
    required this.counterpartInfo,
    this.onTap,
  });

  final Appointment appointment;
  final String counterpartInfo;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.md,
        vertical: AppSpacing.xs,
      ),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppRadius.md),
        child: Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(AppRadius.md),
            border: Border(
              left: BorderSide(
                color: _statusColor,
                width: 4,
              ),
            ),
            color: AppColors.surface,
          ),
          padding: const EdgeInsets.all(AppSpacing.md),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Text(
                      counterpartInfo,
                      style: const TextStyle(
                        fontWeight: FontWeight.w600,
                        fontSize: 15,
                      ),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  const SizedBox(width: AppSpacing.sm),
                  _StatusBadge(status: appointment.status),
                ],
              ),
              const SizedBox(height: AppSpacing.sm),
              Row(
                children: [
                  const Icon(
                    Icons.access_time_rounded,
                    size: 16,
                    color: AppColors.textMuted,
                  ),
                  const SizedBox(width: AppSpacing.xs),
                  Text(
                    DateFormat('d MMMM yyyy, HH:mm', 'tr').format(
                      appointment.scheduledAt,
                    ),
                    style: const TextStyle(
                      fontSize: 14,
                      color: AppColors.textSecondary,
                    ),
                  ),
                ],
              ),
              if (appointment.address != null &&
                  appointment.address!.isNotEmpty) ...[
                const SizedBox(height: AppSpacing.xs),
                Row(
                  children: [
                    const Icon(
                      Icons.location_on_outlined,
                      size: 16,
                      color: AppColors.textMuted,
                    ),
                    const SizedBox(width: AppSpacing.xs),
                    Expanded(
                      child: Text(
                        appointment.address!,
                        style: const TextStyle(
                          fontSize: 14,
                          color: AppColors.textSecondary,
                        ),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Color get _statusColor {
    return switch (appointment.status) {
      AppointmentStatus.scheduled => AppColors.primary,
      AppointmentStatus.providerEnRoute => AppColors.secondary,
      AppointmentStatus.inProgress => AppColors.secondary,
      AppointmentStatus.completed => AppColors.tertiary,
      AppointmentStatus.cancelled => AppColors.error,
    };
  }
}

class _StatusBadge extends StatelessWidget {
  const _StatusBadge({required this.status});

  final AppointmentStatus status;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.sm,
        vertical: AppSpacing.xs / 2,
      ),
      decoration: BoxDecoration(
        color: _color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(AppRadius.sm),
      ),
      child: Text(
        _label(context),
        style: TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w600,
          color: _color,
        ),
      ),
    );
  }

  Color get _color {
    return switch (status) {
      AppointmentStatus.scheduled => AppColors.primary,
      AppointmentStatus.providerEnRoute => AppColors.secondary,
      AppointmentStatus.inProgress => AppColors.secondary,
      AppointmentStatus.completed => AppColors.tertiary,
      AppointmentStatus.cancelled => AppColors.error,
    };
  }

  String _label(BuildContext context) {
    final l10n = context.l10n;
    return switch (status) {
      AppointmentStatus.scheduled => l10n.appointmentScheduled,
      AppointmentStatus.providerEnRoute => l10n.appointmentEnRoute,
      AppointmentStatus.inProgress => l10n.appointmentInProgress,
      AppointmentStatus.completed => l10n.appointmentCompleted,
      AppointmentStatus.cancelled => l10n.appointmentCancelled,
    };
  }
}
