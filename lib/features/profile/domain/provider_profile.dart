import 'package:freezed_annotation/freezed_annotation.dart';

import 'provider_verification_status.dart';

part 'provider_profile.freezed.dart';
part 'provider_profile.g.dart';

@freezed
class ProviderProfile with _$ProviderProfile {
  @JsonSerializable(fieldRename: FieldRename.snake)
  const factory ProviderProfile({
    required String id,
    required String profileId,
    required String categoryId,
    required String title,
    String? description,
    @Default(0) int experienceYears,
    @Default(false) bool emergencyService,
    @Default(5) double emergencyRadiusKm,
    @Default(false) bool isVerified,
    @Default(ProviderVerificationStatus.pending)
    ProviderVerificationStatus verificationStatus,
    String? verificationNote,
    DateTime? verifiedAt,
    String? verifiedBy,
    @Default(0) double avgRating,
    @Default(0) int totalJobs,
    @Default(0) int totalReviews,
    @Default(true) bool isAvailable,
    @Default(<String>[]) List<String> workingDistricts,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) = _ProviderProfile;

  factory ProviderProfile.fromJson(Map<String, dynamic> json) =>
      _$ProviderProfileFromJson(json);
}
