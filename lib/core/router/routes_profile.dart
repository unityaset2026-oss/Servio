import 'package:go_router/go_router.dart';

import '../constants/route_paths.dart';
import '../../features/profile/domain/profile.dart';
import '../../features/profile/presentation/screens/profile_edit_screen.dart';
import '../../features/provider_portfolio/presentation/screens/portfolio_edit_screen.dart';
import '../../features/profile/presentation/screens/public_provider_profile_screen.dart';
import '../../features/profile/presentation/screens/public_customer_profile_screen.dart';

final List<GoRoute> profileRoutes = [
  GoRoute(
    path: RoutePaths.profileEdit,
    name: 'profile-edit',
    builder: (context, state) {
      final profile = state.extra as Profile;
      return ProfileEditScreen(profile: profile);
    },
  ),
  GoRoute(
    path: RoutePaths.portfolioEdit,
    name: 'portfolio-edit',
    builder: (context, state) {
      final providerId = state.extra as String;
      return PortfolioEditScreen(providerId: providerId);
    },
  ),
  GoRoute(
    path: RoutePaths.providerPublicProfile,
    name: 'provider-public-profile',
    builder: (context, state) {
      final providerId = state.extra as String;
      return PublicProviderProfileScreen(providerId: providerId);
    },
  ),
  GoRoute(
    path: RoutePaths.customerPublicProfile,
    name: 'customer-public-profile',
    builder: (context, state) {
      final customerId = state.extra as String;
      return PublicCustomerProfileScreen(customerId: customerId);
    },
  ),
];
