import 'package:flutter_test/flutter_test.dart';
import 'package:servio/features/profile/domain/profile_result.dart';
import 'package:servio/features/profile/domain/profile_failure.dart';

void main() {
  group('ProfileResult', () {
    test('success stores data and isSuccess is true', () {
      const result = ProfileResult.success('data');

      expect(result.data, 'data');
      expect(result.failure, isNull);
      expect(result.isSuccess, isTrue);
    });

    test('failure stores failure and isSuccess is false', () {
      const result = ProfileResult.failure(ProfileFailure.network());

      expect(result.data, isNull);
      expect(result.failure, isNotNull);
      expect(result.isSuccess, isFalse);
    });

    test('when calls success callback on success', () {
      const result = ProfileResult.success(42);

      final value = result.when(
        success: (data) => 'got $data',
        failure: (_) => 'fail',
      );

      expect(value, 'got 42');
    });

    test('when calls failure callback on failure', () {
      const result = ProfileResult.failure(ProfileFailure.unknown());

      final value = result.when(
        success: (_) => 'ok',
        failure: (f) => 'fail: ${f.type}',
      );

      expect(value, 'fail: ProfileFailureType.unknown');
    });
  });
}
