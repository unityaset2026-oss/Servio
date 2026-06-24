import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:servio/features/auth/domain/user_role.dart';
import 'package:servio/features/auth/presentation/controllers/auth_providers.dart';
import 'package:servio/features/catalog/presentation/screens/provider_home_screen.dart';
import 'package:servio/features/profile/presentation/controllers/profile_setup_controller.dart';

import '../../../../helpers/test_helpers.dart';

void main() {
  Widget wrap() {
    return ProviderScope(
      overrides: [
        authControllerProvider.overrideWith(
          (ref) => MockAuthController(role: UserRole.provider),
        ),
        profileSetupControllerProvider.overrideWith(
          (ref) => MockProfileSetupController(role: UserRole.provider),
        ),
      ],
      child: const MaterialApp(
        home: Scaffold(body: ProviderHomeScreen()),
      ),
    );
  }

  testWidgets('ProviderHomeScreen renders without error', (tester) async {
    await tester.pumpWidget(wrap());
    await tester.pumpAndSettle();
  });
}
