import 'package:flutter_test/flutter_test.dart';
import 'package:servio/features/auth/domain/auth_result.dart';
import 'package:servio/features/auth/domain/auth_failure.dart';

void main() {
  group('AuthResult', () {
    test('success stores data and isSuccess is true', () {
      const result = AuthResult.success('data');

      expect(result.data, 'data');
      expect(result.failure, isNull);
      expect(result.isSuccess, isTrue);
    });

    test('failure stores failure and isSuccess is false', () {
      const result = AuthResult.failure(AuthFailure.notConfigured());

      expect(result.data, isNull);
      expect(result.failure, isNotNull);
      expect(result.isSuccess, isFalse);
    });

    test('when calls success callback on success', () {
      const result = AuthResult.success(42);

      final value = result.when(
        success: (data) => 'got $data',
        failure: (_) => 'fail',
      );

      expect(value, 'got 42');
    });

    test('when calls failure callback on failure', () {
      const result = AuthResult.failure(AuthFailure.unknown());

      final value = result.when(
        success: (_) => 'ok',
        failure: (f) => 'fail: ${f.type}',
      );

      expect(value, 'fail: AuthFailureType.unknown');
    });
  });
}
