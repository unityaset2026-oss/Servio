import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_radius.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../catalog/presentation/controllers/catalog_providers.dart';

class CustomerSetupCategoryChips extends ConsumerStatefulWidget {
  const CustomerSetupCategoryChips({
    super.key,
    required this.selectedCategories,
    this.onChanged,
  });

  final Set<String> selectedCategories;
  final VoidCallback? onChanged;

  @override
  ConsumerState<CustomerSetupCategoryChips> createState() =>
      _CustomerSetupCategoryChipsState();
}

class _CustomerSetupCategoryChipsState
    extends ConsumerState<CustomerSetupCategoryChips> {
  @override
  Widget build(BuildContext context) {
    final categoriesAsync = ref.watch(activeCategoriesProvider);

    return categoriesAsync.when(
      data: (categories) {
        if (categories.isEmpty) {
          return const Text(
            'Gösterilecek hizmet alanı bulunamadı.',
            style: TextStyle(fontSize: 13, color: AppColors.textSecondary),
          );
        }
        return Wrap(
          spacing: AppSpacing.xs,
          runSpacing: AppSpacing.xs,
          children: categories.map((category) {
            final isSelected = widget.selectedCategories.contains(category.id);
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
              onSelected: (selected) {
                if (selected) {
                  widget.selectedCategories.add(category.id);
                } else {
                  widget.selectedCategories.remove(category.id);
                }
                widget.onChanged?.call();
              },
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
        'Kategoriler yüklenemedi. Daha sonra tekrar deneyin.',
        style: TextStyle(fontSize: 13, color: AppColors.error),
      ),
    );
  }
}
