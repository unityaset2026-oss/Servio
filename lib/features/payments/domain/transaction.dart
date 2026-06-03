import 'package:freezed_annotation/freezed_annotation.dart';

import 'transaction_status.dart';

part 'transaction.freezed.dart';
part 'transaction.g.dart';

@freezed
class Transaction with _$Transaction {
  @JsonSerializable(fieldRename: FieldRename.snake)
  const factory Transaction({
    required String id,
    required String jobId,
    required String offerId,
    required String customerId,
    required String providerId,
    required double amount,
    required double commissionAmount,
    required double providerAmount,
    String? iyzicoPaymentId,
    String? iyzicoConversationId,
    @Default(TransactionStatus.pending) TransactionStatus status,
    DateTime? paidAt,
    DateTime? transferredAt,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) = _Transaction;

  factory Transaction.fromJson(Map<String, dynamic> json) =>
      _$TransactionFromJson(json);
}
