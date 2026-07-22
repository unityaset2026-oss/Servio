import 'package:flutter_test/flutter_test.dart';
import 'package:servio/features/srv_points/domain/srv_transaction_type.dart';
import 'package:servio/l10n/generated/app_localizations_tr.dart';

void main() {
  final l10n = AppLocalizationsTr();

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
      expect(
        SrvTransactionType.serviceReward.label(l10n),
        l10n.txnTypeServiceReward,
      );
      expect(
        SrvTransactionType.providerSatisfactionBonus.label(l10n),
        l10n.txnTypeSatisfactionBonus,
      );
      expect(
        SrvTransactionType.providerDissatisfactionPenalty.label(l10n),
        l10n.txnTypeDissatisfactionPenalty,
      );
      expect(
        SrvTransactionType.discountTransferHold.label(l10n),
        l10n.txnTypeDiscountHold,
      );
      expect(
        SrvTransactionType.discountTransferRelease.label(l10n),
        l10n.txnTypeDiscountRelease,
      );
      expect(
        SrvTransactionType.discountTransferRefund.label(l10n),
        l10n.txnTypeDiscountRefund,
      );
      expect(SrvTransactionType.adSpend.label(l10n), l10n.txnTypeAdSpend);
      expect(
        SrvTransactionType.campaignBoost.label(l10n),
        l10n.txnTypeCampaignBoost,
      );
      expect(SrvTransactionType.refund.label(l10n), l10n.txnTypeRefund);
      expect(
        SrvTransactionType.adminAdjustment.label(l10n),
        l10n.txnTypeAdminAdjustment,
      );
    });

    test('all types have non-empty value and label', () {
      for (final type in SrvTransactionType.values) {
        expect(type.value, isNotEmpty);
        expect(type.label(l10n), isNotEmpty);
      }
    });
  });
}
