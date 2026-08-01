import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../constants/route_paths.dart';
import '../localization/l10n_extensions.dart';
import 'route_guards.dart';
import 'app_shell.dart';
import '../../features/auth/domain/user_role.dart';
import '../../features/auth/domain/auth_session.dart';
import '../../features/auth/presentation/controllers/auth_controller.dart';
import '../../features/auth/presentation/controllers/auth_providers.dart';
import '../../features/auth/presentation/controllers/onboarding_controller.dart';
import '../../features/profile/presentation/controllers/profile_setup_controller.dart';
import '../../features/auth/presentation/navigation/auth_redirector.dart';

import '../../features/catalog/presentation/screens/customer_home_screen.dart';
import '../../features/catalog/presentation/screens/provider_map_screen.dart';
import '../../features/catalog/presentation/screens/provider_home_screen.dart';
import '../../features/catalog/presentation/screens/provider_search_screen.dart';
import '../../features/jobs/presentation/screens/my_jobs_screen.dart';
import '../../features/jobs/presentation/screens/provider_available_jobs_screen.dart';
import '../../features/offers/presentation/screens/my_offers_screen.dart';
import '../../features/appointments/presentation/screens/appointments_list_screen.dart';
import '../../features/chat/presentation/screens/conversations_screen.dart';
import '../../features/profile/presentation/widgets/profile_tab_body.dart';

import 'routes_auth.dart';
import 'routes_jobs.dart';
import 'routes_profile.dart';
import 'routes_offers.dart';
import 'routes_appointments.dart';
import 'routes_emergency.dart';
import 'routes_misc.dart';
import 'routes_srv_points.dart';

final routerProvider = Provider<GoRouter>((ref) {
  final refreshNotifier = _RouterRefreshNotifier(ref);
  ref.onDispose(refreshNotifier.dispose);

  return GoRouter(
    initialLocation: RoutePaths.splash,
    refreshListenable: refreshNotifier,
    redirect: (context, state) => _redirect(ref, state),
    routes: [
      StatefulShellRoute.indexedStack(
        builder: (context, state, navigationShell) =>
            CustomerNavigationShell(navigationShell: navigationShell),
        branches: [
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: RoutePaths.home,
                name: 'home',
                builder: (context, state) => const CustomerHomeScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: RoutePaths.providerSearch,
                name: 'provider-search',
                builder: (context, state) => ProviderSearchScreen(
                  initialCategoryId: state.uri.queryParameters['categoryId'],
                  initialCity: state.uri.queryParameters['city'],
                  initialDistrict: state.uri.queryParameters['district'],
                ),
              ),
              GoRoute(
                path: RoutePaths.providerMap,
                name: 'provider-map',
                builder: (context, state) => ProviderMapScreen(
                  initialCategoryId: state.uri.queryParameters['categoryId'],
                  initialCity: state.uri.queryParameters['city'],
                  initialDistrict: state.uri.queryParameters['district'],
                ),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: RoutePaths.myJobs,
                name: 'my-jobs',
                builder: (context, state) => const MyJobsScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: RoutePaths.appointmentsList,
                name: 'appointments-list',
                builder: (context, state) => const AppointmentsListScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: RoutePaths.conversations,
                name: 'conversations',
                builder: (context, state) => const ConversationsScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: RoutePaths.profile,
                name: 'profile',
                builder: (context, state) => const CustomerProfileTab(),
              ),
            ],
          ),
        ],
      ),
      StatefulShellRoute.indexedStack(
        builder: (context, state, navigationShell) =>
            ProviderNavigationShell(navigationShell: navigationShell),
        branches: [
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: RoutePaths.providerHome,
                name: 'provider-home',
                builder: (context, state) => const ProviderHomeScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: RoutePaths.providerJobs,
                name: 'provider-jobs',
                builder: (context, state) =>
                    const ProviderAvailableJobsScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: RoutePaths.myOffers,
                name: 'my-offers',
                builder: (context, state) => const MyOffersScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: RoutePaths.providerAppointments,
                name: 'provider-appointments',
                builder: (context, state) => const AppointmentsListScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: RoutePaths.providerChat,
                name: 'provider-chat',
                builder: (context, state) => const ConversationsScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: RoutePaths.providerProfile,
                name: 'provider-profile',
                builder: (context, state) => const ProviderProfileTab(),
              ),
            ],
          ),
        ],
      ),
      ...miscRoutes,
      ...authRoutes,
      ...profileRoutes,
      ...jobRoutes,
      ...offerRoutes,
      ...appointmentRoutes,
      ...emergencyRoutes,
      ...srvPointsRoutes,
    ],
    errorBuilder: (context, state) {
      debugPrint('Router error at ${state.uri}: ${state.error}');
      return _RouteErrorScreen(
        fallbackLocation: _fallbackLocation(ref),
        isAuthenticated: ref.read(authControllerProvider).isAuthenticated,
      );
    },
  );
});

String _fallbackLocation(Ref ref) {
  return AuthRedirector.getTargetLocation(ref);
}

String? _redirect(Ref ref, GoRouterState state) {
  final location = state.uri.path;
  final authState = ref.read(authControllerProvider);
  final access = RouteGuards.accessFor(location);

  if (location == RoutePaths.splash) {
    return null;
  }

  // Authenticated users skip onboarding and auth screens
  if (authState.isAuthenticated) {
    // Ensure onboarding is marked as seen
    final hasSeenOnboarding = ref.read(onboardingControllerProvider);
    if (!hasSeenOnboarding) {
      ref.read(onboardingControllerProvider.notifier).complete();
    }

    final profileState = ref.read(profileSetupControllerProvider);

    if (RouteGuards.isGuestOnly(location) ||
        location == RoutePaths.onboarding) {
      if (location == RoutePaths.register) {
        return RoutePaths.profileSetup;
      }
      if (profileState.isStatusLoading) {
        return null;
      }
      return AuthRedirector.getTargetLocation(ref);
    }

    if (profileState.isStatusLoading) return null;

    final onProfileSetup = RouteGuards.isProfileSetupRoute(location);
    final isProviderPending =
        profileState.selectedRole == UserRole.provider &&
        profileState.providerVerificationStatus != null &&
        !profileState.isCompleted;

    if (isProviderPending &&
        !RouteGuards.isAllowedWhenProviderPending(location) &&
        !onProfileSetup) {
      return RoutePaths.providerApplicationStatus;
    }

    final isSetupNavigableRoute =
        location == RoutePaths.locationPicker ||
        location == RoutePaths.locationView;

    if (!profileState.isCompleted &&
        !onProfileSetup &&
        !isSetupNavigableRoute &&
        !(isProviderPending &&
            RouteGuards.isAllowedWhenProviderPending(location))) {
      return AuthRedirector.getTargetLocation(ref);
    }

    if (profileState.isCompleted &&
        onProfileSetup &&
        location != RoutePaths.applicationSuccess) {
      // Profile completed, should not be on setup routes
      return AuthRedirector.getTargetLocation(ref);
    }

    // Role-based shell path checks
    if (profileState.selectedRole == UserRole.provider &&
        RouteGuards.isCustomerOnly(location)) {
      return RoutePaths.providerHome;
    }
    if (profileState.selectedRole == UserRole.customer &&
        RouteGuards.isProviderOnly(location)) {
      return RoutePaths.home;
    }
  } else {
    // Unauthenticated
    if (access != RouteAccess.public) {
      return AuthRedirector.getTargetLocation(ref);
    }

    // Onboarding/Guest only screens logic
    final hasSeenOnboarding = ref.read(onboardingControllerProvider);
    if (!hasSeenOnboarding &&
        location != RoutePaths.onboarding &&
        location != RoutePaths.register) {
      return RoutePaths.onboarding;
    }

    if (hasSeenOnboarding && location == RoutePaths.onboarding) {
      return RoutePaths.welcome;
    }
  }

  return null;
}

@visibleForTesting
UserRole roleForAuthState(AuthControllerState authState) {
  return authState.session?.user.role ?? UserRole.customer;
}

class _RouterRefreshNotifier extends ChangeNotifier {
  _RouterRefreshNotifier(this._ref) {
    _subscriptions = [
      _ref.listen<_RouterAuthSnapshot>(
        authControllerProvider.select<_RouterAuthSnapshot>(
          (state) => _RouterAuthSnapshot(
            userId: state.session?.user.id,
            role: state.session?.user.role,
          ),
        ),
        (previous, next) {
          final nextSession = _ref.read(authControllerProvider).session;
          if (nextSession == null) {
            _lastProfileStatusUserId = '';
            notifyListeners();
            return;
          }
          if (previous?.userId != next.userId) {
            _loadProfileStatus(nextSession);
          }
          notifyListeners();
        },
      ),
      _ref.listen(onboardingControllerProvider, (_, _) => notifyListeners()),
      _ref.listen(
        profileSetupControllerProvider.select(
          (state) => (
            selectedRole: state.selectedRole,
            isCompleted: state.isCompleted,
            providerVerificationStatus: state.providerVerificationStatus,
            isStatusLoading: state.isStatusLoading,
          ),
        ),
        (_, _) => notifyListeners(),
      ),
    ];

    final session = _ref.read(authControllerProvider).session;
    if (session != null) {
      _loadProfileStatus(session);
    }
  }

  final Ref _ref;
  late final List<ProviderSubscription<Object?>> _subscriptions;
  var _lastProfileStatusUserId = '';

  void _loadProfileStatus(AuthSession session) {
    if (_lastProfileStatusUserId == session.user.id) return;
    _lastProfileStatusUserId = session.user.id;
    unawaited(
      _ref
          .read(profileSetupControllerProvider.notifier)
          .loadProfileSetupStatus(
            userId: session.user.id,
            role: session.user.role,
          ),
    );
  }

  @override
  void dispose() {
    for (final subscription in _subscriptions) {
      subscription.close();
    }
    super.dispose();
  }
}

class _RouterAuthSnapshot {
  const _RouterAuthSnapshot({required this.userId, required this.role});

  final String? userId;
  final UserRole? role;

  @override
  bool operator ==(Object other) {
    return other is _RouterAuthSnapshot &&
        other.userId == userId &&
        other.role == role;
  }

  @override
  int get hashCode => Object.hash(userId, role);
}

class _RouteErrorScreen extends StatelessWidget {
  const _RouteErrorScreen({
    required this.fallbackLocation,
    required this.isAuthenticated,
  });

  final String fallbackLocation;
  final bool isAuthenticated;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Servio')),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.route_outlined, size: 40),
              const SizedBox(height: 16),
              Text(
                context.l10n.pageCouldNotOpen,
                style: const TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 8),
              Text(context.l10n.returnToSafeStart, textAlign: TextAlign.center),
              const SizedBox(height: 24),
              ElevatedButton(
                onPressed: () => _recover(context),
                child: Text(context.l10n.continueAction),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _recover(BuildContext context) async {
    if (isAuthenticated) {
      final container = ProviderScope.containerOf(context, listen: false);
      await container.read(authControllerProvider.notifier).signOut();
      if (!context.mounted) return;
      context.go(RoutePaths.welcome);
      return;
    }

    context.go(fallbackLocation);
  }
}
