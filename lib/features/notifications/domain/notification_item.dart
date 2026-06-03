import 'package:freezed_annotation/freezed_annotation.dart';

import 'notification_type.dart';

part 'notification_item.freezed.dart';
part 'notification_item.g.dart';

@freezed
class NotificationItem with _$NotificationItem {
  @JsonSerializable(fieldRename: FieldRename.snake)
  const factory NotificationItem({
    required String id,
    required String profileId,
    required NotificationType type,
    required String title,
    required String body,
    Map<String, dynamic>? data,
    @Default(false) bool isRead,
    DateTime? createdAt,
  }) = _NotificationItem;

  factory NotificationItem.fromJson(Map<String, dynamic> json) =>
      _$NotificationItemFromJson(json);
}
