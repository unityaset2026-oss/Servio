import 'package:freezed_annotation/freezed_annotation.dart';

part 'favorite_provider.freezed.dart';
part 'favorite_provider.g.dart';

@freezed
class FavoriteProvider with _$FavoriteProvider {
  @JsonSerializable(fieldRename: FieldRename.snake)
  const factory FavoriteProvider({
    required String id,
    required String customerId,
    required String providerId,
    DateTime? createdAt,
  }) = _FavoriteProvider;

  factory FavoriteProvider.fromJson(Map<String, dynamic> json) =>
      _$FavoriteProviderFromJson(json);
}
