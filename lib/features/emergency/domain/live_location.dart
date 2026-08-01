import 'package:freezed_annotation/freezed_annotation.dart';

part 'live_location.freezed.dart';
part 'live_location.g.dart';

@freezed
class LiveLocation with _$LiveLocation {
  @JsonSerializable(fieldRename: FieldRename.snake)
  const factory LiveLocation({
    required String id,
    required String jobId,
    required String profileId,
    required double latitude,
    required double longitude,
    double? heading,
    double? speed,
    double? accuracy,
    required DateTime expiresAt,
    DateTime? createdAt,
  }) = _LiveLocation;

  factory LiveLocation.fromJson(Map<String, dynamic> json) =>
      _$LiveLocationFromJson(json);
}
