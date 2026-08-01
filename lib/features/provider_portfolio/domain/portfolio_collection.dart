import 'package:freezed_annotation/freezed_annotation.dart';

part 'portfolio_collection.freezed.dart';
part 'portfolio_collection.g.dart';

@freezed
class PortfolioCollection with _$PortfolioCollection {
  @JsonSerializable(fieldRename: FieldRename.snake)
  const factory PortfolioCollection({
    required String id,
    required String providerId,
    required String title,
    String? description,
    @Default(0) int sortOrder,
    DateTime? createdAt,
  }) = _PortfolioCollection;

  factory PortfolioCollection.fromJson(Map<String, dynamic> json) =>
      _$PortfolioCollectionFromJson(json);
}
