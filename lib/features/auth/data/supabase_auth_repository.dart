import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:supabase_flutter/supabase_flutter.dart' hide AuthUser;

import 'auth_repository.dart';
import '../../../core/utils/phone_number.dart';
import '../domain/auth_failure.dart';
import '../domain/auth_result.dart';
import '../domain/auth_session.dart';
import '../domain/auth_user.dart';
import '../domain/user_role.dart';

class SupabaseAuthRepository implements AuthRepository {
  const SupabaseAuthRepository(this._supabase);

  final SupabaseClient _supabase;

  static const _oauthRoleKey = 'last_oauth_role';
  static const _mobileAuthRedirectUrl = 'io.supabase.servio://login-callback/';

  Future<void> _persistOAuthRole(UserRole role) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_oauthRoleKey, role.name);
  }

  Future<UserRole?> _getPersistedOAuthRole() async {
    final prefs = await SharedPreferences.getInstance();
    final name = prefs.getString(_oauthRoleKey);
    if (name == null) return null;
    return UserRole.values.firstWhere(
      (r) => r.name == name,
      orElse: () => UserRole.customer,
    );
  }

  Future<void> _clearPersistedOAuthRole() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_oauthRoleKey);
  }

  @override
  Stream<AuthSession?> authStateChanges() {
    return _supabase.auth.onAuthStateChange.asyncMap((event) async {
      final session = event.session;
      if (session == null) return null;

      final persistedRole = await _getPersistedOAuthRole();

      // Bootstrap profile if this is a login event
      if (shouldBootstrapOAuthProfile(
        event.event,
        hasPersistedOAuthRole: persistedRole != null,
      )) {
        try {
          await _bootstrapOAuthProfile(
            session.user,
            persistedRole ?? UserRole.customer,
          );
        } catch (e) {
          // If bootstrap fails, we must sign out to prevent inconsistent state
          // (authed without profile). Return null even if signOut fails so the
          // router treats this as "no valid session" instead of proceeding with
          // a broken profile.
          try {
            await _supabase.auth.signOut();
          } catch (_) {
            // Best-effort sign out; ignore failures.
          }
          await _clearPersistedOAuthRole();
          return null;
        }
      }

      if (persistedRole != null) {
        // Clear after first use to avoid using it for subsequent sessions
        // that might have different roles (e.g. manual sign in)
        await _clearPersistedOAuthRole();
      }

      return _mapSession(session, persistedRole ?? UserRole.customer);
    });
  }

  Future<void> _bootstrapOAuthProfile(User user, UserRole role) async {
    final existingProfile = await _supabase
        .from('profiles')
        .select('id')
        .eq('id', user.id)
        .maybeSingle();

    if (existingProfile == null) {
      final fullName =
          user.userMetadata?['full_name'] as String? ??
          user.email?.split('@').first ??
          'Kullanıcı';

      // Harden against admin role injection via local storage
      final safeRole = role == UserRole.admin ? UserRole.customer : role;

      await _supabase.from('profiles').insert({
        'id': user.id,
        'full_name': fullName,
        'email': user.email,
        'phone': user.phone,
        'role': safeRole.value,
        'is_profile_completed': false,
      });

      // Ensure legal consents are bootstrapped ONLY for new users
      await _upsertLegalConsents(
        user.id,
        acceptedKvkk: false,
        acceptedAgreement: false,
        acceptedMarketing: false,
      );
    }
  }

  @override
  Future<AuthResult<AuthSession>> signInWithEmail({
    required String email,
    required String password,
    required UserRole role,
  }) async {
    try {
      await _clearPersistedOAuthRole();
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

  @override
  Future<AuthResult<AuthSession>> signInWithPhonePassword({
    required String phone,
    required String password,
    required UserRole role,
  }) async {
    try {
      await _clearPersistedOAuthRole();
      final normalizedPhone = normalizePhoneNumber(phone);
      final response = await _signInWithPhonePasswordFallback(
        normalizedPhone,
        password,
      );
      final session = response.session;
      if (session == null) {
        return const AuthResult.failure(AuthFailure.invalidCredentials());
      }
      return AuthResult.success(_mapSession(session, role));
    } on AuthException catch (error) {
      return AuthResult.failure(AuthFailure.fromAuthException(error.message));
    } on _PhoneLoginEmailNotFound {
      return const AuthResult.failure(AuthFailure.phoneNotRegistered());
    } on PostgrestException catch (error) {
      debugPrint(
        'Phone login lookup error: ${error.message}'
        '${error.details == null ? '' : ' | ${error.details}'}',
      );
      return const AuthResult.failure(AuthFailure.phoneNotRegistered());
    } catch (_) {
      return const AuthResult.failure(AuthFailure.unknown());
    }
  }

  Future<AuthResponse> _signInWithPhonePasswordFallback(
    String normalizedPhone,
    String password,
  ) async {
    final email = await _loginEmailForPhone(normalizedPhone);
    if (email != null) {
      return _supabase.auth.signInWithPassword(
        email: email,
        password: password,
      );
    }

    return _supabase.auth.signInWithPassword(
      phone: normalizedPhone,
      password: password,
    );
  }

  String _normalizeLookupEmailResponse(Object? response) {
    if (response is String) return response.trim();
    if (response is Map) {
      final email = response['email'];
      return email is String ? email.trim() : '';
    }
    if (response is List && response.isNotEmpty) {
      return _normalizeLookupEmailResponse(response.first);
    }
    return '';
  }

  Future<String?> _loginEmailForPhone(String normalizedPhone) async {
    final candidates = <String>{
      normalizedPhone,
      if (turkishPhoneDigits(normalizedPhone) case final local?)
        ...{local, '0$local'},
    };

    for (final candidate in candidates) {
      final response = await _supabase.rpc<Object?>(
        'get_login_email_by_phone',
        params: {'phone_number': candidate},
      );
      final email = _normalizeLookupEmailResponse(response);
      if (email.isNotEmpty) return email;
    }

    return null;
  }

  AuthFailure _mapProfilePersistenceFailure(PostgrestException error) {
    return registrationPersistenceFailure(
      message: error.message,
      details: error.details?.toString(),
    );
  }

  @override
  Future<AuthResult<void>> requestPhoneOtp({
    required String phone,
    required UserRole role,
  }) async {
    try {
      await _clearPersistedOAuthRole();
      final normalizedPhone = normalizePhoneNumber(phone);
      await _supabase.auth.signInWithOtp(phone: normalizedPhone);
      return const AuthResult.success(null);
    } on AuthException catch (error) {
      return AuthResult.failure(AuthFailure.fromAuthException(error.message));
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
      await _clearPersistedOAuthRole();
      final response = await _supabase.auth.verifyOTP(
        phone: normalizePhoneNumber(phone),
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
    required String? customerType,
    required bool acceptedKvkk,
    required bool acceptedAgreement,
    required bool acceptedMarketing,
  }) async {
    try {
      await _clearPersistedOAuthRole();
      final currentUser = _supabase.auth.currentUser;
      if (currentUser?.email?.toLowerCase() == email.toLowerCase()) {
        return const AuthResult.failure(AuthFailure.emailAlreadyExists());
      }

      // Check for duplicate phone before creating an auth user.
      // Uses an RPC function so anon users can query without direct table access.
      final phoneCheck = await _supabase.rpc(
        'check_phone_exists',
        params: {'phone_number': phone},
      );
      final legacyTurkishPhone = turkishPhoneDigits(phone);
      final legacyPhoneCheck = phoneCheck is bool && phoneCheck;
      final legacyLocalCheck =
          !legacyPhoneCheck && legacyTurkishPhone != null
          ? await _supabase.rpc(
              'check_phone_exists',
              params: {'phone_number': legacyTurkishPhone},
            )
          : false;
      if (legacyPhoneCheck || legacyLocalCheck == true) {
        return const AuthResult.failure(AuthFailure.phoneAlreadyExists());
      }

      final response = await _supabase.auth.signUp(
        email: email,
        password: password,
        emailRedirectTo: kIsWeb ? null : _mobileAuthRedirectUrl,
        data: {
          'full_name': fullName,
          'phone': phone,
          'role': role.value,
          'customer_type': customerType,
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
          customerType: customerType,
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
    } on PostgrestException catch (error) {
      debugPrint(
        'Supabase registration profile error: ${error.message}'
        '${error.details == null ? '' : ' | ${error.details}'}',
      );
      // Clean up the auth user that was just created so the router
      // does not treat this as a completed login.
      try {
        await _supabase.auth.signOut();
      } catch (_) {
        // Best-effort cleanup; ignore sign-out failures.
      }
      return AuthResult.failure(_mapProfilePersistenceFailure(error));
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
    required String? customerType,
  }) async {
    await _supabase
        .from('profiles')
        .upsert(
          registrationProfilePayload(
            userId: userId,
            fullName: fullName,
            phone: phone,
            email: email,
            role: role,
            customerType: customerType,
          ),
        );
  }

  Future<void> _upsertLegalConsents(
    String userId, {
    required bool acceptedKvkk,
    required bool acceptedAgreement,
    required bool acceptedMarketing,
  }) async {
    await _supabase
        .from('legal_consents')
        .upsert(
          legalConsentPayloads(
            userId: userId,
            acceptedKvkk: acceptedKvkk,
            acceptedAgreement: acceptedAgreement,
            acceptedMarketing: acceptedMarketing,
          ),
          onConflict: 'user_id,consent_type',
        );
  }

  bool _isDuplicateSignUpResponse(AuthResponse response) {
    final identities = response.user?.identities;
    return response.user != null && identities != null && identities.isEmpty;
  }

  @override
  Future<AuthResult<void>> signInWithOAuth({
    required OAuthProvider provider,
    required UserRole role,
  }) async {
    try {
      await _persistOAuthRole(role);
      await _supabase.auth.signInWithOAuth(
        provider,
        redirectTo: kIsWeb ? null : _mobileAuthRedirectUrl,
        queryParams: {'access_type': 'offline', 'prompt': 'consent'},
      );
      return const AuthResult.success(null);
    } on AuthException catch (error) {
      return AuthResult.failure(AuthFailure.fromAuthException(error.message));
    } catch (_) {
      return const AuthResult.failure(AuthFailure.unknown());
    }
  }

  @override
  Future<AuthResult<void>> requestPasswordReset({required String email}) async {
    try {
      await _supabase.auth.resetPasswordForEmail(
        email,
        redirectTo: kIsWeb ? null : _mobileAuthRedirectUrl,
      );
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
      await _clearPersistedOAuthRole();
      await _supabase.auth.signOut();
      return const AuthResult.success(null);
    } on AuthException catch (error) {
      return AuthResult.failure(AuthFailure.fromAuthException(error.message));
    } catch (_) {
      return const AuthResult.failure(AuthFailure.unknown());
    }
  }

  @override
  Future<AuthResult<void>> deleteAccount() async {
    try {
      await _clearPersistedOAuthRole();
      await _supabase.functions.invoke('delete-account');
      await _supabase.auth.signOut();
      return const AuthResult.success(null);
    } on AuthException catch (error) {
      return AuthResult.failure(AuthFailure.fromAuthException(error.message));
    } on FunctionException {
      return const AuthResult.failure(AuthFailure.unknown());
    } catch (_) {
      return const AuthResult.failure(AuthFailure.unknown());
    }
  }

  AuthSession _mapSession(Session session, UserRole fallbackRole) {
    final user = session.user;

    return AuthSession(
      user: authUserFromSupabaseUser(user, fallbackRole: fallbackRole),
      accessToken: session.accessToken,
      refreshToken: session.refreshToken,
      expiresAt: session.expiresAt == null
          ? null
          : DateTime.fromMillisecondsSinceEpoch(session.expiresAt! * 1000),
    );
  }
}

class _PhoneLoginEmailNotFound implements Exception {
  const _PhoneLoginEmailNotFound();
}

@visibleForTesting
AuthUser authUserFromSupabaseUser(User user, {required UserRole fallbackRole}) {
  final metadata = user.userMetadata;

  return AuthUser(
    id: user.id,
    fullName: metadata?['full_name'] as String?,
    email: user.email,
    phone: user.phone ?? metadata?['phone'] as String?,
    role: _roleFromMetadata(user, fallbackRole),
    isPhoneVerified: user.phoneConfirmedAt != null,
  );
}

UserRole _roleFromMetadata(User user, UserRole fallbackRole) {
  final appMetadataRole = user.appMetadata['role'] as String?;
  if (appMetadataRole == UserRole.admin.value) return UserRole.admin;

  final userMetadataRole = user.userMetadata?['role'] as String?;
  final role = UserRoleX.fromValue(userMetadataRole ?? fallbackRole.value);
  return role == UserRole.admin ? fallbackRole : role;
}

@visibleForTesting
bool shouldBootstrapOAuthProfile(
  AuthChangeEvent event, {
  required bool hasPersistedOAuthRole,
}) {
  return hasPersistedOAuthRole &&
      (event == AuthChangeEvent.signedIn ||
          event == AuthChangeEvent.initialSession);
}

@visibleForTesting
Map<String, dynamic> registrationProfilePayload({
  required String userId,
  required String fullName,
  required String phone,
  required String email,
  required UserRole role,
  required String? customerType,
}) {
  return {
    'id': userId,
    'full_name': fullName,
    'phone': normalizePhoneNumber(phone),
    'email': email.trim().toLowerCase(),
    'role': role.value,
    'customer_type': role == UserRole.provider ? null : customerType,
    'is_profile_completed': false,
  };
}

@visibleForTesting
List<Map<String, dynamic>> legalConsentPayloads({
  required String userId,
  required bool acceptedKvkk,
  required bool acceptedAgreement,
  required bool acceptedMarketing,
}) {
  return [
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
  ];
}

@visibleForTesting
AuthFailure registrationPersistenceFailure({
  required String message,
  String? details,
}) {
  final normalized = '$message ${details ?? ''}'.toLowerCase();
  if (normalized.contains('phone')) {
    return const AuthFailure.phoneAlreadyExists();
  }
  if (normalized.contains('email')) {
    return const AuthFailure.emailAlreadyExists();
  }
  return const AuthFailure.unknown();
}
