import 'package:json_annotation/json_annotation.dart';

import '../../../l10n/generated/app_localizations.dart';

enum SrvTransactionStatus {
  approved,
  pending,
  @JsonValue('under_review')
  underReview,
  cancelled,
  refunded,
}

extension SrvTransactionStatusX on SrvTransactionStatus {
  String get value {
    return switch (this) {
      SrvTransactionStatus.underReview => 'under_review',
      _ => name,
    };
  }

  String label(AppLocalizations l10n) {
    return switch (this) {
      SrvTransactionStatus.approved => l10n.txnApproved,
      SrvTransactionStatus.pending => l10n.txnPending,
      SrvTransactionStatus.underReview => l10n.txnUnderReview,
      SrvTransactionStatus.cancelled => l10n.txnCancelled,
      SrvTransactionStatus.refunded => l10n.txnRefunded,
    };
  }
}
