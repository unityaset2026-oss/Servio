import 'package:freezed_annotation/freezed_annotation.dart';

import 'refund_status.dart';

part 'refund_request.freezed.dart';
part 'refund_request.g.dart';

@freezed
class RefundRequest with _$RefundRequest {
  @JsonSerializable(fieldRename: FieldRename.snake)
  const factory RefundRequest({
    required String id,
    required String transactionId,
    required String jobId,
    required String requestedBy,
    required String reason,
    required double amount,
    @Default(RefundStatus.pending) RefundStatus status,
    String? adminNote,
    String? iyzicoRefundId,
    DateTime? processedAt,
    DateTime? createdAt,
  }) = _RefundRequest;

  factory RefundRequest.fromJson(Map<String, dynamic> json) =>
      _$RefundRequestFromJson(json);
}
