import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../../../core/constants/route_paths.dart';
import '../../../../core/localization/l10n_extensions.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_radius.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../catalog/presentation/controllers/catalog_providers.dart';
import '../../domain/campaign.dart';
import '../controllers/srv_providers.dart';

class CampaignsScreen extends ConsumerStatefulWidget {
  const CampaignsScreen({super.key});

  @override
  ConsumerState<CampaignsScreen> createState() => _CampaignsScreenState();
}

class _CampaignsScreenState extends ConsumerState<CampaignsScreen> {
  String? _selectedCategoryId;

  @override
  void initState() {
    super.initState();
    Future.microtask(() {
      final filters = ref.read(campaignFiltersProvider);
      if (filters.categoryId != null) {
        setState(() => _selectedCategoryId = filters.categoryId);
      }
    });
  }

  void _refresh() {
    ref.invalidate(activeCampaignsProvider);
  }

  void _onCategorySelected(String? categoryId) {
    setState(() => _selectedCategoryId = categoryId);
    ref.read(campaignFiltersProvider.notifier).state =
        ref.read(campaignFiltersProvider).copyWith(
              categoryId: categoryId,
              clearCategory: categoryId == null,
            );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final campaignsAsync = ref.watch(activeCampaignsProvider);

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: Text(l10n.campaignsViewTitle),
        backgroundColor: AppColors.background,
        foregroundColor: AppColors.text,
        titleTextStyle: const TextStyle(
          color: AppColors.text,
          fontSize: 18,
          fontWeight: FontWeight.w700,
          height: 1.25,
        ),
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0.5,
      ),
      body: SafeArea(
        child: Column(
          children: [
            _CategoryFilterChips(
              selectedCategoryId: _selectedCategoryId,
              onSelected: _onCategorySelected,
            ),
            Expanded(
              child: campaignsAsync.when(
                data: (campaigns) => _buildCampaignList(context, campaigns),
                loading: () =>
                    const Center(child: CircularProgressIndicator()),
                error: (err, _) => _buildError(err.toString()),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCampaignList(BuildContext context, List<Campaign> campaigns) {
    if (campaigns.isEmpty) {
      return _buildEmpty();
    }

    final boosted =
        campaigns.where((c) => c.isBoosted).toList();
    final regular =
        campaigns.where((c) => !c.isBoosted).toList();

    return RefreshIndicator(
      onRefresh: () async => _refresh(),
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(
          parent: BouncingScrollPhysics(),
        ),
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.md,
          AppSpacing.sm,
          AppSpacing.md,
          AppSpacing.xxl,
        ),
        children: [
          if (boosted.isNotEmpty) ...[
            Padding(
              padding: const EdgeInsets.only(
                  left: AppSpacing.xxs, bottom: AppSpacing.sm),
              child: Row(
                children: [
                  const Icon(Icons.auto_awesome_rounded,
                      size: 18, color: AppColors.secondary),
                  const SizedBox(width: AppSpacing.xxs),
                  Text(
                    context.l10n.featuredCampaigns,
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w700,
                      color: AppColors.text,
                    ),
                  ),
                ],
              ),
            ),
            ...boosted.map((campaign) => Padding(
                  padding: const EdgeInsets.only(bottom: AppSpacing.sm),
                  child: _CampaignCard(campaign: campaign),
                )),
            if (regular.isNotEmpty)
              Padding(
                padding: const EdgeInsets.only(
                    left: AppSpacing.xxs,
                    top: AppSpacing.md,
                    bottom: AppSpacing.sm),
                child: Text(
                  context.l10n.allCampaigns,
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                    color: AppColors.text,
                  ),
                ),
              ),
          ],
          ...regular.map((campaign) => Padding(
                padding: const EdgeInsets.only(bottom: AppSpacing.sm),
                child: _CampaignCard(campaign: campaign),
              )),
        ],
      ),
    );
  }

  Widget _buildEmpty() {
    final l10n = context.l10n;
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.xl),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 80,
              height: 80,
              decoration: BoxDecoration(
                color: AppColors.secondary.withValues(alpha: 0.1),
                shape: BoxShape.circle,
              ),
              child: Icon(Icons.campaign_outlined,
                  size: 40,
                  color: AppColors.secondary.withValues(alpha: 0.6)),
            ),
            const SizedBox(height: AppSpacing.lg),
            Text(
              l10n.campaignNotFound,
              style: const TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.w700,
                color: AppColors.text,
              ),
            ),
            const SizedBox(height: AppSpacing.xs),
            Text(
              l10n.noActiveCampaigns,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 15,
                color: AppColors.textSecondary,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildError(String message) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.xl),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.error_outline_rounded,
                size: 48, color: AppColors.error),
            const SizedBox(height: AppSpacing.md),
            Text(message,
                textAlign: TextAlign.center,
                style: const TextStyle(color: AppColors.error)),
          ],
        ),
      ),
    );
  }
}

class _CategoryFilterChips extends ConsumerWidget {
  const _CategoryFilterChips({required this.selectedCategoryId, required this.onSelected});

  final String? selectedCategoryId;
  final ValueChanged<String?> onSelected;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final categoriesAsync = ref.watch(activeCategoriesProvider);

    return categoriesAsync.when(
      data: (categories) {
        return SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.md,
            vertical: AppSpacing.sm,
          ),
          child: Row(
            children: [
              Padding(
                padding: const EdgeInsets.only(right: AppSpacing.xs),
                child: FilterChip(
                  label: Text(l10n.allLabel),
                  selected: selectedCategoryId == null,
                  onSelected: (_) => onSelected(null),
                  selectedColor: AppColors.secondary.withValues(alpha: 0.12),
                  checkmarkColor: AppColors.secondary,
                  labelStyle: TextStyle(
                    fontSize: 13,
                    fontWeight:
                        selectedCategoryId == null ? FontWeight.w700 : FontWeight.w500,
                    color: selectedCategoryId == null
                        ? AppColors.secondary
                        : AppColors.textSecondary,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(AppRadius.pill),
                    side: BorderSide(
                      color: selectedCategoryId == null
                          ? AppColors.secondary.withValues(alpha: 0.3)
                          : AppColors.border,
                    ),
                  ),
                  backgroundColor: AppColors.surface,
                  elevation: 0,
                  pressElevation: 0,
                ),
              ),
              ...categories.map((category) {
                final isSelected = selectedCategoryId == category.id;
                return Padding(
                  padding: const EdgeInsets.only(right: AppSpacing.xs),
                  child: FilterChip(
                    label: Text(category.name),
                    selected: isSelected,
                    onSelected: (_) {
                      onSelected(isSelected ? null : category.id);
                    },
                    selectedColor: AppColors.secondary.withValues(alpha: 0.12),
                    checkmarkColor: AppColors.secondary,
                    labelStyle: TextStyle(
                      fontSize: 13,
                      fontWeight:
                          isSelected ? FontWeight.w700 : FontWeight.w500,
                      color: isSelected
                          ? AppColors.secondary
                          : AppColors.textSecondary,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(AppRadius.pill),
                      side: BorderSide(
                        color: isSelected
                            ? AppColors.secondary.withValues(alpha: 0.3)
                            : AppColors.border,
                      ),
                    ),
                    backgroundColor: AppColors.surface,
                    elevation: 0,
                    pressElevation: 0,
                  ),
                );
              }),
            ],
          ),
        );
      },
      loading: () => const SizedBox.shrink(),
      error: (_, _) => const SizedBox.shrink(),
    );
  }
}

class _CampaignCard extends StatelessWidget {
  const _CampaignCard({required this.campaign});

  final Campaign campaign;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final locale = Localizations.localeOf(context);
    final dateRange =
        '${DateFormat('d MMM', locale.languageCode).format(campaign.startDate)} - ${DateFormat('d MMM yyyy', locale.languageCode).format(campaign.endDate)}';

    return GestureDetector(
      onTap: () {
        context.push(
          RoutePaths.campaignDetail.replaceAll(
            ':campaignId',
            campaign.id,
          ),
        );
      },
      child: Container(
        padding: const EdgeInsets.all(AppSpacing.md),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(AppRadius.lg),
          border: Border.all(color: AppColors.border.withValues(alpha: 0.7)),
          boxShadow: const [
            BoxShadow(
              color: AppColors.shadow,
              blurRadius: 10,
              offset: Offset(0, 4),
            ),
          ],
        ),
        child: Row(
          children: [
            Container(
              width: 56,
              height: 56,
              decoration: BoxDecoration(
                color: AppColors.secondary.withValues(alpha: 0.08),
                borderRadius: BorderRadius.circular(AppRadius.md),
              ),
              child: campaign.imageUrl != null
                  ? ClipRRect(
                      borderRadius: BorderRadius.circular(AppRadius.md),
                      child: Image.network(
                        campaign.imageUrl!,
                        fit: BoxFit.cover,
                        errorBuilder: (_, _, _) => const Icon(
                          Icons.campaign_outlined,
                          color: AppColors.secondary,
                          size: 24,
                        ),
                      ),
                    )
                  : const Icon(Icons.campaign_outlined,
                      color: AppColors.secondary, size: 24),
            ),
            const SizedBox(width: AppSpacing.sm),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          campaign.title,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w700,
                            color: AppColors.text,
                          ),
                        ),
                      ),
                      if (campaign.isBoosted) ...[
                        const SizedBox(width: AppSpacing.xxs),
                        const Icon(Icons.auto_awesome_rounded,
                            size: 14, color: AppColors.secondary),
                      ],
                    ],
                  ),
                  const SizedBox(height: AppSpacing.xxs),
                  Text(
                    campaign.description ?? '',
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 13,
                      color: AppColors.textSecondary,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.xs),
                  Row(
                    children: [
                      _Badge(
                        label: l10n.discountPercent(
                          campaign.discountRate.toStringAsFixed(0),
                        ),
                        color: AppColors.success,
                      ),
                      const SizedBox(width: AppSpacing.xs),
                      if (campaign.city != null)
                        _Badge(
                          label: campaign.city!,
                          color: AppColors.primary,
                        ),
                      const Spacer(),
                      Text(
                        dateRange,
                        style: const TextStyle(
                          fontSize: 11,
                          color: AppColors.textMuted,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Badge extends StatelessWidget {
  const _Badge({required this.label, required this.color});

  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.xs,
        vertical: AppSpacing.xxs / 2,
      ),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(AppRadius.pill),
      ),
      child: Text(
        label,
        style: TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.w600,
          color: color,
        ),
      ),
    );
  }
}
