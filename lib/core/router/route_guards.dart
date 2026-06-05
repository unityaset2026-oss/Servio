import '../constants/route_paths.dart';
import '../../features/auth/domain/user_role.dart';

enum RouteAccess { public, authenticated, admin }

class RouteGuards {
  const RouteGuards._();

  // TODO(profile-setup): Disable this before production and require auth again.
  static const allowProfileSetupDevAccess = true;

  // TODO(home-design): Remove this before commit — temporary home page preview.
  static const allowHomeDevAccess = true;

  static const _authRoutes = {
    RoutePaths.welcome,
    RoutePaths.login,
    RoutePaths.register,
    RoutePaths.otp,
    RoutePaths.forgotPassword,
    RoutePaths.resetPassword,
  };

  static const _homeRoutes = {
    RoutePaths.home,
    RoutePaths.providerHome,
  };

  static const _profileSetupRoutes = {
    RoutePaths.profileSetup,
    RoutePaths.customerProfileSetup,
    RoutePaths.providerProfileSetup,
    RoutePaths.applicationSuccess,
  };

  static RouteAccess accessFor(String location) {
    if (location == RoutePaths.admin) return RouteAccess.admin;
    if (allowHomeDevAccess && _homeRoutes.contains(location)) {
      return RouteAccess.public;
    }
    if (allowProfileSetupDevAccess && isProfileSetupRoute(location)) {
      return RouteAccess.public;
    }
    if (location == RoutePaths.home ||
        location == RoutePaths.providerHome ||
        isProfileSetupRoute(location)) {
      return RouteAccess.authenticated;
    }
    return RouteAccess.public;
  }

  static bool isGuestOnly(String location) {
    return _authRoutes.contains(location);
  }

  static bool isProfileSetupRoute(String location) {
    return _profileSetupRoutes.contains(location);
  }

  static String homeForRole(UserRole role) {
    return switch (role) {
      UserRole.provider => RoutePaths.providerHome,
      UserRole.admin => RoutePaths.admin,
      UserRole.customer => RoutePaths.home,
    };
  }
}
