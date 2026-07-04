import 'package:freezed_annotation/freezed_annotation.dart';

import '../../auth/domain/user_role.dart';

part 'profile.freezed.dart';
part 'profile.g.dart';

@freezed
class Profile with _$Profile {
  @JsonSerializable(fieldRename: FieldRename.snake)
  const factory Profile({
    required String id,
    String? phone,
    required String fullName,
    String? email,
    String? avatarUrl,
    @Default(UserRole.customer) UserRole role,
    String? customerType,
    String? address,
    @Default(<String>[]) List<String> preferredCategoryIds,
    String? district,
    String? city,
    double? latitude,
    double? longitude,
    @Default(0) double customerAvgRating,
    @Default(0) int customerTotalReviews,
    @Default('tr') String preferredLanguage,
    @Default(true) bool isActive,
    @Default(false) bool isProfileCompleted,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) = _Profile;

  factory Profile.fromJson(Map<String, dynamic> json) =>
      _$ProfileFromJson(json);
}
