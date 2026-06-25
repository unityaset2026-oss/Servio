import 'package:freezed_annotation/freezed_annotation.dart';

part 'message.freezed.dart';
part 'message.g.dart';

@freezed
class Message with _$Message {
  @JsonSerializable(fieldRename: FieldRename.snake)
  const factory Message({
    required String id,
    required String conversationId,
    required String senderId,
    String? text,
    String? imageUrl,
    @Default(false) bool isRead,
    DateTime? createdAt,
    DateTime? editedAt,
    DateTime? deletedAt,
    String? deletedBy,
  }) = _Message;

  factory Message.fromJson(Map<String, dynamic> json) =>
      _$MessageFromJson(json);
}
