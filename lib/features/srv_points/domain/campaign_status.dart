import 'package:json_annotation/json_annotation.dart';

enum CampaignStatus {
  draft,
  @JsonValue('pending_review')
  pendingReview,
  active,
  rejected,
  paused,
  expired,
  removed,
}

extension CampaignStatusX on CampaignStatus {
  String get value {
    return switch (this) {
      CampaignStatus.pendingReview => 'pending_review',
      _ => name,
    };
  }

  String get label {
    return switch (this) {
      CampaignStatus.draft => 'Taslak',
      CampaignStatus.pendingReview => 'Onay Bekliyor',
      CampaignStatus.active => 'Aktif',
      CampaignStatus.rejected => 'Reddedildi',
      CampaignStatus.paused => 'Duraklatildi',
      CampaignStatus.expired => 'Suresi Doldu',
      CampaignStatus.removed => 'Kaldirildi',
    };
  }
}
