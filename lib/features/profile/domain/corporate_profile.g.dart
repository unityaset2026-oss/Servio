// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'corporate_profile.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_$CorporateProfileImpl _$$CorporateProfileImplFromJson(
  Map<String, dynamic> json,
) => _$CorporateProfileImpl(
  id: json['id'] as String,
  profileId: json['profile_id'] as String,
  companyName: json['company_name'] as String,
  taxOffice: json['tax_office'] as String?,
  taxNumber: json['tax_number'] as String?,
  sector: json['sector'] as String?,
  authorizedPersonName: json['authorized_person_name'] as String?,
  authorizedPersonTitle: json['authorized_person_title'] as String?,
  address: json['address'] as String?,
  district: json['district'] as String?,
  city: json['city'] as String?,
  isVerified: json['is_verified'] as bool? ?? false,
  createdAt: json['created_at'] == null
      ? null
      : DateTime.parse(json['created_at'] as String),
  updatedAt: json['updated_at'] == null
      ? null
      : DateTime.parse(json['updated_at'] as String),
);

Map<String, dynamic> _$$CorporateProfileImplToJson(
  _$CorporateProfileImpl instance,
) => <String, dynamic>{
  'id': instance.id,
  'profile_id': instance.profileId,
  'company_name': instance.companyName,
  'tax_office': instance.taxOffice,
  'tax_number': instance.taxNumber,
  'sector': instance.sector,
  'authorized_person_name': instance.authorizedPersonName,
  'authorized_person_title': instance.authorizedPersonTitle,
  'address': instance.address,
  'district': instance.district,
  'city': instance.city,
  'is_verified': instance.isVerified,
  'created_at': instance.createdAt?.toIso8601String(),
  'updated_at': instance.updatedAt?.toIso8601String(),
};
