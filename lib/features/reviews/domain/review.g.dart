// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'review.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_$ReviewImpl _$$ReviewImplFromJson(Map<String, dynamic> json) => _$ReviewImpl(
  id: json['id'] as String,
  jobId: json['job_id'] as String,
  reviewerId: json['reviewer_id'] as String,
  providerId: json['provider_id'] as String,
  rating: (json['rating'] as num).toInt(),
  comment: json['comment'] as String?,
  isVisible: json['is_visible'] as bool? ?? false,
  createdAt: json['created_at'] == null
      ? null
      : DateTime.parse(json['created_at'] as String),
);

Map<String, dynamic> _$$ReviewImplToJson(_$ReviewImpl instance) =>
    <String, dynamic>{
      'id': instance.id,
      'job_id': instance.jobId,
      'reviewer_id': instance.reviewerId,
      'provider_id': instance.providerId,
      'rating': instance.rating,
      'comment': instance.comment,
      'is_visible': instance.isVisible,
      'created_at': instance.createdAt?.toIso8601String(),
    };
