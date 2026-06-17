import 'package:flutter_test/flutter_test.dart';
import 'package:supabase_flutter/supabase_flutter.dart' hide AuthUser;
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

    test('tracks selected role', () {
      final controller = AuthController(
        _FakeAuthRepository(
          signInResult: const AuthResult.failure(AuthFailure.notConfigured()),
        ),
      );

      controller.selectRole(UserRole.provider);

      expect(controller.state.selectedRole, UserRole.provider);

      controller.dispose();
    });

    test('stores session when email sign up returns a session', () async {
      final session = _session();
      final controller = AuthController(
        _FakeAuthRepository(
          signInResult: const AuthResult.failure(AuthFailure.notConfigured()),
          signUpResult: AuthResult.success(session),
        ),
      );

      final success = await controller.signUp(
        fullName: 'Mehmet Akif',
        phone: '5321234567',
        email: 'test@servio.com',
        password: 'password123',
        acceptedKvkk: true,
        acceptedAgreement: true,
        acceptedMarketing: false,
      );

      expect(success, isTrue);
      expect(controller.state.session, session);
      expect(controller.state.isAuthenticated, isTrue);

      controller.dispose();
    });

    test('stores failure when email sign up fails', () async {
      final controller = AuthController(
        _FakeAuthRepository(
          signInResult: const AuthResult.failure(AuthFailure.notConfigured()),
          signUpResult: const AuthResult.failure(
            AuthFailure.emailAlreadyExists(),
          ),
        ),
      );

      final success = await controller.signUp(
        fullName: 'Mehmet Akif',
        phone: '5321234567',
        email: 'test@servio.com',
        password: 'password123',
        acceptedKvkk: true,
        acceptedAgreement: true,
        acceptedMarketing: false,
      );

      expect(success, isFalse);
      expect(controller.state.session, isNull);
      expect(
        controller.state.failure?.type,
        AuthFailureType.emailAlreadyExists,
      );

      controller.dispose();
    });

    test('clears session when sign out succeeds', () async {
      final controller = AuthController(
        _FakeAuthRepository(
          signInResult: AuthResult.success(_session()),
          initialSession: _session(),
        ),
      );
      await Future<void>.delayed(Duration.zero);

      final success = await controller.signOut();

      expect(success, isTrue);
      expect(controller.state.session, isNull);
      expect(controller.state.isSigningOut, isFalse);

      controller.dispose();
    });

    test('stores failure when sign out fails', () async {
      final controller = AuthController(
        _FakeAuthRepository(
          signInResult: AuthResult.success(_session()),
          signOutResult: const AuthResult.failure(AuthFailure.network()),
        ),
      );

      final success = await controller.signOut();

      expect(success, isFalse);
      expect(controller.state.failure?.type, AuthFailureType.network);
      expect(controller.state.isSigningOut, isFalse);

      controller.dispose();
    });
  });
}

AuthSession _session() {
  return const AuthSession(
    user: AuthUser(
      id: 'user-1',
      role: UserRole.customer,
      fullName: 'Test User',
      email: 'test@servio.com',
      phone: '5321234567',
    ),
    accessToken: 'access-token',
  );
}

class _FakeAuthRepository implements AuthRepository {
  const _FakeAuthRepository({
    required this.signInResult,
    this.signOutResult = const AuthResult.success(null),
    this.signUpResult = const AuthResult.success(null),
    this.initialSession,
  });

  final AuthResult<AuthSession> signInResult;
  final AuthResult<void> signOutResult;
  final AuthResult<AuthSession?> signUpResult;
  final AuthSession? initialSession;

  @override
  Stream<AuthSession?> authStateChanges() {
    final session = initialSession;
    if (session == null) return const Stream.empty();
    return Stream.value(session);
  }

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
  Future<AuthResult<AuthSession?>> signUp({
    required String fullName,
    required String phone,
    required String email,
    required String password,
    required UserRole role,
    required String? customerType,
    required bool acceptedKvkk,
    required bool acceptedAgreement,
    required bool acceptedMarketing,
  }) async {
    return signUpResult;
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
  Future<AuthResult<void>> signInWithOAuth({
    required OAuthProvider provider,
    required UserRole role,
  }) async {
    return const AuthResult.success(null);
  }

  @override
  Future<AuthResult<void>> signOut() async {
    return signOutResult;
  }
}
