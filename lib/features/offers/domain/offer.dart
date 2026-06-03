import 'package:freezed_annotation/freezed_annotation.dart';

import 'offer_status.dart';

part 'offer.freezed.dart';
part 'offer.g.dart';

@freezed
class Offer with _$Offer {
  @JsonSerializable(fieldRename: FieldRename.snake)
  const factory Offer({
    required String id,
    required String jobId,
    required String providerId,
    required double price,
    String? description,
    int? estimatedDurationHours,
    @Default(OfferStatus.pending) OfferStatus status,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) = _Offer;

  factory Offer.fromJson(Map<String, dynamic> json) => _$OfferFromJson(json);
}
