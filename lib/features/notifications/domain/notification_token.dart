import 'package:freezed_annotation/freezed_annotation.dart';

import 'notification_platform.dart';

part 'notification_token.freezed.dart';
part 'notification_token.g.dart';

@freezed
class NotificationToken with _$NotificationToken {
  @JsonSerializable(fieldRename: FieldRename.snake)
  const factory NotificationToken({
    required String id,
    required String profileId,
    required String fcmToken,
    required NotificationPlatform platform,
    DateTime? createdAt,
  }) = _NotificationToken;

  factory NotificationToken.fromJson(Map<String, dynamic> json) =>
      _$NotificationTokenFromJson(json);
}
