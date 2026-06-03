import 'package:freezed_annotation/freezed_annotation.dart';

import 'payout_status.dart';

part 'payout_request.freezed.dart';
part 'payout_request.g.dart';

@freezed
class PayoutRequest with _$PayoutRequest {
  @JsonSerializable(fieldRename: FieldRename.snake)
  const factory PayoutRequest({
    required String id,
    required String providerId,
    required String transactionId,
    required double amount,
    required String iban,
    @Default(PayoutStatus.pending) PayoutStatus status,
    String? iyzicoPayoutId,
    DateTime? completedAt,
    DateTime? createdAt,
  }) = _PayoutRequest;

  factory PayoutRequest.fromJson(Map<String, dynamic> json) =>
      _$PayoutRequestFromJson(json);
}
