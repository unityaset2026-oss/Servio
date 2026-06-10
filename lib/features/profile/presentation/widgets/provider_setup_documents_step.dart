import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_radius.dart';
import '../../../../core/theme/app_spacing.dart';
import '../controllers/profile_setup_controller.dart';
import '../controllers/profile_setup_metadata_providers.dart';
import 'profile_step_header.dart';
import 'provider_setup_helpers.dart';

class ProviderSetupDocumentsStep extends ConsumerWidget {
  const ProviderSetupDocumentsStep({super.key});

  void _onNext(WidgetRef ref) {
    ref.read(profileSetupControllerProvider.notifier).nextStep();
  }

  void _onBack(WidgetRef ref) {
    ref.read(profileSetupControllerProvider.notifier).previousStep();
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final documentTypesAsync = ref.watch(activeProviderDocumentTypesProvider);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SizedBox(height: AppSpacing.md),
        const ProfileStepHeader(
          currentStep: 3,
          totalSteps: 4,
          title: 'Belge ve Evrak\nYükleme',
          subtitle:
              'Profesyonel hesabınızı doğrulamak için gerekli belgeleri yükleyin.',
        ),
        const SizedBox(height: AppSpacing.md),
        Container(
          padding: const EdgeInsets.all(AppSpacing.md),
          decoration: BoxDecoration(
            color: AppColors.secondary.withValues(alpha: 0.06),
            borderRadius: BorderRadius.circular(AppRadius.md),
            border: Border.all(
              color: AppColors.secondary.withValues(alpha: 0.15),
            ),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Icon(
                Icons.info_outline,
                color: AppColors.secondary,
                size: 18,
              ),
              const SizedBox(width: AppSpacing.sm),
              const Expanded(
                child: Text(
                  'Belgelerinizin aslına uygun ve okunabilir olduğundan emin olun. '
                  'Onay süreci genellikle 24 saat sürmektedir.',
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w400,
                    color: AppColors.textSecondary,
                    height: 1.4,
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.lg),
        documentTypesAsync.when(
          data: (documentTypes) {
            if (documentTypes.isEmpty) {
              return const Text(
                'Belge türleri yüklenemedi.',
                style: TextStyle(fontSize: 13, color: AppColors.textSecondary),
              );
            }
            return Column(
              children: documentTypes.map((documentType) {
                return _buildDocTile(
                  icon: _documentIcon(documentType.icon),
                  title: documentType.title,
                  subtitle: documentType.description ?? '',
                  status: 'Yakında',
                  isOptional: !documentType.isRequired,
                );
              }).toList(),
            );
          },
          loading: () => const LinearProgressIndicator(minHeight: 2),
          error: (_, _) => const Text(
            'Belge türleri yüklenemedi. Daha sonra tekrar deneyin.',
            style: TextStyle(fontSize: 13, color: AppColors.error),
          ),
        ),
        const SizedBox(height: AppSpacing.lg),
        Row(
          children: [
            Expanded(
              child: OutlinedButton(
                onPressed: () => _onBack(ref),
                style: OutlinedButton.styleFrom(
                  foregroundColor: AppColors.textSecondary,
                  side: const BorderSide(color: AppColors.border),
                  minimumSize: const Size(0, 52),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(AppRadius.lg),
                  ),
                ),
                child: const Text(
                  'Geri',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
                ),
              ),
            ),
            const SizedBox(width: AppSpacing.md),
            Expanded(
              child: ProviderSetupNextButton(
                label: 'Devam Et',
                onPressed: () => _onNext(ref),
              ),
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.lg),
      ],
    );
  }

  IconData _documentIcon(String? icon) {
    return switch (icon) {
      'credit_card' => Icons.credit_card_rounded,
      'description' => Icons.description_outlined,
      'workspace_premium' => Icons.workspace_premium_outlined,
      'directions_car' => Icons.directions_car_outlined,
      'shield' => Icons.shield_outlined,
      _ => Icons.insert_drive_file_outlined,
    };
  }

  Widget _buildDocTile({
    required IconData icon,
    required String title,
    required String subtitle,
    required String status,
    bool isOptional = false,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.sm + 2),
      child: Container(
        padding: const EdgeInsets.all(AppSpacing.md),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(AppRadius.md),
          border: Border.all(color: AppColors.border.withValues(alpha: 0.5)),
        ),
        child: Row(
          children: [
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: AppColors.surfaceVariant,
                borderRadius: BorderRadius.circular(AppRadius.sm),
              ),
              child: Icon(icon, size: 20, color: AppColors.textSecondary),
            ),
            const SizedBox(width: AppSpacing.sm),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Flexible(
                        child: Text(
                          title,
                          style: const TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                            color: AppColors.text,
                          ),
                        ),
                      ),
                      if (isOptional) ...[
                        const SizedBox(width: AppSpacing.xs),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 6,
                            vertical: 2,
                          ),
                          decoration: BoxDecoration(
                            color: AppColors.surfaceVariant,
                            borderRadius: BorderRadius.circular(AppRadius.xs),
                          ),
                          child: const Text(
                            'İsteğe Bağlı',
                            style: TextStyle(
                              fontSize: 10,
                              fontWeight: FontWeight.w700,
                              color: AppColors.textMuted,
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                  const SizedBox(height: 2),
                  Text(
                    subtitle,
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w400,
                      color: AppColors.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: AppSpacing.sm),
            Container(
              constraints: const BoxConstraints(minWidth: 72),
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.sm,
                vertical: AppSpacing.xs,
              ),
              decoration: BoxDecoration(
                color: AppColors.surfaceVariant,
                borderRadius: BorderRadius.circular(AppRadius.pill),
              ),
              child: Text(
                status,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  color: AppColors.textMuted,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
