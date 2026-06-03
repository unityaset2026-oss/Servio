// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'notification_token.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_$NotificationTokenImpl _$$NotificationTokenImplFromJson(
  Map<String, dynamic> json,
) => _$NotificationTokenImpl(
  id: json['id'] as String,
  profileId: json['profile_id'] as String,
  fcmToken: json['fcm_token'] as String,
  platform: json['platform'] as String,
  createdAt: json['created_at'] == null
      ? null
      : DateTime.parse(json['created_at'] as String),
  updatedAt: json['updated_at'] == null
      ? null
      : DateTime.parse(json['updated_at'] as String),
);

Map<String, dynamic> _$$NotificationTokenImplToJson(
  _$NotificationTokenImpl instance,
) => <String, dynamic>{
  'id': instance.id,
  'profile_id': instance.profileId,
  'fcm_token': instance.fcmToken,
  'platform': instance.platform,
  'created_at': instance.createdAt?.toIso8601String(),
  'updated_at': instance.updatedAt?.toIso8601String(),
};
