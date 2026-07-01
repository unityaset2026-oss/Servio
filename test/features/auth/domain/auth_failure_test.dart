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

    test('rateLimited has correct type', () {
      const failure = AuthFailure.rateLimited();
      expect(failure.type, AuthFailureType.rateLimited);
    });

    test('phoneNotRegistered has correct type', () {
      const failure = AuthFailure.phoneNotRegistered();
      expect(failure.type, AuthFailureType.phoneNotRegistered);
    });

    test('smsProviderUnavailable has correct type', () {
      const failure = AuthFailure.smsProviderUnavailable();
      expect(failure.type, AuthFailureType.smsProviderUnavailable);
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
        final failure = AuthFailure.fromAuthException(
          'Invalid login credentials',
        );
        expect(failure.type, AuthFailureType.invalidCredentials);
      });

      test('recognizes expired token', () {
        final failure = AuthFailure.fromAuthException('Token has expired');
        expect(failure.type, AuthFailureType.otpExpired);
      });

      test('recognizes rate limit errors', () {
        final failure = AuthFailure.fromAuthException('Too many requests');
        expect(failure.type, AuthFailureType.rateLimited);
      });

      test('recognizes SMS provider errors', () {
        final failure = AuthFailure.fromAuthException('SMS provider failed');
        expect(failure.type, AuthFailureType.smsProviderUnavailable);
      });

      test('recognizes email already exists', () {
        final failure = AuthFailure.fromAuthException(
          'User already registered',
        );
        expect(failure.type, AuthFailureType.emailAlreadyExists);
      });

      test('recognizes phone already exists', () {
        final failure = AuthFailure.fromAuthException('phone exist');
        expect(failure.type, AuthFailureType.phoneAlreadyExists);
      });

      test('defaults to unknown', () {
        final failure = AuthFailure.fromAuthException('Some random error');
        expect(failure.type, AuthFailureType.unknown);
      });
    });

    group('AuthFailureType enum', () {
      test('has 11 values', () {
        expect(AuthFailureType.values.length, 11);
      });
    });
  });
}
