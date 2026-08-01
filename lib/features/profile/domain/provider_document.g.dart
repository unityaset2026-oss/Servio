// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'provider_document.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_$ProviderDocumentImpl _$$ProviderDocumentImplFromJson(
  Map<String, dynamic> json,
) => _$ProviderDocumentImpl(
  id: json['id'] as String,
  providerId: json['provider_id'] as String,
  fileUrl: json['file_url'] as String,
  documentTypeId: json['document_type_id'] as String?,
  documentType: json['document_type'] as String?,
  title: json['title'] as String?,
  status:
      $enumDecodeNullable(_$ProviderDocumentStatusEnumMap, json['status']) ??
      ProviderDocumentStatus.pending,
  adminNote: json['admin_note'] as String?,
  reviewedBy: json['reviewed_by'] as String?,
  reviewedAt: json['reviewed_at'] == null
      ? null
      : DateTime.parse(json['reviewed_at'] as String),
  createdAt: json['created_at'] == null
      ? null
      : DateTime.parse(json['created_at'] as String),
  updatedAt: json['updated_at'] == null
      ? null
      : DateTime.parse(json['updated_at'] as String),
);

Map<String, dynamic> _$$ProviderDocumentImplToJson(
  _$ProviderDocumentImpl instance,
) => <String, dynamic>{
  'id': instance.id,
  'provider_id': instance.providerId,
  'file_url': instance.fileUrl,
  'document_type_id': instance.documentTypeId,
  'document_type': instance.documentType,
  'title': instance.title,
  'status': _$ProviderDocumentStatusEnumMap[instance.status]!,
  'admin_note': instance.adminNote,
  'reviewed_by': instance.reviewedBy,
  'reviewed_at': instance.reviewedAt?.toIso8601String(),
  'created_at': instance.createdAt?.toIso8601String(),
  'updated_at': instance.updatedAt?.toIso8601String(),
};

const _$ProviderDocumentStatusEnumMap = {
  ProviderDocumentStatus.pending: 'pending',
  ProviderDocumentStatus.approved: 'approved',
  ProviderDocumentStatus.rejected: 'rejected',
};
