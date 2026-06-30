import 'package:freezed_annotation/freezed_annotation.dart';

import 'job_status.dart';

part 'job.freezed.dart';
part 'job.g.dart';

@freezed
class Job with _$Job {
  @JsonSerializable(fieldRename: FieldRename.snake, includeIfNull: false)
  const factory Job({
    required String id,
    required String customerId,
    required String categoryId,
    required String title,
    String? description,
    @Default(<String>[]) List<String> imageUrls,
    String? district,
    String? city,
    String? address,
    double? latitude,
    double? longitude,
    @Default(JobStatus.pending) JobStatus status,
    DateTime? preferredDate,
    double? budgetMin,
    double? budgetMax,
    @Default(false) bool isUrgent,
    @Default(5.0) double emergencyRadiusKm,
    @Default(false) bool liveLocationEnabled,
    String? campaignId,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) = _Job;

  factory Job.fromJson(Map<String, dynamic> json) => _$JobFromJson(json);
}
