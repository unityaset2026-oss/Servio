import 'package:freezed_annotation/freezed_annotation.dart';

part 'provider_sub_merchant.freezed.dart';
part 'provider_sub_merchant.g.dart';

@freezed
class ProviderSubMerchant with _$ProviderSubMerchant {
  @JsonSerializable(fieldRename: FieldRename.snake)
  const factory ProviderSubMerchant({
    required String id,
    required String providerId,
    String? iyzicoSubMerchantKey,
    required String legalName,
    required String iban,
    required String identityNumber,
    @Default(false) bool isVerified,
    String? status,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) = _ProviderSubMerchant;

  factory ProviderSubMerchant.fromJson(Map<String, dynamic> json) =>
      _$ProviderSubMerchantFromJson(json);
}
