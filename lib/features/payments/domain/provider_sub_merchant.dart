import 'package:freezed_annotation/freezed_annotation.dart';

import 'sub_merchant_status.dart';

part 'provider_sub_merchant.freezed.dart';
part 'provider_sub_merchant.g.dart';

@freezed
class ProviderSubMerchant with _$ProviderSubMerchant {
  @JsonSerializable(fieldRename: FieldRename.snake)
  const factory ProviderSubMerchant({
    required String id,
    required String providerId,
    required String subMerchantKey,
    @Default(SubMerchantStatus.pending) SubMerchantStatus subMerchantStatus,
    required String name,
    required String email,
    required String gsmNumber,
    required String iban,
    String? taxOffice,
    String? taxNumber,
    String? identityNumber,
    String? legalCompanyTitle,
    String? address,
    String? district,
    String? city,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) = _ProviderSubMerchant;

  factory ProviderSubMerchant.fromJson(Map<String, dynamic> json) =>
      _$ProviderSubMerchantFromJson(json);
}
