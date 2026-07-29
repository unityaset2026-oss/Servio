import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../constants/route_paths.dart';
import '../localization/l10n_extensions.dart';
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
  const CustomerNavigationShell({required this.navigationShell, super.key});

  final StatefulNavigationShell navigationShell;

  @override
  Widget build(BuildContext context) {
    final isHomeTab = navigationShell.currentIndex == 0;
    final currentPath = GoRouterState.of(context).uri.path;
    final navItems = [
      _NavItem(Icons.home_rounded, Icons.home_filled, context.l10n.home),
      _NavItem(Icons.search_rounded, Icons.search, context.l10n.discover),
      _NavItem(
        Icons.work_outline_rounded,
        Icons.work_rounded,
        context.l10n.myJobs,
      ),
      _NavItem(
        Icons.calendar_month_outlined,
        Icons.calendar_month_rounded,
        context.l10n.appointments,
      ),
      _NavItem(Icons.chat_outlined, Icons.chat_rounded, context.l10n.messages),
      _NavItem(
        Icons.person_outline_rounded,
        Icons.person_rounded,
        context.l10n.profile,
      ),
    ];

    return Scaffold(
      backgroundColor: AppColors.background,
      body: NavigationShellProvider(
        navigationShell: navigationShell,
        child: navigationShell,
      ),
      floatingActionButton: isHomeTab && currentPath == RoutePaths.home
          ? FloatingActionButton(
              onPressed: () => context.go(RoutePaths.jobCreate),
              backgroundColor: AppColors.secondary,
              child: const Icon(Icons.add_rounded, color: Colors.white),
            )
          : null,
      bottomNavigationBar: NavigationBar(
        selectedIndex: navigationShell.currentIndex,
        onDestinationSelected: (index) => _onTabSelected(index),
        destinations: navItems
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
  const ProviderNavigationShell({required this.navigationShell, super.key});

  final StatefulNavigationShell navigationShell;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final navItems = [
      _NavItem(
        Icons.dashboard_rounded,
        Icons.dashboard_rounded,
        context.l10n.dashboard,
      ),
      _NavItem(
        Icons.search_rounded,
        Icons.search_rounded,
        context.l10n.requests,
      ),
      _NavItem(
        Icons.local_offer_outlined,
        Icons.local_offer_outlined,
        context.l10n.offers,
      ),
      _NavItem(
        Icons.calendar_month_outlined,
        Icons.calendar_month_outlined,
        context.l10n.appointments,
      ),
      _NavItem(Icons.chat_outlined, Icons.chat_outlined, context.l10n.messages),
      _NavItem(
        Icons.person_outline_rounded,
        Icons.person_outline_rounded,
        context.l10n.profile,
      ),
    ];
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
              SnackBar(
                content: Text(context.l10n.providerReviewRestriction),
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
        destinations: navItems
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
