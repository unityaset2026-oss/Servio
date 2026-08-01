// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'live_location.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_$LiveLocationImpl _$$LiveLocationImplFromJson(Map<String, dynamic> json) =>
    _$LiveLocationImpl(
      id: json['id'] as String,
      jobId: json['job_id'] as String,
      profileId: json['profile_id'] as String,
      latitude: (json['latitude'] as num).toDouble(),
      longitude: (json['longitude'] as num).toDouble(),
      heading: (json['heading'] as num?)?.toDouble(),
      speed: (json['speed'] as num?)?.toDouble(),
      accuracy: (json['accuracy'] as num?)?.toDouble(),
      expiresAt: DateTime.parse(json['expires_at'] as String),
      createdAt: json['created_at'] == null
          ? null
          : DateTime.parse(json['created_at'] as String),
    );

Map<String, dynamic> _$$LiveLocationImplToJson(_$LiveLocationImpl instance) =>
    <String, dynamic>{
      'id': instance.id,
      'job_id': instance.jobId,
      'profile_id': instance.profileId,
      'latitude': instance.latitude,
      'longitude': instance.longitude,
      'heading': instance.heading,
      'speed': instance.speed,
      'accuracy': instance.accuracy,
      'expires_at': instance.expiresAt.toIso8601String(),
      'created_at': instance.createdAt?.toIso8601String(),
    };
