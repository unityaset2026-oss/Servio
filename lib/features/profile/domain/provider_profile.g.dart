// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'provider_profile.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_$ProviderProfileImpl _$$ProviderProfileImplFromJson(
  Map<String, dynamic> json,
) => _$ProviderProfileImpl(
  id: json['id'] as String,
  profileId: json['profile_id'] as String,
  categoryId: json['category_id'] as String,
  title: json['title'] as String,
  description: json['description'] as String?,
  experienceYears: (json['experience_years'] as num?)?.toInt() ?? 0,
  emergencyService: json['emergency_service'] as bool? ?? false,
  emergencyRadiusKm: (json['emergency_radius_km'] as num?)?.toDouble() ?? 5,
  isVerified: json['is_verified'] as bool? ?? false,
  verificationStatus:
      $enumDecodeNullable(
        _$ProviderVerificationStatusEnumMap,
        json['verification_status'],
      ) ??
      ProviderVerificationStatus.pending,
  verificationNote: json['verification_note'] as String?,
  verifiedAt: json['verified_at'] == null
      ? null
      : DateTime.parse(json['verified_at'] as String),
  verifiedBy: json['verified_by'] as String?,
  avgRating: (json['avg_rating'] as num?)?.toDouble() ?? 0,
  totalJobs: (json['total_jobs'] as num?)?.toInt() ?? 0,
  totalReviews: (json['total_reviews'] as num?)?.toInt() ?? 0,
  isAvailable: json['is_available'] as bool? ?? true,
  workingDistricts:
      (json['working_districts'] as List<dynamic>?)
          ?.map((e) => e as String)
          .toList() ??
      const <String>[],
  createdAt: json['created_at'] == null
      ? null
      : DateTime.parse(json['created_at'] as String),
  updatedAt: json['updated_at'] == null
      ? null
      : DateTime.parse(json['updated_at'] as String),
);

Map<String, dynamic> _$$ProviderProfileImplToJson(
  _$ProviderProfileImpl instance,
) => <String, dynamic>{
  'id': instance.id,
  'profile_id': instance.profileId,
  'category_id': instance.categoryId,
  'title': instance.title,
  'description': instance.description,
  'experience_years': instance.experienceYears,
  'emergency_service': instance.emergencyService,
  'emergency_radius_km': instance.emergencyRadiusKm,
  'is_verified': instance.isVerified,
  'verification_status':
      _$ProviderVerificationStatusEnumMap[instance.verificationStatus]!,
  'verification_note': instance.verificationNote,
  'verified_at': instance.verifiedAt?.toIso8601String(),
  'verified_by': instance.verifiedBy,
  'avg_rating': instance.avgRating,
  'total_jobs': instance.totalJobs,
  'total_reviews': instance.totalReviews,
  'is_available': instance.isAvailable,
  'working_districts': instance.workingDistricts,
  'created_at': instance.createdAt?.toIso8601String(),
  'updated_at': instance.updatedAt?.toIso8601String(),
};

const _$ProviderVerificationStatusEnumMap = {
  ProviderVerificationStatus.pending: 'pending',
  ProviderVerificationStatus.approved: 'approved',
  ProviderVerificationStatus.needsRevision: 'needs_revision',
  ProviderVerificationStatus.rejected: 'rejected',
};
