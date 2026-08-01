import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/localization/l10n_extensions.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_radius.dart';
import '../../../../core/theme/app_spacing.dart';
import '../controllers/emergency_providers.dart';

class ProviderEmergencyJobsScreen extends ConsumerWidget {
  const ProviderEmergencyJobsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final jobsAsync = ref.watch(emergencyJobsProvider);

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.emergencyCallsTitle),
        backgroundColor: AppColors.secondary,
        foregroundColor: AppColors.surface,
      ),
      body: jobsAsync.when(
        data: (jobs) {
          if (jobs.isEmpty) {
            return Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(
                    Icons.bolt_rounded,
                    size: 64,
                    color: AppColors.textMuted,
                  ),
                  const SizedBox(height: AppSpacing.md),
                  Text(
                    l10n.noEmergencyNearby,
                    style: const TextStyle(
                      fontSize: 16,
                      color: AppColors.textSecondary,
                    ),
                  ),
                ],
              ),
            );
          }

          return RefreshIndicator(
            onRefresh: () async {
              ref.invalidate(emergencyJobsProvider);
              await ref.read(emergencyJobsProvider.future);
            },
            child: ListView.separated(
              padding: const EdgeInsets.all(AppSpacing.md),
              itemCount: jobs.length,
              separatorBuilder: (context, index) =>
                  const SizedBox(height: AppSpacing.sm),
              itemBuilder: (context, index) {
                final job = jobs[index];
                return _EmergencyJobCard(job: job);
              },
            ),
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, _) => Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(
                Icons.error_outline_rounded,
                size: 48,
                color: AppColors.error,
              ),
              const SizedBox(height: AppSpacing.md),
              Text(l10n.loadFailedError(error)),
              const SizedBox(height: AppSpacing.md),
              FilledButton(
                onPressed: () => ref.invalidate(emergencyJobsProvider),
                child: Text(l10n.tryAgainLabel),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _EmergencyJobCard extends ConsumerStatefulWidget {
  const _EmergencyJobCard({required this.job});

  final EmergencyJobViewModel job;

  @override
  ConsumerState<_EmergencyJobCard> createState() => _EmergencyJobCardState();
}

class _EmergencyJobCardState extends ConsumerState<_EmergencyJobCard> {
  Future<void> _acceptCall() async {
    final l10n = context.l10n;
    final priceController = TextEditingController();

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(l10n.acceptEmergencyCall),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              widget.job.title,
              style: const TextStyle(fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: AppSpacing.sm),
            TextFormField(
              controller: priceController,
              keyboardType: TextInputType.number,
              decoration: InputDecoration(
                labelText: l10n.priceTl,
                hintText: l10n.budgetHint,
                border: const OutlineInputBorder(),
              ),
              autofocus: true,
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: Text(l10n.cancelAction),
          ),
          FilledButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            child: Text(l10n.acceptButton),
          ),
        ],
      ),
    );

    if (confirmed != true || !mounted) return;

    final priceText = priceController.text.trim();
    if (priceText.isEmpty) return;

    final price = double.tryParse(priceText);
    if (price == null) return;

    final success = await ref
        .read(emergencyActionControllerProvider.notifier)
        .acceptJob(
          jobId: widget.job.jobId,
          providerId: widget.job.providerProfileId,
          price: price,
        );

    if (!mounted) return;

    if (success) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(l10n.emergencyAccepted),
          backgroundColor: AppColors.tertiary,
        ),
      );
      ref.invalidate(emergencyJobsProvider);
    } else {
      final error = ref.read(emergencyActionControllerProvider).error;
      if (error != null) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(error),
            backgroundColor: AppColors.error,
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final job = widget.job;
    final isAccepting = ref.watch(emergencyActionControllerProvider).isAccepting;

    return Card(
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppRadius.md),
        side: BorderSide(color: AppColors.border),
      ),
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.md),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Icon(
                  Icons.bolt_rounded,
                  color: AppColors.secondary,
                  size: 20,
                ),
                const SizedBox(width: AppSpacing.xs),
                Expanded(
                  child: Text(
                    job.title,
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
            if (job.description.isNotEmpty) ...[
              const SizedBox(height: AppSpacing.xs),
              Text(
                job.description,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: AppColors.textMuted,
                ),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
            ],
            const SizedBox(height: AppSpacing.sm),
            Row(
              children: [
                if (job.distanceKm != null) ...[
                  const Icon(
                    Icons.near_me_rounded,
                    size: 16,
                    color: AppColors.textMuted,
                  ),
                  const SizedBox(width: 2),
                  Text(
                    _formatDistance(job.distanceKm!),
                    style: theme.textTheme.labelMedium?.copyWith(
                      color: AppColors.textMuted,
                    ),
                  ),
                  const SizedBox(width: AppSpacing.md),
                ],
                const Icon(
                  Icons.location_on_rounded,
                  size: 14,
                  color: AppColors.textMuted,
                ),
                Text(
                  job.district.isNotEmpty
                      ? '${job.district}, ${job.city}'
                      : job.city,
                  style: theme.textTheme.labelMedium?.copyWith(
                    color: AppColors.textMuted,
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.sm),
            SizedBox(
              width: double.infinity,
              child: FilledButton.icon(
                onPressed: isAccepting ? null : _acceptCall,
                icon: isAccepting
                    ? const SizedBox(
                        height: 18,
                        width: 18,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: Colors.white,
                        ),
                      )
                    : const Icon(Icons.check_rounded, size: 18),
                label: Text(isAccepting ? l10n.sending : l10n.sendOfferAction),
                style: FilledButton.styleFrom(
                  backgroundColor: AppColors.secondary,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  String _formatDistance(double distanceKm) {
    if (distanceKm < 1) {
      final meters = (distanceKm * 1000).round();
      return '${meters < 1 ? 1 : meters} m';
    }
    return '${distanceKm.toStringAsFixed(1)} km';
  }
}
