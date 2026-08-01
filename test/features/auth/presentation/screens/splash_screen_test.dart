import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mocktail/mocktail.dart';
import 'package:servio/features/auth/presentation/controllers/auth_providers.dart';
import 'package:servio/features/auth/presentation/controllers/auth_controller.dart';
import 'package:servio/features/auth/presentation/controllers/onboarding_controller.dart';
import 'package:servio/features/auth/presentation/screens/splash_screen.dart';
import 'package:servio/features/profile/presentation/controllers/profile_setup_controller.dart';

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
  group('SplashScreen', () {
    testWidgets('renders correctly', (tester) async {
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            onboardingControllerProvider.overrideWith((ref) => MockOnboardingController(false)),
            authControllerProvider.overrideWith((ref) => MockAuthController(const AuthControllerState())),
            profileSetupControllerProvider.overrideWith((ref) => MockProfileSetupController(const ProfileSetupState())),
          ],
          child: const MaterialApp(
            home: SplashScreen(),
          ),
        ),
      );

      // Wait for async init (date formatting) to complete
      await tester.pumpAndSettle();

      expect(find.text('Başla'), findsOneWidget);
      expect(find.text('Hizmet ihtiyaçlarınız için güvenli pazaryeri'), findsOneWidget);
    });
  });
}
