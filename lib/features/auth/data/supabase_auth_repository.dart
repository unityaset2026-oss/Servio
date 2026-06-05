import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart' hide AuthUser;

import 'auth_repository.dart';
import '../domain/auth_failure.dart';
import '../domain/auth_result.dart';
import '../domain/auth_session.dart';
import '../domain/auth_user.dart';
import '../domain/user_role.dart';

class SupabaseAuthRepository implements AuthRepository {
  const SupabaseAuthRepository(this._supabase);

  final SupabaseClient _supabase;

  @override
  Stream<AuthSession?> authStateChanges() {
    return _supabase.auth.onAuthStateChange.map((event) {
      final session = event.session;
      if (session == null) return null;
      return _mapSession(session, UserRole.customer);
    });
  }

  @override
  Future<AuthResult<AuthSession>> signInWithEmail({
    required String email,
    required String password,
    required UserRole role,
  }) async {
    try {
      final response = await _supabase.auth.signInWithPassword(
        email: email,
        password: password,
      );
      final session = response.session;
      if (session == null) {
        return const AuthResult.failure(AuthFailure.invalidCredentials());
      }
      return AuthResult.success(_mapSession(session, role));
    } on AuthException catch (error) {
      return AuthResult.failure(AuthFailure.fromAuthException(error.message));
    } catch (_) {
      return const AuthResult.failure(AuthFailure.unknown());
    }
  }

  AuthFailure _mapProfilePersistenceFailure(PostgrestException error) {
    final normalized = '${error.message} ${error.details ?? ''}'.toLowerCase();
    if (normalized.contains('phone')) {
      return const AuthFailure.phoneAlreadyExists();
    }
    if (normalized.contains('email')) {
      return const AuthFailure.emailAlreadyExists();
    }
    return const AuthFailure.unknown();
  }

  @override
  Future<AuthResult<void>> requestPhoneOtp({
    required String phone,
    required UserRole role,
  }) async {
    try {
      await _supabase.auth.signInWithOtp(phone: '+90$phone');
      return const AuthResult.success(null);
    } on AuthException catch (error) {
      return AuthResult.failure(AuthFailure.fromAuthException(error.message));
    } on PostgrestException catch (error) {
      debugPrint(
        'Supabase registration profile error: ${error.message}'
        '${error.details == null ? '' : ' | ${error.details}'}',
      );
      return AuthResult.failure(_mapProfilePersistenceFailure(error));
    } catch (_) {
      return const AuthResult.failure(AuthFailure.unknown());
    }
  }

  @override
  Future<AuthResult<AuthSession>> verifyPhoneOtp({
    required String phone,
    required String token,
    required UserRole role,
  }) async {
    try {
      final response = await _supabase.auth.verifyOTP(
        phone: '+90$phone',
        token: token,
        type: OtpType.sms,
      );
      final session = response.session;
      if (session == null) {
        return const AuthResult.failure(AuthFailure.otpInvalid());
      }
      return AuthResult.success(_mapSession(session, role));
    } on AuthException catch (error) {
      return AuthResult.failure(AuthFailure.fromAuthException(error.message));
    } catch (_) {
      return const AuthResult.failure(AuthFailure.unknown());
    }
  }

  @override
  Future<AuthResult<AuthSession?>> signUp({
    required String fullName,
    required String phone,
    required String email,
    required String password,
    required UserRole role,
    required bool acceptedKvkk,
    required bool acceptedAgreement,
    required bool acceptedMarketing,
  }) async {
    try {
      final currentUser = _supabase.auth.currentUser;
      if (currentUser?.email?.toLowerCase() == email.toLowerCase()) {
        return const AuthResult.failure(AuthFailure.emailAlreadyExists());
      }

      final response = await _supabase.auth.signUp(
        email: email,
        password: password,
        data: {
          'full_name': fullName,
          'phone': phone,
          'role': role.value,
          'accepted_kvkk': acceptedKvkk,
          'accepted_agreement': acceptedAgreement,
          'accepted_marketing': acceptedMarketing,
        },
      );
      if (_isDuplicateSignUpResponse(response)) {
        return const AuthResult.failure(AuthFailure.emailAlreadyExists());
      }

      final session = response.session;
      if (session != null) {
        await _upsertRegistrationProfile(
          session.user.id,
          fullName: fullName,
          phone: phone,
          email: email,
          role: role,
        );
        await _upsertLegalConsents(
          session.user.id,
          acceptedKvkk: acceptedKvkk,
          acceptedAgreement: acceptedAgreement,
          acceptedMarketing: acceptedMarketing,
        );
      }

      // TODO(auth): Enable Supabase email confirmation before production and
      // route confirmed users back through the login/deep-link flow.
      return AuthResult.success(
        session == null ? null : _mapSession(session, role),
      );
    } on AuthException catch (error) {
      return AuthResult.failure(AuthFailure.fromAuthException(error.message));
    } catch (_) {
      return const AuthResult.failure(AuthFailure.unknown());
    }
  }

  Future<void> _upsertRegistrationProfile(
    String userId, {
    required String fullName,
    required String phone,
    required String email,
    required UserRole role,
  }) async {
    await _supabase.from('profiles').upsert({
      'id': userId,
      'full_name': fullName,
      'phone': phone,
      'email': email,
      'role': role.value,
      'customer_type': role == UserRole.provider ? null : 'individual',
      'is_profile_completed': false,
    });
  }

  Future<void> _upsertLegalConsents(
    String userId, {
    required bool acceptedKvkk,
    required bool acceptedAgreement,
    required bool acceptedMarketing,
  }) async {
    await _supabase.from('legal_consents').upsert([
      {
        'user_id': userId,
        'consent_type': 'kvkk',
        'accepted': acceptedKvkk,
        'document_version': '1.0',
      },
      {
        'user_id': userId,
        'consent_type': 'user_agreement',
        'accepted': acceptedAgreement,
        'document_version': '1.0',
      },
      {
        'user_id': userId,
        'consent_type': 'marketing',
        'accepted': acceptedMarketing,
        'document_version': '1.0',
      },
    ], onConflict: 'user_id,consent_type');
  }

  bool _isDuplicateSignUpResponse(AuthResponse response) {
    final identities = response.user?.identities;
    return response.user != null && identities != null && identities.isEmpty;
  }

  @override
  Future<AuthResult<void>> requestPasswordReset({required String email}) async {
    try {
      await _supabase.auth.resetPasswordForEmail(email);
      return const AuthResult.success(null);
    } on AuthException catch (error) {
      return AuthResult.failure(AuthFailure.fromAuthException(error.message));
    } catch (_) {
      return const AuthResult.failure(AuthFailure.unknown());
    }
  }

  @override
  Future<AuthResult<void>> updatePassword({required String password}) async {
    try {
      await _supabase.auth.updateUser(UserAttributes(password: password));
      return const AuthResult.success(null);
    } on AuthException catch (error) {
      return AuthResult.failure(AuthFailure.fromAuthException(error.message));
    } catch (_) {
      return const AuthResult.failure(AuthFailure.unknown());
    }
  }

  @override
  Future<AuthResult<void>> signOut() async {
    try {
      await _supabase.auth.signOut();
      return const AuthResult.success(null);
    } on AuthException catch (error) {
      return AuthResult.failure(AuthFailure.fromAuthException(error.message));
    } catch (_) {
      return const AuthResult.failure(AuthFailure.unknown());
    }
  }

  AuthSession _mapSession(Session session, UserRole fallbackRole) {
    final user = session.user;
    final metadataRole = user.userMetadata?['role'] as String?;
    final metadataFullName = user.userMetadata?['full_name'] as String?;
    final role = metadataRole == null
        ? fallbackRole
        : UserRoleX.fromValue(metadataRole);

    return AuthSession(
      user: AuthUser(
        id: user.id,
        fullName: metadataFullName,
        email: user.email,
        phone: user.phone ?? user.userMetadata?['phone'] as String?,
        role: role,
        isPhoneVerified: user.phoneConfirmedAt != null,
      ),
      accessToken: session.accessToken,
      refreshToken: session.refreshToken,
      expiresAt: session.expiresAt == null
          ? null
          : DateTime.fromMillisecondsSinceEpoch(session.expiresAt! * 1000),
    );
  }
}
