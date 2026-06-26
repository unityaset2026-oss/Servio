import 'package:json_annotation/json_annotation.dart';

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

  String get label {
    return switch (this) {
      SrvTransactionStatus.approved => 'Onaylandi',
      SrvTransactionStatus.pending => 'Bekliyor',
      SrvTransactionStatus.underReview => 'Incelemede',
      SrvTransactionStatus.cancelled => 'Iptal Edildi',
      SrvTransactionStatus.refunded => 'Iade Edildi',
    };
  }
}
