import 'package:flutter_test/flutter_test.dart';
import 'package:servio/features/auth/domain/auth_session.dart';
import 'package:servio/features/auth/domain/auth_user.dart';
import 'package:servio/features/auth/domain/user_role.dart';

void main() {
  group('AuthSession', () {
    test('creates session with required fields', () {
      const user = AuthUser(id: 'user-1', role: UserRole.customer);
      const session = AuthSession(user: user, accessToken: 'token123');

      expect(session.user, user);
      expect(session.accessToken, 'token123');
      expect(session.refreshToken, isNull);
      expect(session.expiresAt, isNull);
    });

    test('creates session with all fields', () {
      const user = AuthUser(id: 'user-1', role: UserRole.provider);
      final expiresAt = DateTime.utc(2026, 7, 1);
      final session = AuthSession(
        user: user,
        accessToken: 'token123',
        refreshToken: 'refresh456',
        expiresAt: expiresAt,
      );

      expect(session.refreshToken, 'refresh456');
      expect(session.expiresAt, expiresAt);
    });
  });
}
