// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'live_location.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

T _$identity<T>(T value) => value;

final _privateConstructorUsedError = UnsupportedError(
  'It seems like you constructed your class using `MyClass._()`. This constructor is only meant to be used by freezed and you are not supposed to need it nor use it.\nPlease check the documentation here for more information: https://github.com/rrousselGit/freezed#adding-getters-and-methods-to-our-models',
);

LiveLocation _$LiveLocationFromJson(Map<String, dynamic> json) {
  return _LiveLocation.fromJson(json);
}

/// @nodoc
mixin _$LiveLocation {
  String get id => throw _privateConstructorUsedError;
  String get jobId => throw _privateConstructorUsedError;
  String get profileId => throw _privateConstructorUsedError;
  double get latitude => throw _privateConstructorUsedError;
  double get longitude => throw _privateConstructorUsedError;
  double? get heading => throw _privateConstructorUsedError;
  double? get speed => throw _privateConstructorUsedError;
  double? get accuracy => throw _privateConstructorUsedError;
  DateTime get expiresAt => throw _privateConstructorUsedError;
  DateTime? get createdAt => throw _privateConstructorUsedError;

  /// Serializes this LiveLocation to a JSON map.
  Map<String, dynamic> toJson() => throw _privateConstructorUsedError;

  /// Create a copy of LiveLocation
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  $LiveLocationCopyWith<LiveLocation> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $LiveLocationCopyWith<$Res> {
  factory $LiveLocationCopyWith(
    LiveLocation value,
    $Res Function(LiveLocation) then,
  ) = _$LiveLocationCopyWithImpl<$Res, LiveLocation>;
  @useResult
  $Res call({
    String id,
    String jobId,
    String profileId,
    double latitude,
    double longitude,
    double? heading,
    double? speed,
    double? accuracy,
    DateTime expiresAt,
    DateTime? createdAt,
  });
}

/// @nodoc
class _$LiveLocationCopyWithImpl<$Res, $Val extends LiveLocation>
    implements $LiveLocationCopyWith<$Res> {
  _$LiveLocationCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  /// Create a copy of LiveLocation
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? id = null,
    Object? jobId = null,
    Object? profileId = null,
    Object? latitude = null,
    Object? longitude = null,
    Object? heading = freezed,
    Object? speed = freezed,
    Object? accuracy = freezed,
    Object? expiresAt = null,
    Object? createdAt = freezed,
  }) {
    return _then(
      _value.copyWith(
            id: null == id
                ? _value.id
                : id // ignore: cast_nullable_to_non_nullable
                      as String,
            jobId: null == jobId
                ? _value.jobId
                : jobId // ignore: cast_nullable_to_non_nullable
                      as String,
            profileId: null == profileId
                ? _value.profileId
                : profileId // ignore: cast_nullable_to_non_nullable
                      as String,
            latitude: null == latitude
                ? _value.latitude
                : latitude // ignore: cast_nullable_to_non_nullable
                      as double,
            longitude: null == longitude
                ? _value.longitude
                : longitude // ignore: cast_nullable_to_non_nullable
                      as double,
            heading: freezed == heading
                ? _value.heading
                : heading // ignore: cast_nullable_to_non_nullable
                      as double?,
            speed: freezed == speed
                ? _value.speed
                : speed // ignore: cast_nullable_to_non_nullable
                      as double?,
            accuracy: freezed == accuracy
                ? _value.accuracy
                : accuracy // ignore: cast_nullable_to_non_nullable
                      as double?,
            expiresAt: null == expiresAt
                ? _value.expiresAt
                : expiresAt // ignore: cast_nullable_to_non_nullable
                      as DateTime,
            createdAt: freezed == createdAt
                ? _value.createdAt
                : createdAt // ignore: cast_nullable_to_non_nullable
                      as DateTime?,
          )
          as $Val,
    );
  }
}

/// @nodoc
abstract class _$$LiveLocationImplCopyWith<$Res>
    implements $LiveLocationCopyWith<$Res> {
  factory _$$LiveLocationImplCopyWith(
    _$LiveLocationImpl value,
    $Res Function(_$LiveLocationImpl) then,
  ) = __$$LiveLocationImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call({
    String id,
    String jobId,
    String profileId,
    double latitude,
    double longitude,
    double? heading,
    double? speed,
    double? accuracy,
    DateTime expiresAt,
    DateTime? createdAt,
  });
}

/// @nodoc
class __$$LiveLocationImplCopyWithImpl<$Res>
    extends _$LiveLocationCopyWithImpl<$Res, _$LiveLocationImpl>
    implements _$$LiveLocationImplCopyWith<$Res> {
  __$$LiveLocationImplCopyWithImpl(
    _$LiveLocationImpl _value,
    $Res Function(_$LiveLocationImpl) _then,
  ) : super(_value, _then);

  /// Create a copy of LiveLocation
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? id = null,
    Object? jobId = null,
    Object? profileId = null,
    Object? latitude = null,
    Object? longitude = null,
    Object? heading = freezed,
    Object? speed = freezed,
    Object? accuracy = freezed,
    Object? expiresAt = null,
    Object? createdAt = freezed,
  }) {
    return _then(
      _$LiveLocationImpl(
        id: null == id
            ? _value.id
            : id // ignore: cast_nullable_to_non_nullable
                  as String,
        jobId: null == jobId
            ? _value.jobId
            : jobId // ignore: cast_nullable_to_non_nullable
                  as String,
        profileId: null == profileId
            ? _value.profileId
            : profileId // ignore: cast_nullable_to_non_nullable
                  as String,
        latitude: null == latitude
            ? _value.latitude
            : latitude // ignore: cast_nullable_to_non_nullable
                  as double,
        longitude: null == longitude
            ? _value.longitude
            : longitude // ignore: cast_nullable_to_non_nullable
                  as double,
        heading: freezed == heading
            ? _value.heading
            : heading // ignore: cast_nullable_to_non_nullable
                  as double?,
        speed: freezed == speed
            ? _value.speed
            : speed // ignore: cast_nullable_to_non_nullable
                  as double?,
        accuracy: freezed == accuracy
            ? _value.accuracy
            : accuracy // ignore: cast_nullable_to_non_nullable
                  as double?,
        expiresAt: null == expiresAt
            ? _value.expiresAt
            : expiresAt // ignore: cast_nullable_to_non_nullable
                  as DateTime,
        createdAt: freezed == createdAt
            ? _value.createdAt
            : createdAt // ignore: cast_nullable_to_non_nullable
                  as DateTime?,
      ),
    );
  }
}

/// @nodoc

@JsonSerializable(fieldRename: FieldRename.snake)
class _$LiveLocationImpl implements _LiveLocation {
  const _$LiveLocationImpl({
    required this.id,
    required this.jobId,
    required this.profileId,
    required this.latitude,
    required this.longitude,
    this.heading,
    this.speed,
    this.accuracy,
    required this.expiresAt,
    this.createdAt,
  });

  factory _$LiveLocationImpl.fromJson(Map<String, dynamic> json) =>
      _$$LiveLocationImplFromJson(json);

  @override
  final String id;
  @override
  final String jobId;
  @override
  final String profileId;
  @override
  final double latitude;
  @override
  final double longitude;
  @override
  final double? heading;
  @override
  final double? speed;
  @override
  final double? accuracy;
  @override
  final DateTime expiresAt;
  @override
  final DateTime? createdAt;

  @override
  String toString() {
    return 'LiveLocation(id: $id, jobId: $jobId, profileId: $profileId, latitude: $latitude, longitude: $longitude, heading: $heading, speed: $speed, accuracy: $accuracy, expiresAt: $expiresAt, createdAt: $createdAt)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$LiveLocationImpl &&
            (identical(other.id, id) || other.id == id) &&
            (identical(other.jobId, jobId) || other.jobId == jobId) &&
            (identical(other.profileId, profileId) ||
                other.profileId == profileId) &&
            (identical(other.latitude, latitude) ||
                other.latitude == latitude) &&
            (identical(other.longitude, longitude) ||
                other.longitude == longitude) &&
            (identical(other.heading, heading) || other.heading == heading) &&
            (identical(other.speed, speed) || other.speed == speed) &&
            (identical(other.accuracy, accuracy) ||
                other.accuracy == accuracy) &&
            (identical(other.expiresAt, expiresAt) ||
                other.expiresAt == expiresAt) &&
            (identical(other.createdAt, createdAt) ||
                other.createdAt == createdAt));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode => Object.hash(
    runtimeType,
    id,
    jobId,
    profileId,
    latitude,
    longitude,
    heading,
    speed,
    accuracy,
    expiresAt,
    createdAt,
  );

  /// Create a copy of LiveLocation
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$LiveLocationImplCopyWith<_$LiveLocationImpl> get copyWith =>
      __$$LiveLocationImplCopyWithImpl<_$LiveLocationImpl>(this, _$identity);

  @override
  Map<String, dynamic> toJson() {
    return _$$LiveLocationImplToJson(this);
  }
}

abstract class _LiveLocation implements LiveLocation {
  const factory _LiveLocation({
    required final String id,
    required final String jobId,
    required final String profileId,
    required final double latitude,
    required final double longitude,
    final double? heading,
    final double? speed,
    final double? accuracy,
    required final DateTime expiresAt,
    final DateTime? createdAt,
  }) = _$LiveLocationImpl;

  factory _LiveLocation.fromJson(Map<String, dynamic> json) =
      _$LiveLocationImpl.fromJson;

  @override
  String get id;
  @override
  String get jobId;
  @override
  String get profileId;
  @override
  double get latitude;
  @override
  double get longitude;
  @override
  double? get heading;
  @override
  double? get speed;
  @override
  double? get accuracy;
  @override
  DateTime get expiresAt;
  @override
  DateTime? get createdAt;

  /// Create a copy of LiveLocation
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$LiveLocationImplCopyWith<_$LiveLocationImpl> get copyWith =>
      throw _privateConstructorUsedError;
}
