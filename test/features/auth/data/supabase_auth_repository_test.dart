import 'package:flutter_test/flutter_test.dart';
import 'package:servio/features/auth/data/supabase_auth_repository.dart';
import 'package:servio/features/auth/domain/auth_failure.dart';
import 'package:servio/features/auth/domain/user_role.dart';

void main() {
  group('registrationProfilePayload', () {
    test('stores customer registration data as an incomplete profile', () {
      final payload = registrationProfilePayload(
        userId: 'user-1',
        fullName: 'Mehmet Akif',
        phone: '5321234567',
        email: 'test@servio.com',
        role: UserRole.customer,
      );

      expect(payload, {
        'id': 'user-1',
        'full_name': 'Mehmet Akif',
        'phone': '5321234567',
        'email': 'test@servio.com',
        'role': 'customer',
        'customer_type': 'individual',
        'is_profile_completed': false,
      });
    });

    test('does not assign customer type for provider registration', () {
      final payload = registrationProfilePayload(
        userId: 'provider-1',
        fullName: 'Servio Usta',
        phone: '5321234567',
        email: 'provider@servio.com',
        role: UserRole.provider,
      );

      expect(payload['role'], 'provider');
      expect(payload['customer_type'], isNull);
      expect(payload['is_profile_completed'], isFalse);
    });
  });

  group('legalConsentPayloads', () {
    test('creates all registration consent rows', () {
      final payloads = legalConsentPayloads(
        userId: 'user-1',
        acceptedKvkk: true,
        acceptedAgreement: true,
        acceptedMarketing: false,
      );

      expect(payloads, [
        {
          'user_id': 'user-1',
          'consent_type': 'kvkk',
          'accepted': true,
          'document_version': '1.0',
        },
        {
          'user_id': 'user-1',
          'consent_type': 'user_agreement',
          'accepted': true,
          'document_version': '1.0',
        },
        {
          'user_id': 'user-1',
          'consent_type': 'marketing',
          'accepted': false,
          'document_version': '1.0',
        },
      ]);
    });
  });

  group('registrationPersistenceFailure', () {
    test('maps duplicate phone constraint to phone failure', () {
      final failure = registrationPersistenceFailure(
        message: 'duplicate key value violates unique constraint',
        details: 'Key (phone)=(5321234567) already exists.',
      );

      expect(failure.type, AuthFailureType.phoneAlreadyExists);
    });

    test('maps duplicate email constraint to email failure', () {
      final failure = registrationPersistenceFailure(
        message: 'duplicate key value violates unique constraint',
        details: 'Key (email)=(test@servio.com) already exists.',
      );

      expect(failure.type, AuthFailureType.emailAlreadyExists);
    });

    test('maps unknown persistence error to unknown failure', () {
      final failure = registrationPersistenceFailure(
        message: 'new row violates row-level security policy',
      );

      expect(failure.type, AuthFailureType.unknown);
    });
  });
}
