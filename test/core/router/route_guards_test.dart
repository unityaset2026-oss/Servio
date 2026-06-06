import 'package:flutter_test/flutter_test.dart';
import 'package:servio/core/constants/route_paths.dart';
import 'package:servio/core/router/app_router.dart';
import 'package:servio/core/router/route_guards.dart';
import 'package:servio/features/auth/presentation/controllers/auth_controller.dart';
import 'package:servio/features/auth/domain/user_role.dart';

void main() {
  group('RouteGuards', () {
    test(
      'marks customer and provider home as public while dev access is enabled',
      () {
        expect(RouteGuards.accessFor(RoutePaths.home), RouteAccess.public);
        expect(
          RouteGuards.accessFor(RoutePaths.providerHome),
          RouteAccess.public,
        );
      },
    );

    test(
      'marks profile setup routes as public while dev access is enabled',
      () {
        expect(
          RouteGuards.accessFor(RoutePaths.profileSetup),
          RouteAccess.public,
        );
        expect(
          RouteGuards.accessFor(RoutePaths.customerProfileSetup),
          RouteAccess.public,
        );
        expect(
          RouteGuards.accessFor(RoutePaths.providerProfileSetup),
          RouteAccess.public,
        );
        expect(
          RouteGuards.accessFor(RoutePaths.providerApplicationStatus),
          RouteAccess.public,
        );
      },
    );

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
  });
}
