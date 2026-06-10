import 'package:freezed_annotation/freezed_annotation.dart';

part 'corporate_profile.freezed.dart';
part 'corporate_profile.g.dart';

@freezed
class CorporateProfile with _$CorporateProfile {
  @JsonSerializable(fieldRename: FieldRename.snake)
  const factory CorporateProfile({
    required String id,
    required String profileId,
    required String companyName,
    String? taxOffice,
    String? taxNumber,
    String? sector,
    String? authorizedPersonName,
    String? authorizedPersonTitle,
    String? address,
    String? district,
    String? city,
    @Default(false) bool isVerified,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) = _CorporateProfile;

  factory CorporateProfile.fromJson(Map<String, dynamic> json) =>
      _$CorporateProfileFromJson(json);
}
