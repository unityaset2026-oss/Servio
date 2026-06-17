import 'package:flutter_test/flutter_test.dart';
import 'package:servio/core/constants/route_paths.dart';
import 'package:servio/core/router/app_router.dart';
import 'package:servio/core/router/route_guards.dart';
import 'package:servio/features/auth/presentation/controllers/auth_controller.dart';
import 'package:servio/features/auth/domain/user_role.dart';

void main() {
  group('RouteGuards', () {
    test('marks customer and provider home as authenticated', () {
      expect(RouteGuards.accessFor(RoutePaths.home), RouteAccess.authenticated);
      expect(
        RouteGuards.accessFor(RoutePaths.providerHome),
        RouteAccess.authenticated,
      );
    });

    test('marks profile setup routes as authenticated', () {
      expect(
        RouteGuards.accessFor(RoutePaths.profileSetup),
        RouteAccess.authenticated,
      );
      expect(
        RouteGuards.accessFor(RoutePaths.customerProfileSetup),
        RouteAccess.authenticated,
      );
      expect(
        RouteGuards.accessFor(RoutePaths.providerProfileSetup),
        RouteAccess.authenticated,
      );
      expect(
        RouteGuards.accessFor(RoutePaths.providerApplicationStatus),
        RouteAccess.authenticated,
      );
    });

    test('marks job routes as authenticated', () {
      expect(
        RouteGuards.accessFor(RoutePaths.jobCreate),
        RouteAccess.authenticated,
      );
      expect(
        RouteGuards.accessFor(RoutePaths.myJobs),
        RouteAccess.authenticated,
      );
      expect(
        RouteGuards.accessFor(RoutePaths.jobDetail),
        RouteAccess.authenticated,
      );
    });

    test('marks offer routes as authenticated', () {
      expect(
        RouteGuards.accessFor(RoutePaths.offerCreate),
        RouteAccess.authenticated,
      );
      expect(
        RouteGuards.accessFor(RoutePaths.myOffers),
        RouteAccess.authenticated,
      );
      expect(
        RouteGuards.accessFor(RoutePaths.offerDetail),
        RouteAccess.authenticated,
      );
    });

    test('marks appointment routes as authenticated', () {
      expect(
        RouteGuards.accessFor(RoutePaths.appointmentCreate),
        RouteAccess.authenticated,
      );
      expect(
        RouteGuards.accessFor(RoutePaths.appointmentDetail),
        RouteAccess.authenticated,
      );
      expect(
        RouteGuards.accessFor(RoutePaths.appointmentsList),
        RouteAccess.authenticated,
      );
    });

    test('marks chat routes as authenticated', () {
      expect(
        RouteGuards.accessFor(RoutePaths.conversations),
        RouteAccess.authenticated,
      );
      expect(
        RouteGuards.accessFor(RoutePaths.chatDetail),
        RouteAccess.authenticated,
      );
    });

    test('marks admin route as admin only', () {
      expect(RouteGuards.accessFor(RoutePaths.admin), RouteAccess.admin);
    });

    test('maps roles to their home route', () {
      expect(RouteGuards.homeForRole(UserRole.customer), RoutePaths.home);
      expect(
        RouteGuards.homeForRole(UserRole.provider),
        RoutePaths.providerHome,
      );
      expect(RouteGuards.homeForRole(UserRole.admin), RoutePaths.admin);
    });

    test('falls back to customer role when auth session is missing', () {
      expect(roleForAuthState(const AuthControllerState()), UserRole.customer);
    });

    test('detects guest-only auth routes', () {
      expect(RouteGuards.isGuestOnly(RoutePaths.login), isTrue);
      expect(RouteGuards.isGuestOnly(RoutePaths.register), isTrue);
      expect(RouteGuards.isGuestOnly(RoutePaths.home), isFalse);
    });

    test('allows provider home while provider verification is pending', () {
      expect(
        RouteGuards.isAllowedWhenProviderPending(RoutePaths.providerHome),
        isTrue,
      );
      expect(
        RouteGuards.isAllowedWhenProviderPending(
          RoutePaths.providerApplicationStatus,
        ),
        isTrue,
      );
      expect(
        RouteGuards.isAllowedWhenProviderPending(RoutePaths.providerJobs),
        isFalse,
      );
    });
  });
}
