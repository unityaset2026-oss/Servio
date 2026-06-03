import 'package:freezed_annotation/freezed_annotation.dart';

part 'conversation.freezed.dart';
part 'conversation.g.dart';

@freezed
class Conversation with _$Conversation {
  @JsonSerializable(fieldRename: FieldRename.snake)
  const factory Conversation({
    required String id,
    required String jobId,
    required String customerId,
    required String providerId,
    String? lastMessage,
    DateTime? lastMessageAt,
    DateTime? createdAt,
  }) = _Conversation;

  factory Conversation.fromJson(Map<String, dynamic> json) =>
      _$ConversationFromJson(json);
}
