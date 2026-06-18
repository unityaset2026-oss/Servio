import 'package:freezed_annotation/freezed_annotation.dart';

part 'emergency_job_request.freezed.dart';
part 'emergency_job_request.g.dart';

@freezed
class EmergencyJobRequest with _$EmergencyJobRequest {
  @JsonSerializable(fieldRename: FieldRename.snake)
  const factory EmergencyJobRequest({
    required String categoryId,
    required String title,
    String? description,
    @Default(<String>[]) List<String> imageUrls,
    required double latitude,
    required double longitude,
    String? city,
    String? district,
    String? address,
    @Default(5.0) double emergencyRadiusKm,
    @Default(true) bool liveLocationEnabled,
    double? budgetMin,
    double? budgetMax,
  }) = _EmergencyJobRequest;

  factory EmergencyJobRequest.fromJson(Map<String, dynamic> json) =>
      _$EmergencyJobRequestFromJson(json);
}
