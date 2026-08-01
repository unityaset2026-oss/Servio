import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mocktail/mocktail.dart';
import 'package:servio/core/constants/route_paths.dart';
import 'package:servio/features/auth/domain/auth_session.dart';
import 'package:servio/features/auth/domain/auth_user.dart';
import 'package:servio/features/auth/domain/user_role.dart';
import 'package:servio/features/auth/presentation/controllers/auth_providers.dart';
import 'package:servio/features/auth/presentation/controllers/auth_controller.dart';
import 'package:servio/features/auth/presentation/controllers/onboarding_controller.dart';
import 'package:servio/features/auth/presentation/navigation/auth_redirector.dart';
import 'package:servio/features/profile/presentation/controllers/profile_setup_controller.dart';
import 'package:servio/features/profile/domain/provider_verification_status.dart';

class MockOnboardingController extends StateNotifier<bool>
    with Mock
    implements OnboardingController {
  MockOnboardingController(super.state);
}

class MockAuthController extends StateNotifier<AuthControllerState>
    with Mock
    implements AuthController {
  MockAuthController(super.state);
}

class MockProfileSetupController extends StateNotifier<ProfileSetupState>
    with Mock
    implements ProfileSetupController {
  MockProfileSetupController(super.state);
}

void main() {
  group('AuthRedirector.getTargetLocation', () {
    test('returns onboarding when unauthenticated and onboarding not seen', () {
      final onboarding = MockOnboardingController(false);
      final auth = MockAuthController(const AuthControllerState());
      final profile = MockProfileSetupController(const ProfileSetupState());

      final container = ProviderContainer(
        overrides: [
          onboardingControllerProvider.overrideWith((ref) => onboarding),
          authControllerProvider.overrideWith((ref) => auth),
          profileSetupControllerProvider.overrideWith((ref) => profile),
        ],
      );

      final target = AuthRedirector.getTargetLocation(container);
      expect(target, RoutePaths.onboarding);
      container.dispose();
    });

    test('returns welcome when unauthenticated and onboarding seen', () {
      final onboarding = MockOnboardingController(true);
      final auth = MockAuthController(const AuthControllerState());
      final profile = MockProfileSetupController(const ProfileSetupState());

      final container = ProviderContainer(
        overrides: [
          onboardingControllerProvider.overrideWith((ref) => onboarding),
          authControllerProvider.overrideWith((ref) => auth),
          profileSetupControllerProvider.overrideWith((ref) => profile),
        ],
      );

      final target = AuthRedirector.getTargetLocation(container);
      expect(target, RoutePaths.welcome);
      container.dispose();
    });

    test('returns splash when authenticated but profile status loading', () {
      final user = AuthUser(id: '1', email: 'test@test.com', role: UserRole.customer);
      final session = AuthSession(user: user, accessToken: 'token');

      final onboarding = MockOnboardingController(true);
      final auth = MockAuthController(AuthControllerState(session: session));
      final profile = MockProfileSetupController(const ProfileSetupState(isStatusLoading: true));

      final container = ProviderContainer(
        overrides: [
          onboardingControllerProvider.overrideWith((ref) => onboarding),
          authControllerProvider.overrideWith((ref) => auth),
          profileSetupControllerProvider.overrideWith((ref) => profile),
        ],
      );

      final target = AuthRedirector.getTargetLocation(container);
      expect(target, RoutePaths.splash);
      container.dispose();
    });

    test('returns profile setup when authenticated but profile incomplete', () {
      final user = AuthUser(id: '1', email: 'test@test.com', role: UserRole.customer);
      final session = AuthSession(user: user, accessToken: 'token');

      final onboarding = MockOnboardingController(true);
      final auth = MockAuthController(AuthControllerState(session: session));
      final profile = MockProfileSetupController(const ProfileSetupState(isCompleted: false, selectedRole: UserRole.customer));

      final container = ProviderContainer(
        overrides: [
          onboardingControllerProvider.overrideWith((ref) => onboarding),
          authControllerProvider.overrideWith((ref) => auth),
          profileSetupControllerProvider.overrideWith((ref) => profile),
        ],
      );

      final target = AuthRedirector.getTargetLocation(container);
      expect(target, RoutePaths.profileSetup);
      container.dispose();
    });

    test('returns provider profile setup when authenticated provider profile incomplete', () {
      final user = AuthUser(id: '1', email: 'test@test.com', role: UserRole.provider);
      final session = AuthSession(user: user, accessToken: 'token');

      final onboarding = MockOnboardingController(true);
      final auth = MockAuthController(AuthControllerState(session: session));
      final profile = MockProfileSetupController(const ProfileSetupState(isCompleted: false, selectedRole: UserRole.provider));

      final container = ProviderContainer(
        overrides: [
          onboardingControllerProvider.overrideWith((ref) => onboarding),
          authControllerProvider.overrideWith((ref) => auth),
          profileSetupControllerProvider.overrideWith((ref) => profile),
        ],
      );

      final target = AuthRedirector.getTargetLocation(container);
      expect(target, RoutePaths.providerProfileSetup);
      container.dispose();
    });

    test('returns status screen when provider verification pending', () {
      final user = AuthUser(id: '1', email: 'test@test.com', role: UserRole.provider);
      final session = AuthSession(user: user, accessToken: 'token');

      final onboarding = MockOnboardingController(true);
      final auth = MockAuthController(AuthControllerState(session: session));
      final profile = MockProfileSetupController(const ProfileSetupState(
        isCompleted: false,
        selectedRole: UserRole.provider,
        providerVerificationStatus: ProviderVerificationStatus.pending,
      ));

      final container = ProviderContainer(
        overrides: [
          onboardingControllerProvider.overrideWith((ref) => onboarding),
          authControllerProvider.overrideWith((ref) => auth),
          profileSetupControllerProvider.overrideWith((ref) => profile),
        ],
      );

      final target = AuthRedirector.getTargetLocation(container);
      expect(target, RoutePaths.providerApplicationStatus);
      container.dispose();
    });

    test('returns home when profile completed', () {
      final user = AuthUser(id: '1', email: 'test@test.com', role: UserRole.customer);
      final session = AuthSession(user: user, accessToken: 'token');

      final onboarding = MockOnboardingController(true);
      final auth = MockAuthController(AuthControllerState(session: session));
      final profile = MockProfileSetupController(const ProfileSetupState(isCompleted: true, selectedRole: UserRole.customer));

      final container = ProviderContainer(
        overrides: [
          onboardingControllerProvider.overrideWith((ref) => onboarding),
          authControllerProvider.overrideWith((ref) => auth),
          profileSetupControllerProvider.overrideWith((ref) => profile),
        ],
      );

      final target = AuthRedirector.getTargetLocation(container);
      expect(target, RoutePaths.home);
      container.dispose();
    });
  });
}
