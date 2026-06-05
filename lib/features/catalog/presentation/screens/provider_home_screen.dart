import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../widgets/home_identity_widgets.dart';
import '../widgets/home_job_card.dart';
import '../widgets/home_section_header.dart';
import '../widgets/home_stat_card.dart';

final _providerNavIndexProvider = StateProvider<int>((ref) => 0);

class ProviderHomeScreen extends ConsumerWidget {
  const ProviderHomeScreen({super.key});

  static const _navItems = [
    _ProviderNavItem(Icons.dashboard_rounded, 'Panel'),
    _ProviderNavItem(Icons.search_rounded, 'Talepler'),
    _ProviderNavItem(Icons.local_offer_outlined, 'Teklifler'),
    _ProviderNavItem(Icons.chat_outlined, 'Mesajlar'),
    _ProviderNavItem(Icons.person_outline_rounded, 'Profil'),
  ];

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final navIndex = ref.watch(_providerNavIndexProvider);

    return Scaffold(
      backgroundColor: AppColors.background,
      body: Column(
        children: [
          const _ProviderHeader(),
          Expanded(
            child: RefreshIndicator(
              onRefresh: () async =>
                  Future<void>.delayed(const Duration(milliseconds: 350)),
              child: ListView(
                padding: const EdgeInsets.only(bottom: AppSpacing.lg),
                children: const [
                  SizedBox(height: AppSpacing.md),
                  _StatsRow(),
                  SizedBox(height: AppSpacing.xl),
                  HomeSectionHeader(title: 'Aktif İşler'),
                  SizedBox(height: AppSpacing.md),
                  _ActiveJobs(),
                  SizedBox(height: AppSpacing.xl),
                  HomeSectionHeader(
                    title: 'Yakındaki Talepler',
                    actionLabel: 'Tümünü Gör',
                  ),
                  SizedBox(height: AppSpacing.md),
                  _NearbyRequests(),
                  SizedBox(height: AppSpacing.xl),
                  HomeSectionHeader(title: 'Son Teklifler'),
                  SizedBox(height: AppSpacing.md),
                  _RecentOffers(),
                ],
              ),
            ),
          ),
        ],
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: navIndex,
        onDestinationSelected: (index) {
          ref.read(_providerNavIndexProvider.notifier).state = index;
        },
        destinations: _navItems.map((item) {
          return NavigationDestination(
            icon: Icon(item.icon),
            selectedIcon: Icon(item.icon),
            label: item.label,
          );
        }).toList(),
      ),
    );
  }
}

class _ProviderHeader extends StatelessWidget {
  const _ProviderHeader();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Container(
      color: AppColors.primary,
      child: SafeArea(
        bottom: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 18),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Center(child: HomeServioWordmark()),
              const SizedBox(height: AppSpacing.lg),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const HomeRolePill(label: 'Hizmet Veren'),
                  IconButton(
                    tooltip: 'Bildirimler',
                    color: AppColors.surface,
                    icon: const Icon(Icons.notifications_outlined),
                    onPressed: () {},
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.sm),
              Text.rich(
                TextSpan(
                  text: 'Merhaba, ',
                  children: [
                    TextSpan(
                      text: 'Mehmet Usta',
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
              const SizedBox(height: AppSpacing.xs),
              Text(
                'Kadıköy, İstanbul',
                style: theme.textTheme.labelMedium?.copyWith(
                  color: AppColors.surface.withValues(alpha: 0.75),
                ),
              ),
            ],
          ),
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

class _ActiveJobs extends StatelessWidget {
  const _ActiveJobs();

  @override
  Widget build(BuildContext context) {
    return const Padding(
      padding: EdgeInsets.symmetric(horizontal: AppSpacing.md),
      child: Column(
        children: [
          HomeJobCard(
            title: 'Kombi bakım ve onarım',
            customerName: 'Ahmet Yılmaz',
            location: 'Kadıköy',
            price: '₺750',
            status: 'Devam Ediyor',
            remainingText: 'Yarın 14:00',
            isUrgent: true,
          ),
          HomeJobCard(
            title: 'Elektrik tesisatı kontrolü',
            customerName: 'Mehmet Demir',
            location: 'Üsküdar',
            price: '₺450',
            status: 'Bekliyor',
            remainingText: 'Onay bekliyor',
          ),
        ],
      ),
    );
  }
}

class _NearbyRequests extends StatelessWidget {
  const _NearbyRequests();

  @override
  Widget build(BuildContext context) {
    return const Padding(
      padding: EdgeInsets.symmetric(horizontal: AppSpacing.md),
      child: Column(
        children: [
          HomeJobCard(
            title: 'Su kaçağı tespiti ve onarım',
            customerName: 'Ayşe Kaya',
            location: 'Kadıköy',
            price: '₺500 - ₺1,000',
            status: 'Yeni Talep',
            remainingText: '2 saat önce',
            isUrgent: true,
          ),
          HomeJobCard(
            title: '3+1 ev boyama',
            customerName: 'Can Tekin',
            location: 'Maltepe',
            price: '₺3,000 - ₺5,000',
            status: 'Yeni Talep',
            remainingText: '4 saat önce',
          ),
          HomeJobCard(
            title: 'Klima montajı',
            customerName: 'Zeynep Öz',
            location: 'Ataşehir',
            price: '₺1,500',
            status: 'Yeni Talep',
            remainingText: '5 saat önce',
          ),
        ],
      ),
    );
  }
}

class _RecentOffers extends StatelessWidget {
  const _RecentOffers();

  @override
  Widget build(BuildContext context) {
    return const Padding(
      padding: EdgeInsets.symmetric(horizontal: AppSpacing.md),
      child: Column(
        children: [
          HomeJobCard(
            title: 'Su tesisatı yenileme',
            customerName: 'Ali Yıldız',
            location: 'Beşiktaş',
            price: '₺2,200',
            status: 'Teklif Verildi',
            remainingText: 'Dün 16:30',
          ),
          HomeJobCard(
            title: 'Parke döşeme işi',
            customerName: 'Selin Arslan',
            location: 'Bakırköy',
            price: '₺4,500',
            status: 'Teklif Verildi',
            remainingText: 'Dün 12:00',
          ),
        ],
      ),
    );
  }
}

class _ProviderNavItem {
  const _ProviderNavItem(this.icon, this.label);

  final IconData icon;
  final String label;
}
