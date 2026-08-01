import 'package:flutter_test/flutter_test.dart';
import 'package:servio/core/errors/repository_exception.dart';
import 'package:servio/core/state/async_controller_state.dart';

void main() {
  group('AsyncControllerState', () {
    test('creates with default values', () {
      const state = AsyncControllerState<String>();
      expect(state.isLoading, false);
      expect(state.data, isNull);
      expect(state.error, isNull);
    });

    test('creates with custom values', () {
      const state = AsyncControllerState<String>(isLoading: true, data: 'test');
      expect(state.isLoading, true);
      expect(state.data, 'test');
      expect(state.error, isNull);
    });

    test('creates with error', () {
      const error = RepositoryException(RepositoryFailureType.unknown, 'msg');
      final state = AsyncControllerState<String>(error: error);
      expect(state.error, error);
    });

    group('copyWith', () {
      test('updates isLoading', () {
        const original = AsyncControllerState<String>(isLoading: false);
        final updated = original.copyWith(isLoading: true);
        expect(updated.isLoading, true);
        expect(updated.data, isNull);
        expect(updated.error, isNull);
      });

      test('updates data', () {
        const original = AsyncControllerState<String>();
        final updated = original.copyWith(data: 'new');
        expect(updated.data, 'new');
      });

      test('clears data', () {
        const original = AsyncControllerState<String>(data: 'old');
        final updated = original.copyWith(clearData: true);
        expect(updated.data, isNull);
      });

      test('updates error', () {
        const original = AsyncControllerState<String>();
        const error = RepositoryException(RepositoryFailureType.unknown, 'e');
        final updated = original.copyWith(error: error);
        expect(updated.error, error);
      });

      test('clears error', () {
        const error = RepositoryException(RepositoryFailureType.unknown, 'e');
        final original = AsyncControllerState<String>(error: error);
        final updated = original.copyWith(clearError: true);
        expect(updated.error, isNull);
      });

      test('does not clear data when clearData is false and data is null', () {
        const original = AsyncControllerState<String>(data: 'keep');
        final updated = original.copyWith(data: null);
        expect(updated.data, 'keep');
      });

      test(
        'does not clear error when clearError is false and error is null',
        () {
          const error = RepositoryException(RepositoryFailureType.unknown, 'e');
          final original = AsyncControllerState<String>(error: error);
          final updated = original.copyWith(error: null);
          expect(updated.error, error);
        },
      );
    });
  });

  group('repositoryExceptionFromObject', () {
    test('returns RepositoryException when given RepositoryException', () {
      const original = RepositoryException(
        RepositoryFailureType.notFound,
        'not found',
      );
      final result = repositoryExceptionFromObject(original);
      expect(result, same(original));
      expect(result.type, RepositoryFailureType.notFound);
      expect(result.message, 'not found');
    });

    test('wraps unknown error into RepositoryException', () {
      final error = Exception('random');
      final result = repositoryExceptionFromObject(error);
      expect(result.type, RepositoryFailureType.unknown);
      expect(result.message, 'İşlem tamamlanamadı. Lütfen tekrar deneyin.');
    });

    test('wraps String error into RepositoryException', () {
      final result = repositoryExceptionFromObject('error string');
      expect(result.type, RepositoryFailureType.unknown);
      expect(result.message, 'İşlem tamamlanamadı. Lütfen tekrar deneyin.');
    });
  });
}
