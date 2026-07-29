import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:latlong2/latlong.dart';

import '../../../../core/constants/route_paths.dart';
import '../../../../core/localization/l10n_extensions.dart';
import '../../../../core/router/app_shell.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_radius.dart';
import '../../../../core/theme/app_spacing.dart';
import '../controllers/customer_home_provider.dart';
import '../../domain/provider_search_result.dart';
import '../widgets/category_icon_resolver.dart';
import '../widgets/home_category_chips.dart';
import '../widgets/home_identity_widgets.dart';
import '../../../auth/presentation/controllers/auth_providers.dart';
import '../../../profile/presentation/controllers/profile_view_providers.dart';

class CustomerHomeScreen extends ConsumerWidget {
  const CustomerHomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final homeData = ref.watch(customerHomeDataProvider);
    return RefreshIndicator(
      onRefresh: () async => ref.invalidate(customerHomeDataProvider),
      child: CustomScrollView(
        slivers: [
          const _CustomerSliverHeader(),
          const _CustomerGreeting(),
          const SliverToBoxAdapter(child: SizedBox(height: AppSpacing.md)),
          const SliverToBoxAdapter(child: _SearchEntry()),
          const SliverToBoxAdapter(child: SizedBox(height: AppSpacing.xl)),
          const SliverToBoxAdapter(child: _QuickActionsRow()),
          const SliverToBoxAdapter(child: SizedBox(height: AppSpacing.xl)),
          SliverToBoxAdapter(child: _CategorySection(homeData: homeData)),
          const SliverToBoxAdapter(child: SizedBox(height: AppSpacing.lg)),
          SliverToBoxAdapter(child: _NearbyMapSection(homeData: homeData)),
          const SliverToBoxAdapter(child: SizedBox(height: AppSpacing.lg)),
        ],
      ),
    );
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
                Row(
                  children: [
                    IconButton(
                      tooltip: 'Harita',
                      color: AppColors.surface,
                      icon: const Icon(Icons.map_outlined),
                      onPressed: () => context.push(RoutePaths.providerMap),
                    ),
                    IconButton(
                      tooltip: context.l10n.notifications,
                      color: AppColors.surface,
                      icon: const Icon(Icons.notifications_outlined),
                      onPressed: () => context.push(RoutePaths.notifications),
                    ),
                  ],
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

class _QuickActionsRow extends StatelessWidget {
  const _QuickActionsRow();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
      child: const Row(
        children: [
          Expanded(
            child: _QuickActionCard(
              title: 'Acil Servis',
              subtitle: 'En yakını çağır',
              icon: Icons.bolt_rounded,
              route: RoutePaths.emergencyRequest,
              filled: true,
            ),
          ),
          SizedBox(width: AppSpacing.sm),
          Expanded(
            child: _QuickActionCard(
              title: 'Kampanyalar',
              subtitle: 'Fırsatları keşfet',
              icon: Icons.campaign_rounded,
              route: RoutePaths.campaigns,
            ),
          ),
        ],
      ),
    );
  }
}

class _QuickActionCard extends StatelessWidget {
  const _QuickActionCard({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.route,
    this.filled = false,
  });

  final String title;
  final String subtitle;
  final IconData icon;
  final String route;
  final bool filled;

  @override
  Widget build(BuildContext context) {
    final background = filled
        ? AppColors.secondary
        : AppColors.secondary.withValues(alpha: 0.08);
    final foreground = filled ? AppColors.surface : AppColors.text;
    final secondaryText = filled
        ? AppColors.surface.withValues(alpha: 0.88)
        : AppColors.textSecondary;
    final iconBackground = filled
        ? AppColors.surface
        : AppColors.secondary.withValues(alpha: 0.12);

    return Material(
      color: background,
      borderRadius: BorderRadius.circular(AppRadius.lg),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () => context.push(route),
        child: SizedBox(
          height: 118,
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.md),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    CircleAvatar(
                      radius: 18,
                      backgroundColor: iconBackground,
                      child: Icon(icon, color: AppColors.secondary, size: 20),
                    ),
                    const Spacer(),
                    Icon(
                      Icons.chevron_right_rounded,
                      color: filled ? AppColors.surface : AppColors.secondary,
                      size: 22,
                    ),
                  ],
                ),
                const Spacer(),
                Text(
                  title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context).textTheme.titleSmall?.copyWith(
                    color: foreground,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 0,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  subtitle,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: secondaryText,
                    height: 1.15,
                  ),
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
                icon: categoryIconFor(c),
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

class _NearbyMapSection extends StatelessWidget {
  const _NearbyMapSection({required this.homeData});

  final AsyncValue<CustomerHomeData> homeData;

  @override
  Widget build(BuildContext context) {
    final data = homeData.valueOrNull;
    final providers = data?.nearbyProviders ?? const <ProviderSearchResult>[];
    final route = _mapRoute(data);

    return Container(
      color: AppColors.primary,
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.lg,
        AppSpacing.lg,
        AppSpacing.lg,
        AppSpacing.xl,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              const Icon(
                Icons.map_outlined,
                color: AppColors.secondary,
                size: 28,
              ),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: Text(
                  'Yakınındakiler',
                  style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                    color: AppColors.surface,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 0,
                  ),
                ),
              ),
              TextButton(
                onPressed: () => context.push(route),
                style: TextButton.styleFrom(
                  foregroundColor: AppColors.secondary,
                  padding: const EdgeInsets.symmetric(horizontal: 4),
                  textStyle: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w800,
                    letterSpacing: 0,
                  ),
                ),
                child: const Text('Haritayı Aç'),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.lg),
          _NearbyMapPreview(
            providers: providers,
            isLoading: homeData.isLoading,
            onTap: () => context.push(route),
          ),
        ],
      ),
    );
  }

  String _mapRoute(CustomerHomeData? data) {
    final query = <String, String>{};
    final city = data?.nearbyCity?.trim();
    final district = data?.nearbyDistrict?.trim();
    if (city != null && city.isNotEmpty) query['city'] = city;
    if (district != null && district.isNotEmpty) query['district'] = district;
    if (query.isEmpty) return RoutePaths.providerMap;
    return Uri(path: RoutePaths.providerMap, queryParameters: query).toString();
  }
}

class _NearbyMapPreview extends StatelessWidget {
  const _NearbyMapPreview({
    required this.providers,
    required this.isLoading,
    required this.onTap,
  });

  static const _fallbackCenter = LatLng(41.0215, 29.032);
  static const _fallbackPoints = [
    LatLng(41.031, 29.015),
    LatLng(41.029, 29.025),
    LatLng(41.033, 29.039),
    LatLng(41.025, 29.047),
    LatLng(41.018, 29.048),
    LatLng(41.014, 29.039),
    LatLng(41.012, 29.026),
    LatLng(41.016, 29.017),
    LatLng(41.022, 29.021),
    LatLng(41.026, 29.032),
    LatLng(41.018, 29.031),
    LatLng(41.008, 29.051),
    LatLng(41.036, 29.052),
    LatLng(41.006, 29.014),
    LatLng(41.039, 29.028),
    LatLng(41.020, 29.057),
  ];

  final List<ProviderSearchResult> providers;
  final bool isLoading;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final points = _providerPoints();
    final center = points.isEmpty ? _fallbackCenter : _centerOf(points);
    final markerPoints = points.length < 6
        ? [...points, ..._fallbackPoints].take(16)
        : points.take(16);

    return Material(
      color: AppColors.primarySwatch.first,
      elevation: 0,
      borderRadius: BorderRadius.circular(24),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: AspectRatio(
          aspectRatio: 2.28,
          child: Stack(
            fit: StackFit.expand,
            children: [
              IgnorePointer(
                child: FlutterMap(
                  options: MapOptions(
                    initialCenter: center,
                    initialZoom: points.isEmpty ? 12 : 11.5,
                    interactionOptions: const InteractionOptions(
                      flags: InteractiveFlag.none,
                    ),
                  ),
                  children: [
                    TileLayer(
                      urlTemplate:
                          'https://{s}.basemaps.cartocdn.com/dark_all/{z}/{x}/{y}{r}.png',
                      subdomains: const ['a', 'b', 'c', 'd'],
                      userAgentPackageName: 'com.servio.app',
                    ),
                    MarkerLayer(
                      markers: [
                        Marker(
                          point: center,
                          width: 70,
                          height: 70,
                          child: const _PreviewLocationMarker(),
                        ),
                        ...markerPoints.map(
                          (point) => Marker(
                            point: point,
                            width: 46,
                            height: 46,
                            child: const _PreviewPlaceMarker(),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      AppColors.primary.withValues(alpha: 0.10),
                      AppColors.primary.withValues(alpha: 0.24),
                    ],
                  ),
                ),
              ),
              DecoratedBox(
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(24),
                  border: Border.all(
                    color: AppColors.surface.withValues(alpha: 0.08),
                    width: 1.2,
                  ),
                ),
              ),
              Positioned.fill(
                child: IgnorePointer(
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(24),
                      boxShadow: [
                        BoxShadow(
                          color: AppColors.primary.withValues(alpha: 0.45),
                          blurRadius: 26,
                          spreadRadius: -18,
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              if (isLoading)
                const Center(
                  child: CircularProgressIndicator(color: AppColors.secondary),
                ),
            ],
          ),
        ),
      ),
    );
  }

  List<LatLng> _providerPoints() {
    return providers
        .where((p) => p.latitude != null && p.longitude != null)
        .map((p) => LatLng(p.latitude!, p.longitude!))
        .toList();
  }

  LatLng _centerOf(List<LatLng> points) {
    var latitude = 0.0;
    var longitude = 0.0;
    for (final point in points) {
      latitude += point.latitude;
      longitude += point.longitude;
    }
    return LatLng(latitude / points.length, longitude / points.length);
  }
}

class _PreviewPlaceMarker extends StatelessWidget {
  const _PreviewPlaceMarker();

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: AppColors.surface,
        shape: BoxShape.circle,
        border: Border.all(color: AppColors.secondary, width: 3.2),
        boxShadow: const [
          BoxShadow(
            color: Color(0x33000000),
            blurRadius: 10,
            offset: Offset(0, 4),
          ),
        ],
      ),
      child: const Icon(
        Icons.local_cafe_rounded,
        color: AppColors.secondary,
        size: 21,
      ),
    );
  }
}

class _PreviewLocationMarker extends StatelessWidget {
  const _PreviewLocationMarker();

  @override
  Widget build(BuildContext context) {
    return Stack(
      alignment: Alignment.center,
      children: [
        DecoratedBox(
          decoration: BoxDecoration(
            color: AppColors.secondary.withValues(alpha: 0.18),
            shape: BoxShape.circle,
          ),
          child: const SizedBox.expand(),
        ),
        Container(
          width: 54,
          height: 54,
          decoration: BoxDecoration(
            color: AppColors.primary,
            shape: BoxShape.circle,
            border: Border.all(color: AppColors.secondary, width: 4),
            boxShadow: const [
              BoxShadow(
                color: Color(0x4D000000),
                blurRadius: 16,
                offset: Offset(0, 5),
              ),
            ],
          ),
          child: const Center(
            child: Text(
              'T',
              style: TextStyle(
                color: AppColors.surface,
                fontSize: 22,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
        ),
        Container(
          width: 18,
          height: 18,
          margin: const EdgeInsets.only(top: 46),
          decoration: BoxDecoration(
            color: AppColors.secondary,
            shape: BoxShape.circle,
            border: Border.all(color: AppColors.primary, width: 3),
          ),
        ),
      ],
    );
  }
}
