import 'package:freezed_annotation/freezed_annotation.dart';

part 'nearby_place.freezed.dart';
part 'nearby_place.g.dart';

@freezed
class NearbyPlace with _$NearbyPlace {
  @JsonSerializable(fieldRename: FieldRename.snake)
  const factory NearbyPlace({
    required String id,
    required String osmType,
    required int osmId,
    required String name,
    required String categoryLabel,
    required String categoryKey,
    required double latitude,
    required double longitude,
    String? address,
    String? phone,
    String? website,
  }) = _NearbyPlace;

  factory NearbyPlace.fromJson(Map<String, dynamic> json) =>
      _$NearbyPlaceFromJson(json);
}
