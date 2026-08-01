import 'package:flutter_test/flutter_test.dart';
import 'package:servio/features/auth/data/supabase_auth_repository.dart';
import 'package:servio/features/auth/domain/auth_failure.dart';
import 'package:servio/features/auth/domain/user_role.dart';
import 'package:supabase_flutter/supabase_flutter.dart' show AuthChangeEvent, User;

void main() {
  group('shouldBootstrapOAuthProfile', () {
    test('does not bootstrap email sign in without persisted OAuth role', () {
      final shouldBootstrap = shouldBootstrapOAuthProfile(
        AuthChangeEvent.signedIn,
        hasPersistedOAuthRole: false,
      );

      expect(shouldBootstrap, isFalse);
    });

    test('bootstraps OAuth sign in when a persisted OAuth role exists', () {
      final shouldBootstrap = shouldBootstrapOAuthProfile(
        AuthChangeEvent.signedIn,
        hasPersistedOAuthRole: true,
      );

      expect(shouldBootstrap, isTrue);
    });
  });

  group('registrationProfilePayload', () {
    test('stores customer registration data as an incomplete profile', () {
      final payload = registrationProfilePayload(
        userId: 'user-1',
        fullName: 'Mehmet Akif',
        phone: '5321234567',
        email: 'test@servio.com',
        role: UserRole.customer,
        customerType: null,
      );

      expect(payload, {
        'id': 'user-1',
        'full_name': 'Mehmet Akif',
        'phone': '+905321234567',
        'email': 'test@servio.com',
        'role': 'customer',
        'customer_type': null,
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
        customerType: 'individual',
      );

      expect(payload['role'], 'provider');
      expect(payload['customer_type'], isNull);
      expect(payload['is_profile_completed'], isFalse);
      expect(payload['phone'], '+905321234567');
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

  group('authUserFromSupabaseUser', () {
    test('maps auth user metadata without requiring a profile lookup', () {
      final user = _supabaseUser(
        userMetadata: {
          'full_name': 'Servio Usta',
          'phone': '5321234567',
          'role': 'provider',
        },
      );

      final authUser = authUserFromSupabaseUser(
        user,
        fallbackRole: UserRole.customer,
      );

      expect(authUser.id, 'user-1');
      expect(authUser.fullName, 'Servio Usta');
      expect(authUser.email, 'user@servio.com');
      expect(authUser.phone, '5321234567');
      expect(authUser.role, UserRole.provider);
    });

    test('does not trust admin role from user metadata', () {
      final user = _supabaseUser(userMetadata: {'role': 'admin'});

      final authUser = authUserFromSupabaseUser(
        user,
        fallbackRole: UserRole.customer,
      );

      expect(authUser.role, UserRole.customer);
    });

    test('allows admin role only from app metadata', () {
      final user = _supabaseUser(
        appMetadata: {'role': 'admin'},
        userMetadata: {'role': 'customer'},
      );

      final authUser = authUserFromSupabaseUser(
        user,
        fallbackRole: UserRole.customer,
      );

      expect(authUser.role, UserRole.admin);
    });
  });
}

User _supabaseUser({
  Map<String, dynamic> appMetadata = const {},
  Map<String, dynamic>? userMetadata,
}) {
  return User(
    id: 'user-1',
    appMetadata: appMetadata,
    userMetadata: userMetadata,
    aud: 'authenticated',
    email: 'user@servio.com',
    createdAt: DateTime(2026).toIso8601String(),
  );
}
