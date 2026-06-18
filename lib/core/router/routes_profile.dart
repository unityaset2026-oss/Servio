import 'package:go_router/go_router.dart';

import '../constants/route_paths.dart';
import '../../features/profile/domain/corporate_profile.dart';
import '../../features/profile/domain/profile.dart';
import '../../features/profile/presentation/screens/profile_screen.dart';
import '../../features/profile/presentation/screens/provider_profile_screen.dart';
import '../../features/profile/presentation/screens/corporate_profile_screen.dart';
import '../../features/profile/presentation/screens/profile_edit_screen.dart';
import '../../features/provider_portfolio/presentation/screens/portfolio_edit_screen.dart';
import '../../features/profile/presentation/screens/public_provider_profile_screen.dart';

final List<GoRoute> profileRoutes = [
  GoRoute(
    path: RoutePaths.profile,
    name: 'profile',
    builder: (context, state) => const ProfileScreen(),
  ),
  GoRoute(
    path: RoutePaths.providerProfile,
    name: 'provider-profile',
    builder: (context, state) => const ProviderProfileScreen(),
  ),
  GoRoute(
    path: RoutePaths.corporateProfile,
    name: 'corporate-profile',
    builder: (context, state) => const CorporateProfileScreen(),
  ),
  GoRoute(
    path: RoutePaths.profileEdit,
    name: 'profile-edit',
    builder: (context, state) {
      final (Profile profile, CorporateProfile? corporateProfile) =
          state.extra as (Profile, CorporateProfile?);
      return ProfileEditScreen(
        profile: profile,
        corporateProfile: corporateProfile,
      );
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
];
