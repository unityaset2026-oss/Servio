// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'campaign.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_$CampaignImpl _$$CampaignImplFromJson(Map<String, dynamic> json) =>
    _$CampaignImpl(
      id: json['id'] as String,
      providerId: json['provider_id'] as String,
      title: json['title'] as String,
      description: json['description'] as String?,
      discountRate: (json['discount_rate'] as num).toDouble(),
      categoryId: json['category_id'] as String?,
      city: json['city'] as String?,
      districts: (json['districts'] as List<dynamic>?)
          ?.map((e) => e as String)
          .toList(),
      imageUrl: json['image_url'] as String?,
      terms: json['terms'] as String?,
      startDate: DateTime.parse(json['start_date'] as String),
      endDate: DateTime.parse(json['end_date'] as String),
      status:
          $enumDecodeNullable(_$CampaignStatusEnumMap, json['status']) ??
          CampaignStatus.draft,
      isBoosted: json['is_boosted'] as bool? ?? false,
      boostStart: json['boost_start'] == null
          ? null
          : DateTime.parse(json['boost_start'] as String),
      boostEnd: json['boost_end'] == null
          ? null
          : DateTime.parse(json['boost_end'] as String),
      createdAt: json['created_at'] == null
          ? null
          : DateTime.parse(json['created_at'] as String),
      updatedAt: json['updated_at'] == null
          ? null
          : DateTime.parse(json['updated_at'] as String),
      providerInfo: json['provider_info'] as Map<String, dynamic>?,
    );

Map<String, dynamic> _$$CampaignImplToJson(_$CampaignImpl instance) =>
    <String, dynamic>{
      'id': instance.id,
      'provider_id': instance.providerId,
      'title': instance.title,
      'description': instance.description,
      'discount_rate': instance.discountRate,
      'category_id': instance.categoryId,
      'city': instance.city,
      'districts': instance.districts,
      'image_url': instance.imageUrl,
      'terms': instance.terms,
      'start_date': instance.startDate.toIso8601String(),
      'end_date': instance.endDate.toIso8601String(),
      'status': _$CampaignStatusEnumMap[instance.status]!,
      'is_boosted': instance.isBoosted,
      'boost_start': instance.boostStart?.toIso8601String(),
      'boost_end': instance.boostEnd?.toIso8601String(),
      'created_at': instance.createdAt?.toIso8601String(),
      'updated_at': instance.updatedAt?.toIso8601String(),
      'provider_info': instance.providerInfo,
    };

const _$CampaignStatusEnumMap = {
  CampaignStatus.draft: 'draft',
  CampaignStatus.pendingReview: 'pending_review',
  CampaignStatus.active: 'active',
  CampaignStatus.rejected: 'rejected',
  CampaignStatus.paused: 'paused',
  CampaignStatus.expired: 'expired',
  CampaignStatus.removed: 'removed',
};
