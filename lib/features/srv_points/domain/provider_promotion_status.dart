import 'package:json_annotation/json_annotation.dart';

import '../../../l10n/generated/app_localizations.dart';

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

  String label(AppLocalizations l10n) {
    return switch (this) {
      ProviderPromotionStatus.active => l10n.promotionActive,
      ProviderPromotionStatus.expired => l10n.promotionExpired,
      ProviderPromotionStatus.cancelled => l10n.promotionCancelled,
      ProviderPromotionStatus.underReview => l10n.promotionUnderReview,
    };
  }
}
