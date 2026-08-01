import 'package:freezed_annotation/freezed_annotation.dart';

import 'srv_transaction_type.dart';
import 'srv_transaction_status.dart';

part 'srv_transaction.freezed.dart';
part 'srv_transaction.g.dart';

@freezed
class SrvTransaction with _$SrvTransaction {
  @JsonSerializable(fieldRename: FieldRename.snake)
  const factory SrvTransaction({
    required String id,
    String? jobId,
    String? appointmentId,
    String? offerId,
    String? fromProfileId,
    String? toProfileId,
    String? fromProviderId,
    String? toProviderId,
    required SrvTransactionType transactionType,
    required int pointsAmount,
    @Default(SrvTransactionStatus.approved) SrvTransactionStatus status,
    @Default(false) bool riskFlag,
    String? riskReason,
    String? adminNote,
    @Default('system') String createdBy,
    DateTime? createdAt,
    DateTime? confirmedAt,
  }) = _SrvTransaction;

  factory SrvTransaction.fromJson(Map<String, dynamic> json) =>
      _$SrvTransactionFromJson(json);
}
