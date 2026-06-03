import 'package:freezed_annotation/freezed_annotation.dart';

part 'review.freezed.dart';
part 'review.g.dart';

@freezed
class Review with _$Review {
  @JsonSerializable(fieldRename: FieldRename.snake)
  const factory Review({
    required String id,
    required String jobId,
    required String reviewerId,
    required String providerId,
    required int rating,
    String? comment,
    @Default(false) bool isVisible,
    DateTime? createdAt,
  }) = _Review;

  factory Review.fromJson(Map<String, dynamic> json) => _$ReviewFromJson(json);
}
