// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'profile_stats.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

T _$identity<T>(T value) => value;

final _privateConstructorUsedError = UnsupportedError(
  'It seems like you constructed your class using `MyClass._()`. This constructor is only meant to be used by freezed and you are not supposed to need it nor use it.\nPlease check the documentation here for more information: https://github.com/rrousselGit/freezed#adding-getters-and-methods-to-our-models',
);

ProfileStats _$ProfileStatsFromJson(Map<String, dynamic> json) {
  return _ProfileStats.fromJson(json);
}

/// @nodoc
mixin _$ProfileStats {
  int get totalJobs => throw _privateConstructorUsedError;
  int get completedJobs => throw _privateConstructorUsedError;
  int get activeJobs => throw _privateConstructorUsedError;
  double get avgRating => throw _privateConstructorUsedError;
  int get totalReviews => throw _privateConstructorUsedError;

  /// Serializes this ProfileStats to a JSON map.
  Map<String, dynamic> toJson() => throw _privateConstructorUsedError;

  /// Create a copy of ProfileStats
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  $ProfileStatsCopyWith<ProfileStats> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $ProfileStatsCopyWith<$Res> {
  factory $ProfileStatsCopyWith(
    ProfileStats value,
    $Res Function(ProfileStats) then,
  ) = _$ProfileStatsCopyWithImpl<$Res, ProfileStats>;
  @useResult
  $Res call({
    int totalJobs,
    int completedJobs,
    int activeJobs,
    double avgRating,
    int totalReviews,
  });
}

/// @nodoc
class _$ProfileStatsCopyWithImpl<$Res, $Val extends ProfileStats>
    implements $ProfileStatsCopyWith<$Res> {
  _$ProfileStatsCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  /// Create a copy of ProfileStats
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? totalJobs = null,
    Object? completedJobs = null,
    Object? activeJobs = null,
    Object? avgRating = null,
    Object? totalReviews = null,
  }) {
    return _then(
      _value.copyWith(
            totalJobs: null == totalJobs
                ? _value.totalJobs
                : totalJobs // ignore: cast_nullable_to_non_nullable
                      as int,
            completedJobs: null == completedJobs
                ? _value.completedJobs
                : completedJobs // ignore: cast_nullable_to_non_nullable
                      as int,
            activeJobs: null == activeJobs
                ? _value.activeJobs
                : activeJobs // ignore: cast_nullable_to_non_nullable
                      as int,
            avgRating: null == avgRating
                ? _value.avgRating
                : avgRating // ignore: cast_nullable_to_non_nullable
                      as double,
            totalReviews: null == totalReviews
                ? _value.totalReviews
                : totalReviews // ignore: cast_nullable_to_non_nullable
                      as int,
          )
          as $Val,
    );
  }
}

/// @nodoc
abstract class _$$ProfileStatsImplCopyWith<$Res>
    implements $ProfileStatsCopyWith<$Res> {
  factory _$$ProfileStatsImplCopyWith(
    _$ProfileStatsImpl value,
    $Res Function(_$ProfileStatsImpl) then,
  ) = __$$ProfileStatsImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call({
    int totalJobs,
    int completedJobs,
    int activeJobs,
    double avgRating,
    int totalReviews,
  });
}

/// @nodoc
class __$$ProfileStatsImplCopyWithImpl<$Res>
    extends _$ProfileStatsCopyWithImpl<$Res, _$ProfileStatsImpl>
    implements _$$ProfileStatsImplCopyWith<$Res> {
  __$$ProfileStatsImplCopyWithImpl(
    _$ProfileStatsImpl _value,
    $Res Function(_$ProfileStatsImpl) _then,
  ) : super(_value, _then);

  /// Create a copy of ProfileStats
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? totalJobs = null,
    Object? completedJobs = null,
    Object? activeJobs = null,
    Object? avgRating = null,
    Object? totalReviews = null,
  }) {
    return _then(
      _$ProfileStatsImpl(
        totalJobs: null == totalJobs
            ? _value.totalJobs
            : totalJobs // ignore: cast_nullable_to_non_nullable
                  as int,
        completedJobs: null == completedJobs
            ? _value.completedJobs
            : completedJobs // ignore: cast_nullable_to_non_nullable
                  as int,
        activeJobs: null == activeJobs
            ? _value.activeJobs
            : activeJobs // ignore: cast_nullable_to_non_nullable
                  as int,
        avgRating: null == avgRating
            ? _value.avgRating
            : avgRating // ignore: cast_nullable_to_non_nullable
                  as double,
        totalReviews: null == totalReviews
            ? _value.totalReviews
            : totalReviews // ignore: cast_nullable_to_non_nullable
                  as int,
      ),
    );
  }
}

/// @nodoc

@JsonSerializable(fieldRename: FieldRename.snake)
class _$ProfileStatsImpl implements _ProfileStats {
  const _$ProfileStatsImpl({
    this.totalJobs = 0,
    this.completedJobs = 0,
    this.activeJobs = 0,
    this.avgRating = 0,
    this.totalReviews = 0,
  });

  factory _$ProfileStatsImpl.fromJson(Map<String, dynamic> json) =>
      _$$ProfileStatsImplFromJson(json);

  @override
  @JsonKey()
  final int totalJobs;
  @override
  @JsonKey()
  final int completedJobs;
  @override
  @JsonKey()
  final int activeJobs;
  @override
  @JsonKey()
  final double avgRating;
  @override
  @JsonKey()
  final int totalReviews;

  @override
  String toString() {
    return 'ProfileStats(totalJobs: $totalJobs, completedJobs: $completedJobs, activeJobs: $activeJobs, avgRating: $avgRating, totalReviews: $totalReviews)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$ProfileStatsImpl &&
            (identical(other.totalJobs, totalJobs) ||
                other.totalJobs == totalJobs) &&
            (identical(other.completedJobs, completedJobs) ||
                other.completedJobs == completedJobs) &&
            (identical(other.activeJobs, activeJobs) ||
                other.activeJobs == activeJobs) &&
            (identical(other.avgRating, avgRating) ||
                other.avgRating == avgRating) &&
            (identical(other.totalReviews, totalReviews) ||
                other.totalReviews == totalReviews));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode => Object.hash(
    runtimeType,
    totalJobs,
    completedJobs,
    activeJobs,
    avgRating,
    totalReviews,
  );

  /// Create a copy of ProfileStats
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$ProfileStatsImplCopyWith<_$ProfileStatsImpl> get copyWith =>
      __$$ProfileStatsImplCopyWithImpl<_$ProfileStatsImpl>(this, _$identity);

  @override
  Map<String, dynamic> toJson() {
    return _$$ProfileStatsImplToJson(this);
  }
}

abstract class _ProfileStats implements ProfileStats {
  const factory _ProfileStats({
    final int totalJobs,
    final int completedJobs,
    final int activeJobs,
    final double avgRating,
    final int totalReviews,
  }) = _$ProfileStatsImpl;

  factory _ProfileStats.fromJson(Map<String, dynamic> json) =
      _$ProfileStatsImpl.fromJson;

  @override
  int get totalJobs;
  @override
  int get completedJobs;
  @override
  int get activeJobs;
  @override
  double get avgRating;
  @override
  int get totalReviews;

  /// Create a copy of ProfileStats
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$ProfileStatsImplCopyWith<_$ProfileStatsImpl> get copyWith =>
      throw _privateConstructorUsedError;
}
