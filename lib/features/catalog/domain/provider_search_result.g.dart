// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'provider_search_result.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_$ProviderSearchResultImpl _$$ProviderSearchResultImplFromJson(
  Map<String, dynamic> json,
) => _$ProviderSearchResultImpl(
  id: json['id'] as String,
  profileId: json['profile_id'] as String?,
  title: json['title'] as String?,
  fullName: json['full_name'] as String?,
  phone: json['phone'] as String?,
  avatarUrl: json['avatar_url'] as String?,
  portfolioImageUrl: json['portfolio_image_url'] as String?,
  categoryName: json['category_name'] as String?,
  city: json['city'] as String?,
  district: json['district'] as String?,
  latitude: (json['latitude'] as num?)?.toDouble(),
  longitude: (json['longitude'] as num?)?.toDouble(),
  avgRating: (json['avg_rating'] as num?)?.toDouble(),
  totalReviews: (json['total_reviews'] as num?)?.toInt(),
  totalJobs: (json['total_jobs'] as num?)?.toInt(),
  isAvailable: json['is_available'] as bool?,
  description: json['description'] as String?,
  isBoosted: json['is_boosted'] as bool? ?? false,
  boostEnd: json['boost_end'] == null
      ? null
      : DateTime.parse(json['boost_end'] as String),
);

Map<String, dynamic> _$$ProviderSearchResultImplToJson(
  _$ProviderSearchResultImpl instance,
) => <String, dynamic>{
  'id': instance.id,
  'profile_id': instance.profileId,
  'title': instance.title,
  'full_name': instance.fullName,
  'phone': instance.phone,
  'avatar_url': instance.avatarUrl,
  'portfolio_image_url': instance.portfolioImageUrl,
  'category_name': instance.categoryName,
  'city': instance.city,
  'district': instance.district,
  'latitude': instance.latitude,
  'longitude': instance.longitude,
  'avg_rating': instance.avgRating,
  'total_reviews': instance.totalReviews,
  'total_jobs': instance.totalJobs,
  'is_available': instance.isAvailable,
  'description': instance.description,
  'is_boosted': instance.isBoosted,
  'boost_end': instance.boostEnd?.toIso8601String(),
};
