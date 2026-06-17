import 'package:flutter_test/flutter_test.dart';
import 'package:servio/features/profile/domain/profile_failure.dart';

void main() {
  group('ProfileFailure', () {
    test('notConfigured has correct type and message', () {
      const failure = ProfileFailure.notConfigured();
      expect(failure.type, ProfileFailureType.notConfigured);
      expect(failure.message, contains('Supabase'));
    });

    test('network has correct type', () {
      const failure = ProfileFailure.network();
      expect(failure.type, ProfileFailureType.network);
    });

    test('unknown has correct type', () {
      const failure = ProfileFailure.unknown();
      expect(failure.type, ProfileFailureType.unknown);
    });

    test('validation has correct type and message', () {
      const failure = ProfileFailure.validation('Name is required');
      expect(failure.type, ProfileFailureType.validation);
      expect(failure.message, 'Name is required');
    });

    test('database has correct type and message', () {
      const failure = ProfileFailure.database('Insert failed');
      expect(failure.type, ProfileFailureType.database);
      expect(failure.message, 'Insert failed');
    });

    group('ProfileFailureType enum', () {
      test('has 5 values', () {
        expect(ProfileFailureType.values.length, 5);
        expect(ProfileFailureType.values, [
          ProfileFailureType.notConfigured,
          ProfileFailureType.network,
          ProfileFailureType.validation,
          ProfileFailureType.database,
          ProfileFailureType.unknown,
        ]);
      });
    });
  });
}
