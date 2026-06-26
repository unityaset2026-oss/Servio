import 'package:json_annotation/json_annotation.dart';

enum ProviderPromotionStatus {
  active,
  expired,
  cancelled,
  @JsonValue('under_review')
  underReview,
}

extension ProviderPromotionStatusX on ProviderPromotionStatus {
  String get value {
    return switch (this) {
      ProviderPromotionStatus.underReview => 'under_review',
      _ => name,
    };
  }

  String get label {
    return switch (this) {
      ProviderPromotionStatus.active => 'Aktif',
      ProviderPromotionStatus.expired => 'Suresi Doldu',
      ProviderPromotionStatus.cancelled => 'Iptal Edildi',
      ProviderPromotionStatus.underReview => 'Incelemede',
    };
  }
}
