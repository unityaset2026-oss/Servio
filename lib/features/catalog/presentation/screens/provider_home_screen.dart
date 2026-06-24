import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/constants/route_paths.dart';
import '../../../../core/router/app_shell.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_radius.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../auth/presentation/controllers/auth_providers.dart';
import '../../../profile/presentation/controllers/profile_setup_controller.dart';
import '../../../profile/presentation/controllers/profile_view_providers.dart';
import '../widgets/home_identity_widgets.dart';
import '../widgets/home_job_card.dart';
import '../widgets/home_section_header.dart';
import '../widgets/home_stat_card.dart';

const _activeJobs = [
  _ProviderJobItem(
    title: 'Kombi bakım ve onarım',
    customerName: 'Ahmet Yılmaz',
    location: 'Kadıköy',
    price: '₺750',
    status: 'Devam Ediyor',
    remainingText: 'Yarın 14:00',
    isUrgent: true,
  ),
  _ProviderJobItem(
    title: 'Elektrik tesisatı kontrolü',
    customerName: 'Mehmet Demir',
    location: 'Üsküdar',
    price: '₺450',
    status: 'Bekliyor',
    remainingText: 'Onay bekliyor',
  ),
];

const _nearbyRequests = [
  _ProviderJobItem(
    title: 'Su kaçağı tespiti ve onarım',
    customerName: 'Ayşe Kaya',
    location: 'Kadıköy',
    price: '₺500 - ₺1,000',
    status: 'Yeni Talep',
    remainingText: '2 saat önce',
    isUrgent: true,
  ),
  _ProviderJobItem(
    title: '3+1 ev boyama',
    customerName: 'Can Tekin',
    location: 'Maltepe',
    price: '₺3,000 - ₺5,000',
    status: 'Yeni Talep',
    remainingText: '4 saat önce',
  ),
  _ProviderJobItem(
    title: 'Klima montajı',
    customerName: 'Zeynep Öz',
    location: 'Ataşehir',
    price: '₺1,500',
    status: 'Yeni Talep',
    remainingText: '5 saat önce',
  ),
];

const _recentOffers = [
  _ProviderJobItem(
    title: 'Su tesisatı yenileme',
    customerName: 'Ali Yıldız',
    location: 'Beşiktaş',
    price: '₺2,200',
    status: 'Teklif Verildi',
    remainingText: 'Dün 16:30',
  ),
  _ProviderJobItem(
    title: 'Parke döşeme işi',
    customerName: 'Selin Arslan',
    location: 'Bakırköy',
    price: '₺4,500',
    status: 'Teklif Verildi',
    remainingText: 'Dün 12:00',
  ),
];

class ProviderHomeScreen extends ConsumerWidget {
  const ProviderHomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final profileState = ref.watch(profileSetupControllerProvider);
    final isUnderReview =
        profileState.providerVerificationStatus != null &&
        !profileState.isCompleted;

    return RefreshIndicator(
      onRefresh: () async =>
          Future<void>.delayed(const Duration(milliseconds: 350)),
      child: CustomScrollView(
        slivers: [
          const _ProviderSliverHeader(),
          const _ProviderGreeting(),
          const SliverToBoxAdapter(child: SizedBox(height: AppSpacing.md)),
          if (isUnderReview) ...const [
            SliverToBoxAdapter(child: _ProviderReviewBanner()),
            SliverToBoxAdapter(child: SizedBox(height: AppSpacing.xl)),
          ],
          const SliverToBoxAdapter(child: _StatsRow()),
          const SliverToBoxAdapter(child: SizedBox(height: AppSpacing.xl)),
          const SliverToBoxAdapter(
            child: HomeSectionHeader(title: 'Aktif İşler'),
          ),
          const SliverToBoxAdapter(child: SizedBox(height: AppSpacing.md)),
          const _ProviderJobList(items: _activeJobs),
          const SliverToBoxAdapter(child: SizedBox(height: AppSpacing.xl)),
          const SliverToBoxAdapter(child: _EmergencyJobsBanner()),
          const SliverToBoxAdapter(child: SizedBox(height: AppSpacing.xl)),
          const SliverToBoxAdapter(
            child: _NearbyRequestsHeader(),
          ),
          const SliverToBoxAdapter(child: SizedBox(height: AppSpacing.md)),
          const _ProviderJobList(items: _nearbyRequests),
          const SliverToBoxAdapter(child: SizedBox(height: AppSpacing.xl)),
          const SliverToBoxAdapter(
            child: HomeSectionHeader(title: 'Son Teklifler'),
          ),
          const SliverToBoxAdapter(child: SizedBox(height: AppSpacing.md)),
          const _ProviderJobList(items: _recentOffers),
          const SliverToBoxAdapter(child: SizedBox(height: AppSpacing.lg)),
        ],
      ),
    );
  }
}

class _NearbyRequestsHeader extends StatelessWidget {
  const _NearbyRequestsHeader();

  @override
  Widget build(BuildContext context) {
    return HomeSectionHeader(
      title: 'Yakındaki Talepler',
      actionLabel: 'Tümünü Gör',
      onActionTap: () =>
          NavigationShellProvider.of(context)?.goToTab(1),
    );
  }
}

class _ProviderReviewBanner extends StatelessWidget {
  const _ProviderReviewBanner();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
      child: Container(
        padding: const EdgeInsets.all(AppSpacing.md),
        decoration: BoxDecoration(
          color: AppColors.secondary.withValues(alpha: 0.08),
          borderRadius: BorderRadius.circular(AppRadius.md),
          border: Border.all(color: AppColors.secondary.withValues(alpha: 0.2)),
        ),
        child: const Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(Icons.schedule_rounded, color: AppColors.secondary),
            SizedBox(width: AppSpacing.sm),
            Expanded(
              child: Text(
                'Başvurunuz incelemede. Onay tamamlanmadan talep ve teklif '
                'işlemleri kapalı kalır.',
                style: TextStyle(
                  color: AppColors.text,
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  height: 1.35,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ProviderSliverHeader extends StatelessWidget {
  const _ProviderSliverHeader();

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

class _ProviderGreeting extends ConsumerWidget {
  const _ProviderGreeting();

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
                const HomeRolePill(label: 'Hizmet Veren'),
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

class _StatsRow extends StatelessWidget {
  const _StatsRow();

  @override
  Widget build(BuildContext context) {
    return const Padding(
      padding: EdgeInsets.symmetric(horizontal: AppSpacing.md),
      child: Row(
        children: [
          Expanded(
            child: HomeStatCard(
              label: 'Aktif iş',
              value: '2',
              icon: Icons.work_rounded,
              color: AppColors.primary,
            ),
          ),
          SizedBox(width: AppSpacing.sm),
          Expanded(
            child: HomeStatCard(
              label: 'Yeni talep',
              value: '3',
              icon: Icons.near_me_rounded,
              color: AppColors.secondary,
            ),
          ),
          SizedBox(width: AppSpacing.sm),
          Expanded(
            child: HomeStatCard(
              label: 'Puan',
              value: '4.8',
              icon: Icons.star_rounded,
              color: AppColors.tertiary,
            ),
          ),
        ],
      ),
    );
  }
}

class _ProviderJobList extends StatelessWidget {
  const _ProviderJobList({required this.items});

  final List<_ProviderJobItem> items;

  @override
  Widget build(BuildContext context) {
    return SliverPadding(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
      sliver: SliverList.builder(
        itemCount: items.length,
        itemBuilder: (context, index) {
          final item = items[index];

          return HomeJobCard(
            title: item.title,
            customerName: item.customerName,
            location: item.location,
            price: item.price,
            status: item.status,
            remainingText: item.remainingText,
            isUrgent: item.isUrgent,
          );
        },
      ),
    );
  }
}

class _ProviderJobItem {
  const _ProviderJobItem({
    required this.title,
    required this.customerName,
    required this.location,
    required this.price,
    required this.status,
    required this.remainingText,
    this.isUrgent = false,
  });

  final String title;
  final String customerName;
  final String location;
  final String price;
  final String status;
  final String remainingText;
  final bool isUrgent;
}

class _EmergencyJobsBanner extends ConsumerWidget {
  const _EmergencyJobsBanner();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final profileState = ref.watch(profileSetupControllerProvider);
    final isUnderReview =
        profileState.providerVerificationStatus != null &&
        !profileState.isCompleted;

    if (isUnderReview) return const SizedBox.shrink();

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
      child: Material(
        color: AppColors.secondary,
        borderRadius: BorderRadius.circular(AppRadius.md),
        child: InkWell(
          borderRadius: BorderRadius.circular(AppRadius.md),
          onTap: () => context.push(RoutePaths.providerEmergencyJobs),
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
                        'Acil Çağrılar',
                        style: theme.textTheme.titleMedium?.copyWith(
                          color: AppColors.surface,
                        ),
                      ),
                      Text(
                        'Yakındaki acil talepleri gör',
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: AppColors.surface.withValues(alpha: 0.9),
                        ),
                      ),
                    ],
                  ),
                ),
                const Icon(Icons.chevron_right_rounded,
                    color: AppColors.surface),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

