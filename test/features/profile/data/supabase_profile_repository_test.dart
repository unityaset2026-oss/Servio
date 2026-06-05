import 'package:flutter_test/flutter_test.dart';
import 'package:servio/core/errors/repository_exception.dart';
import 'package:servio/features/profile/data/supabase_profile_repository.dart';
import 'package:servio/features/profile/domain/profile_failure.dart';

void main() {
  group('profileFailureFromRepositoryException', () {
    test('maps validation failures with repository message', () {
      final failure = profileFailureFromRepositoryException(
        const RepositoryException(
          RepositoryFailureType.validation,
          'Geçerli bir hizmet kategorisi seçiniz.',
        ),
      );

      expect(failure.type, ProfileFailureType.validation);
      expect(failure.message, 'Geçerli bir hizmet kategorisi seçiniz.');
    });

    test('maps database failures with repository message', () {
      final failure = profileFailureFromRepositoryException(
        const RepositoryException(
          RepositoryFailureType.database,
          'Veritabanı işlemi tamamlanamadı.',
        ),
      );

      expect(failure.type, ProfileFailureType.database);
      expect(failure.message, 'Veritabanı işlemi tamamlanamadı.');
    });

    test('maps unknown failures to generic profile failure', () {
      final failure = profileFailureFromRepositoryException(
        const RepositoryException(
          RepositoryFailureType.unknown,
          'İşlem tamamlanamadı.',
        ),
      );

      expect(failure.type, ProfileFailureType.unknown);
    });
  });
}
