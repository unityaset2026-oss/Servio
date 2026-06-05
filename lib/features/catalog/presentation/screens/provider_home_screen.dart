import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_radius.dart';
import '../../../../core/theme/app_spacing.dart';
import '../widgets/home_job_card.dart';
import '../widgets/home_section_header.dart';
import '../widgets/home_stat_card.dart';

final _providerNavIndexProvider = StateProvider<int>((ref) => 0);

class ProviderHomeScreen extends ConsumerStatefulWidget {
  const ProviderHomeScreen({super.key});

  @override
  ConsumerState<ProviderHomeScreen> createState() =>
      _ProviderHomeScreenState();
}

class _ProviderHomeScreenState extends ConsumerState<ProviderHomeScreen> {
  static const _activeJobs = [
    _ProviderJob(
      title: 'Kombi bakım ve onarım',
      customer: 'Ahmet Yılmaz',
      location: 'Kadıköy, İstanbul',
      price: '₺750',
      status: 'Devam Ediyor',
      remaining: 'Yarın 14:00',
      isUrgent: true,
    ),
    _ProviderJob(
      title: 'Elektrik tesisatı kontrolü',
      customer: 'Mehmet Demir',
      location: 'Üsküdar, İstanbul',
      price: '₺450',
      status: 'Bekliyor',
      remaining: 'Onay bekliyor',
      isUrgent: false,
    ),
  ];

  static const _nearbyRequests = [
    _ProviderJob(
      title: 'Su kaçağı tespiti ve onarım',
      customer: 'Ayşe Kaya',
      location: 'Kadıköy, İstanbul',
      price: '₺500 - ₺1,000',
      status: 'Yeni Talep',
      remaining: '2 saat önce',
      isUrgent: true,
    ),
    _ProviderJob(
      title: '3+1 ev boyama',
      customer: 'Can Tekin',
      location: 'Maltepe, İstanbul',
      price: '₺3,000 - ₺5,000',
      status: 'Yeni Talep',
      remaining: '4 saat önce',
      isUrgent: false,
    ),
    _ProviderJob(
      title: 'Klima montajı',
      customer: 'Zeynep Öz',
      location: 'Ataşehir, İstanbul',
      price: '₺1,500',
      status: 'Yeni Talep',
      remaining: '5 saat önce',
      isUrgent: false,
    ),
  ];

  static const _recentOffers = [
    _ProviderJob(
      title: 'Su tesisatı yenileme',
      customer: 'Ali Yıldız',
      location: 'Beşiktaş, İstanbul',
      price: '₺2,200',
      status: 'Teklif Verildi',
      remaining: 'Dün 16:30',
      isUrgent: false,
    ),
    _ProviderJob(
      title: 'Parke döşeme işi',
      customer: 'Selin Arslan',
      location: 'Bakırköy, İstanbul',
      price: '₺4,500',
      status: 'Teklif Verildi',
      remaining: 'Dün 12:00',
      isUrgent: false,
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final navIndex = ref.watch(_providerNavIndexProvider);

    return Scaffold(
      backgroundColor: AppColors.background,
      body: Column(
        children: [
          _buildHeader(theme),
          Expanded(
            child: RefreshIndicator(
              onRefresh: () async => await Future<void>.delayed(
                  const Duration(seconds: 1)),
              child: CustomScrollView(
              slivers: [
                _buildStatsRow(theme),
                _buildActiveJobs(theme),
                _buildNearbyRequests(theme),
                _buildRecentOffers(theme),
                const SliverToBoxAdapter(
                    child: SizedBox(height: AppSpacing.lg)),
              ],
            ),
            ),
          ),
        ],
      ),
      bottomNavigationBar: _buildBottomNav(theme, navIndex),
    );
  }

  Widget _buildHeader(ThemeData theme) {
    return Container(
      color: AppColors.primary,
      child: SafeArea(
        bottom: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
          child: Column(
            children: [
              // Row 0: SERVIO logo centered
              const SizedBox(height: 8),
              Center(
                child: RichText(
                  text: const TextSpan(
                    style: TextStyle(
                      fontSize: 28,
                      fontWeight: FontWeight.w700,
                      color: AppColors.surface,
                      letterSpacing: 2,
                    ),
                    children: [
                      TextSpan(text: 'SERV'),
                      TextSpan(
                        text: 'IO',
                        style: TextStyle(color: AppColors.secondary),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Container(
                height: 1,
                color: AppColors.surface.withValues(alpha: 0.15),
              ),
              const SizedBox(height: 20),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 12, vertical: 4),
                    decoration: BoxDecoration(
                      color: AppColors.surface,
                      borderRadius: BorderRadius.circular(AppRadius.pill),
                    ),
                    child: Text(
                      'Hizmet Veren',
                      style: theme.textTheme.labelMedium?.copyWith(
                        color: AppColors.primary,
                      ),
                    ),
                  ),
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      IconButton(
                        icon: const Icon(Icons.notifications_outlined,
                            size: 22),
                        color: AppColors.surface,
                        tooltip: 'Bildirimler',
                        onPressed: () {},
                        visualDensity: VisualDensity.compact,
                        padding: EdgeInsets.zero,
                        constraints: const BoxConstraints(
                            minWidth: 44, minHeight: 44),
                      ),
                      const SizedBox(width: 8),
                      Container(
                        width: 32,
                        height: 32,
                        decoration: BoxDecoration(
                          color: const Color(0xFFE6E8EB),
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: const Icon(Icons.person_rounded,
                            size: 18, color: AppColors.text),
                      ),
                    ],
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Text(
                    'Merhaba,',
                    style: theme.textTheme.headlineMedium?.copyWith(
                      color: AppColors.surface,
                    ),
                  ),
                  const SizedBox(width: 6),
                  Text(
                    'Mehmet Usta',
                    style: theme.textTheme.headlineMedium?.copyWith(
                      color: AppColors.secondary,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 6),
              SizedBox(
                height: 44,
                child: Material(
                  color: Colors.transparent,
                  child: InkWell(
                    borderRadius: BorderRadius.circular(AppRadius.sm),
                    onTap: () {},
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.location_on_outlined,
                            size: 14,
                            color: AppColors.surface
                                .withValues(alpha: 0.7)),
                        const SizedBox(width: 4),
                        Text(
                          'Kadıköy, İstanbul',
                          style: theme.textTheme.labelMedium?.copyWith(
                            color: AppColors.surface
                                .withValues(alpha: 0.7),
                          ),
                        ),
                        const SizedBox(width: 2),
                        Icon(Icons.keyboard_arrow_down_rounded,
                            size: 16,
                            color: AppColors.surface
                                .withValues(alpha: 0.7)),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildStatsRow(ThemeData theme) {
    return SliverToBoxAdapter(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(AppSpacing.md, 20, AppSpacing.md, 0),
        child: Row(
          children: const [
            Expanded(
              child: HomeStatCard(
                label: 'Bu Ay Kazanç',
                value: '₺12.450',
                icon: Icons.account_balance_wallet_rounded,
                color: AppColors.tertiary,
              ),
            ),
            SizedBox(width: AppSpacing.sm),
            Expanded(
              child: HomeStatCard(
                label: 'Aktif İşler',
                value: '3',
                icon: Icons.work_rounded,
                color: AppColors.secondary,
              ),
            ),
            SizedBox(width: AppSpacing.sm),
            Expanded(
              child: HomeStatCard(
                label: 'Tamamlanan',
                value: '47',
                icon: Icons.check_circle_rounded,
                color: AppColors.primary,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildActiveJobs(ThemeData theme) {
    if (_activeJobs.isEmpty) return const SliverToBoxAdapter();

    return SliverToBoxAdapter(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(height: AppSpacing.lg),
          HomeSectionHeader(
            title: 'Aktif İşler',
            actionLabel: 'Tüm İşler',
            onActionTap: () {},
          ),
          const SizedBox(height: AppSpacing.sm),
          ..._activeJobs.map(
            (job) => Padding(
              padding:
                  const EdgeInsets.symmetric(horizontal: AppSpacing.md),
              child: HomeJobCard(
                title: job.title,
                customerName: job.customer,
                location: job.location,
                price: job.price,
                status: job.status,
                remainingText: job.remaining,
                isUrgent: job.isUrgent,
                onTap: () {},
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildNearbyRequests(ThemeData theme) {
    return SliverToBoxAdapter(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(height: AppSpacing.lg),
          HomeSectionHeader(
            title: 'Yakınındaki Talepler',
            actionLabel: 'Tümünü Gör',
            onActionTap: () {},
          ),
          const SizedBox(height: AppSpacing.sm),
          SizedBox(
            height: 180,
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              padding:
                  const EdgeInsets.symmetric(horizontal: AppSpacing.md),
              itemCount: _nearbyRequests.length,
              itemBuilder: (context, index) {
                final req = _nearbyRequests[index];
                return _RequestCard(
                  title: req.title,
                  customer: req.customer,
                  location: req.location,
                  price: req.price,
                  status: req.status,
                  remaining: req.remaining,
                  isUrgent: req.isUrgent,
                  onTap: () {},
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildRecentOffers(ThemeData theme) {
    return SliverToBoxAdapter(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(height: AppSpacing.lg),
          HomeSectionHeader(
            title: 'Son Tekliflerin',
            actionLabel: 'Tüm Teklifler',
            onActionTap: () {},
          ),
          const SizedBox(height: AppSpacing.sm),
          ..._recentOffers.map(
            (job) => Padding(
              padding:
                  const EdgeInsets.symmetric(horizontal: AppSpacing.md),
              child: HomeJobCard(
                title: job.title,
                customerName: job.customer,
                location: job.location,
                price: job.price,
                status: job.status,
                remainingText: job.remaining,
                isUrgent: job.isUrgent,
                onTap: () {},
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBottomNav(ThemeData theme, int currentIndex) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.surface,
        boxShadow: [
          BoxShadow(
            color: AppColors.shadow,
            blurRadius: 8,
            offset: const Offset(0, -2),
          ),
        ],
      ),
      child: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: AppSpacing.xs),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _navItem(Icons.home_rounded, 'Anasayfa', 0, currentIndex),
              _navItem(Icons.work_outline_rounded, 'İşler', 1, currentIndex),
              _navItem(
                  Icons.chat_outlined, 'Mesajlar', 2, currentIndex),
              _navItem(Icons.payments_outlined, 'Kazançlar', 3, currentIndex),
              _navItem(
                  Icons.person_outline_rounded, 'Profil', 4, currentIndex),
            ],
          ),
        ),
      ),
    );
  }

  Widget _navItem(
      IconData icon, String label, int index, int currentIndex) {
    final isSelected = index == currentIndex;
    return GestureDetector(
      onTap: () =>
          ref.read(_providerNavIndexProvider.notifier).state = index,
      behavior: HitTestBehavior.opaque,
      child: SizedBox(
        width: 56,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              isSelected ? _filledVariant(icon) : icon,
              size: 22,
              color: isSelected ? AppColors.primary : AppColors.textSecondary,
            ),
            const SizedBox(height: 2),
            Text(
              label,
              style: TextStyle(
                fontSize: 12,
                fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                color:
                    isSelected ? AppColors.primary : AppColors.textSecondary,
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ),
      ),
    );
  }

  IconData _filledVariant(IconData icon) {
    return switch (icon) {
      Icons.home_rounded => Icons.home_filled,
      Icons.work_outline_rounded => Icons.work_rounded,
      Icons.chat_outlined => Icons.chat_rounded,
      Icons.payments_outlined => Icons.payments_rounded,
      Icons.person_outline_rounded => Icons.person_rounded,
      _ => icon,
    };
  }

}

class _ProviderJob {
  const _ProviderJob({
    required this.title,
    required this.customer,
    required this.location,
    required this.price,
    required this.status,
    required this.remaining,
    required this.isUrgent,
  });

  final String title;
  final String customer;
  final String location;
  final String price;
  final String status;
  final String remaining;
  final bool isUrgent;
}

class _RequestCard extends StatelessWidget {
  const _RequestCard({
    required this.title,
    required this.customer,
    required this.location,
    required this.price,
    required this.status,
    required this.remaining,
    this.isUrgent = false,
    this.onTap,
  });

  final String title;
  final String customer;
  final String location;
  final String price;
  final String status;
  final String remaining;
  final bool isUrgent;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 220,
        margin: const EdgeInsets.only(right: AppSpacing.sm),
        padding: const EdgeInsets.all(AppSpacing.md),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(AppRadius.md),
          boxShadow: [
            BoxShadow(
              color: AppColors.shadow,
              blurRadius: 4,
              offset: const Offset(0, 1),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    title,
                    style: theme.textTheme.labelLarge,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                if (isUrgent)
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.xxs,
                      vertical: 2,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.error.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(AppRadius.xs),
                    ),
                    child: Text(
                      'ACİL',
                      style: theme.textTheme.labelMedium?.copyWith(
                        color: AppColors.error,
                        fontSize: 9,
                      ),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: AppSpacing.sm),
            Row(
              children: [
                const Icon(Icons.person_outline_rounded,
                    size: 13, color: AppColors.textMuted),
                const SizedBox(width: 4),
                Expanded(
                  child: Text(
                    customer,
                    style: theme.textTheme.bodyMedium?.copyWith(fontSize: 12),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.xxs),
            Row(
              children: [
                const Icon(Icons.location_on_outlined,
                    size: 13, color: AppColors.textMuted),
                const SizedBox(width: 4),
                Expanded(
                  child: Text(
                    location,
                    style: theme.textTheme.bodyMedium?.copyWith(fontSize: 12),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
            const Spacer(),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  price,
                  style: theme.textTheme.labelLarge?.copyWith(
                    color: AppColors.tertiary,
                    fontSize: 14,
                  ),
                ),
                Text(
                  remaining,
                  style: theme.textTheme.labelMedium?.copyWith(
                    color: AppColors.textMuted,
                    fontSize: 11,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
