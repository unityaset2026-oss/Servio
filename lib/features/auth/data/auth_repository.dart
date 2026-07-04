import 'package:supabase_flutter/supabase_flutter.dart' hide AuthUser;
import '../domain/auth_result.dart';
import '../domain/auth_session.dart';
import '../domain/user_role.dart';

abstract class AuthRepository {
  Stream<AuthSession?> authStateChanges();

  Future<AuthResult<AuthSession>> signInWithEmail({
    required String email,
    required String password,
    required UserRole role,
  });

  Future<AuthResult<AuthSession>> signInWithPhonePassword({
    required String phone,
    required String password,
    required UserRole role,
  });

  Future<AuthResult<void>> requestPhoneOtp({
    required String phone,
    required UserRole role,
  });

  Future<AuthResult<AuthSession>> verifyPhoneOtp({
    required String phone,
    required String token,
    required UserRole role,
  });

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
  });

  Future<AuthResult<void>> signInWithOAuth({
    required OAuthProvider provider,
    required UserRole role,
  });

  Future<AuthResult<void>> requestPasswordReset({required String email});

  Future<AuthResult<void>> updatePassword({required String password});

  Future<AuthResult<void>> signOut();

  Future<AuthResult<void>> deleteAccount();
}
