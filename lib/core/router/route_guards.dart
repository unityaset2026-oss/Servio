import '../constants/route_paths.dart';
import '../../features/auth/domain/user_role.dart';

enum RouteAccess { public, authenticated }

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
    RoutePaths.notificationSettings,
    RoutePaths.reviewCreate,
    RoutePaths.receivedReviews,
    RoutePaths.providerPublicProfile,
    RoutePaths.providerSearch,
    RoutePaths.providerMap,
    RoutePaths.favorites,
    RoutePaths.emergencyRequest,
    RoutePaths.emergencyLocationPicker,
    RoutePaths.emergencyLiveTracking,
    RoutePaths.providerEmergencyJobs,
    RoutePaths.locationPicker,
    RoutePaths.locationView,
    RoutePaths.providerAppointments,
    RoutePaths.providerChat,
    RoutePaths.srvWallet,
    RoutePaths.srvTransactions,
    RoutePaths.srvLoyalty,
    RoutePaths.serviceCompletionConfirm,
    RoutePaths.srvDiscount,
    RoutePaths.srvLoyaltyDetail,
    RoutePaths.providerPromotionNew,
    RoutePaths.providerPromotions,
    RoutePaths.campaigns,
    RoutePaths.campaignDetail,
    RoutePaths.providerCampaignCreate,
    RoutePaths.providerCampaigns,
    RoutePaths.providerCampaignEdit,
    RoutePaths.providerSrvDiscountRequests,
    ..._profileSetupRoutes,
  };

  static RouteAccess accessFor(String location) {
    final normalized = _normalizeDynamicPath(location);
    if (_normalizedAuthenticatedRoutes.contains(normalized)) {
      return RouteAccess.authenticated;
    }
    return RouteAccess.public;
  }

  static bool isGuestOnly(String location) {
    return _normalizedAuthRoutes.contains(_normalizeDynamicPath(location));
  }

  static bool isProfileSetupRoute(String location) {
    return _normalizedProfileSetupRoutes.contains(
      _normalizeDynamicPath(location),
    );
  }

  static bool isAllowedWhenProviderPending(String location) {
    return _normalizedProviderPendingRoutes.contains(
      _normalizeDynamicPath(location),
    );
  }

  /// Normalizes both template params (:jobId, :offerId ...) and runtime values
  /// (UUIDs, integers) to `:param` so dynamic paths match their templates.
  static String _normalizeDynamicPath(String location) {
    final segments = location.split('/');
    return segments
        .map((seg) {
          if (_isUuid(seg) || _isInt(seg) || _isTemplateParam(seg)) {
            return ':param';
          }
          return seg;
        })
        .join('/');
  }

  static bool _isTemplateParam(String segment) => segment.startsWith(':');

  static final _uuidRegex = RegExp(
    r'^[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}$',
  );

  static bool _isUuid(String segment) => _uuidRegex.hasMatch(segment);

  static final _intRegex = RegExp(r'^\d+$');

  static bool _isInt(String segment) => _intRegex.hasMatch(segment);

  // Pre-normalized sets: all :param placeholders reduced for comparison
  static final _normalizedAuthenticatedRoutes = _authenticatedRoutes
      .map(_normalizeDynamicPath)
      .toSet();

  static final _normalizedAuthRoutes = _authRoutes
      .map(_normalizeDynamicPath)
      .toSet();

  static final _normalizedProfileSetupRoutes = _profileSetupRoutes
      .map(_normalizeDynamicPath)
      .toSet();

  static final _normalizedProviderPendingRoutes = _providerPendingAllowedRoutes
      .map(_normalizeDynamicPath)
      .toSet();

  static const customerShellPaths = {
    RoutePaths.home,
    RoutePaths.profile,
    RoutePaths.providerSearch,
    RoutePaths.myJobs,
    RoutePaths.appointmentsList,
    RoutePaths.conversations,
  };

  static const providerShellPaths = {
    RoutePaths.providerHome,
    RoutePaths.providerProfile,
    RoutePaths.providerJobs,
    RoutePaths.myOffers,
    RoutePaths.providerAppointments,
    RoutePaths.providerChat,
  };

  static bool isCustomerOnly(String location) {
    return customerShellPaths.contains(location);
  }

  static bool isProviderOnly(String location) {
    return providerShellPaths.contains(location);
  }

  static String homeForRole(UserRole role) {
    return switch (role) {
      UserRole.provider => RoutePaths.providerHome,
      UserRole.admin => RoutePaths.home,
      UserRole.customer => RoutePaths.home,
    };
  }
}
