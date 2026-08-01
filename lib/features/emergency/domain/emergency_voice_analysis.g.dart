// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'emergency_voice_analysis.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_$EmergencyVoiceAnalysisImpl _$$EmergencyVoiceAnalysisImplFromJson(
  Map<String, dynamic> json,
) => _$EmergencyVoiceAnalysisImpl(
  transcript: json['transcript'] as String,
  title: json['title'] as String,
  description: json['description'] as String,
  categoryId: json['category_id'] as String?,
  categoryName: json['category_name'] as String?,
  categoryConfidence: (json['category_confidence'] as num?)?.toDouble() ?? 0.0,
  budgetMin: (json['budget_min'] as num?)?.toDouble(),
  budgetMax: (json['budget_max'] as num?)?.toDouble(),
  budgetConfidence: (json['budget_confidence'] as num?)?.toDouble() ?? 0.0,
  needsBudget: json['needs_budget'] as bool? ?? false,
  needsCategoryConfirmation:
      json['needs_category_confirmation'] as bool? ?? false,
  warnings:
      (json['warnings'] as List<dynamic>?)?.map((e) => e as String).toList() ??
      const <String>[],
);

Map<String, dynamic> _$$EmergencyVoiceAnalysisImplToJson(
  _$EmergencyVoiceAnalysisImpl instance,
) => <String, dynamic>{
  'transcript': instance.transcript,
  'title': instance.title,
  'description': instance.description,
  'category_id': instance.categoryId,
  'category_name': instance.categoryName,
  'category_confidence': instance.categoryConfidence,
  'budget_min': instance.budgetMin,
  'budget_max': instance.budgetMax,
  'budget_confidence': instance.budgetConfidence,
  'needs_budget': instance.needsBudget,
  'needs_category_confirmation': instance.needsCategoryConfirmation,
  'warnings': instance.warnings,
};
