import 'package:flutter_test/flutter_test.dart';
import 'package:servio/features/srv_points/domain/srv_transaction_type.dart';

void main() {
  group('SrvTransactionType', () {
    test('has 10 transaction types', () {
      expect(SrvTransactionType.values.length, 10);
    });

    test('value returns correct snake_case for each type', () {
      expect(SrvTransactionType.serviceReward.value, 'service_reward');
      expect(
        SrvTransactionType.providerSatisfactionBonus.value,
        'provider_satisfaction_bonus',
      );
      expect(
        SrvTransactionType.providerDissatisfactionPenalty.value,
        'provider_dissatisfaction_penalty',
      );
      expect(
        SrvTransactionType.discountTransferHold.value,
        'discount_transfer_hold',
      );
      expect(
        SrvTransactionType.discountTransferRelease.value,
        'discount_transfer_release',
      );
      expect(
        SrvTransactionType.discountTransferRefund.value,
        'discount_transfer_refund',
      );
      expect(SrvTransactionType.adSpend.value, 'ad_spend');
      expect(SrvTransactionType.campaignBoost.value, 'campaign_boost');
      expect(SrvTransactionType.refund.value, 'refund');
      expect(SrvTransactionType.adminAdjustment.value, 'admin_adjustment');
    });

    test('label returns Turkish label for each type', () {
      expect(SrvTransactionType.serviceReward.label, 'Hizmet Odulu');
      expect(
        SrvTransactionType.providerSatisfactionBonus.label,
        'Memnuniyet Bonusu',
      );
      expect(
        SrvTransactionType.providerDissatisfactionPenalty.label,
        'Memnuniyetsizlik Cezasi',
      );
      expect(
        SrvTransactionType.discountTransferHold.label,
        'Indirim Transfer Beklemede',
      );
      expect(
        SrvTransactionType.discountTransferRelease.label,
        'Indirim Transfer Aktarildi',
      );
      expect(
        SrvTransactionType.discountTransferRefund.label,
        'Indirim Transfer Iade',
      );
      expect(SrvTransactionType.adSpend.label, 'Reklam Harcamasi');
      expect(SrvTransactionType.campaignBoost.label, 'Kampanya One Cikarma');
      expect(SrvTransactionType.refund.label, 'Iade');
      expect(SrvTransactionType.adminAdjustment.label, 'Admin Duzenlemesi');
    });

    test('all types have non-empty value and label', () {
      for (final type in SrvTransactionType.values) {
        expect(type.value, isNotEmpty);
        expect(type.label, isNotEmpty);
      }
    });
  });
}
