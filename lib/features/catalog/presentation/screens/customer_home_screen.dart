import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/constants/route_paths.dart';
import '../../../../core/router/app_shell.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_radius.dart';
import '../../../../core/theme/app_spacing.dart';
import '../widgets/home_category_chips.dart';
import '../widgets/home_identity_widgets.dart';
import '../widgets/home_job_card.dart';
import '../widgets/home_section_header.dart';
import '../widgets/home_service_card.dart';
import '../../../auth/presentation/controllers/auth_providers.dart';
import '../../../profile/presentation/controllers/profile_view_providers.dart';

class CustomerHomeScreen extends ConsumerWidget {
  const CustomerHomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return RefreshIndicator(
      onRefresh: () async =>
          Future<void>.delayed(const Duration(milliseconds: 350)),
      child: CustomScrollView(
        slivers: [
          const _CustomerSliverHeader(),
          const _CustomerGreeting(),
          const SliverToBoxAdapter(
            child: SizedBox(height: AppSpacing.md),
          ),
          const SliverToBoxAdapter(child: _SearchEntry()),
          const SliverToBoxAdapter(
            child: SizedBox(height: AppSpacing.xl),
          ),
          const SliverToBoxAdapter(child: _EmergencyBanner()),
          const SliverToBoxAdapter(
            child: SizedBox(height: AppSpacing.xl),
          ),
          const SliverToBoxAdapter(child: _CategorySection()),
          const SliverToBoxAdapter(
            child: SizedBox(height: AppSpacing.xl),
          ),
          const SliverToBoxAdapter(
            child: HomeSectionHeader(
              title: 'Popüler Hizmetler',
              actionLabel: 'Tümünü Gör',
            ),
          ),
          const SliverToBoxAdapter(
            child: SizedBox(height: AppSpacing.md),
          ),
          const SliverToBoxAdapter(child: _PopularServices()),
          const SliverToBoxAdapter(
            child: SizedBox(height: AppSpacing.xl),
          ),
          const SliverToBoxAdapter(
            child: HomeSectionHeader(
              title: 'Yakınındakiler',
              actionLabel: 'Tümünü Gör',
            ),
          ),
          const SliverToBoxAdapter(
            child: SizedBox(height: AppSpacing.md),
          ),
          const SliverToBoxAdapter(child: _NearbyJobs()),
          const SliverToBoxAdapter(
            child: SizedBox(height: AppSpacing.lg),
          ),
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

    String label = 'Bireysel';
    String name = '';
    String location = '';

    if (uid != null) {
      final view = ref.watch(profileViewProvider(uid)).valueOrNull;
      if (view?.profile != null) {
        final p = view!.profile!;
        label = p.customerType == 'corporate' ? 'Kurumsal' : 'Bireysel';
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
                HomeRolePill(label: label),
                IconButton(
                  tooltip: 'Bildirimler',
                  color: AppColors.surface,
                  icon: const Icon(Icons.notifications_outlined),
                  onPressed: () => context.push(RoutePaths.notifications),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.sm),
            Text.rich(
              TextSpan(
                text: name.isNotEmpty ? 'Merhaba, ' : '',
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
          onTap: () =>
              NavigationShellProvider.of(context)?.goToTab(1),
          child: const Padding(
            padding: EdgeInsets.symmetric(horizontal: 16, vertical: 18),
            child: Row(
              children: [
                Icon(Icons.search_rounded, color: AppColors.textMuted),
                SizedBox(width: AppSpacing.sm),
                Expanded(child: Text('Hizmet veya usta ara...')),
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
                        'Acil servise mi ihtiyacın var?',
                        style: theme.textTheme.titleMedium?.copyWith(
                          color: AppColors.surface,
                        ),
                      ),
                      Text(
                        'Anında en yakın ustayı çağır.',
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

class _CategorySection extends StatelessWidget {
  const _CategorySection();

  @override
  Widget build(BuildContext context) {
    return const Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        HomeSectionHeader(title: 'Kategoriler'),
        SizedBox(height: AppSpacing.md),
        HomeCategoryChips(
          categories: [
            HomeCategoryChip(label: 'Tesisat', icon: Icons.plumbing_rounded),
            HomeCategoryChip(label: 'Elektrik', icon: Icons.bolt_rounded),
            HomeCategoryChip(label: 'Boyama', icon: Icons.format_paint_rounded),
            HomeCategoryChip(
              label: 'Temizlik',
              icon: Icons.cleaning_services_rounded,
            ),
          ],
        ),
      ],
    );
  }
}

class _PopularServices extends StatelessWidget {
  const _PopularServices();

  @override
  Widget build(BuildContext context) {
    return const SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: EdgeInsets.only(left: AppSpacing.md),
      child: Row(
        children: [
          HomeServiceCard(
            title: 'Kombi Bakımı',
            category: 'Tesisat',
            price: '₺750',
            rating: 4.8,
            reviewCount: 42,
          ),
          HomeServiceCard(
            title: 'Priz Tamiri',
            category: 'Elektrik',
            price: '₺350',
            rating: 4.7,
            reviewCount: 31,
          ),
        ],
      ),
    );
  }
}

class _NearbyJobs extends StatelessWidget {
  const _NearbyJobs();

  @override
  Widget build(BuildContext context) {
    return const Padding(
      padding: EdgeInsets.symmetric(horizontal: AppSpacing.md),
      child: Column(
        children: [
          HomeJobCard(
            title: 'Su Tesisatı Onarımı',
            customerName: 'Servio müşterisi',
            location: 'Kadıköy',
            price: '₺500',
            status: '3 teklif',
            remainingText: 'Bugün',
          ),
          HomeJobCard(
            title: 'Klima Montajı',
            customerName: 'Servio müşterisi',
            location: 'Ataşehir',
            price: '₺1.800',
            status: '5 teklif',
            remainingText: 'Yarın',
          ),
        ],
      ),
    );
  }
}

