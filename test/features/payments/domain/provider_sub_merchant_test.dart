import 'package:flutter_test/flutter_test.dart';
import 'package:servio/features/payments/domain/provider_sub_merchant.dart';
import 'package:servio/features/payments/domain/sub_merchant_status.dart';

void main() {
  group('ProviderSubMerchant', () {
    final fullJson = {
      'id': 'sm-1',
      'provider_id': 'prov-1',
      'sub_merchant_key': 'sub-key-1',
      'sub_merchant_status': 'active',
      'name': 'Test Provider',
      'email': 'test@provider.com',
      'gsm_number': '5551234567',
      'iban': 'TR330006100519786457841326',
      'tax_office': 'Ankara Kurumlar',
      'tax_number': '1234567890',
      'identity_number': '12345678901',
      'legal_company_title': 'Test Ltd. Sti.',
      'address': 'Test Address',
      'district': 'Kadikoy',
      'city': 'Istanbul',
      'created_at': '2026-06-10T12:00:00Z',
      'updated_at': '2026-06-10T12:00:00Z',
    };

    test('fromJson parses full sub merchant', () {
      final sm = ProviderSubMerchant.fromJson(fullJson);

      expect(sm.id, 'sm-1');
      expect(sm.providerId, 'prov-1');
      expect(sm.subMerchantKey, 'sub-key-1');
      expect(sm.subMerchantStatus, SubMerchantStatus.active);
      expect(sm.name, 'Test Provider');
      expect(sm.email, 'test@provider.com');
      expect(sm.iban, 'TR330006100519786457841326');
      expect(sm.taxOffice, 'Ankara Kurumlar');
      expect(sm.taxNumber, '1234567890');
    });

    test('fromJson handles null optional fields', () {
      final minimalJson = {
        'id': 'sm-2',
        'provider_id': 'prov-2',
        'sub_merchant_key': 'sub-key-2',
        'name': 'New Provider',
        'email': 'new@provider.com',
        'gsm_number': '5559876543',
        'iban': 'TR330006100519786457841327',
      };

      final sm = ProviderSubMerchant.fromJson(minimalJson);

      expect(sm.subMerchantStatus, SubMerchantStatus.pending);
      expect(sm.taxOffice, isNull);
      expect(sm.taxNumber, isNull);
      expect(sm.identityNumber, isNull);
      expect(sm.legalCompanyTitle, isNull);
    });

    test('fromJson maps snake_case keys', () {
      final sm = ProviderSubMerchant.fromJson(fullJson);

      expect(sm.subMerchantKey, 'sub-key-1');
      expect(sm.gsmNumber, '5551234567');
      expect(sm.legalCompanyTitle, 'Test Ltd. Sti.');
      expect(sm.createdAt, isNotNull);
    });

    test('toJson uses subMerchantStatus.value', () {
      final sm = ProviderSubMerchant(
        id: 'sm-1',
        providerId: 'prov-1',
        subMerchantKey: 'sub-key-1',
        name: 'Test Provider',
        email: 'test@provider.com',
        gsmNumber: '5551234567',
        iban: 'TR330006100519786457841326',
        subMerchantStatus: SubMerchantStatus.suspended,
      );

      final json = sm.toJson();

      expect(json['sub_merchant_status'], 'suspended');
    });
  });
}
