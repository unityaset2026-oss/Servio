// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'job.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_$JobImpl _$$JobImplFromJson(Map<String, dynamic> json) => _$JobImpl(
  id: json['id'] as String,
  customerId: json['customer_id'] as String,
  categoryId: json['category_id'] as String,
  title: json['title'] as String,
  description: json['description'] as String?,
  imageUrls:
      (json['image_urls'] as List<dynamic>?)
          ?.map((e) => e as String)
          .toList() ??
      const <String>[],
  district: json['district'] as String?,
  city: json['city'] as String?,
  address: json['address'] as String?,
  latitude: (json['latitude'] as num?)?.toDouble(),
  longitude: (json['longitude'] as num?)?.toDouble(),
  status:
      $enumDecodeNullable(_$JobStatusEnumMap, json['status']) ??
      JobStatus.pending,
  preferredDate: json['preferred_date'] == null
      ? null
      : DateTime.parse(json['preferred_date'] as String),
  budgetMin: (json['budget_min'] as num?)?.toDouble(),
  budgetMax: (json['budget_max'] as num?)?.toDouble(),
  isUrgent: json['is_urgent'] as bool? ?? false,
  emergencyRadiusKm: (json['emergency_radius_km'] as num?)?.toDouble() ?? 5.0,
  liveLocationEnabled: json['live_location_enabled'] as bool? ?? false,
  campaignId: json['campaign_id'] as String?,
  createdAt: json['created_at'] == null
      ? null
      : DateTime.parse(json['created_at'] as String),
  updatedAt: json['updated_at'] == null
      ? null
      : DateTime.parse(json['updated_at'] as String),
);

Map<String, dynamic> _$$JobImplToJson(_$JobImpl instance) => <String, dynamic>{
  'id': instance.id,
  'customer_id': instance.customerId,
  'category_id': instance.categoryId,
  'title': instance.title,
  if (instance.description case final value?) 'description': value,
  'image_urls': instance.imageUrls,
  if (instance.district case final value?) 'district': value,
  if (instance.city case final value?) 'city': value,
  if (instance.address case final value?) 'address': value,
  if (instance.latitude case final value?) 'latitude': value,
  if (instance.longitude case final value?) 'longitude': value,
  'status': _$JobStatusEnumMap[instance.status]!,
  if (instance.preferredDate?.toIso8601String() case final value?)
    'preferred_date': value,
  if (instance.budgetMin case final value?) 'budget_min': value,
  if (instance.budgetMax case final value?) 'budget_max': value,
  'is_urgent': instance.isUrgent,
  'emergency_radius_km': instance.emergencyRadiusKm,
  'live_location_enabled': instance.liveLocationEnabled,
  if (instance.campaignId case final value?) 'campaign_id': value,
  if (instance.createdAt?.toIso8601String() case final value?)
    'created_at': value,
  if (instance.updatedAt?.toIso8601String() case final value?)
    'updated_at': value,
};

const _$JobStatusEnumMap = {
  JobStatus.pending: 'pending',
  JobStatus.offered: 'offered',
  JobStatus.accepted: 'accepted',
  JobStatus.inProgress: 'in_progress',
  JobStatus.completed: 'completed',
  JobStatus.cancelled: 'cancelled',
};
