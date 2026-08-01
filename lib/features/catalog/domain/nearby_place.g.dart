// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'nearby_place.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_$NearbyPlaceImpl _$$NearbyPlaceImplFromJson(Map<String, dynamic> json) =>
    _$NearbyPlaceImpl(
      id: json['id'] as String,
      osmType: json['osm_type'] as String,
      osmId: (json['osm_id'] as num).toInt(),
      name: json['name'] as String,
      categoryLabel: json['category_label'] as String,
      categoryKey: json['category_key'] as String,
      latitude: (json['latitude'] as num).toDouble(),
      longitude: (json['longitude'] as num).toDouble(),
      address: json['address'] as String?,
      phone: json['phone'] as String?,
      website: json['website'] as String?,
    );

Map<String, dynamic> _$$NearbyPlaceImplToJson(_$NearbyPlaceImpl instance) =>
    <String, dynamic>{
      'id': instance.id,
      'osm_type': instance.osmType,
      'osm_id': instance.osmId,
      'name': instance.name,
      'category_label': instance.categoryLabel,
      'category_key': instance.categoryKey,
      'latitude': instance.latitude,
      'longitude': instance.longitude,
      'address': instance.address,
      'phone': instance.phone,
      'website': instance.website,
    };
