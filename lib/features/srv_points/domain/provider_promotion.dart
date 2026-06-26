import 'package:freezed_annotation/freezed_annotation.dart';

import 'provider_promotion_status.dart';

part 'provider_promotion.freezed.dart';
part 'provider_promotion.g.dart';

@freezed
class ProviderPromotion with _$ProviderPromotion {
  @JsonSerializable(fieldRename: FieldRename.snake)
  const factory ProviderPromotion({
    required String id,
    required String providerId,
    required String promotionType,
    String? campaignId,
    required int pointsSpent,
    required DateTime startTime,
    required DateTime endTime,
    @Default(ProviderPromotionStatus.active) ProviderPromotionStatus status,
    DateTime? createdAt,
  }) = _ProviderPromotion;

  factory ProviderPromotion.fromJson(Map<String, dynamic> json) =>
      _$ProviderPromotionFromJson(json);
}
