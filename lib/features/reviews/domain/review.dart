import 'package:freezed_annotation/freezed_annotation.dart';

part 'review.freezed.dart';
part 'review.g.dart';

enum ReviewTargetType {
  provider,
  customer;

  String get value => name;
}

@freezed
class Review with _$Review {
  @JsonSerializable(fieldRename: FieldRename.snake)
  const factory Review({
    required String id,
    required String jobId,
    required String reviewerId,
    required String revieweeId,
    @Default(ReviewTargetType.provider) ReviewTargetType targetType,
    required int rating,
    String? providerId,
    String? comment,
    DateTime? createdAt,
    DateTime? updatedAt,
    DateTime? hiddenAt,
  }) = _Review;

  factory Review.fromJson(Map<String, dynamic> json) => _$ReviewFromJson(json);
}
