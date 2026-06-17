import 'package:flutter_test/flutter_test.dart';
import 'package:servio/features/auth/domain/auth_user.dart';
import 'package:servio/features/auth/domain/user_role.dart';

void main() {
  group('AuthUser', () {
    test('creates user with required fields', () {
      const user = AuthUser(id: 'user-1', role: UserRole.customer);

      expect(user.id, 'user-1');
      expect(user.role, UserRole.customer);
      expect(user.fullName, isNull);
      expect(user.email, isNull);
      expect(user.phone, isNull);
      expect(user.isPhoneVerified, isFalse);
    });

    test('creates user with all fields', () {
      const user = AuthUser(
        id: 'user-2',
        role: UserRole.provider,
        fullName: 'Ahmet',
        email: 'ahmet@test.com',
        phone: '5551234567',
        isPhoneVerified: true,
      );

      expect(user.id, 'user-2');
      expect(user.role, UserRole.provider);
      expect(user.fullName, 'Ahmet');
      expect(user.email, 'ahmet@test.com');
      expect(user.phone, '5551234567');
      expect(user.isPhoneVerified, isTrue);
    });
  });
}
