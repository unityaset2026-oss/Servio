import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_radius.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/utils/distance.dart';
import '../../../auth/presentation/controllers/auth_providers.dart';
import '../../../profile/domain/provider_verification_status.dart';
import '../../../profile/presentation/controllers/profile_view_providers.dart';
import '../controllers/emergency_providers.dart';

final _emergencyJobsProvider =
    FutureProvider.autoDispose<List<_EmergencyJobViewModel>>((ref) async {
      final uid = ref.read(authControllerProvider).session?.user.id;
      if (uid == null) return [];

      final profileView = await ref.read(profileViewProvider(uid).future);
      final providerProfile = profileView.providerProfile;
      if (providerProfile == null) return [];
      // Only approved providers with emergency service enabled can see emergency jobs.
      if (!providerProfile.verificationStatus.isApproved) return [];
      if (!providerProfile.emergencyService) return [];

      final repository = ref.read(emergencyRepositoryProvider);
      final profile = profileView.profile;

      final jobs = await repository.getNearbyEmergencyJobs(
        providerId: providerProfile.id,
        categoryId: providerProfile.categoryId,
      );

      return jobs.map((job) {
        final distance = (job.latitude != null && job.longitude != null)
            ? haversineKm(
                lat1: profile?.latitude ?? 0,
                lon1: profile?.longitude ?? 0,
                lat2: job.latitude!,
                lon2: job.longitude!,
              )
            : null;

        return _EmergencyJobViewModel(
          jobId: job.id,
          title: job.title,
          description: job.description ?? '',
          categoryId: job.categoryId,
          district: job.district ?? '',
          city: job.city ?? '',
          distanceKm: distance,
          emergencyRadiusKm: job.emergencyRadiusKm,
          createdAt: job.createdAt ?? DateTime.now(),
          providerProfileId: providerProfile.id,
        );
      }).toList();
    });

class _EmergencyJobViewModel {
  const _EmergencyJobViewModel({
    required this.jobId,
    required this.title,
    required this.description,
    required this.categoryId,
    required this.district,
    required this.city,
    this.distanceKm,
    required this.emergencyRadiusKm,
    required this.createdAt,
    required this.providerProfileId,
  });

  final String jobId;
  final String title;
  final String description;
  final String categoryId;
  final String district;
  final String city;
  final double? distanceKm;
  final double emergencyRadiusKm;
  final DateTime createdAt;
  final String providerProfileId;
}

class ProviderEmergencyJobsScreen extends ConsumerWidget {
  const ProviderEmergencyJobsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final jobsAsync = ref.watch(_emergencyJobsProvider);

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
              ref.invalidate(_emergencyJobsProvider);
              await ref.read(_emergencyJobsProvider.future);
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
                onPressed: () => ref.invalidate(_emergencyJobsProvider),
                child: const Text('Tekrar Dene'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _EmergencyJobCard extends ConsumerWidget {
  const _EmergencyJobCard({required this.job});

  final _EmergencyJobViewModel job;

  Future<void> _acceptCall(BuildContext context, WidgetRef ref) async {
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
              job.title,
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

    if (confirmed != true || !context.mounted) return;

    final priceText = priceController.text.trim();
    if (priceText.isEmpty) return;

    final price = double.tryParse(priceText);
    if (price == null) return;

    try {
      final repository = ref.read(emergencyRepositoryProvider);
      await repository.acceptEmergencyCall(
        jobId: job.jobId,
        providerId: job.providerProfileId,
        price: price,
        description: 'Acil servis çağrısı kabul edildi.',
      );

      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Acil çağrı kabul edildi!'),
            backgroundColor: AppColors.tertiary,
          ),
        );
        ref.invalidate(_emergencyJobsProvider);
      }
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Hata: $e'), backgroundColor: AppColors.error),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);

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
                    '${job.distanceKm!.toStringAsFixed(1)} km',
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
                const Spacer(),
                Text(
                  '${job.emergencyRadiusKm.toStringAsFixed(0)} km yarıçap',
                  style: theme.textTheme.labelSmall?.copyWith(
                    color: AppColors.secondary,
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.sm),
            SizedBox(
              width: double.infinity,
              child: FilledButton.icon(
                onPressed: () => _acceptCall(context, ref),
                icon: const Icon(Icons.check_rounded, size: 18),
                label: const Text('Teklif Ver'),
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
}
