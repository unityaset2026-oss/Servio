import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../data/auth_repository.dart';
import '../../domain/auth_failure.dart';
import '../../domain/auth_session.dart';
import '../../domain/user_role.dart';
import '../../../../core/cache/hive_cache_store.dart';
import '../../../../core/utils/phone_number.dart';

class AuthControllerState {
  const AuthControllerState({
    this.isSubmitting = false,
    this.isResendingOtp = false,
    this.isSigningOut = false,
    this.isDeletingAccount = false,
    this.session,
    this.failure,
    this.selectedRole = UserRole.customer,
    this.isPasswordResetSent = false,
  });

  final bool isSubmitting;
  final bool isResendingOtp;
  final bool isSigningOut;
  final bool isDeletingAccount;
  final AuthSession? session;
  final AuthFailure? failure;
  final UserRole selectedRole;
  final bool isPasswordResetSent;

  bool get isLoading => isSubmitting;

  bool get isAuthenticated => session != null;

  AuthControllerState copyWith({
    bool? isSubmitting,
    bool? isResendingOtp,
    bool? isSigningOut,
    bool? isDeletingAccount,
    AuthSession? session,
    bool clearSession = false,
    AuthFailure? failure,
    bool clearFailure = false,
    UserRole? selectedRole,
    bool? isPasswordResetSent,
  }) {
    return AuthControllerState(
      isSubmitting: isSubmitting ?? this.isSubmitting,
      isResendingOtp: isResendingOtp ?? this.isResendingOtp,
      isSigningOut: isSigningOut ?? this.isSigningOut,
      isDeletingAccount: isDeletingAccount ?? this.isDeletingAccount,
      session: clearSession ? null : session ?? this.session,
      failure: clearFailure ? null : failure ?? this.failure,
      selectedRole: selectedRole ?? this.selectedRole,
      isPasswordResetSent: isPasswordResetSent ?? this.isPasswordResetSent,
    );
  }
}

class AuthController extends StateNotifier<AuthControllerState> {
  AuthController(this._repository) : super(const AuthControllerState()) {
    _authSubscription = _repository.authStateChanges().listen(
      (session) {
        state = state.copyWith(session: session, clearSession: session == null);
      },
      onError: (error) {
        state = state.copyWith(
          isSubmitting: false,
          failure: AuthFailure.fromAuthException(error.toString()),
        );
      },
    );
  }

  final AuthRepository _repository;
  late final StreamSubscription<AuthSession?> _authSubscription;

  void selectRole(UserRole role) {
    state = state.copyWith(selectedRole: role, clearFailure: true);
  }

  void clearFailure() {
    state = state.copyWith(clearFailure: true);
  }

  Future<bool> signInWithEmail({
    required String email,
    required String password,
  }) async {
    state = state.copyWith(isSubmitting: true, clearFailure: true);
    final result = await _repository.signInWithEmail(
      email: email,
      password: password,
      role: state.selectedRole,
    );
    return result.when(
      success: (session) {
        state = state.copyWith(isSubmitting: false, session: session);
        return true;
      },
      failure: (failure) {
        state = state.copyWith(isSubmitting: false, failure: failure);
        return false;
      },
    );
  }

  Future<bool> signInWithPhonePassword({
    required String phone,
    required String password,
  }) async {
    state = state.copyWith(isSubmitting: true, clearFailure: true);
    final result = await _repository.signInWithPhonePassword(
      phone: normalizeTurkishMobileNumber(phone),
      password: password,
      role: state.selectedRole,
    );
    return result.when(
      success: (session) {
        state = state.copyWith(isSubmitting: false, session: session);
        return true;
      },
      failure: (failure) {
        state = state.copyWith(isSubmitting: false, failure: failure);
        return false;
      },
    );
  }

  Future<bool> requestPhoneOtp({
    required String phone,
    bool isResend = false,
  }) async {
    state = state.copyWith(
      isSubmitting: isResend ? state.isSubmitting : true,
      isResendingOtp: isResend,
      clearFailure: true,
    );
    final result = await _repository.requestPhoneOtp(
      phone: normalizeTurkishMobileNumber(phone),
      role: state.selectedRole,
    );
    return result.when(
      success: (_) {
        state = state.copyWith(isSubmitting: false, isResendingOtp: false);
        return true;
      },
      failure: (failure) {
        state = state.copyWith(
          isSubmitting: false,
          isResendingOtp: false,
          failure: failure,
        );
        return false;
      },
    );
  }

  Future<bool> verifyPhoneOtp({
    required String phone,
    required String token,
  }) async {
    state = state.copyWith(isSubmitting: true, clearFailure: true);
    final result = await _repository.verifyPhoneOtp(
      phone: normalizeTurkishMobileNumber(phone),
      token: token,
      role: state.selectedRole,
    );
    return result.when(
      success: (session) {
        state = state.copyWith(isSubmitting: false, session: session);
        return true;
      },
      failure: (failure) {
        state = state.copyWith(isSubmitting: false, failure: failure);
        return false;
      },
    );
  }

  Future<bool> signUp({
    required String fullName,
    required String phone,
    required String email,
    required String password,
    String? customerType,
    required bool acceptedKvkk,
    required bool acceptedAgreement,
    required bool acceptedMarketing,
  }) async {
    state = state.copyWith(isSubmitting: true, clearFailure: true);
    final result = await _repository.signUp(
      fullName: fullName,
      phone: normalizeTurkishMobileNumber(phone),
      email: email,
      password: password,
      role: state.selectedRole,
      customerType: state.selectedRole == UserRole.provider
          ? null
          : customerType,
      acceptedKvkk: acceptedKvkk,
      acceptedAgreement: acceptedAgreement,
      acceptedMarketing: acceptedMarketing,
    );
    return result.when(
      success: (session) {
        state = session == null
            ? state.copyWith(isSubmitting: false)
            : state.copyWith(isSubmitting: false, session: session);
        return true;
      },
      failure: (failure) {
        state = state.copyWith(isSubmitting: false, failure: failure);
        return false;
      },
    );
  }

  Future<bool> requestPasswordReset({required String email}) async {
    state = state.copyWith(
      isSubmitting: true,
      clearFailure: true,
      isPasswordResetSent: false,
    );
    final result = await _repository.requestPasswordReset(email: email);
    return result.when(
      success: (_) {
        state = state.copyWith(isSubmitting: false, isPasswordResetSent: true);
        return true;
      },
      failure: (failure) {
        state = state.copyWith(isSubmitting: false, failure: failure);
        return false;
      },
    );
  }

  void resetPasswordResetSent() {
    if (state.isPasswordResetSent) {
      state = state.copyWith(isPasswordResetSent: false);
    }
  }

  Future<bool> updatePassword({required String password}) async {
    state = state.copyWith(isSubmitting: true, clearFailure: true);
    final result = await _repository.updatePassword(password: password);
    return result.when(
      success: (_) {
        state = state.copyWith(isSubmitting: false);
        return true;
      },
      failure: (failure) {
        state = state.copyWith(isSubmitting: false, failure: failure);
        return false;
      },
    );
  }

  Future<bool> signInWithOAuth(OAuthProvider provider) async {
    state = state.copyWith(isSubmitting: true, clearFailure: true);
    final result = await _repository.signInWithOAuth(
      provider: provider,
      role: state.selectedRole,
    );
    return result.when(
      success: (_) {
        state = state.copyWith(isSubmitting: false);
        return true;
      },
      failure: (failure) {
        state = state.copyWith(isSubmitting: false, failure: failure);
        return false;
      },
    );
  }

  Future<bool> signOut() async {
    state = state.copyWith(isSigningOut: true, clearFailure: true);
    final result = await _repository.signOut();
    return result.when(
      success: (_) {
        HiveCacheStore.clearAll(); // fire-and-forget cache clear
        state = state.copyWith(
          isSigningOut: false,
          clearSession: true,
          clearFailure: true,
        );
        return true;
      },
      failure: (failure) {
        state = state.copyWith(isSigningOut: false, failure: failure);
        return false;
      },
    );
  }

  Future<bool> deleteAccount() async {
    state = state.copyWith(isDeletingAccount: true, clearFailure: true);
    final result = await _repository.deleteAccount();
    return result.when(
      success: (_) {
        HiveCacheStore.clearAll();
        state = state.copyWith(
          isDeletingAccount: false,
          clearSession: true,
          clearFailure: true,
        );
        return true;
      },
      failure: (failure) {
        state = state.copyWith(isDeletingAccount: false, failure: failure);
        return false;
      },
    );
  }

  @override
  void dispose() {
    _authSubscription.cancel();
    super.dispose();
  }
}
