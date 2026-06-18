// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'emergency_job_request.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_$EmergencyJobRequestImpl _$$EmergencyJobRequestImplFromJson(
  Map<String, dynamic> json,
) => _$EmergencyJobRequestImpl(
  categoryId: json['category_id'] as String,
  title: json['title'] as String,
  description: json['description'] as String?,
  imageUrls:
      (json['image_urls'] as List<dynamic>?)
          ?.map((e) => e as String)
          .toList() ??
      const <String>[],
  latitude: (json['latitude'] as num).toDouble(),
  longitude: (json['longitude'] as num).toDouble(),
  city: json['city'] as String?,
  district: json['district'] as String?,
  address: json['address'] as String?,
  emergencyRadiusKm: (json['emergency_radius_km'] as num?)?.toDouble() ?? 5.0,
  liveLocationEnabled: json['live_location_enabled'] as bool? ?? true,
  budgetMin: (json['budget_min'] as num?)?.toDouble(),
  budgetMax: (json['budget_max'] as num?)?.toDouble(),
);

Map<String, dynamic> _$$EmergencyJobRequestImplToJson(
  _$EmergencyJobRequestImpl instance,
) => <String, dynamic>{
  'category_id': instance.categoryId,
  'title': instance.title,
  'description': instance.description,
  'image_urls': instance.imageUrls,
  'latitude': instance.latitude,
  'longitude': instance.longitude,
  'city': instance.city,
  'district': instance.district,
  'address': instance.address,
  'emergency_radius_km': instance.emergencyRadiusKm,
  'live_location_enabled': instance.liveLocationEnabled,
  'budget_min': instance.budgetMin,
  'budget_max': instance.budgetMax,
};
