// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'provider_payment_details.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_$ProviderPaymentDetailsImpl _$$ProviderPaymentDetailsImplFromJson(
  Map<String, dynamic> json,
) => _$ProviderPaymentDetailsImpl(
  id: json['id'] as String,
  profileId: json['profile_id'] as String,
  providerProfileId: json['provider_profile_id'] as String?,
  accountHolderName: json['account_holder_name'] as String?,
  iban: json['iban'] as String?,
  identityNumber: json['identity_number'] as String?,
  taxNumber: json['tax_number'] as String?,
  createdAt: json['created_at'] == null
      ? null
      : DateTime.parse(json['created_at'] as String),
  updatedAt: json['updated_at'] == null
      ? null
      : DateTime.parse(json['updated_at'] as String),
);

Map<String, dynamic> _$$ProviderPaymentDetailsImplToJson(
  _$ProviderPaymentDetailsImpl instance,
) => <String, dynamic>{
  'id': instance.id,
  'profile_id': instance.profileId,
  'provider_profile_id': instance.providerProfileId,
  'account_holder_name': instance.accountHolderName,
  'iban': instance.iban,
  'identity_number': instance.identityNumber,
  'tax_number': instance.taxNumber,
  'created_at': instance.createdAt?.toIso8601String(),
  'updated_at': instance.updatedAt?.toIso8601String(),
};
