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

  static const _providerPendingAllowedRoutes = {
    RoutePaths.providerHome,
    RoutePaths.providerApplicationStatus,
  };

  static const _authenticatedRoutes = {
    RoutePaths.home,
    RoutePaths.providerHome,
    RoutePaths.profile,
    RoutePaths.providerProfile,
    RoutePaths.corporateProfile,
    RoutePaths.profileEdit,
    RoutePaths.portfolioEdit,
    RoutePaths.jobCreate,
    RoutePaths.myJobs,
    RoutePaths.jobDetail,
    RoutePaths.providerJobs,
    RoutePaths.offerCreate,
    RoutePaths.myOffers,
    RoutePaths.offerDetail,
    RoutePaths.appointmentCreate,
    RoutePaths.appointmentDetail,
    RoutePaths.appointmentsList,
    RoutePaths.conversations,
    RoutePaths.chatDetail,
    RoutePaths.reviewCreate,
    RoutePaths.providerPublicProfile,
    RoutePaths.providerSearch,
    RoutePaths.favorites,
    RoutePaths.emergencyRequest,
    RoutePaths.emergencyLocationPicker,
    RoutePaths.emergencyLiveTracking,
    RoutePaths.providerEmergencyJobs,
    RoutePaths.locationPicker,
    RoutePaths.locationView,
    ..._profileSetupRoutes,
  };

  static RouteAccess accessFor(String location) {
    if (location == RoutePaths.admin) return RouteAccess.admin;
    if (_authenticatedRoutes.contains(location)) {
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

  static bool isAllowedWhenProviderPending(String location) {
    return _providerPendingAllowedRoutes.contains(location);
  }

  static String homeForRole(UserRole role) {
    return switch (role) {
      UserRole.provider => RoutePaths.providerHome,
      UserRole.admin => RoutePaths.admin,
      UserRole.customer => RoutePaths.home,
    };
  }
}
