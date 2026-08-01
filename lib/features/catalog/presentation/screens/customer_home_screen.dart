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
    final textTheme = Theme.of(context).textTheme;

    return Container(
      color: AppColors.primary,
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.md,
        AppSpacing.lg,
        AppSpacing.md,
        AppSpacing.xl,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: AppColors.secondary.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(AppRadius.md),
                  border: Border.all(
                    color: AppColors.secondary.withValues(alpha: 0.18),
                  ),
                ),
                child: const Icon(
                  Icons.map_outlined,
                  color: AppColors.secondary,
                  size: 25,
                ),
              ),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      context.l10n.nearbyProviders,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: textTheme.headlineSmall?.copyWith(
                        color: AppColors.surface,
                        fontWeight: FontWeight.w800,
                        letterSpacing: 0,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.xxs),
                    Text(
                      'Konumuna göre keşfet',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: textTheme.bodySmall?.copyWith(
                        color: AppColors.surface.withValues(alpha: 0.68),
                        fontWeight: FontWeight.w600,
                        letterSpacing: 0,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: AppSpacing.sm),
              FilledButton.tonalIcon(
                onPressed: () => context.push(route),
                icon: const Icon(Icons.open_in_new_rounded, size: 18),
                label: const Text('Aç'),
                style: FilledButton.styleFrom(
                  backgroundColor: AppColors.secondary,
                  foregroundColor: AppColors.surface,
                  minimumSize: const Size(72, 40),
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.sm,
                  ),
                  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  visualDensity: VisualDensity.compact,
                  textStyle: textTheme.labelLarge?.copyWith(
                    fontWeight: FontWeight.w800,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(AppRadius.pill),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.md),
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

  final List<ProviderSearchResult> providers;
  final bool isLoading;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final points = _providerPoints();
    final markerPoints = points.take(16);

    return Material(
      color: AppColors.primarySwatch.first,
      elevation: 14,
      shadowColor: Colors.black.withValues(alpha: 0.22),
      borderRadius: BorderRadius.circular(AppRadius.xl),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: AspectRatio(
          aspectRatio: 2.45,
          child: Stack(
            fit: StackFit.expand,
            children: [
              Positioned.fill(
                child: CustomPaint(
                  painter: const _MapPreviewBackgroundPainter(),
                ),
              ),
              Positioned.fill(
                child: LayoutBuilder(
                  builder: (context, constraints) {
                    if (markerPoints.isEmpty) return const SizedBox.shrink();
                    final bounds = _PreviewBounds.from(markerPoints);
                    return Stack(
                      children: [
                        for (final point in markerPoints)
                          Positioned(
                            left:
                                bounds.x(point) * constraints.maxWidth -
                                _PreviewPlaceMarker.dimension / 2,
                            top:
                                bounds.y(point) * constraints.maxHeight -
                                _PreviewPlaceMarker.dimension / 2,
                            child: const _PreviewPlaceMarker(),
                          ),
                      ],
                    );
                  },
                ),
              ),
              DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [
                      AppColors.primary.withValues(alpha: 0.08),
                      AppColors.primary.withValues(alpha: 0.20),
                      AppColors.secondary.withValues(alpha: 0.10),
                    ],
                  ),
                ),
              ),
              DecoratedBox(
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(AppRadius.xl),
                  border: Border.all(
                    color: AppColors.surface.withValues(alpha: 0.12),
                    width: 1.2,
                  ),
                ),
              ),
              Positioned.fill(
                child: IgnorePointer(
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(AppRadius.xl),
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
              Positioned(
                left: AppSpacing.md,
                right: AppSpacing.md,
                bottom: AppSpacing.md,
                child: _PreviewMapInfoBar(
                  hasResults: points.isNotEmpty,
                  isLoading: isLoading,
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

  List<_PreviewPoint> _providerPoints() {
    return providers
        .where((p) => p.latitude != null && p.longitude != null)
        .map(
          (p) => _PreviewPoint(latitude: p.latitude!, longitude: p.longitude!),
        )
        .toList();
  }
}

class _PreviewMapInfoBar extends StatelessWidget {
  const _PreviewMapInfoBar({required this.hasResults, required this.isLoading});

  final bool hasResults;
  final bool isLoading;

  @override
  Widget build(BuildContext context) {
    final label = isLoading
        ? 'Yakındakiler yükleniyor'
        : hasResults
        ? 'Yakındaki sonuçları görüntüle'
        : 'Haritayı aç ve çevrendekileri keşfet';

    return DecoratedBox(
      decoration: BoxDecoration(
        color: AppColors.primary.withValues(alpha: 0.82),
        borderRadius: BorderRadius.circular(AppRadius.pill),
        border: Border.all(color: AppColors.surface.withValues(alpha: 0.12)),
        boxShadow: const [
          BoxShadow(
            color: Color(0x33000000),
            blurRadius: 18,
            offset: Offset(0, 8),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.sm,
          vertical: AppSpacing.xs,
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 26,
              height: 26,
              decoration: BoxDecoration(
                color: AppColors.secondary,
                borderRadius: BorderRadius.circular(AppRadius.pill),
              ),
              child: const Icon(
                Icons.near_me_rounded,
                color: AppColors.surface,
                size: 15,
              ),
            ),
            const SizedBox(width: AppSpacing.xs),
            Expanded(
              child: Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: Theme.of(context).textTheme.labelMedium?.copyWith(
                  color: AppColors.surface,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 0,
                ),
              ),
            ),
            const SizedBox(width: AppSpacing.xs),
            const Icon(
              Icons.chevron_right_rounded,
              color: AppColors.secondary,
              size: 22,
            ),
          ],
        ),
      ),
    );
  }
}

class _MapPreviewBackgroundPainter extends CustomPainter {
  const _MapPreviewBackgroundPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final backgroundPaint = Paint()
      ..shader = const LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [AppColors.primary, Color(0xFF132B4A)],
      ).createShader(Offset.zero & size);
    canvas.drawRect(Offset.zero & size, backgroundPaint);

    final roadPaint = Paint()
      ..color = AppColors.surface.withValues(alpha: 0.10)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.4
      ..strokeCap = StrokeCap.round;

    final accentRoadPaint = Paint()
      ..color = AppColors.secondary.withValues(alpha: 0.16)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2
      ..strokeCap = StrokeCap.round;

    for (var i = 0; i < 7; i++) {
      final y = size.height * (0.12 + i * 0.13);
      final path = Path()
        ..moveTo(-12, y)
        ..quadraticBezierTo(size.width * 0.28, y - 18, size.width * 0.58, y + 8)
        ..quadraticBezierTo(size.width * 0.82, y + 28, size.width + 12, y - 6);
      canvas.drawPath(path, i.isEven ? roadPaint : accentRoadPaint);
    }

    for (var i = 0; i < 5; i++) {
      final x = size.width * (0.10 + i * 0.22);
      final path = Path()
        ..moveTo(x, -10)
        ..quadraticBezierTo(
          x + 20,
          size.height * 0.32,
          x - 8,
          size.height * 0.62,
        )
        ..quadraticBezierTo(
          x - 22,
          size.height * 0.84,
          x + 18,
          size.height + 10,
        );
      canvas.drawPath(path, roadPaint);
    }
  }

  @override
  bool shouldRepaint(covariant _MapPreviewBackgroundPainter oldDelegate) =>
      false;
}

class _PreviewPoint {
  const _PreviewPoint({required this.latitude, required this.longitude});

  final double latitude;
  final double longitude;
}

class _PreviewBounds {
  const _PreviewBounds({
    required this.minLatitude,
    required this.maxLatitude,
    required this.minLongitude,
    required this.maxLongitude,
  });

  final double minLatitude;
  final double maxLatitude;
  final double minLongitude;
  final double maxLongitude;

  factory _PreviewBounds.from(Iterable<_PreviewPoint> points) {
    final iterator = points.iterator;
    if (!iterator.moveNext()) {
      return const _PreviewBounds(
        minLatitude: 0,
        maxLatitude: 1,
        minLongitude: 0,
        maxLongitude: 1,
      );
    }

    var minLat = iterator.current.latitude;
    var maxLat = iterator.current.latitude;
    var minLon = iterator.current.longitude;
    var maxLon = iterator.current.longitude;

    while (iterator.moveNext()) {
      final point = iterator.current;
      minLat = point.latitude < minLat ? point.latitude : minLat;
      maxLat = point.latitude > maxLat ? point.latitude : maxLat;
      minLon = point.longitude < minLon ? point.longitude : minLon;
      maxLon = point.longitude > maxLon ? point.longitude : maxLon;
    }

    return _PreviewBounds(
      minLatitude: minLat,
      maxLatitude: maxLat,
      minLongitude: minLon,
      maxLongitude: maxLon,
    );
  }

  double x(_PreviewPoint point) {
    final range = maxLongitude - minLongitude;
    if (range.abs() < 0.000001) return 0.5;
    return _withPadding((point.longitude - minLongitude) / range);
  }

  double y(_PreviewPoint point) {
    final range = maxLatitude - minLatitude;
    if (range.abs() < 0.000001) return 0.5;
    return _withPadding(1 - ((point.latitude - minLatitude) / range));
  }

  double _withPadding(double value) =>
      0.12 + value.clamp(0, 1).toDouble() * 0.76;
}

class _PreviewPlaceMarker extends StatelessWidget {
  const _PreviewPlaceMarker();

  static const dimension = 38.0;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: AppColors.surface,
        shape: BoxShape.circle,
        border: Border.all(color: AppColors.secondary, width: 2.6),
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
        size: 18,
      ),
    );
  }
}
