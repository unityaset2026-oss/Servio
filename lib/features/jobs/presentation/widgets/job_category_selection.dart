import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/localization/l10n_extensions.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_radius.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../catalog/domain/category.dart';
import '../../../catalog/presentation/controllers/catalog_providers.dart';
import '../controllers/job_create_controller.dart';

class JobCategorySelection extends ConsumerWidget {
  const JobCategorySelection({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final draft = ref.watch(
      jobCreateControllerProvider.select((s) => s.draft),
    );
    final selectedCategoryId = draft?.categoryId;
    final categoriesAsync = ref.watch(activeCategoriesProvider);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SizedBox(height: AppSpacing.lg),
        categoriesAsync.when(
          data: (categories) {
            final activeCategories = categories
                .where((c) => c.isActive)
                .toList();
            if (activeCategories.isEmpty) {
              return Center(
                child: Text(
                  context.l10n.noCategoriesYet,
                  style: TextStyle(color: AppColors.textMuted),
                ),
              );
            }
            return GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: activeCategories.length,
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                mainAxisSpacing: AppSpacing.sm,
                crossAxisSpacing: AppSpacing.sm,
                mainAxisExtent: 64, // Fixed height for compact look
              ),
              itemBuilder: (context, index) {
                final category = activeCategories[index];
                final isSelected = category.id == selectedCategoryId;
                return _CategoryCard(
                  category: category,
                  isSelected: isSelected,
                  onTap: () {
                    final notifier = ref.read(
                      jobCreateControllerProvider.notifier,
                    );
                    notifier.updateDraft(
                      (d) => d.copyWith(
                        categoryId: category.id,
                        categoryName: category.name,
                      ),
                    );
                  },
                );
              },
            );
          },
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (_, _) => Center(
            child: Text(
              context.l10n.categoriesLoadFailedShort,
              style: TextStyle(color: AppColors.error),
            ),
          ),
        ),
        const SizedBox(height: AppSpacing.md),
        if (selectedCategoryId == null)
          Padding(
            padding: const EdgeInsets.only(top: AppSpacing.xs),
            child: Text(
              context.l10n.selectCategoryToContinue,
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w500,
                color: AppColors.error.withValues(alpha: 0.8),
              ),
            ),
          ),
      ],
    );
  }
}

class _CategoryCard extends StatelessWidget {
  const _CategoryCard({
    required this.category,
    required this.isSelected,
    required this.onTap,
  });

  final Category category;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(AppSpacing.sm),
        decoration: BoxDecoration(
          color: isSelected
              ? AppColors.secondary.withValues(alpha: 0.08)
              : AppColors.surface,
          borderRadius: BorderRadius.circular(AppRadius.lg),
          border: Border.all(
            color: isSelected ? AppColors.secondary : AppColors.border,
            width: isSelected ? 2 : 1,
          ),
          boxShadow: [
            BoxShadow(
              color: AppColors.shadow.withValues(alpha: 0.04),
              blurRadius: 8,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Row(
          children: [
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: isSelected
                    ? AppColors.secondary.withValues(alpha: 0.15)
                    : AppColors.primary.withValues(alpha: 0.06),
                borderRadius: BorderRadius.circular(AppRadius.md),
              ),
              child: Center(
                child: Icon(
                  _iconForCategory(category.slug),
                  size: 20,
                  color: isSelected
                      ? AppColors.secondary
                      : AppColors.primary,
                ),
              ),
            ),
            const SizedBox(width: AppSpacing.sm),
            Expanded(
              child: Text(
                category.name,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 13,
                  height: 1.1,
                  fontWeight: isSelected
                      ? FontWeight.w700
                      : FontWeight.w500,
                  color: isSelected ? AppColors.secondary : AppColors.text,
                ),
              ),
            ),
            if (isSelected) ...[
              const SizedBox(width: AppSpacing.xs),
              Container(
                width: 18,
                height: 18,
                decoration: const BoxDecoration(
                  color: AppColors.secondary,
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.check,
                  size: 12,
                  color: Colors.white,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  IconData _iconForCategory(String slug) {
    return switch (slug) {
      'temizlik' => Icons.cleaning_services_rounded,
      'tadilat' => Icons.handyman_rounded,
      'nakliyat' => Icons.local_shipping_rounded,
      'elektrik' => Icons.electrical_services_rounded,
      'tesisat' => Icons.plumbing_rounded,
      'boya' => Icons.format_paint_rounded,
      'mobilya' => Icons.chair_rounded,
      'klima' => Icons.ac_unit_rounded,
      'televizyon' => Icons.tv_rounded,
      'bilgisayar' => Icons.computer_rounded,
      'beyaz-esya' || 'beyaz_esya' => Icons.kitchen_rounded,
      'camasir-makinesi' ||
      'camasir_makinesi' => Icons.local_laundry_service_rounded,
      'bulasik-makinesi' || 'bulasik_makinesi' => Icons.local_cafe_rounded,
      'kombi' => Icons.whatshot_rounded,
      'bahce' => Icons.yard_rounded,
      'cati' => Icons.roofing_rounded,
      'kamera' => Icons.videocam_rounded,
      'otomobil' || 'araba' => Icons.directions_car_rounded,
      'cep-telefonu' || 'telefon' => Icons.phone_android_rounded,
      'fotograf' || 'fotografci' => Icons.camera_alt_rounded,
      'evcil-hayvan' || 'pet' => Icons.pets_rounded,
      'ozel-ders' || 'egitim' => Icons.school_rounded,
      'saglik' => Icons.medical_services_rounded,
      'guvenlik' => Icons.security_rounded,
      _ => Icons.build_circle_rounded,
    };
  }
}
