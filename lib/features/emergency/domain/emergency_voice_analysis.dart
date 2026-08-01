import 'package:freezed_annotation/freezed_annotation.dart';

part 'emergency_voice_analysis.freezed.dart';
part 'emergency_voice_analysis.g.dart';

@freezed
class EmergencyVoiceAnalysis with _$EmergencyVoiceAnalysis {
  @JsonSerializable(fieldRename: FieldRename.snake)
  const factory EmergencyVoiceAnalysis({
    required String transcript,
    required String title,
    required String description,
    String? categoryId,
    String? categoryName,
    @Default(0.0) double categoryConfidence,
    double? budgetMin,
    double? budgetMax,
    @Default(0.0) double budgetConfidence,
    @Default(false) bool needsBudget,
    @Default(false) bool needsCategoryConfirmation,
    @Default(<String>[]) List<String> warnings,
  }) = _EmergencyVoiceAnalysis;

  factory EmergencyVoiceAnalysis.fromJson(Map<String, dynamic> json) =>
      _$EmergencyVoiceAnalysisFromJson(json);
}
