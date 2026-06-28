// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'media_file.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_$MediaFileImpl _$$MediaFileImplFromJson(Map<String, dynamic> json) =>
    _$MediaFileImpl(
      id: json['id'] as String,
      ownerId: json['owner_id'] as String,
      entityType: $enumDecode(_$MediaEntityTypeEnumMap, json['entity_type']),
      entityId: json['entity_id'] as String,
      objectKey: json['object_key'] as String,
      url: json['url'] as String,
      mimeType: json['mime_type'] as String,
      sizeBytes: (json['size_bytes'] as num).toInt(),
      width: (json['width'] as num?)?.toInt(),
      height: (json['height'] as num?)?.toInt(),
      durationSeconds: (json['duration_seconds'] as num?)?.toInt(),
      createdAt: json['created_at'] == null
          ? null
          : DateTime.parse(json['created_at'] as String),
    );

Map<String, dynamic> _$$MediaFileImplToJson(_$MediaFileImpl instance) =>
    <String, dynamic>{
      'id': instance.id,
      'owner_id': instance.ownerId,
      'entity_type': _$MediaEntityTypeEnumMap[instance.entityType]!,
      'entity_id': instance.entityId,
      'object_key': instance.objectKey,
      'url': instance.url,
      'mime_type': instance.mimeType,
      'size_bytes': instance.sizeBytes,
      'width': instance.width,
      'height': instance.height,
      'duration_seconds': instance.durationSeconds,
      'created_at': instance.createdAt?.toIso8601String(),
    };

const _$MediaEntityTypeEnumMap = {
  MediaEntityType.avatar: 'avatar',
  MediaEntityType.job: 'job',
  MediaEntityType.portfolio: 'portfolio',
  MediaEntityType.chat: 'chat',
  MediaEntityType.review: 'review',
  MediaEntityType.providerDocument: 'provider_document',
  MediaEntityType.campaign: 'campaign',
};
