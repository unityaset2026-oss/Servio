import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mocktail/mocktail.dart';
import 'package:servio/features/auth/domain/auth_session.dart';
import 'package:servio/features/auth/domain/auth_user.dart';
import 'package:servio/features/auth/domain/user_role.dart';
import 'package:servio/features/auth/presentation/controllers/auth_controller.dart';
import 'package:servio/features/profile/presentation/controllers/profile_setup_controller.dart';

class MockAuthController extends StateNotifier<AuthControllerState>
    with Mock
    implements AuthController {
  MockAuthController({UserRole role = UserRole.customer})
    : super(
        AuthControllerState(
          session: AuthSession(
            user: AuthUser(id: 'test-user-1', role: role),
            accessToken: 'fake-token',
          ),
        ),
      );
}

class MockProfileSetupController extends StateNotifier<ProfileSetupState>
    with Mock
    implements ProfileSetupController {
  MockProfileSetupController({
    UserRole role = UserRole.customer,
    String? providerProfileId,
  }) : super(
        ProfileSetupState(
          selectedRole: role,
          isCompleted: true,
          isStatusLoading: false,
          providerProfileId: providerProfileId,
        ),
      );
}
