import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/constants/route_paths.dart';
import '../../../../core/localization/l10n_extensions.dart';
import '../../../../core/router/app_shell.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_radius.dart';
import '../../../../core/theme/app_spacing.dart';
import '../controllers/customer_home_provider.dart';
import '../widgets/home_category_chips.dart';
import '../widgets/home_identity_widgets.dart';
import '../widgets/home_section_header.dart';
import '../widgets/home_service_card.dart';
import '../../../auth/presentation/controllers/auth_providers.dart';
import '../../../profile/presentation/controllers/profile_view_providers.dart';
import '../../domain/category.dart';

class CustomerHomeScreen extends ConsumerWidget {
  const CustomerHomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final homeData = ref.watch(customerHomeDataProvider);
    final nearbyCity = homeData.valueOrNull?.nearbyCity;
    final nearbyDistrict = homeData.valueOrNull?.nearbyDistrict;

    return RefreshIndicator(
      onRefresh: () async => ref.invalidate(customerHomeDataProvider),
      child: CustomScrollView(
        slivers: [
          const _CustomerSliverHeader(),
          const _CustomerGreeting(),
          const SliverToBoxAdapter(child: SizedBox(height: AppSpacing.md)),
          const SliverToBoxAdapter(child: _SearchEntry()),
          const SliverToBoxAdapter(child: SizedBox(height: AppSpacing.xl)),
          const SliverToBoxAdapter(child: _EmergencyBanner()),
          const SliverToBoxAdapter(child: SizedBox(height: AppSpacing.xl)),
          const SliverToBoxAdapter(child: _CampaignBanner()),
          const SliverToBoxAdapter(child: SizedBox(height: AppSpacing.xl)),
          SliverToBoxAdapter(child: _CategorySection(homeData: homeData)),
          const SliverToBoxAdapter(child: SizedBox(height: AppSpacing.lg)),
          SliverToBoxAdapter(
            child: HomeSectionHeader(
              title: context.l10n.nearbyProviders,
              actionLabel: context.l10n.viewAllTitle,
              onActionTap: () => context.go(
                _buildNearbyProvidersRoute(
                  city: nearbyCity,
                  district: nearbyDistrict,
                ),
              ),
            ),
          ),
          const SliverToBoxAdapter(child: SizedBox(height: AppSpacing.md)),
          SliverToBoxAdapter(child: _NearbyProviders(homeData: homeData)),
          const SliverToBoxAdapter(child: SizedBox(height: AppSpacing.lg)),
        ],
      ),
    );
  }

  String _buildNearbyProvidersRoute({String? city, String? district}) {
    final query = <String, String>{};
    if (city != null && city.trim().isNotEmpty) {
      query['city'] = city.trim();
    }
    if (district != null && district.trim().isNotEmpty) {
      query['district'] = district.trim();
    }

    if (query.isEmpty) return RoutePaths.providerSearch;
    return Uri(
      path: RoutePaths.providerSearch,
      queryParameters: query,
    ).toString();
  }
}

class _CustomerSliverHeader extends StatelessWidget {
  const _CustomerSliverHeader();

  @override
  Widget build(BuildContext context) {
    return SliverAppBar(
      pinned: true,
      floating: false,
      backgroundColor: AppColors.primary,
      surfaceTintColor: AppColors.primary,
      elevation: 0,
      scrolledUnderElevation: 0,
      centerTitle: true,
      title: const HomeServioWordmark(),
    );
  }
}

class _CustomerGreeting extends ConsumerWidget {
  const _CustomerGreeting();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final auth = ref.watch(authControllerProvider);
    final uid = auth.session?.user.id;

    String name = '';
    String location = '';

    if (uid != null) {
      final view = ref.watch(profileViewProvider(uid)).valueOrNull;
      if (view?.profile != null) {
        final p = view!.profile!;
        name = p.fullName;
        if (p.district != null && p.city != null) {
          location = '${p.district}, ${p.city}';
        }
      }
    }

    if (name.isEmpty) name = auth.session?.user.fullName ?? '';

    return SliverToBoxAdapter(
      child: Container(
        color: AppColors.primary,
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const HomeRolePill(label: 'Bireysel'),
                IconButton(
                   tooltip: context.l10n.notifications,
                  color: AppColors.surface,
                  icon: const Icon(Icons.notifications_outlined),
                  onPressed: () => context.push(RoutePaths.notifications),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.sm),
            Text.rich(
              TextSpan(
                  text: name.isNotEmpty ? context.l10n.helloNamePrefix : '',
                children: [
                  if (name.isNotEmpty)
                    TextSpan(
                      text: name,
                      style: theme.textTheme.headlineMedium?.copyWith(
                        color: AppColors.secondary,
                      ),
                    ),
                ],
              ),
              style: theme.textTheme.headlineMedium?.copyWith(
                color: AppColors.surface,
              ),
            ),
            if (location.isNotEmpty) ...[
              const SizedBox(height: AppSpacing.xs),
              Text(
                location,
                style: theme.textTheme.labelMedium?.copyWith(
                  color: AppColors.surface.withValues(alpha: 0.75),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _SearchEntry extends StatelessWidget {
  const _SearchEntry();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
      child: Material(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppRadius.md),
        child: InkWell(
          borderRadius: BorderRadius.circular(AppRadius.md),
          onTap: () => NavigationShellProvider.of(context)?.goToTab(1),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 18),
            child: Row(
              children: [
                Icon(Icons.search_rounded, color: AppColors.textMuted),
                SizedBox(width: AppSpacing.sm),
                Expanded(child: Text(context.l10n.searchHintCatalog)),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _EmergencyBanner extends StatelessWidget {
  const _EmergencyBanner();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
      child: Material(
        color: AppColors.secondary,
        borderRadius: BorderRadius.circular(AppRadius.md),
        child: InkWell(
          borderRadius: BorderRadius.circular(AppRadius.md),
          onTap: () => context.push(RoutePaths.emergencyRequest),
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.md),
            child: Row(
              children: [
                const CircleAvatar(
                  backgroundColor: AppColors.surface,
                  child: Icon(Icons.bolt_rounded, color: AppColors.secondary),
                ),
                const SizedBox(width: AppSpacing.md),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        context.l10n.needEmergencyServiceTitle,
                        style: theme.textTheme.titleMedium?.copyWith(
                          color: AppColors.surface,
                        ),
                      ),
                      Text(
                        context.l10n.callNearestProvider,
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: AppColors.surface.withValues(alpha: 0.9),
                        ),
                      ),
                    ],
                  ),
                ),
                const Icon(
                  Icons.chevron_right_rounded,
                  color: AppColors.surface,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _CategorySection extends ConsumerWidget {
  const _CategorySection({required this.homeData});

  final AsyncValue<CustomerHomeData> homeData;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return homeData.when(
      loading: () => const SizedBox.shrink(),
      error: (_, _) => const SizedBox.shrink(),
      data: (data) {
        if (data.categories.isEmpty) return const SizedBox.shrink();
        final chips = data.categories
            .map(
              (c) => HomeCategoryChip(
                label: c.name,
                icon: _categoryIcon(c),
                onTap: () => context.go(
                  '${RoutePaths.providerSearch}?categoryId=${Uri.encodeComponent(c.id)}',
                ),
              ),
            )
            .toList();
        return HomeCategoryChips(categories: chips);
      },
    );
  }
}

class _NearbyProviders extends ConsumerWidget {
  const _NearbyProviders({required this.homeData});

  final AsyncValue<CustomerHomeData> homeData;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return homeData.when(
      loading: () => const Padding(
        padding: EdgeInsets.all(AppSpacing.lg),
        child: Center(child: CircularProgressIndicator()),
      ),
      error: (_, _) => const SizedBox.shrink(),
      data: (data) {
        if (data.nearbyProviders.isEmpty) {
          return Padding(
            padding: EdgeInsets.symmetric(horizontal: AppSpacing.lg),
            child: Text(
              context.l10n.noProvidersNearby,
              style: TextStyle(color: AppColors.textSecondary, fontSize: 13),
            ),
          );
        }
        return SizedBox(
          height: 200,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
            itemCount: data.nearbyProviders.take(4).length,
            separatorBuilder: (_, _) => const SizedBox(width: AppSpacing.sm),
            itemBuilder: (context, index) {
              final p = data.nearbyProviders[index];
              return SizedBox(
                width: 240,
                child: HomeServiceCard(
                  title: p.title ?? p.fullName ?? context.l10n.providerFallback,
                  category: p.categoryName ?? '',
                  price: '',
                  rating: p.avgRating ?? 0,
                  reviewCount: p.totalReviews ?? 0,
                  imageUrl: p.portfolioImageUrl ?? p.avatarUrl,
                  isBoosted: p.isBoosted,
                  onTap: () => context.push(
                    RoutePaths.providerPublicProfile,
                    extra: p.id,
                  ),
                ),
              );
            },
          ),
        );
      },
    );
  }
}

IconData _categoryIcon(Category category) {
  final text = '${category.slug} ${category.name} ${category.icon ?? ''}'
      .toLowerCase();

  if (text.contains('temiz')) return Icons.cleaning_services_rounded;
  if (text.contains('elektr')) return Icons.electrical_services_rounded;
  if (text.contains('tesisat') || text.contains('su')) {
    return Icons.plumbing_rounded;
  }
  if (text.contains('klima') || text.contains('kombi')) {
    return Icons.ac_unit_rounded;
  }
  if (text.contains('boya')) return Icons.format_paint_rounded;
  if (text.contains('nakliye') ||
      text.contains('tasima') ||
      text.contains('taşıma')) {
    return Icons.local_shipping_rounded;
  }
  if (text.contains('tamir') || text.contains('onar')) {
    return Icons.handyman_rounded;
  }
  if (text.contains('oto') || text.contains('arac') || text.contains('araç')) {
    return Icons.car_repair_rounded;
  }
  if (text.contains('bahce') || text.contains('bahçe')) {
    return Icons.yard_rounded;
  }
  if (text.contains('guven') || text.contains('güven')) {
    return Icons.security_rounded;
  }

  return Icons.home_repair_service_rounded;
}

class _CampaignBanner extends StatelessWidget {
  const _CampaignBanner();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
      child: Material(
        color: AppColors.secondary.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(AppRadius.md),
        child: InkWell(
          borderRadius: BorderRadius.circular(AppRadius.md),
          onTap: () => context.push(RoutePaths.campaigns),
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.md),
            child: Row(
              children: [
                const CircleAvatar(
                  backgroundColor: AppColors.secondary,
                  child: Icon(Icons.campaign_rounded, color: AppColors.surface),
                ),
                const SizedBox(width: AppSpacing.md),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Kampanyalar',
                        style: theme.textTheme.titleMedium?.copyWith(
                          color: AppColors.text,
                        ),
                      ),
                      Text(
                        context.l10n.discoverCampaigns,
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: AppColors.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
                const Icon(
                  Icons.chevron_right_rounded,
                  color: AppColors.textSecondary,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
