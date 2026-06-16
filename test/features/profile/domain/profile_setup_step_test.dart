import 'package:flutter_test/flutter_test.dart';
import 'package:servio/features/profile/domain/profile_setup_step.dart';

void main() {
  group('ProfileSetupStep', () {
    test('has 4 steps in correct order', () {
      expect(ProfileSetupStep.values.length, 4);
      expect(ProfileSetupStep.values, [
        ProfileSetupStep.personalInfo,
        ProfileSetupStep.serviceAreas,
        ProfileSetupStep.documents,
        ProfileSetupStep.paymentInfo,
      ]);
    });
  });
}
