import 'package:json_annotation/json_annotation.dart';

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

  String get label {
    return switch (this) {
      SrvTransactionType.serviceReward => 'Hizmet Odulu',
      SrvTransactionType.providerSatisfactionBonus => 'Memnuniyet Bonusu',
      SrvTransactionType.providerDissatisfactionPenalty => 'Memnuniyetsizlik Cezasi',
      SrvTransactionType.discountTransferHold => 'Indirim Transfer Beklemede',
      SrvTransactionType.discountTransferRelease => 'Indirim Transfer Aktarildi',
      SrvTransactionType.discountTransferRefund => 'Indirim Transfer Iade',
      SrvTransactionType.adSpend => 'Reklam Harcamasi',
      SrvTransactionType.campaignBoost => 'Kampanya One Cikarma',
      SrvTransactionType.refund => 'Iade',
      SrvTransactionType.adminAdjustment => 'Admin Duzenlemesi',
    };
  }
}
