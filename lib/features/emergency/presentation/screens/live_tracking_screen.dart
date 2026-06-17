import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_radius.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../appointments/domain/appointment.dart';
import '../../../appointments/domain/appointment_status.dart';
import '../controllers/live_tracking_controller.dart';

class LiveTrackingScreen extends ConsumerStatefulWidget {
  const LiveTrackingScreen({
    super.key,
    required this.appointment,
    required this.jobId,
    required this.providerId,
  });

  final Appointment appointment;
  final String jobId;
  final String providerId;

  @override
  ConsumerState<LiveTrackingScreen> createState() =>
      _LiveTrackingScreenState();
}

class _LiveTrackingScreenState extends ConsumerState<LiveTrackingScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.read(liveTrackingControllerProvider.notifier).startTracking(
            jobId: widget.jobId,
            providerId: widget.providerId,
          );
    });
  }

  @override
  void dispose() {
    ref.read(liveTrackingControllerProvider.notifier).stopTracking();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final trackingState = ref.watch(liveTrackingControllerProvider);
    final status = widget.appointment.status;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Canlı Takip'),
        backgroundColor: AppColors.secondary,
        foregroundColor: AppColors.surface,
      ),
      body: Column(
        children: [
          // Status chips
          _StatusHeader(status: status),
          // Map placeholder + location info
          Expanded(child: _TrackingBody(state: trackingState, theme: theme)),
          // Distance and action buttons
          _TrackingFooter(
            distanceKm: trackingState.distanceKm,
            lastUpdate: trackingState.lastUpdate,
            updating: trackingState.updating,
            errorMessage: trackingState.errorMessage,
            status: status,
            onMarkEnRoute: () {
              ref
                  .read(liveTrackingControllerProvider.notifier)
                  .markProviderEnRoute(widget.appointment.id);
            },
          ),
        ],
      ),
    );
  }
}

class _StatusHeader extends StatelessWidget {
  const _StatusHeader({required this.status});

  final AppointmentStatus status;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.md,
        vertical: AppSpacing.sm,
      ),
      color: AppColors.surfaceVariant,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          _StatusChip(
            label: 'Planlandı',
            active: status == AppointmentStatus.scheduled,
          ),
          const Icon(Icons.chevron_right_rounded,
              size: 18, color: AppColors.textMuted),
          _StatusChip(
            label: 'Yolda',
            active: status == AppointmentStatus.providerEnRoute,
          ),
          const Icon(Icons.chevron_right_rounded,
              size: 18, color: AppColors.textMuted),
          _StatusChip(
            label: 'Başladı',
            active: status == AppointmentStatus.inProgress,
          ),
          const Icon(Icons.chevron_right_rounded,
              size: 18, color: AppColors.textMuted),
          _StatusChip(
            label: 'Tamamlandı',
            active: status == AppointmentStatus.completed,
          ),
        ],
      ),
    );
  }
}

class _StatusChip extends StatelessWidget {
  const _StatusChip({required this.label, required this.active});

  final String label;
  final bool active;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: active ? AppColors.secondary : AppColors.surface,
        borderRadius: BorderRadius.circular(AppRadius.sm),
        border: Border.all(
          color: active ? AppColors.secondary : AppColors.border,
        ),
      ),
      child: Text(
        label,
        style: TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w600,
          color: active ? AppColors.surface : AppColors.textMuted,
        ),
      ),
    );
  }
}

class _TrackingBody extends StatelessWidget {
  const _TrackingBody({
    required this.state,
    required this.theme,
  });

  final LiveTrackingState state;
  final ThemeData theme;

  @override
  Widget build(BuildContext context) {
    return Container(
      color: AppColors.surfaceVariant,
      child: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Map placeholder
            Container(
              width: 200,
              height: 200,
              decoration: BoxDecoration(
                color: AppColors.surface,
                borderRadius: BorderRadius.circular(AppRadius.lg),
                border: Border.all(color: AppColors.border),
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.map_rounded,
                      size: 64, color: AppColors.textMuted),
                  const SizedBox(height: AppSpacing.sm),
                  Text(
                    'Harita',
                    style: theme.textTheme.bodyLarge?.copyWith(
                      color: AppColors.textMuted,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.lg),
            // Provider location info
            if (state.providerLocation != null) ...[
              const Icon(Icons.person_pin_circle_rounded,
                  size: 40, color: AppColors.secondary),
              const SizedBox(height: AppSpacing.xs),
              Text(
                'Usta konumu: ${state.providerLocation!.latitude.toStringAsFixed(4)}, '
                '${state.providerLocation!.longitude.toStringAsFixed(4)}',
                style: theme.textTheme.bodyMedium,
              ),
            ],
            if (state.customerLocation != null) ...[
              const SizedBox(height: AppSpacing.sm),
              const Icon(Icons.location_on_rounded,
                  size: 40, color: AppColors.primary),
              const SizedBox(height: AppSpacing.xs),
              Text(
                'Müşteri konumu: ${state.customerLocation!.latitude.toStringAsFixed(4)}, '
                '${state.customerLocation!.longitude.toStringAsFixed(4)}',
                style: theme.textTheme.bodyMedium,
              ),
            ],
            if (state.providerLocation == null &&
                state.customerLocation == null) ...[
              const Icon(Icons.location_searching_rounded,
                  size: 48, color: AppColors.textMuted),
              const SizedBox(height: AppSpacing.md),
              Text(
                'Konum bekleniyor...',
                style: theme.textTheme.bodyLarge?.copyWith(
                  color: AppColors.textMuted,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _TrackingFooter extends StatelessWidget {
  const _TrackingFooter({
    required this.distanceKm,
    required this.lastUpdate,
    required this.updating,
    required this.errorMessage,
    required this.status,
    required this.onMarkEnRoute,
  });

  final double? distanceKm;
  final DateTime? lastUpdate;
  final bool updating;
  final String? errorMessage;
  final AppointmentStatus status;
  final VoidCallback onMarkEnRoute;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.md),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (distanceKm != null) ...[
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.near_me_rounded, color: AppColors.secondary),
                  const SizedBox(width: AppSpacing.xs),
                  Text(
                    'Tahmini Mesafe: ${distanceKm!.toStringAsFixed(1)} km',
                    style: theme.textTheme.titleMedium?.copyWith(
                      color: AppColors.secondary,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.xs),
            ],
            if (lastUpdate != null)
              Text(
                'Son güncelleme: ${_formatTime(lastUpdate!)}',
                textAlign: TextAlign.center,
                style: theme.textTheme.labelSmall
                    ?.copyWith(color: AppColors.textMuted),
              ),
            if (updating)
              const Padding(
                padding: EdgeInsets.only(top: AppSpacing.xs),
                child: LinearProgressIndicator(),
              ),
            if (errorMessage != null) ...[
              const SizedBox(height: AppSpacing.sm),
              Text(
                errorMessage!,
                textAlign: TextAlign.center,
                style: theme.textTheme.bodySmall
                    ?.copyWith(color: AppColors.error),
              ),
            ],
            const SizedBox(height: AppSpacing.md),
            // Provider action: mark en route
            if (status == AppointmentStatus.scheduled)
              FilledButton.icon(
                onPressed: onMarkEnRoute,
                icon: const Icon(Icons.directions_car_rounded),
                label: const Text('Yola Çıktım'),
                style: FilledButton.styleFrom(
                  backgroundColor: AppColors.secondary,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                ),
              ),
            if (status == AppointmentStatus.providerEnRoute)
              FilledButton.icon(
                onPressed: () {
                  // Navigate to chat with customer
                },
                icon: const Icon(Icons.chat_rounded),
                label: const Text('Müşteriye Mesaj Gönder'),
                style: FilledButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                ),
              ),
          ],
        ),
      ),
    );
  }

  String _formatTime(DateTime dt) {
    return '${dt.hour.toString().padLeft(2, '0')}:'
        '${dt.minute.toString().padLeft(2, '0')}:'
        '${dt.second.toString().padLeft(2, '0')}';
  }
}
