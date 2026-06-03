import 'user_role.dart';

class AuthState {
  const AuthState({
    required this.isAuthenticated,
    this.userRole,
  });

  const AuthState.guest()
      : isAuthenticated = false,
        userRole = null;

  final bool isAuthenticated;
  final UserRole? userRole;
}
