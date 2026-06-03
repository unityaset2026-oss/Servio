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
  subMerchantKey: json['sub_merchant_key'] as String,
  subMerchantStatus:
      $enumDecodeNullable(
        _$SubMerchantStatusEnumMap,
        json['sub_merchant_status'],
      ) ??
      SubMerchantStatus.pending,
  name: json['name'] as String,
  email: json['email'] as String,
  gsmNumber: json['gsm_number'] as String,
  iban: json['iban'] as String,
  taxOffice: json['tax_office'] as String?,
  taxNumber: json['tax_number'] as String?,
  identityNumber: json['identity_number'] as String?,
  legalCompanyTitle: json['legal_company_title'] as String?,
  address: json['address'] as String?,
  district: json['district'] as String?,
  city: json['city'] as String?,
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
  'sub_merchant_key': instance.subMerchantKey,
  'sub_merchant_status':
      _$SubMerchantStatusEnumMap[instance.subMerchantStatus]!,
  'name': instance.name,
  'email': instance.email,
  'gsm_number': instance.gsmNumber,
  'iban': instance.iban,
  'tax_office': instance.taxOffice,
  'tax_number': instance.taxNumber,
  'identity_number': instance.identityNumber,
  'legal_company_title': instance.legalCompanyTitle,
  'address': instance.address,
  'district': instance.district,
  'city': instance.city,
  'created_at': instance.createdAt?.toIso8601String(),
  'updated_at': instance.updatedAt?.toIso8601String(),
};

const _$SubMerchantStatusEnumMap = {
  SubMerchantStatus.pending: 'pending',
  SubMerchantStatus.active: 'active',
  SubMerchantStatus.suspended: 'suspended',
  SubMerchantStatus.rejected: 'rejected',
};
