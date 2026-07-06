import 'package:json_annotation/json_annotation.dart';

import '../../../l10n/generated/app_localizations.dart';

enum SrvTransactionType {
  @JsonValue('service_reward')
  serviceReward,
  @JsonValue('provider_satisfaction_bonus')
  providerSatisfactionBonus,
  @JsonValue('provider_dissatisfaction_penalty')
  providerDissatisfactionPenalty,
  @JsonValue('discount_transfer_hold')
  discountTransferHold,
  @JsonValue('discount_transfer_release')
  discountTransferRelease,
  @JsonValue('discount_transfer_refund')
  discountTransferRefund,
  @JsonValue('ad_spend')
  adSpend,
  @JsonValue('campaign_boost')
  campaignBoost,
  refund,
  @JsonValue('admin_adjustment')
  adminAdjustment,
}

extension SrvTransactionTypeX on SrvTransactionType {
  String get value {
    return switch (this) {
      SrvTransactionType.serviceReward => 'service_reward',
      SrvTransactionType.providerSatisfactionBonus => 'provider_satisfaction_bonus',
      SrvTransactionType.providerDissatisfactionPenalty => 'provider_dissatisfaction_penalty',
      SrvTransactionType.discountTransferHold => 'discount_transfer_hold',
      SrvTransactionType.discountTransferRelease => 'discount_transfer_release',
      SrvTransactionType.discountTransferRefund => 'discount_transfer_refund',
      SrvTransactionType.adSpend => 'ad_spend',
      SrvTransactionType.campaignBoost => 'campaign_boost',
      SrvTransactionType.refund => 'refund',
      SrvTransactionType.adminAdjustment => 'admin_adjustment',
    };
  }

  String label(AppLocalizations l10n) {
    return switch (this) {
      SrvTransactionType.serviceReward => l10n.txnTypeServiceReward,
      SrvTransactionType.providerSatisfactionBonus => l10n.txnTypeSatisfactionBonus,
      SrvTransactionType.providerDissatisfactionPenalty => l10n.txnTypeDissatisfactionPenalty,
      SrvTransactionType.discountTransferHold => l10n.txnTypeDiscountHold,
      SrvTransactionType.discountTransferRelease => l10n.txnTypeDiscountRelease,
      SrvTransactionType.discountTransferRefund => l10n.txnTypeDiscountRefund,
      SrvTransactionType.adSpend => l10n.txnTypeAdSpend,
      SrvTransactionType.campaignBoost => l10n.txnTypeCampaignBoost,
      SrvTransactionType.refund => l10n.txnTypeRefund,
      SrvTransactionType.adminAdjustment => l10n.txnTypeAdminAdjustment,
    };
  }
}
