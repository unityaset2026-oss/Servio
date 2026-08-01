import 'user_role.dart';

class AuthUser {
  const AuthUser({
    required this.id,
    required this.role,
    this.fullName,
    this.email,
    this.phone,
    this.isPhoneVerified = false,
  });

  final String id;
  final String? fullName;
  final String? email;
  final String? phone;
  final UserRole role;
  final bool isPhoneVerified;
}
