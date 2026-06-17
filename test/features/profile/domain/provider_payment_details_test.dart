import 'package:flutter_test/flutter_test.dart';
import 'package:servio/features/profile/domain/provider_payment_details.dart';

void main() {
  group('ProviderPaymentDetails', () {
    final fullJson = {
      'id': 'ppd-1',
      'profile_id': 'prof-1',
      'provider_profile_id': 'prov-prof-1',
      'account_holder_name': 'Ahmet Test',
      'iban': 'TR330006100519786457841326',
      'identity_number': '12345678901',
      'tax_number': '1234567890',
      'created_at': '2026-06-10T12:00:00Z',
      'updated_at': '2026-06-10T12:00:00Z',
    };

    test('fromJson parses full payment details', () {
      final pd = ProviderPaymentDetails.fromJson(fullJson);

      expect(pd.id, 'ppd-1');
      expect(pd.profileId, 'prof-1');
      expect(pd.providerProfileId, 'prov-prof-1');
      expect(pd.accountHolderName, 'Ahmet Test');
      expect(pd.iban, 'TR330006100519786457841326');
      expect(pd.identityNumber, '12345678901');
      expect(pd.taxNumber, '1234567890');
    });

    test('fromJson handles null optional fields', () {
      final minimalJson = {
        'id': 'ppd-2',
        'profile_id': 'prof-2',
      };

      final pd = ProviderPaymentDetails.fromJson(minimalJson);

      expect(pd.providerProfileId, isNull);
      expect(pd.accountHolderName, isNull);
      expect(pd.iban, isNull);
      expect(pd.identityNumber, isNull);
      expect(pd.taxNumber, isNull);
    });

    test('fromJson maps snake_case keys', () {
      final pd = ProviderPaymentDetails.fromJson(fullJson);

      expect(pd.profileId, 'prof-1');
      expect(pd.providerProfileId, 'prov-prof-1');
      expect(pd.accountHolderName, 'Ahmet Test');
      expect(pd.createdAt, isNotNull);
    });

    test('toJson includes all fields', () {
      final pd = ProviderPaymentDetails(
        id: 'ppd-1',
        profileId: 'prof-1',
        iban: 'TR330006100519786457841326',
      );

      final json = pd.toJson();

      expect(json['id'], 'ppd-1');
      expect(json['profile_id'], 'prof-1');
      expect(json['iban'], 'TR330006100519786457841326');
    });
  });
}
