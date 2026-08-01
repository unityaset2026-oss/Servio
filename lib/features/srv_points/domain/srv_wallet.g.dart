// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'srv_wallet.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_$SrvWalletImpl _$$SrvWalletImplFromJson(Map<String, dynamic> json) =>
    _$SrvWalletImpl(
      id: json['id'] as String,
      profileId: json['profile_id'] as String,
      providerId: json['provider_id'] as String?,
      role: json['role'] as String,
      totalPoints: (json['total_points'] as num?)?.toInt() ?? 0,
      availablePoints: (json['available_points'] as num?)?.toInt() ?? 0,
      pendingPoints: (json['pending_points'] as num?)?.toInt() ?? 0,
      spentPoints: (json['spent_points'] as num?)?.toInt() ?? 0,
      frozenPoints: (json['frozen_points'] as num?)?.toInt() ?? 0,
      createdAt: json['created_at'] == null
          ? null
          : DateTime.parse(json['created_at'] as String),
      updatedAt: json['updated_at'] == null
          ? null
          : DateTime.parse(json['updated_at'] as String),
    );

Map<String, dynamic> _$$SrvWalletImplToJson(_$SrvWalletImpl instance) =>
    <String, dynamic>{
      'id': instance.id,
      'profile_id': instance.profileId,
      'provider_id': instance.providerId,
      'role': instance.role,
      'total_points': instance.totalPoints,
      'available_points': instance.availablePoints,
      'pending_points': instance.pendingPoints,
      'spent_points': instance.spentPoints,
      'frozen_points': instance.frozenPoints,
      'created_at': instance.createdAt?.toIso8601String(),
      'updated_at': instance.updatedAt?.toIso8601String(),
    };
