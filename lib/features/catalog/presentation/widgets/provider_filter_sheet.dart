import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/localization/l10n_extensions.dart';
import '../../../../core/theme/app_spacing.dart';
import '../controllers/catalog_providers.dart';

class ProviderFilterSheet extends ConsumerStatefulWidget {
  const ProviderFilterSheet({
    super.key,
    required this.filters,
    required this.onApply,
  });

  final ProviderSearchFilters filters;
  final ValueChanged<ProviderSearchFilters> onApply;

  @override
  ConsumerState<ProviderFilterSheet> createState() =>
      _ProviderFilterSheetState();
}

class _ProviderFilterSheetState extends ConsumerState<ProviderFilterSheet> {
  late String? _categoryId;
  late String? _city;
  late String? _district;
  late double? _minRating;
  late String _sortBy;

  @override
  void initState() {
    super.initState();
    _categoryId = widget.filters.categoryId;
    _city = widget.filters.city;
    _district = widget.filters.district;
    _minRating = widget.filters.minRating;
    _sortBy = widget.filters.sortBy;
  }

  @override
  Widget build(BuildContext context) {
    final categories = ref.watch(categoriesProvider).valueOrNull ?? [];

    return Padding(
      padding: const EdgeInsets.all(AppSpacing.lg),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Center(
            child: Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: Colors.grey.shade300,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          Text(
            context.l10n.filterTitle,
            style: Theme.of(context).textTheme.titleLarge,
          ),
          const SizedBox(height: AppSpacing.lg),

          // Category dropdown
          Text(
            context.l10n.category,
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: AppSpacing.xs),
          DropdownButtonFormField<String?>(
            initialValue: _categoryId,
            decoration: const InputDecoration(
              border: OutlineInputBorder(),
              contentPadding: EdgeInsets.symmetric(
                horizontal: AppSpacing.md,
                vertical: AppSpacing.sm,
              ),
            ),
            items: [
              DropdownMenuItem<String?>(
                value: null,
                child: Text(context.l10n.allFilter),
              ),
              ...categories.map(
                (cat) => DropdownMenuItem(value: cat.id, child: Text(cat.name)),
              ),
            ],
            onChanged: (value) => setState(() => _categoryId = value),
          ),
          const SizedBox(height: AppSpacing.md),

          // City
          Text(
            context.l10n.cityFilter,
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: AppSpacing.xs),
          TextFormField(
            initialValue: _city,
            decoration: InputDecoration(
              hintText: context.l10n.cityExample,
              border: OutlineInputBorder(),
              contentPadding: EdgeInsets.symmetric(
                horizontal: AppSpacing.md,
                vertical: AppSpacing.sm,
              ),
            ),
            onChanged: (value) =>
                setState(() => _city = value.isEmpty ? null : value),
          ),
          const SizedBox(height: AppSpacing.md),

          // District
          Text(
            context.l10n.districtFilter,
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: AppSpacing.xs),
          TextFormField(
            initialValue: _district,
            decoration: InputDecoration(
              hintText: context.l10n.districtExample,
              border: OutlineInputBorder(),
              contentPadding: EdgeInsets.symmetric(
                horizontal: AppSpacing.md,
                vertical: AppSpacing.sm,
              ),
            ),
            onChanged: (value) =>
                setState(() => _district = value.isEmpty ? null : value),
          ),
          const SizedBox(height: AppSpacing.md),

          // Min rating
          Text(
            context.l10n.minRatingFilter,
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: AppSpacing.xs),
          Slider(
            value: _minRating ?? 0,
            min: 0,
            max: 5,
            divisions: 5,
            label: _minRating != null
                ? '${_minRating!.toInt()}+'
                : context.l10n.allFilter,
            onChanged: (value) =>
                setState(() => _minRating = value == 0 ? null : value),
          ),
          const SizedBox(height: AppSpacing.md),

          // Sort
          Text(
            context.l10n.sortBy,
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: AppSpacing.xs),
          DropdownButtonFormField<String>(
            initialValue: _sortBy,
            decoration: const InputDecoration(
              border: OutlineInputBorder(),
              contentPadding: EdgeInsets.symmetric(
                horizontal: AppSpacing.md,
                vertical: AppSpacing.sm,
              ),
            ),
            items: [
              DropdownMenuItem(
                value: 'rating',
                child: Text(context.l10n.sortByRating),
              ),
              DropdownMenuItem(
                value: 'reviews',
                child: Text(context.l10n.sortByReviews),
              ),
              DropdownMenuItem(
                value: 'jobs',
                child: Text(context.l10n.sortByJobs),
              ),
            ],
            onChanged: (value) {
              if (value != null) setState(() => _sortBy = value);
            },
          ),
          const SizedBox(height: AppSpacing.lg),

          // Apply button
          SizedBox(
            width: double.infinity,
            child: FilledButton(
              onPressed: () {
                widget.onApply(
                  ProviderSearchFilters(
                    query: widget.filters.query,
                    categoryId: _categoryId,
                    city: _city,
                    district: _district,
                    minRating: _minRating,
                    sortBy: _sortBy,
                  ),
                );
              },
              child: Text(context.l10n.applyFilter),
            ),
          ),
          const SizedBox(height: AppSpacing.md),
        ],
      ),
    );
  }
}
