import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'repository_exception.dart';

class SupabaseErrorMapper {
  const SupabaseErrorMapper._();

  static Future<T> guard<T>(
    String context,
    Future<T> Function() operation,
  ) async {
    try {
      return await operation();
    } on RepositoryException {
      rethrow;
    } on PostgrestException catch (error) {
      throw fromPostgrest(error);
    } catch (error, stackTrace) {
      debugPrint('Unexpected repository error in $context: $error');
      debugPrintStack(stackTrace: stackTrace);
      throw const RepositoryException(
        RepositoryFailureType.unknown,
        'İşlem tamamlanamadı. Lütfen tekrar deneyin.',
      );
    }
  }

  static RepositoryException fromPostgrest(PostgrestException error) {
    final code = error.code;
    final normalized = '${error.message} ${error.details ?? ''}'.toLowerCase();
    debugPrint('SupabaseErrorMapper: code=$code message=${error.message} details=${error.details} hint=${error.hint}');

    if (code == 'PGRST116' || normalized.contains('0 rows')) {
      return RepositoryException(
        RepositoryFailureType.notFound,
        'Kayıt bulunamadı.',
        code: code,
      );
    }

    if (normalized.contains('row-level security') ||
        normalized.contains('permission denied') ||
        normalized.contains('not authorized') ||
        code == '42501') {
      return RepositoryException(
        RepositoryFailureType.permission,
        'Bu işlem için yetkiniz yok.',
        code: code,
      );
    }

    if (code == '23505' ||
        code == '23514' ||
        normalized.contains('duplicate key') ||
        normalized.contains('violates check constraint')) {
      return RepositoryException(
        RepositoryFailureType.validation,
        'Gönderilen bilgiler doğrulanamadı.',
        code: code,
      );
    }

    return RepositoryException(
      RepositoryFailureType.database,
      'Veritabanı işlemi tamamlanamadı.',
      code: code,
    );
  }
}
