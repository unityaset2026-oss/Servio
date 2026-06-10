import 'package:freezed_annotation/freezed_annotation.dart';

part 'provider_payment_details.freezed.dart';
part 'provider_payment_details.g.dart';

@freezed
class ProviderPaymentDetails with _$ProviderPaymentDetails {
  @JsonSerializable(fieldRename: FieldRename.snake)
  const factory ProviderPaymentDetails({
    required String id,
    required String profileId,
    String? providerProfileId,
    String? accountHolderName,
    String? iban,
    String? identityNumber,
    String? taxNumber,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) = _ProviderPaymentDetails;

  factory ProviderPaymentDetails.fromJson(Map<String, dynamic> json) =>
      _$ProviderPaymentDetailsFromJson(json);
}
