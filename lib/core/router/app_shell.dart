import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../constants/route_paths.dart';
import '../theme/app_colors.dart';
import '../../features/profile/presentation/controllers/profile_setup_controller.dart';

class NavigationShellProvider extends InheritedWidget {
  const NavigationShellProvider({
    required this.navigationShell,
    required super.child,
    super.key,
  });

  final StatefulNavigationShell navigationShell;

  void goToTab(int index) {
    navigationShell.goBranch(
      index,
      initialLocation: index == navigationShell.currentIndex,
    );
  }

  static NavigationShellProvider? of(BuildContext context) {
    return context
        .dependOnInheritedWidgetOfExactType<NavigationShellProvider>();
  }

  @override
  bool updateShouldNotify(NavigationShellProvider oldWidget) =>
      oldWidget.navigationShell != navigationShell;
}

class CustomerNavigationShell extends StatelessWidget {
  const CustomerNavigationShell({
    required this.navigationShell,
    super.key,
  });

  final StatefulNavigationShell navigationShell;

  static const _navItems = [
    _NavItem(Icons.home_rounded, Icons.home_filled, 'Anasayfa'),
    _NavItem(Icons.search_rounded, Icons.search, 'Keşfet'),
    _NavItem(Icons.work_outline_rounded, Icons.work_rounded, 'İşlerim'),
    _NavItem(
      Icons.calendar_month_outlined,
      Icons.calendar_month_rounded,
      'Randevu',
    ),
    _NavItem(Icons.chat_outlined, Icons.chat_rounded, 'Mesajlar'),
    _NavItem(Icons.person_outline_rounded, Icons.person_rounded, 'Profil'),
  ];

  @override
  Widget build(BuildContext context) {
    final isProfileTab = navigationShell.currentIndex == 5;

    return Scaffold(
      backgroundColor: AppColors.background,
      body: NavigationShellProvider(
        navigationShell: navigationShell,
        child: navigationShell,
      ),
      floatingActionButton: isProfileTab
          ? null
          : FloatingActionButton(
              onPressed: () => context.go(RoutePaths.jobCreate),
              backgroundColor: AppColors.secondary,
              child: const Icon(Icons.add_rounded, color: Colors.white),
            ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: navigationShell.currentIndex,
        onDestinationSelected: (index) => _onTabSelected(index),
        destinations: _navItems
            .map(
              (item) => NavigationDestination(
                icon: Icon(item.icon),
                selectedIcon: Icon(item.selectedIcon),
                label: item.label,
              ),
            )
            .toList(),
      ),
    );
  }

  void _onTabSelected(int index) {
    navigationShell.goBranch(
      index,
      initialLocation: index == navigationShell.currentIndex,
    );
  }
}

class ProviderNavigationShell extends ConsumerWidget {
  const ProviderNavigationShell({
    required this.navigationShell,
    super.key,
  });

  final StatefulNavigationShell navigationShell;

  static const _navItems = [
    _NavItem(Icons.dashboard_rounded, Icons.dashboard_rounded, 'Panel'),
    _NavItem(Icons.search_rounded, Icons.search_rounded, 'Talepler'),
    _NavItem(
      Icons.local_offer_outlined,
      Icons.local_offer_outlined,
      'Teklifler',
    ),
    _NavItem(
      Icons.calendar_month_outlined,
      Icons.calendar_month_outlined,
      'Randevu',
    ),
    _NavItem(Icons.chat_outlined, Icons.chat_outlined, 'Mesajlar'),
    _NavItem(
      Icons.person_outline_rounded,
      Icons.person_outline_rounded,
      'Profil',
    ),
  ];

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final profileState = ref.watch(profileSetupControllerProvider);
    final isUnderReview =
        profileState.providerVerificationStatus != null &&
        !profileState.isCompleted;

    return Scaffold(
      backgroundColor: AppColors.background,
      body: NavigationShellProvider(
        navigationShell: navigationShell,
        child: navigationShell,
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: navigationShell.currentIndex,
        onDestinationSelected: (index) {
          if (isUnderReview && (index == 1 || index == 2 || index == 3)) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text(
                  'Onay tamamlanmadan talep ve teklif işlemleri kapalıdır.',
                ),
                behavior: SnackBarBehavior.floating,
              ),
            );
            return;
          }
          navigationShell.goBranch(
            index,
            initialLocation: index == navigationShell.currentIndex,
          );
        },
        destinations: _navItems
            .map(
              (item) => NavigationDestination(
                icon: Icon(item.icon),
                selectedIcon: Icon(item.icon),
                label: item.label,
              ),
            )
            .toList(),
      ),
    );
  }
}

class _NavItem {
  const _NavItem(this.icon, this.selectedIcon, this.label);

  final IconData icon;
  final IconData selectedIcon;
  final String label;
}
