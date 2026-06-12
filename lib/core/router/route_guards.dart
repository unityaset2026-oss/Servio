import '../constants/route_paths.dart';
import '../../features/auth/domain/user_role.dart';

enum RouteAccess { public, authenticated, admin }

class RouteGuards {
  const RouteGuards._();

  static const _authRoutes = {
    RoutePaths.welcome,
    RoutePaths.login,
    RoutePaths.register,
    RoutePaths.otp,
    RoutePaths.forgotPassword,
    RoutePaths.resetPassword,
  };

  static const _profileSetupRoutes = {
    RoutePaths.profileSetup,
    RoutePaths.customerProfileSetup,
    RoutePaths.providerProfileSetup,
    RoutePaths.applicationSuccess,
    RoutePaths.providerApplicationStatus,
  };

  static const _profileViewRoutes = {
    RoutePaths.profile,
    RoutePaths.providerProfile,
    RoutePaths.corporateProfile,
  };

  static const _jobRoutes = {
    RoutePaths.jobCreate,
    RoutePaths.myJobs,
    RoutePaths.jobDetail,
    RoutePaths.providerJobs,
  };

  static const _offerRoutes = {
    RoutePaths.offerCreate,
    RoutePaths.myOffers,
    RoutePaths.offerDetail,
  };

  static const _appointmentRoutes = {
    RoutePaths.appointmentCreate,
    RoutePaths.appointmentDetail,
  };

  static const _chatRoutes = {RoutePaths.conversations, RoutePaths.chatDetail};

  static RouteAccess accessFor(String location) {
    if (location == RoutePaths.admin) return RouteAccess.admin;
    if (location == RoutePaths.home ||
        location == RoutePaths.providerHome ||
        isProfileSetupRoute(location) ||
        _jobRoutes.contains(location) ||
        _offerRoutes.contains(location) ||
        _appointmentRoutes.contains(location) ||
        _chatRoutes.contains(location) ||
        _profileViewRoutes.contains(location)) {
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
