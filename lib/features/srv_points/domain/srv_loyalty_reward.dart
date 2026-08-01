import 'package:freezed_annotation/freezed_annotation.dart';

part 'srv_loyalty_reward.freezed.dart';
part 'srv_loyalty_reward.g.dart';

@freezed
class SrvLoyaltyReward with _$SrvLoyaltyReward {
  @JsonSerializable(fieldRename: FieldRename.snake)
  const factory SrvLoyaltyReward({
    required String id,
    required String customerId,
    required String providerId,
    @Default(0) int completedCount,
    @Default(false) bool rewardAvailable,
    DateTime? rewardUsedAt,
    DateTime? cycleStartedAt,
    DateTime? updatedAt,
  }) = _SrvLoyaltyReward;

  factory SrvLoyaltyReward.fromJson(Map<String, dynamic> json) =>
      _$SrvLoyaltyRewardFromJson(json);
}
