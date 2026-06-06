import 'package:freezed_annotation/freezed_annotation.dart';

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

  String get label {
    return switch (this) {
      ProviderVerificationStatus.pending => 'İncelemede',
      ProviderVerificationStatus.approved => 'Onaylandı',
      ProviderVerificationStatus.needsRevision => 'Revizyon gerekli',
      ProviderVerificationStatus.rejected => 'Reddedildi',
    };
  }

  bool get isApproved => this == ProviderVerificationStatus.approved;
}
