import 'package:freezed_annotation/freezed_annotation.dart';

part 'srv_discount_request.freezed.dart';
part 'srv_discount_request.g.dart';

@freezed
class SrvDiscountRequest with _$SrvDiscountRequest {
  @JsonSerializable(fieldRename: FieldRename.snake)
  const factory SrvDiscountRequest({
    required String id,
    required String jobId,
    required String offerId,
    required String customerId,
    required String providerId,
    required int pointsAmount,
    required double discountRate,
    @Default('pending') String status,
    String? holdTransactionId,
    @JsonKey(includeToJson: false) String? customerName,
    @JsonKey(includeToJson: false) String? jobTitle,
    @JsonKey(includeToJson: false) double? offerPrice,
    DateTime? createdAt,
    DateTime? respondedAt,
    DateTime? releasedAt,
  }) = _SrvDiscountRequest;

  factory SrvDiscountRequest.fromJson(Map<String, dynamic> json) =>
      _$SrvDiscountRequestFromJson(json);
}
