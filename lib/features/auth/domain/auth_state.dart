import 'package:freezed_annotation/freezed_annotation.dart';

import 'user_role.dart';

part 'auth_state.freezed.dart';

@freezed
class AuthState with _$AuthState {
  const factory AuthState({
    required bool isAuthenticated,
    String? userId,
    UserRole? userRole,
  }) = _AuthState;

  factory AuthState.guest() => const AuthState(isAuthenticated: false);
}
