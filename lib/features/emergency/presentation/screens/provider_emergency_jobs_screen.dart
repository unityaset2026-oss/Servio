import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_radius.dart';
import '../../../../core/theme/app_spacing.dart';
import '../controllers/emergency_providers.dart';

class ProviderEmergencyJobsScreen extends ConsumerWidget {
  const ProviderEmergencyJobsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final jobsAsync = ref.watch(emergencyJobsProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Acil Çağrılar'),
        backgroundColor: AppColors.secondary,
        foregroundColor: AppColors.surface,
      ),
      body: jobsAsync.when(
        data: (jobs) {
          if (jobs.isEmpty) {
            return const Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    Icons.bolt_rounded,
                    size: 64,
                    color: AppColors.textMuted,
                  ),
                  SizedBox(height: AppSpacing.md),
                  Text(
                    'Yakınlarda acil çağrı yok',
                    style: TextStyle(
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
              Text('Yüklenemedi: $error'),
              const SizedBox(height: AppSpacing.md),
              FilledButton(
                onPressed: () => ref.invalidate(emergencyJobsProvider),
                child: const Text('Tekrar Dene'),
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
  bool _isAccepting = false;

  Future<void> _acceptCall() async {
    final priceController = TextEditingController();

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Acil Çağrıyı Kabul Et'),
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
              decoration: const InputDecoration(
                labelText: 'Fiyat (₺)',
                hintText: 'örn: 500',
                border: OutlineInputBorder(),
              ),
              autofocus: true,
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: const Text('Vazgeç'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            child: const Text('Kabul Et'),
          ),
        ],
      ),
    );

    if (confirmed != true || !mounted) return;

    final priceText = priceController.text.trim();
    if (priceText.isEmpty) return;

    final price = double.tryParse(priceText);
    if (price == null) return;

    setState(() => _isAccepting = true);
    try {
      await ref.read(emergencyRepositoryProvider).acceptEmergencyCall(
            jobId: widget.job.jobId,
            providerId: widget.job.providerProfileId,
            price: price,
            description: 'Acil servis çağrısı kabul edildi.',
          );

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Acil çağrı kabul edildi!'),
          backgroundColor: AppColors.tertiary,
        ),
      );
      ref.invalidate(emergencyJobsProvider);
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Hata: $e'),
          backgroundColor: AppColors.error,
        ),
      );
    } finally {
      if (mounted) setState(() => _isAccepting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final job = widget.job;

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
                onPressed: _isAccepting ? null : _acceptCall,
                icon: _isAccepting
                    ? const SizedBox(
                        height: 18,
                        width: 18,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: Colors.white,
                        ),
                      )
                    : const Icon(Icons.check_rounded, size: 18),
                label: Text(_isAccepting ? 'Gönderiliyor...' : 'Teklif Ver'),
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
