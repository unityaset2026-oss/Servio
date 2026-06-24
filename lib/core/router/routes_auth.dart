import 'package:go_router/go_router.dart';

import '../constants/route_paths.dart';
import '../../features/auth/presentation/screens/forgot_password_screen.dart';
import '../../features/auth/presentation/screens/login_screen.dart';
import '../../features/auth/presentation/screens/onboarding_screen.dart';
import '../../features/auth/presentation/screens/otp_verification_screen.dart';
import '../../features/auth/presentation/screens/register_screen.dart';
import '../../features/auth/presentation/screens/reset_password_screen.dart';
import '../../features/auth/presentation/screens/splash_screen.dart';
import '../../features/auth/presentation/screens/welcome_screen.dart';
import '../../features/admin/presentation/screens/admin_dashboard_screen.dart';
import '../../features/profile/presentation/screens/profile_setup_select_screen.dart';
import '../../features/profile/presentation/screens/customer_profile_setup_screen.dart';
import '../../features/profile/presentation/widgets/provider_profile_setup_content.dart';
import '../../features/profile/presentation/screens/application_success_screen.dart';
import '../../features/profile/presentation/screens/provider_application_status_screen.dart';

final List<GoRoute> authRoutes = [
  GoRoute(
    path: RoutePaths.splash,
    name: 'splash',
    builder: (context, state) => const SplashScreen(),
  ),
  GoRoute(
    path: RoutePaths.onboarding,
    name: 'onboarding',
    builder: (context, state) => const OnboardingScreen(),
  ),
  GoRoute(
    path: RoutePaths.welcome,
    name: 'welcome',
    builder: (context, state) => const WelcomeScreen(),
  ),
  GoRoute(
    path: RoutePaths.login,
    name: 'login',
    builder: (context, state) => const LoginScreen(),
  ),
  GoRoute(
    path: RoutePaths.register,
    name: 'register',
    builder: (context, state) => const RegisterScreen(),
  ),
  GoRoute(
    path: RoutePaths.otp,
    name: 'otp',
    builder: (context, state) {
      final phone = state.extra is String ? state.extra as String : null;
      return OtpVerificationScreen(phoneNumber: phone ?? '5XX XXX XX XX');
    },
  ),
  GoRoute(
    path: RoutePaths.forgotPassword,
    name: 'forgot-password',
    builder: (context, state) => const ForgotPasswordScreen(),
  ),
  GoRoute(
    path: RoutePaths.resetPassword,
    name: 'reset-password',
    builder: (context, state) => const ResetPasswordScreen(),
  ),
  GoRoute(
    path: RoutePaths.admin,
    name: 'admin',
    builder: (context, state) => const AdminDashboardScreen(),
  ),
  GoRoute(
    path: RoutePaths.profileSetup,
    name: 'profile-setup',
    builder: (context, state) => const ProfileSetupSelectScreen(),
  ),
  GoRoute(
    path: RoutePaths.customerProfileSetup,
    name: 'customer-profile-setup',
    builder: (context, state) => const CustomerProfileSetupScreen(),
  ),
  GoRoute(
    path: RoutePaths.providerProfileSetup,
    name: 'provider-profile-setup',
    builder: (context, state) => const ProviderProfileSetupScreen(),
  ),
  GoRoute(
    path: RoutePaths.applicationSuccess,
    name: 'application-success',
    builder: (context, state) => const ApplicationSuccessScreen(),
  ),
  GoRoute(
    path: RoutePaths.providerApplicationStatus,
    name: 'provider-application-status',
    builder: (context, state) => const ProviderApplicationStatusScreen(),
  ),
];
