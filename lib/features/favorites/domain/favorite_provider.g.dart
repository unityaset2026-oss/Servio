// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'favorite_provider.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_$FavoriteProviderImpl _$$FavoriteProviderImplFromJson(
  Map<String, dynamic> json,
) => _$FavoriteProviderImpl(
  id: json['id'] as String,
  customerId: json['customer_id'] as String,
  providerId: json['provider_id'] as String,
  createdAt: json['created_at'] == null
      ? null
      : DateTime.parse(json['created_at'] as String),
);

Map<String, dynamic> _$$FavoriteProviderImplToJson(
  _$FavoriteProviderImpl instance,
) => <String, dynamic>{
  'id': instance.id,
  'customer_id': instance.customerId,
  'provider_id': instance.providerId,
  'created_at': instance.createdAt?.toIso8601String(),
};
