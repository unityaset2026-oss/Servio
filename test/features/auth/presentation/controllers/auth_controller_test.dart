import 'package:flutter_test/flutter_test.dart';
import 'package:servio/features/auth/data/auth_repository.dart';
import 'package:servio/features/auth/domain/auth_failure.dart';
import 'package:servio/features/auth/domain/auth_result.dart';
import 'package:servio/features/auth/domain/auth_session.dart';
import 'package:servio/features/auth/domain/auth_user.dart';
import 'package:servio/features/auth/domain/user_role.dart';
import 'package:servio/features/auth/presentation/controllers/auth_controller.dart';

void main() {
  group('AuthController', () {
    test('stores failure when email sign in fails', () async {
      final controller = AuthController(
        _FakeAuthRepository(
          signInResult: const AuthResult.failure(AuthFailure.notConfigured()),
        ),
      );

      final success = await controller.signInWithEmail(
        email: 'test@servio.com',
        password: 'password123',
      );

      expect(success, isFalse);
      expect(controller.state.isLoading, isFalse);
      expect(controller.state.failure?.type, AuthFailureType.notConfigured);

      controller.dispose();
    });

    test('stores session when email sign in succeeds', () async {
      final session = _session();
      final controller = AuthController(
        _FakeAuthRepository(signInResult: AuthResult.success(session)),
      );

      final success = await controller.signInWithEmail(
        email: 'test@servio.com',
        password: 'password123',
      );

      expect(success, isTrue);
      expect(controller.state.session, session);
      expect(controller.state.isAuthenticated, isTrue);

      controller.dispose();
    });
  });
}

AuthSession _session() {
  return const AuthSession(
    user: AuthUser(
      id: 'user-1',
      role: UserRole.customer,
      email: 'test@servio.com',
    ),
    accessToken: 'access-token',
  );
}

class _FakeAuthRepository implements AuthRepository {
  const _FakeAuthRepository({required this.signInResult});

  final AuthResult<AuthSession> signInResult;

  @override
  Stream<AuthSession?> authStateChanges() => const Stream.empty();

  @override
  Future<AuthResult<AuthSession>> signInWithEmail({
    required String email,
    required String password,
    required UserRole role,
  }) async {
    return signInResult;
  }

  @override
  Future<AuthResult<void>> requestPhoneOtp({
    required String phone,
    required UserRole role,
  }) async {
    return const AuthResult.success(null);
  }

  @override
  Future<AuthResult<AuthSession>> verifyPhoneOtp({
    required String phone,
    required String token,
    required UserRole role,
  }) async {
    return AuthResult.success(_session());
  }

  @override
  Future<AuthResult<void>> signUp({
    required String fullName,
    required String phone,
    required String email,
    required String password,
    required UserRole role,
    required bool acceptedKvkk,
    required bool acceptedAgreement,
    required bool acceptedMarketing,
  }) async {
    return const AuthResult.success(null);
  }

  @override
  Future<AuthResult<void>> requestPasswordReset({required String email}) async {
    return const AuthResult.success(null);
  }

  @override
  Future<AuthResult<void>> updatePassword({required String password}) async {
    return const AuthResult.success(null);
  }

  @override
  Future<void> signOut() async {}
}
