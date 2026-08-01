import 'package:freezed_annotation/freezed_annotation.dart';

part 'provider_search_result.freezed.dart';
part 'provider_search_result.g.dart';

@freezed
class ProviderSearchResult with _$ProviderSearchResult {
  @JsonSerializable(fieldRename: FieldRename.snake)
  const factory ProviderSearchResult({
    required String id,
    String? profileId,
    String? title,
    String? fullName,
    String? phone,
    String? avatarUrl,
    String? portfolioImageUrl,
    String? categoryName,
    String? city,
    String? district,
    double? latitude,
    double? longitude,
    double? avgRating,
    int? totalReviews,
    int? totalJobs,
    bool? isAvailable,
    String? description,
    @Default(false) bool isBoosted,
    DateTime? boostEnd,
  }) = _ProviderSearchResult;

  factory ProviderSearchResult.fromJson(Map<String, dynamic> json) =>
      _$ProviderSearchResultFromJson(json);
}
