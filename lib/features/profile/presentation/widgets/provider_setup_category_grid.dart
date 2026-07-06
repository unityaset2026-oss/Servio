import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/localization/l10n_extensions.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_radius.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../catalog/presentation/controllers/catalog_providers.dart';

class ProviderSetupCategoryGrid extends ConsumerStatefulWidget {
  const ProviderSetupCategoryGrid({
    super.key,
    required this.selectedCategories,
    required this.categoryError,
    required this.onChanged,
  });

  final Set<String> selectedCategories;
  final String? categoryError;
  final VoidCallback onChanged;

  @override
  ConsumerState<ProviderSetupCategoryGrid> createState() =>
      _ProviderSetupCategoryGridState();
}

class _ProviderSetupCategoryGridState
    extends ConsumerState<ProviderSetupCategoryGrid> {
  @override
  Widget build(BuildContext context) {
    final categoriesAsync = ref.watch(activeCategoriesProvider);

    return categoriesAsync.when(
      data: (categories) {
        if (categories.isEmpty) {
          return Text(
            context.l10n.noServiceAreasFound,
            style: const TextStyle(
              fontSize: 13,
              color: AppColors.textSecondary,
            ),
          );
        }
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Wrap(
              spacing: AppSpacing.xs,
              runSpacing: AppSpacing.xs,
              children: categories.map((category) {
                final isSelected = widget.selectedCategories.contains(
                  category.id,
                );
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
                    widget.onChanged();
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
            ),
            if (widget.categoryError != null) ...[
              const SizedBox(height: AppSpacing.xs),
              Text(
                widget.categoryError!,
                style: const TextStyle(
                  color: AppColors.error,
                  fontSize: 12,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ],
        );
      },
      loading: () => const LinearProgressIndicator(minHeight: 2),
      error: (_, _) => Text(
        context.l10n.categoriesLoadFailed,
        style: const TextStyle(fontSize: 13, color: AppColors.error),
      ),
    );
  }
}
