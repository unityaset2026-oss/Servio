// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'profile.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_$ProfileImpl _$$ProfileImplFromJson(
  Map<String, dynamic> json,
) => _$ProfileImpl(
  id: json['id'] as String,
  phone: json['phone'] as String?,
  fullName: json['full_name'] as String,
  email: json['email'] as String?,
  avatarUrl: json['avatar_url'] as String?,
  role:
      $enumDecodeNullable(_$UserRoleEnumMap, json['role']) ?? UserRole.customer,
  customerType: json['customer_type'] as String?,
  address: json['address'] as String?,
  preferredCategoryIds:
      (json['preferred_category_ids'] as List<dynamic>?)
          ?.map((e) => e as String)
          .toList() ??
      const <String>[],
  district: json['district'] as String?,
  city: json['city'] as String?,
  latitude: (json['latitude'] as num?)?.toDouble(),
  longitude: (json['longitude'] as num?)?.toDouble(),
  customerAvgRating: (json['customer_avg_rating'] as num?)?.toDouble() ?? 0,
  customerTotalReviews: (json['customer_total_reviews'] as num?)?.toInt() ?? 0,
  preferredLanguage: json['preferred_language'] as String? ?? 'tr',
  isActive: json['is_active'] as bool? ?? true,
  isProfileCompleted: json['is_profile_completed'] as bool? ?? false,
  createdAt: json['created_at'] == null
      ? null
      : DateTime.parse(json['created_at'] as String),
  updatedAt: json['updated_at'] == null
      ? null
      : DateTime.parse(json['updated_at'] as String),
);

Map<String, dynamic> _$$ProfileImplToJson(_$ProfileImpl instance) =>
    <String, dynamic>{
      'id': instance.id,
      'phone': instance.phone,
      'full_name': instance.fullName,
      'email': instance.email,
      'avatar_url': instance.avatarUrl,
      'role': _$UserRoleEnumMap[instance.role]!,
      'customer_type': instance.customerType,
      'address': instance.address,
      'preferred_category_ids': instance.preferredCategoryIds,
      'district': instance.district,
      'city': instance.city,
      'latitude': instance.latitude,
      'longitude': instance.longitude,
      'customer_avg_rating': instance.customerAvgRating,
      'customer_total_reviews': instance.customerTotalReviews,
      'preferred_language': instance.preferredLanguage,
      'is_active': instance.isActive,
      'is_profile_completed': instance.isProfileCompleted,
      'created_at': instance.createdAt?.toIso8601String(),
      'updated_at': instance.updatedAt?.toIso8601String(),
    };

const _$UserRoleEnumMap = {
  UserRole.customer: 'customer',
  UserRole.provider: 'provider',
  UserRole.admin: 'admin',
};
