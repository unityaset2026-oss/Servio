import 'package:freezed_annotation/freezed_annotation.dart';

part 'portfolio_item.freezed.dart';
part 'portfolio_item.g.dart';

@freezed
class PortfolioItem with _$PortfolioItem {
  @JsonSerializable(fieldRename: FieldRename.snake)
  const factory PortfolioItem({
    required String id,
    required String providerId,
    required String imageUrl,
    String? collectionId,
    String? title,
    String? description,
    @Default(0) int sortOrder,
    DateTime? createdAt,
  }) = _PortfolioItem;

  factory PortfolioItem.fromJson(Map<String, dynamic> json) =>
      _$PortfolioItemFromJson(json);
}
