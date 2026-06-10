import 'package:flutter_test/flutter_test.dart';
import 'package:servio/core/errors/repository_exception.dart';
import 'package:servio/core/errors/supabase_error_mapper.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

void main() {
  group('SupabaseErrorMapper', () {
    test('maps RLS failures to permission', () {
      final exception = SupabaseErrorMapper.fromPostgrest(
        const PostgrestException(
          message: 'new row violates row-level security policy',
          code: '42501',
        ),
      );

      expect(exception.type, RepositoryFailureType.permission);
    });

    test('maps duplicate key failures to validation', () {
      final exception = SupabaseErrorMapper.fromPostgrest(
        const PostgrestException(
          message: 'duplicate key value violates unique constraint',
          code: '23505',
        ),
      );

      expect(exception.type, RepositoryFailureType.validation);
    });

    test('maps maybe-single no row failures to not found', () {
      final exception = SupabaseErrorMapper.fromPostgrest(
        const PostgrestException(
          message: 'JSON object requested',
          code: 'PGRST116',
        ),
      );

      expect(exception.type, RepositoryFailureType.notFound);
    });

    test('maps unknown database errors to database', () {
      final exception = SupabaseErrorMapper.fromPostgrest(
        const PostgrestException(message: 'database error', code: 'XX000'),
      );

      expect(exception.type, RepositoryFailureType.database);
    });
  });
}
