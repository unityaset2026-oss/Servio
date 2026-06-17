import 'package:flutter_test/flutter_test.dart';
import 'package:servio/features/auth/domain/auth_failure.dart';

void main() {
  group('AuthFailure', () {
    test('invalidCredentials has correct type and message', () {
      const failure = AuthFailure.invalidCredentials();
      expect(failure.type, AuthFailureType.invalidCredentials);
      expect(failure.message, contains('hatalı'));
    });

    test('network has correct type', () {
      const failure = AuthFailure.network();
      expect(failure.type, AuthFailureType.network);
    });

    test('otpExpired has correct type', () {
      const failure = AuthFailure.otpExpired();
      expect(failure.type, AuthFailureType.otpExpired);
    });

    test('otpInvalid has correct type', () {
      const failure = AuthFailure.otpInvalid();
      expect(failure.type, AuthFailureType.otpInvalid);
    });

    test('emailAlreadyExists has correct type', () {
      const failure = AuthFailure.emailAlreadyExists();
      expect(failure.type, AuthFailureType.emailAlreadyExists);
    });

    test('phoneAlreadyExists has correct type', () {
      const failure = AuthFailure.phoneAlreadyExists();
      expect(failure.type, AuthFailureType.phoneAlreadyExists);
    });

    test('notConfigured has correct type', () {
      const failure = AuthFailure.notConfigured();
      expect(failure.type, AuthFailureType.notConfigured);
    });

    test('unknown has correct type', () {
      const failure = AuthFailure.unknown();
      expect(failure.type, AuthFailureType.unknown);
    });

    group('fromAuthException', () {
      test('recognizes invalid credentials', () {
        final failure = AuthFailure.fromAuthException('Invalid login credentials');
        expect(failure.type, AuthFailureType.invalidCredentials);
      });

      test('recognizes expired token', () {
        final failure = AuthFailure.fromAuthException('Token has expired');
        expect(failure.type, AuthFailureType.otpExpired);
      });

      test('recognizes email already exists', () {
        final failure = AuthFailure.fromAuthException(
          'User already registered',
        );
        expect(failure.type, AuthFailureType.emailAlreadyExists);
      });

      test('recognizes phone already exists', () {
        final failure = AuthFailure.fromAuthException(
          'phone exist',
        );
        expect(failure.type, AuthFailureType.phoneAlreadyExists);
      });

      test('defaults to unknown', () {
        final failure = AuthFailure.fromAuthException('Some random error');
        expect(failure.type, AuthFailureType.unknown);
      });
    });

    group('AuthFailureType enum', () {
      test('has 8 values', () {
        expect(AuthFailureType.values.length, 8);
      });
    });
  });
}
