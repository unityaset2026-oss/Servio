import 'package:freezed_annotation/freezed_annotation.dart';

import '../../../../l10n/generated/app_localizations.dart';

enum ProviderVerificationStatus {
  @JsonValue('pending')
  pending,
  @JsonValue('approved')
  approved,
  @JsonValue('needs_revision')
  needsRevision,
  @JsonValue('rejected')
  rejected,
}

extension ProviderVerificationStatusX on ProviderVerificationStatus {
  String get value {
    return switch (this) {
      ProviderVerificationStatus.pending => 'pending',
      ProviderVerificationStatus.approved => 'approved',
      ProviderVerificationStatus.needsRevision => 'needs_revision',
      ProviderVerificationStatus.rejected => 'rejected',
    };
  }

  String label(AppLocalizations l10n) {
    return switch (this) {
      ProviderVerificationStatus.pending => l10n.underReview,
      ProviderVerificationStatus.approved => l10n.approvedLabel,
      ProviderVerificationStatus.needsRevision => l10n.revisionRequiredLabel,
      ProviderVerificationStatus.rejected => l10n.rejectedLabel,
    };
  }

  bool get isApproved => this == ProviderVerificationStatus.approved;
}
