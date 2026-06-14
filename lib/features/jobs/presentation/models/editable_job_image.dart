import 'package:freezed_annotation/freezed_annotation.dart';

part 'editable_job_image.freezed.dart';

enum EditableJobImageSource { remote, local }

@freezed
class EditableJobImage with _$EditableJobImage {
  const factory EditableJobImage({
    required String id,
    required EditableJobImageSource sourceType,
    String? url,
    String? localPath,
    String? objectKey,
    @Default(false) bool isMarkedForDeletion,
  }) = _EditableJobImage;
}
