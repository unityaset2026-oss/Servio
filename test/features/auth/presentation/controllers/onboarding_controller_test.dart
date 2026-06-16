import 'package:flutter_test/flutter_test.dart';
import 'package:servio/features/auth/presentation/controllers/onboarding_controller.dart';

void main() {
  group('OnboardingController', () {
    test('initial state is false', () {
      final controller = OnboardingController();
      expect(controller.state, isFalse);
    });

    test('complete sets state to true', () {
      final controller = OnboardingController();
      controller.complete();
      expect(controller.state, isTrue);
    });
  });
}
