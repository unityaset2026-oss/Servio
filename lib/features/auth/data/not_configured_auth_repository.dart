import 'package:supabase_flutter/supabase_flutter.dart' hide AuthUser;
import 'auth_repository.dart';
import '../domain/auth_failure.dart';
import '../domain/auth_result.dart';
import '../domain/auth_session.dart';
import '../domain/user_role.dart';

class NotConfiguredAuthRepository implements AuthRepository {
  const NotConfiguredAuthRepository();

  @override
  Stream<AuthSession?> authStateChanges() => const Stream.empty();

  @override
  Future<AuthResult<AuthSession>> signInWithEmail({
    required String email,
    required String password,
    required UserRole role,
  }) async {
    return const AuthResult.failure(AuthFailure.notConfigured());
  }

  @override
  Future<AuthResult<AuthSession>> signInWithPhonePassword({
    required String phone,
    required String password,
    required UserRole role,
  }) async {
    return const AuthResult.failure(AuthFailure.notConfigured());
  }

  @override
  Future<AuthResult<void>> requestPhoneOtp({
    required String phone,
    required UserRole role,
  }) async {
    return const AuthResult.failure(AuthFailure.notConfigured());
  }

  @override
  Future<AuthResult<AuthSession>> verifyPhoneOtp({
    required String phone,
    required String token,
    required UserRole role,
  }) async {
    return const AuthResult.failure(AuthFailure.notConfigured());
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
    return const AuthResult.failure(AuthFailure.notConfigured());
  }

  @override
  Future<AuthResult<void>> signInWithOAuth({
    required OAuthProvider provider,
    required UserRole role,
  }) async {
    return const AuthResult.failure(AuthFailure.notConfigured());
  }

  @override
  Future<AuthResult<void>> requestPasswordReset({required String email}) async {
    return const AuthResult.failure(AuthFailure.notConfigured());
  }

  @override
  Future<AuthResult<void>> updatePassword({required String password}) async {
    return const AuthResult.failure(AuthFailure.notConfigured());
  }

  @override
  Future<AuthResult<void>> signOut() async {
    return const AuthResult.success(null);
  }

  @override
  Future<AuthResult<void>> deleteAccount() async {
    return const AuthResult.failure(AuthFailure.notConfigured());
  }
}
