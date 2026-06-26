// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'srv_loyalty_reward.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_$SrvLoyaltyRewardImpl _$$SrvLoyaltyRewardImplFromJson(
  Map<String, dynamic> json,
) => _$SrvLoyaltyRewardImpl(
  id: json['id'] as String,
  customerId: json['customer_id'] as String,
  providerId: json['provider_id'] as String,
  completedCount: (json['completed_count'] as num?)?.toInt() ?? 0,
  rewardAvailable: json['reward_available'] as bool? ?? false,
  rewardUsedAt: json['reward_used_at'] == null
      ? null
      : DateTime.parse(json['reward_used_at'] as String),
  cycleStartedAt: json['cycle_started_at'] == null
      ? null
      : DateTime.parse(json['cycle_started_at'] as String),
  updatedAt: json['updated_at'] == null
      ? null
      : DateTime.parse(json['updated_at'] as String),
);

Map<String, dynamic> _$$SrvLoyaltyRewardImplToJson(
  _$SrvLoyaltyRewardImpl instance,
) => <String, dynamic>{
  'id': instance.id,
  'customer_id': instance.customerId,
  'provider_id': instance.providerId,
  'completed_count': instance.completedCount,
  'reward_available': instance.rewardAvailable,
  'reward_used_at': instance.rewardUsedAt?.toIso8601String(),
  'cycle_started_at': instance.cycleStartedAt?.toIso8601String(),
  'updated_at': instance.updatedAt?.toIso8601String(),
};
