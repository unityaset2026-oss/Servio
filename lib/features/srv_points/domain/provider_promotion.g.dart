// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'provider_promotion.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_$ProviderPromotionImpl _$$ProviderPromotionImplFromJson(
  Map<String, dynamic> json,
) => _$ProviderPromotionImpl(
  id: json['id'] as String,
  providerId: json['provider_id'] as String,
  promotionType: json['promotion_type'] as String,
  campaignId: json['campaign_id'] as String?,
  pointsSpent: (json['points_spent'] as num).toInt(),
  startTime: DateTime.parse(json['start_time'] as String),
  endTime: DateTime.parse(json['end_time'] as String),
  status:
      $enumDecodeNullable(_$ProviderPromotionStatusEnumMap, json['status']) ??
      ProviderPromotionStatus.active,
  createdAt: json['created_at'] == null
      ? null
      : DateTime.parse(json['created_at'] as String),
);

Map<String, dynamic> _$$ProviderPromotionImplToJson(
  _$ProviderPromotionImpl instance,
) => <String, dynamic>{
  'id': instance.id,
  'provider_id': instance.providerId,
  'promotion_type': instance.promotionType,
  'campaign_id': instance.campaignId,
  'points_spent': instance.pointsSpent,
  'start_time': instance.startTime.toIso8601String(),
  'end_time': instance.endTime.toIso8601String(),
  'status': _$ProviderPromotionStatusEnumMap[instance.status]!,
  'created_at': instance.createdAt?.toIso8601String(),
};

const _$ProviderPromotionStatusEnumMap = {
  ProviderPromotionStatus.active: 'active',
  ProviderPromotionStatus.expired: 'expired',
  ProviderPromotionStatus.cancelled: 'cancelled',
  ProviderPromotionStatus.underReview: 'under_review',
};
