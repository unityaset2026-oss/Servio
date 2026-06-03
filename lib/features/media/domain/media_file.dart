import 'package:freezed_annotation/freezed_annotation.dart';

import 'media_entity_type.dart';

part 'media_file.freezed.dart';
part 'media_file.g.dart';

@freezed
class MediaFile with _$MediaFile {
  @JsonSerializable(fieldRename: FieldRename.snake)
  const factory MediaFile({
    required String id,
    required String ownerId,
    required MediaEntityType entityType,
    required String entityId,
    required String objectKey,
    required String url,
    required String mimeType,
    required int sizeBytes,
    int? width,
    int? height,
    int? durationSeconds,
    DateTime? createdAt,
  }) = _MediaFile;

  factory MediaFile.fromJson(Map<String, dynamic> json) =>
      _$MediaFileFromJson(json);
}
