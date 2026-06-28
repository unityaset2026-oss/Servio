import 'package:freezed_annotation/freezed_annotation.dart';

import 'campaign_status.dart';

part 'campaign.freezed.dart';
part 'campaign.g.dart';

@freezed
class Campaign with _$Campaign {
  @JsonSerializable(fieldRename: FieldRename.snake)
  const factory Campaign({
    required String id,
    required String providerId,
    required String title,
    String? description,
    required double discountRate,
    String? categoryId,
    String? city,
    List<String>? districts,
    String? imageUrl,
    String? terms,
    required DateTime startDate,
    required DateTime endDate,
    @Default(CampaignStatus.draft) CampaignStatus status,
    @Default(false) bool isBoosted,
    DateTime? boostStart,
    DateTime? boostEnd,
    DateTime? createdAt,
    DateTime? updatedAt,
    @JsonKey(name: 'provider_info') Map<String, dynamic>? providerInfo,
  }) = _Campaign;

  factory Campaign.fromJson(Map<String, dynamic> json) =>
      _$CampaignFromJson(json);
}
