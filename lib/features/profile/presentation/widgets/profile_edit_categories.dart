import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_radius.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../catalog/domain/category.dart';
import 'profile_edit_section_card.dart';

class ProfileEditCategories extends StatelessWidget {
  const ProfileEditCategories({
    super.key,
    required this.categoriesAsync,
    required this.selectedCategories,
    required this.onCategorySelected,
  });

  final AsyncValue<List<Category>> categoriesAsync;
  final Set<String> selectedCategories;
  final void Function(String categoryId, bool selected) onCategorySelected;

  @override
  Widget build(BuildContext context) {
    return ProfileEditSectionCard(
      icon: Icons.category_rounded,
      title: 'Tercih Edilen Kategoriler',
      children: [
        const SizedBox(height: AppSpacing.md),
        categoriesAsync.when(
          data: (categories) {
            if (categories.isEmpty) {
              return const Text(
                'Gösterilecek hizmet alanı bulunamadı.',
                style: TextStyle(
                  fontSize: 13,
                  color: AppColors.textSecondary,
                ),
              );
            }
            return Wrap(
              spacing: AppSpacing.xs,
              runSpacing: AppSpacing.xs,
              children: categories.map((category) {
                final isSelected = selectedCategories.contains(category.id);
                return FilterChip(
                  label: Text(
                    category.name,
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: isSelected ? AppColors.surface : AppColors.text,
                    ),
                  ),
                  selected: isSelected,
                  onSelected: (selected) =>
                      onCategorySelected(category.id, selected),
                  backgroundColor: AppColors.surfaceVariant,
                  selectedColor: AppColors.secondary,
                  checkmarkColor: AppColors.surface,
                  side: BorderSide.none,
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.sm + 2,
                    vertical: AppSpacing.xs + 2,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(AppRadius.pill),
                  ),
                );
              }).toList(),
            );
          },
          loading: () => const LinearProgressIndicator(minHeight: 2),
          error: (_, _) => const Text(
            'Kategoriler yüklenemedi.',
            style: TextStyle(fontSize: 13, color: AppColors.error),
          ),
        ),
      ],
    );
  }
}
