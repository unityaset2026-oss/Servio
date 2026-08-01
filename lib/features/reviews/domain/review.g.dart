// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'review.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_$ReviewImpl _$$ReviewImplFromJson(Map<String, dynamic> json) => _$ReviewImpl(
  id: json['id'] as String,
  jobId: json['job_id'] as String,
  reviewerId: json['reviewer_id'] as String,
  revieweeId: json['reviewee_id'] as String,
  targetType:
      $enumDecodeNullable(_$ReviewTargetTypeEnumMap, json['target_type']) ??
      ReviewTargetType.provider,
  rating: (json['rating'] as num).toInt(),
  providerId: json['provider_id'] as String?,
  comment: json['comment'] as String?,
  createdAt: json['created_at'] == null
      ? null
      : DateTime.parse(json['created_at'] as String),
  updatedAt: json['updated_at'] == null
      ? null
      : DateTime.parse(json['updated_at'] as String),
  hiddenAt: json['hidden_at'] == null
      ? null
      : DateTime.parse(json['hidden_at'] as String),
);

Map<String, dynamic> _$$ReviewImplToJson(_$ReviewImpl instance) =>
    <String, dynamic>{
      'id': instance.id,
      'job_id': instance.jobId,
      'reviewer_id': instance.reviewerId,
      'reviewee_id': instance.revieweeId,
      'target_type': _$ReviewTargetTypeEnumMap[instance.targetType]!,
      'rating': instance.rating,
      'provider_id': instance.providerId,
      'comment': instance.comment,
      'created_at': instance.createdAt?.toIso8601String(),
      'updated_at': instance.updatedAt?.toIso8601String(),
      'hidden_at': instance.hiddenAt?.toIso8601String(),
    };

const _$ReviewTargetTypeEnumMap = {
  ReviewTargetType.provider: 'provider',
  ReviewTargetType.customer: 'customer',
};
