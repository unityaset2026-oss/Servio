import 'package:freezed_annotation/freezed_annotation.dart';

import '../../jobs/domain/job.dart';
import '../../profile/domain/profile.dart';
import 'offer_provider_info.dart';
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
    String? estimatedDuration,
    @Default(OfferStatus.pending) OfferStatus status,
    DateTime? createdAt,
    DateTime? updatedAt,
    @JsonKey(includeToJson: false) Job? job,
    @JsonKey(name: 'customer_profile', includeToJson: false)
    Profile? customerProfile,
    @JsonKey(includeToJson: false) OfferProviderInfo? providerInfo,
  }) = _Offer;

  factory Offer.fromJson(Map<String, dynamic> json) => _$OfferFromJson(json);
}
