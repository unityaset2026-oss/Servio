import 'package:flutter_test/flutter_test.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:servio/core/errors/repository_exception.dart';
import 'package:servio/core/errors/supabase_error_mapper.dart';

void main() {
  group('SupabaseErrorMapper', () {
    group('fromPostgrest', () {
      test('maps RLS violations to permission', () {
        final exception = SupabaseErrorMapper.fromPostgrest(
          const PostgrestException(
            message: 'new row violates row-level security policy',
            code: '42501',
          ),
        );
        expect(exception.type, RepositoryFailureType.permission);
      });

      test('maps duplicate key to validation', () {
        final exception = SupabaseErrorMapper.fromPostgrest(
          const PostgrestException(
            message: 'duplicate key value violates unique constraint',
            code: '23505',
          ),
        );
        expect(exception.type, RepositoryFailureType.validation);
      });

      test('maps check constraint violation to validation', () {
        final exception = SupabaseErrorMapper.fromPostgrest(
          const PostgrestException(
            message: 'violates check constraint',
            code: '23514',
          ),
        );
        expect(exception.type, RepositoryFailureType.validation);
      });

      test('maps permission denied text to permission', () {
        final exception = SupabaseErrorMapper.fromPostgrest(
          const PostgrestException(message: 'permission denied', code: '99999'),
        );
        expect(exception.type, RepositoryFailureType.permission);
      });

      test('maps not authorized to permission', () {
        final exception = SupabaseErrorMapper.fromPostgrest(
          const PostgrestException(message: 'not authorized', code: '99999'),
        );
        expect(exception.type, RepositoryFailureType.permission);
      });

      test('maps PGRST116 to not found', () {
        final exception = SupabaseErrorMapper.fromPostgrest(
          const PostgrestException(
            message: 'JSON object requested',
            code: 'PGRST116',
          ),
        );
        expect(exception.type, RepositoryFailureType.notFound);
      });

      test('maps 0 rows to not found', () {
        final exception = SupabaseErrorMapper.fromPostgrest(
          const PostgrestException(
            message: 'Query returned 0 rows',
            code: 'PGRST999',
          ),
        );
        expect(exception.type, RepositoryFailureType.notFound);
      });

      test('maps unknown errors to database', () {
        final exception = SupabaseErrorMapper.fromPostgrest(
          const PostgrestException(message: 'something failed', code: 'XX999'),
        );
        expect(exception.type, RepositoryFailureType.database);
      });

      test('includes code in RepositoryException', () {
        final exception = SupabaseErrorMapper.fromPostgrest(
          const PostgrestException(message: 'failed', code: 'XX999'),
        );
        expect(exception.code, 'XX999');
      });

      test('maps null details handling', () {
        final exception = SupabaseErrorMapper.fromPostgrest(
          const PostgrestException(message: 'test', code: '99999'),
        );
        expect(exception.type, RepositoryFailureType.database);
      });
    });

    group('guard', () {
      test('returns value on success', () async {
        final result = await SupabaseErrorMapper.guard(
          'test',
          () async => 'success',
        );
        expect(result, 'success');
      });

      test('rethrows RepositoryException', () async {
        const original = RepositoryException(
          RepositoryFailureType.validation,
          'test error',
        );

        await expectLater(
          SupabaseErrorMapper.guard('test', () async => throw original),
          throwsA(same(original)),
        );
      });

      test('wraps PostgrestException into RepositoryException', () async {
        await expectLater(
          SupabaseErrorMapper.guard(
            'test',
            () async => throw const PostgrestException(
              message: 'permission denied',
              code: '99999',
            ),
          ),
          throwsA(
            isA<RepositoryException>().having(
              (e) => e.type,
              'type',
              RepositoryFailureType.permission,
            ),
          ),
        );
      });

      test('wraps unexpected exceptions into RepositoryException', () async {
        await expectLater(
          SupabaseErrorMapper.guard(
            'test',
            () async => throw Exception('random'),
          ),
          throwsA(
            isA<RepositoryException>().having(
              (e) => e.type,
              'type',
              RepositoryFailureType.unknown,
            ),
          ),
        );
      });
    });
  });
}
