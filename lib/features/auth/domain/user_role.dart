enum UserRole { customer, provider, admin }

extension UserRoleX on UserRole {
  String get value => name;

  static UserRole fromValue(String value) {
    return UserRole.values.firstWhere(
      (role) => role.value == value,
      orElse: () => UserRole.customer,
    );
  }
}
