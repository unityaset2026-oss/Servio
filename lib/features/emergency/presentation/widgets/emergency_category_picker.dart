import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/localization/l10n_extensions.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_radius.dart';
import '../../../catalog/domain/category.dart';
import '../../../catalog/presentation/controllers/catalog_providers.dart';
import '../../../catalog/presentation/widgets/category_icon_resolver.dart';

class EmergencyCategoryPicker extends ConsumerWidget {
  const EmergencyCategoryPicker({
    super.key,
    required this.selectedId,
    required this.selectedName,
    required this.onSelected,
    this.needsConfirmation = false,
  });

  final String? selectedId;
  final String? selectedName;
  final void Function(String id, String name) onSelected;
  final bool needsConfirmation;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final categoriesAsync = ref.watch(activeCategoriesProvider);

    return ListTile(
      contentPadding: EdgeInsets.zero,
      leading: const Icon(Icons.category_rounded, color: AppColors.secondary),
      title: Text(
        selectedName ?? context.l10n.selectCategory,
        style: theme.textTheme.bodyLarge?.copyWith(
          color: selectedName != null ? AppColors.text : AppColors.textMuted,
        ),
      ),
      subtitle: Text(
        needsConfirmation
            ? context.l10n.categoryUnclear
            : context.l10n.emergencyHelpArea,
        style: theme.textTheme.bodySmall?.copyWith(
          color: needsConfirmation ? AppColors.warning : AppColors.textMuted,
        ),
      ),
      trailing: const Icon(Icons.chevron_right_rounded),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppRadius.md),
        side: BorderSide(
          color: needsConfirmation ? AppColors.warning : AppColors.border,
        ),
      ),
      onTap: () async {
        final categories = categoriesAsync.valueOrNull;
        if (categories == null || categories.isEmpty) {
          return;
        }
        final result = await showDialog<({String id, String name})>(
          context: context,
          builder: (_) => _EmergencyCategoryDialog(categories: categories),
        );
        if (result != null) {
          onSelected(result.id, result.name);
        }
      },
    );
  }
}

class _EmergencyCategoryDialog extends StatelessWidget {
  const _EmergencyCategoryDialog({required this.categories});

  final List<Category> categories;

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(context.l10n.selectCategoryTitle),
      content: SizedBox(
        width: double.maxFinite,
        child: ListView.builder(
          shrinkWrap: true,
          itemCount: categories.length,
          itemBuilder: (context, index) {
            final cat = categories[index];
            return ListTile(
              leading: Icon(categoryIconFor(cat), color: AppColors.secondary),
              title: Text(cat.name),
              onTap: () {
                Navigator.of(context).pop((id: cat.id, name: cat.name));
              },
            );
          },
        ),
      ),
    );
  }
}
