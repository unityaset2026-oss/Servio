// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'provider_sub_merchant.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_$ProviderSubMerchantImpl _$$ProviderSubMerchantImplFromJson(
  Map<String, dynamic> json,
) => _$ProviderSubMerchantImpl(
  id: json['id'] as String,
  providerId: json['provider_id'] as String,
  iyzicoSubMerchantKey: json['iyzico_sub_merchant_key'] as String?,
  legalName: json['legal_name'] as String,
  iban: json['iban'] as String,
  identityNumber: json['identity_number'] as String,
  isVerified: json['is_verified'] as bool? ?? false,
  status: json['status'] as String?,
  createdAt: json['created_at'] == null
      ? null
      : DateTime.parse(json['created_at'] as String),
  updatedAt: json['updated_at'] == null
      ? null
      : DateTime.parse(json['updated_at'] as String),
);

Map<String, dynamic> _$$ProviderSubMerchantImplToJson(
  _$ProviderSubMerchantImpl instance,
) => <String, dynamic>{
  'id': instance.id,
  'provider_id': instance.providerId,
  'iyzico_sub_merchant_key': instance.iyzicoSubMerchantKey,
  'legal_name': instance.legalName,
  'iban': instance.iban,
  'identity_number': instance.identityNumber,
  'is_verified': instance.isVerified,
  'status': instance.status,
  'created_at': instance.createdAt?.toIso8601String(),
  'updated_at': instance.updatedAt?.toIso8601String(),
};
