// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'offer.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_$OfferImpl _$$OfferImplFromJson(Map<String, dynamic> json) => _$OfferImpl(
  id: json['id'] as String,
  jobId: json['job_id'] as String,
  providerId: json['provider_id'] as String,
  price: (json['price'] as num).toDouble(),
  description: json['description'] as String?,
  estimatedDuration: json['estimated_duration'] as String?,
  status:
      $enumDecodeNullable(_$OfferStatusEnumMap, json['status']) ??
      OfferStatus.pending,
  createdAt: json['created_at'] == null
      ? null
      : DateTime.parse(json['created_at'] as String),
  updatedAt: json['updated_at'] == null
      ? null
      : DateTime.parse(json['updated_at'] as String),
  job: json['job'] == null
      ? null
      : Job.fromJson(json['job'] as Map<String, dynamic>),
  customerProfile: json['customer_profile'] == null
      ? null
      : Profile.fromJson(json['customer_profile'] as Map<String, dynamic>),
  providerInfo: json['provider_info'] == null
      ? null
      : OfferProviderInfo.fromJson(
          json['provider_info'] as Map<String, dynamic>,
        ),
);

Map<String, dynamic> _$$OfferImplToJson(_$OfferImpl instance) =>
    <String, dynamic>{
      'id': instance.id,
      'job_id': instance.jobId,
      'provider_id': instance.providerId,
      'price': instance.price,
      'description': instance.description,
      'estimated_duration': instance.estimatedDuration,
      'status': _$OfferStatusEnumMap[instance.status]!,
      'created_at': instance.createdAt?.toIso8601String(),
      'updated_at': instance.updatedAt?.toIso8601String(),
    };

const _$OfferStatusEnumMap = {
  OfferStatus.pending: 'pending',
  OfferStatus.accepted: 'accepted',
  OfferStatus.rejected: 'rejected',
  OfferStatus.cancelled: 'cancelled',
};
