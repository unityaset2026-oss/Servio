import 'package:json_annotation/json_annotation.dart';

import '../../../../l10n/generated/app_localizations.dart';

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

  String label(AppLocalizations l10n) {
    return switch (this) {
      CampaignStatus.draft => l10n.draftLabel,
      CampaignStatus.pendingReview => l10n.pendingApprovalLabel,
      CampaignStatus.active => l10n.active,
      CampaignStatus.rejected => l10n.rejectedLabel,
      CampaignStatus.paused => l10n.pausedLabel,
      CampaignStatus.expired => l10n.expiredLabel,
      CampaignStatus.removed => l10n.removedLabel,
    };
  }
}
