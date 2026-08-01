import 'package:freezed_annotation/freezed_annotation.dart';

part 'srv_wallet.freezed.dart';
part 'srv_wallet.g.dart';

@freezed
class SrvWallet with _$SrvWallet {
  @JsonSerializable(fieldRename: FieldRename.snake)
  const factory SrvWallet({
    required String id,
    required String profileId,
    String? providerId,
    required String role,
    @Default(0) int totalPoints,
    @Default(0) int availablePoints,
    @Default(0) int pendingPoints,
    @Default(0) int spentPoints,
    @Default(0) int frozenPoints,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) = _SrvWallet;

  factory SrvWallet.fromJson(Map<String, dynamic> json) =>
      _$SrvWalletFromJson(json);
}
