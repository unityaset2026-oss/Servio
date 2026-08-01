import 'package:flutter_test/flutter_test.dart';
import 'package:servio/features/auth/domain/user_role.dart';

void main() {
  group('UserRole', () {
    test('has 3 roles', () {
      expect(UserRole.values.length, 3);
      expect(UserRole.values, [
        UserRole.customer,
        UserRole.provider,
        UserRole.admin,
      ]);
    });

    test('value returns name', () {
      expect(UserRole.customer.value, 'customer');
      expect(UserRole.provider.value, 'provider');
      expect(UserRole.admin.value, 'admin');
    });

    test('fromValue returns correct role', () {
      expect(UserRoleX.fromValue('customer'), UserRole.customer);
      expect(UserRoleX.fromValue('provider'), UserRole.provider);
      expect(UserRoleX.fromValue('admin'), UserRole.admin);
    });

    test('fromValue returns customer as default for unknown', () {
      expect(UserRoleX.fromValue('unknown'), UserRole.customer);
    });
  });
}
