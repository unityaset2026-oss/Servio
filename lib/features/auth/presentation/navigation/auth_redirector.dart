import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/constants/route_paths.dart';
import '../../../../core/router/route_guards.dart';
import '../../domain/user_role.dart';
import '../controllers/onboarding_controller.dart';
import '../controllers/auth_providers.dart';
import '../../../profile/presentation/controllers/profile_setup_controller.dart';

class AuthRedirector {
  const AuthRedirector._();

  static String getTargetLocation(dynamic ref) {
    final hasSeenOnboarding = ref.read(onboardingControllerProvider);
    final authState = ref.read(authControllerProvider);

    if (!authState.isAuthenticated) {
      return hasSeenOnboarding ? RoutePaths.welcome : RoutePaths.onboarding;
    }

    final profileState = ref.read(profileSetupControllerProvider);
    if (profileState.isStatusLoading) return RoutePaths.splash;

    final role = profileState.selectedRole;

    // Provider verification pending/rejected but application exists
    if (role == UserRole.provider &&
        profileState.providerVerificationStatus != null &&
        !profileState.isCompleted) {
      return RoutePaths.providerApplicationStatus;
    }

    if (!profileState.isCompleted) {
      return role == UserRole.provider
          ? RoutePaths.providerProfileSetup
          : RoutePaths.profileSetup;
    }

    return RouteGuards.homeForRole(role);
  }

  static Future<bool> goAfterAuth({
    required BuildContext context,
    required WidgetRef ref,
    bool forceProfileSetup = false,
  }) async {
    final session = ref.read(authControllerProvider).session;
    if (session == null) return false;

    final role = session.user.role;
    final profileController = ref.read(profileSetupControllerProvider.notifier);

    await profileController.loadProfileSetupStatus(
      userId: session.user.id,
      role: role,
    );

    if (!context.mounted) return true;

    final profileState = ref.read(profileSetupControllerProvider);
    if (role == UserRole.provider &&
        profileState.providerVerificationStatus != null &&
        !profileState.isCompleted) {
      context.go(RoutePaths.providerApplicationStatus);
      return true;
    }

    if (forceProfileSetup || !profileState.isCompleted) {
      _goToProfileSetup(context, profileController, role);
      return true;
    }

    context.go(RouteGuards.homeForRole(role));
    return true;
  }

  static void _goToProfileSetup(
    BuildContext context,
    ProfileSetupController profileController,
    UserRole role,
  ) {
    if (role == UserRole.provider) {
      profileController.selectAccountType(AccountType.provider);
      context.go(RoutePaths.providerProfileSetup);
      return;
    }

    context.go(RoutePaths.profileSetup);
  }
}
