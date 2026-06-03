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
  platform: $enumDecode(_$NotificationPlatformEnumMap, json['platform']),
  createdAt: json['created_at'] == null
      ? null
      : DateTime.parse(json['created_at'] as String),
);

Map<String, dynamic> _$$NotificationTokenImplToJson(
  _$NotificationTokenImpl instance,
) => <String, dynamic>{
  'id': instance.id,
  'profile_id': instance.profileId,
  'fcm_token': instance.fcmToken,
  'platform': _$NotificationPlatformEnumMap[instance.platform]!,
  'created_at': instance.createdAt?.toIso8601String(),
};

const _$NotificationPlatformEnumMap = {
  NotificationPlatform.ios: 'ios',
  NotificationPlatform.android: 'android',
};
