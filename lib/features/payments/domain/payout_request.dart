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
    required double amount,
    @Default(PayoutStatus.pending) PayoutStatus status,
    String? adminNote,
    DateTime? requestedAt,
    DateTime? processedAt,
  }) = _PayoutRequest;

  factory PayoutRequest.fromJson(Map<String, dynamic> json) =>
      _$PayoutRequestFromJson(json);
}
