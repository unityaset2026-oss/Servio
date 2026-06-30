import 'package:freezed_annotation/freezed_annotation.dart';

part 'profile_stats.freezed.dart';
part 'profile_stats.g.dart';

@freezed
class ProfileStats with _$ProfileStats {
  @JsonSerializable(fieldRename: FieldRename.snake)
  const factory ProfileStats({
    @Default(0) int totalJobs,
    @Default(0) int completedJobs,
    @Default(0) int activeJobs,
    @Default(0) double avgRating,
    @Default(0) int totalReviews,
  }) = _ProfileStats;

  factory ProfileStats.fromJson(Map<String, dynamic> json) =>
      _$ProfileStatsFromJson(json);
}
