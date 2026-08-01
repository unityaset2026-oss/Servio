import 'package:json_annotation/json_annotation.dart';

enum NotificationType {
  message,
  offer,
  @JsonValue('offer_accepted')
  offerAccepted,
  appointment,
  payment,
  system,
  // SRV Points
  @JsonValue('srv_service_reward_earned')
  srvServiceRewardEarned,
  @JsonValue('srv_provider_bonus_applied')
  srvProviderBonusApplied,
  @JsonValue('srv_provider_penalty_applied')
  srvProviderPenaltyApplied,
  @JsonValue('srv_discount_requested')
  srvDiscountRequested,
  @JsonValue('srv_discount_accepted')
  srvDiscountAccepted,
  @JsonValue('srv_discount_rejected')
  srvDiscountRejected,
  @JsonValue('srv_discount_released')
  srvDiscountReleased,
  @JsonValue('srv_discount_refunded')
  srvDiscountRefunded,
  @JsonValue('srv_promotion_started')
  srvPromotionStarted,
  @JsonValue('srv_campaign_created')
  srvCampaignCreated,
  @JsonValue('srv_campaign_boosted')
  srvCampaignBoosted,
  @JsonValue('srv_transaction_under_review')
  srvTransactionUnderReview,
  @JsonValue('srv_loyalty_reward_earned')
  srvLoyaltyRewardEarned,
}
