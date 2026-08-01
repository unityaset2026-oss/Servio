import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/constants/route_paths.dart';
import '../../../../core/localization/l10n_extensions.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../favorites/presentation/widgets/favorite_toggle_button.dart';
import '../controllers/catalog_providers.dart';
import '../widgets/provider_filter_sheet.dart';
import '../widgets/provider_search_bar.dart';
import '../widgets/provider_search_empty_state.dart';
import '../widgets/provider_search_result_card.dart';

class ProviderSearchScreen extends ConsumerStatefulWidget {
  const ProviderSearchScreen({
    super.key,
    this.initialCategoryId,
    this.initialCity,
    this.initialDistrict,
  });

  final String? initialCategoryId;
  final String? initialCity;
  final String? initialDistrict;

  @override
  ConsumerState<ProviderSearchScreen> createState() =>
      _ProviderSearchScreenState();
}

class _ProviderSearchScreenState extends ConsumerState<ProviderSearchScreen> {
  String? _appliedInitialCategoryId;
  String? _appliedInitialCity;
  String? _appliedInitialDistrict;
  bool _hasAppliedInitialSearch = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _applyInitialSearch();
    });
  }

  @override
  void didUpdateWidget(covariant ProviderSearchScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.initialCategoryId != widget.initialCategoryId ||
        oldWidget.initialCity != widget.initialCity ||
        oldWidget.initialDistrict != widget.initialDistrict) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        _applyInitialSearch();
      });
    }
  }

  void _applyInitialSearch() {
    if (!mounted ||
        (_hasAppliedInitialSearch &&
            _appliedInitialCategoryId == widget.initialCategoryId &&
            _appliedInitialCity == widget.initialCity &&
            _appliedInitialDistrict == widget.initialDistrict)) {
      return;
    }

    _appliedInitialCategoryId = widget.initialCategoryId;
    _appliedInitialCity = widget.initialCity;
    _appliedInitialDistrict = widget.initialDistrict;
    _hasAppliedInitialSearch = true;
    ref
        .read(providerSearchControllerProvider.notifier)
        .search(
          ProviderSearchFilters(
            categoryId: widget.initialCategoryId,
            city: widget.initialCity,
            district: widget.initialDistrict,
          ),
        );
  }

  void _openFilterSheet() {
    final currentFilters = ref.read(providerSearchControllerProvider).filters;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (_) => ProviderFilterSheet(
        filters: currentFilters,
        onApply: (filters) {
          ref.read(providerSearchControllerProvider.notifier).search(filters);
          context.pop();
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final state = ref.watch(providerSearchControllerProvider);

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.searchProvider),
        actions: [
          IconButton(
            tooltip: 'Haritada gör',
            onPressed: () => context.push(_buildMapRoute(state.filters)),
            icon: const Icon(Icons.map_outlined),
          ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(AppSpacing.md),
            child: ProviderSearchBar(
              value: state.filters.query ?? '',
              onChanged: (query) {
                final filters = state.filters.copyWith(query: query);
                ref
                    .read(providerSearchControllerProvider.notifier)
                    .search(filters);
              },
              onFilterTap: _openFilterSheet,
            ),
          ),
          if (state.filters.hasActiveFilters)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
              child: Row(
                children: [
                  Text(
                    l10n.filtersActive,
                    style: const TextStyle(fontSize: 12),
                  ),
                  TextButton(
                    onPressed: () {
                      ref
                          .read(providerSearchControllerProvider.notifier)
                          .search(
                            state.filters.copyWith(
                              sortBy: 'rating',
                              clearCategory: true,
                              clearCity: true,
                              clearDistrict: true,
                              clearMinRating: true,
                            ),
                          );
                    },
                    child: Text(
                      l10n.clearFilters,
                      style: const TextStyle(fontSize: 12),
                    ),
                  ),
                ],
              ),
            ),
          Expanded(child: _buildBody(state)),
        ],
      ),
    );
  }

  String _buildMapRoute(ProviderSearchFilters filters) {
    final query = <String, String>{};
    if (filters.categoryId != null) {
      query['categoryId'] = filters.categoryId!;
    }
    if (filters.city != null && filters.city!.trim().isNotEmpty) {
      query['city'] = filters.city!.trim();
    }
    if (filters.district != null && filters.district!.trim().isNotEmpty) {
      query['district'] = filters.district!.trim();
    }

    if (query.isEmpty) return RoutePaths.providerMap;
    return Uri(path: RoutePaths.providerMap, queryParameters: query).toString();
  }

  Widget _buildBody(ProviderSearchState state) {
    if (state.isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (state.failure != null) {
      return Center(child: Text(state.failure!.message));
    }

    if (state.results.isEmpty) {
      return ProviderSearchEmptyState(
        hasFilters: state.filters.hasActiveFilters,
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.only(top: AppSpacing.sm),
      itemCount: state.results.length,
      itemBuilder: (context, index) {
        final result = state.results[index];
        return ProviderSearchResultCard(
          result: result,
          onTap: () {
            context.push(RoutePaths.providerPublicProfile, extra: result.id);
          },
          favoriteIcon: FavoriteToggleButton(providerId: result.id, size: 20),
        );
      },
    );
  }
}
