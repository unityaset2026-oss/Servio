// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'srv_loyalty_reward.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

T _$identity<T>(T value) => value;

final _privateConstructorUsedError = UnsupportedError(
  'It seems like you constructed your class using `MyClass._()`. This constructor is only meant to be used by freezed and you are not supposed to need it nor use it.\nPlease check the documentation here for more information: https://github.com/rrousselGit/freezed#adding-getters-and-methods-to-our-models',
);

SrvLoyaltyReward _$SrvLoyaltyRewardFromJson(Map<String, dynamic> json) {
  return _SrvLoyaltyReward.fromJson(json);
}

/// @nodoc
mixin _$SrvLoyaltyReward {
  String get id => throw _privateConstructorUsedError;
  String get customerId => throw _privateConstructorUsedError;
  String get providerId => throw _privateConstructorUsedError;
  int get completedCount => throw _privateConstructorUsedError;
  bool get rewardAvailable => throw _privateConstructorUsedError;
  DateTime? get rewardUsedAt => throw _privateConstructorUsedError;
  DateTime? get cycleStartedAt => throw _privateConstructorUsedError;
  DateTime? get updatedAt => throw _privateConstructorUsedError;

  /// Serializes this SrvLoyaltyReward to a JSON map.
  Map<String, dynamic> toJson() => throw _privateConstructorUsedError;

  /// Create a copy of SrvLoyaltyReward
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  $SrvLoyaltyRewardCopyWith<SrvLoyaltyReward> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $SrvLoyaltyRewardCopyWith<$Res> {
  factory $SrvLoyaltyRewardCopyWith(
    SrvLoyaltyReward value,
    $Res Function(SrvLoyaltyReward) then,
  ) = _$SrvLoyaltyRewardCopyWithImpl<$Res, SrvLoyaltyReward>;
  @useResult
  $Res call({
    String id,
    String customerId,
    String providerId,
    int completedCount,
    bool rewardAvailable,
    DateTime? rewardUsedAt,
    DateTime? cycleStartedAt,
    DateTime? updatedAt,
  });
}

/// @nodoc
class _$SrvLoyaltyRewardCopyWithImpl<$Res, $Val extends SrvLoyaltyReward>
    implements $SrvLoyaltyRewardCopyWith<$Res> {
  _$SrvLoyaltyRewardCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  /// Create a copy of SrvLoyaltyReward
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? id = null,
    Object? customerId = null,
    Object? providerId = null,
    Object? completedCount = null,
    Object? rewardAvailable = null,
    Object? rewardUsedAt = freezed,
    Object? cycleStartedAt = freezed,
    Object? updatedAt = freezed,
  }) {
    return _then(
      _value.copyWith(
            id: null == id
                ? _value.id
                : id // ignore: cast_nullable_to_non_nullable
                      as String,
            customerId: null == customerId
                ? _value.customerId
                : customerId // ignore: cast_nullable_to_non_nullable
                      as String,
            providerId: null == providerId
                ? _value.providerId
                : providerId // ignore: cast_nullable_to_non_nullable
                      as String,
            completedCount: null == completedCount
                ? _value.completedCount
                : completedCount // ignore: cast_nullable_to_non_nullable
                      as int,
            rewardAvailable: null == rewardAvailable
                ? _value.rewardAvailable
                : rewardAvailable // ignore: cast_nullable_to_non_nullable
                      as bool,
            rewardUsedAt: freezed == rewardUsedAt
                ? _value.rewardUsedAt
                : rewardUsedAt // ignore: cast_nullable_to_non_nullable
                      as DateTime?,
            cycleStartedAt: freezed == cycleStartedAt
                ? _value.cycleStartedAt
                : cycleStartedAt // ignore: cast_nullable_to_non_nullable
                      as DateTime?,
            updatedAt: freezed == updatedAt
                ? _value.updatedAt
                : updatedAt // ignore: cast_nullable_to_non_nullable
                      as DateTime?,
          )
          as $Val,
    );
  }
}

/// @nodoc
abstract class _$$SrvLoyaltyRewardImplCopyWith<$Res>
    implements $SrvLoyaltyRewardCopyWith<$Res> {
  factory _$$SrvLoyaltyRewardImplCopyWith(
    _$SrvLoyaltyRewardImpl value,
    $Res Function(_$SrvLoyaltyRewardImpl) then,
  ) = __$$SrvLoyaltyRewardImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call({
    String id,
    String customerId,
    String providerId,
    int completedCount,
    bool rewardAvailable,
    DateTime? rewardUsedAt,
    DateTime? cycleStartedAt,
    DateTime? updatedAt,
  });
}

/// @nodoc
class __$$SrvLoyaltyRewardImplCopyWithImpl<$Res>
    extends _$SrvLoyaltyRewardCopyWithImpl<$Res, _$SrvLoyaltyRewardImpl>
    implements _$$SrvLoyaltyRewardImplCopyWith<$Res> {
  __$$SrvLoyaltyRewardImplCopyWithImpl(
    _$SrvLoyaltyRewardImpl _value,
    $Res Function(_$SrvLoyaltyRewardImpl) _then,
  ) : super(_value, _then);

  /// Create a copy of SrvLoyaltyReward
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? id = null,
    Object? customerId = null,
    Object? providerId = null,
    Object? completedCount = null,
    Object? rewardAvailable = null,
    Object? rewardUsedAt = freezed,
    Object? cycleStartedAt = freezed,
    Object? updatedAt = freezed,
  }) {
    return _then(
      _$SrvLoyaltyRewardImpl(
        id: null == id
            ? _value.id
            : id // ignore: cast_nullable_to_non_nullable
                  as String,
        customerId: null == customerId
            ? _value.customerId
            : customerId // ignore: cast_nullable_to_non_nullable
                  as String,
        providerId: null == providerId
            ? _value.providerId
            : providerId // ignore: cast_nullable_to_non_nullable
                  as String,
        completedCount: null == completedCount
            ? _value.completedCount
            : completedCount // ignore: cast_nullable_to_non_nullable
                  as int,
        rewardAvailable: null == rewardAvailable
            ? _value.rewardAvailable
            : rewardAvailable // ignore: cast_nullable_to_non_nullable
                  as bool,
        rewardUsedAt: freezed == rewardUsedAt
            ? _value.rewardUsedAt
            : rewardUsedAt // ignore: cast_nullable_to_non_nullable
                  as DateTime?,
        cycleStartedAt: freezed == cycleStartedAt
            ? _value.cycleStartedAt
            : cycleStartedAt // ignore: cast_nullable_to_non_nullable
                  as DateTime?,
        updatedAt: freezed == updatedAt
            ? _value.updatedAt
            : updatedAt // ignore: cast_nullable_to_non_nullable
                  as DateTime?,
      ),
    );
  }
}

/// @nodoc

@JsonSerializable(fieldRename: FieldRename.snake)
class _$SrvLoyaltyRewardImpl implements _SrvLoyaltyReward {
  const _$SrvLoyaltyRewardImpl({
    required this.id,
    required this.customerId,
    required this.providerId,
    this.completedCount = 0,
    this.rewardAvailable = false,
    this.rewardUsedAt,
    this.cycleStartedAt,
    this.updatedAt,
  });

  factory _$SrvLoyaltyRewardImpl.fromJson(Map<String, dynamic> json) =>
      _$$SrvLoyaltyRewardImplFromJson(json);

  @override
  final String id;
  @override
  final String customerId;
  @override
  final String providerId;
  @override
  @JsonKey()
  final int completedCount;
  @override
  @JsonKey()
  final bool rewardAvailable;
  @override
  final DateTime? rewardUsedAt;
  @override
  final DateTime? cycleStartedAt;
  @override
  final DateTime? updatedAt;

  @override
  String toString() {
    return 'SrvLoyaltyReward(id: $id, customerId: $customerId, providerId: $providerId, completedCount: $completedCount, rewardAvailable: $rewardAvailable, rewardUsedAt: $rewardUsedAt, cycleStartedAt: $cycleStartedAt, updatedAt: $updatedAt)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$SrvLoyaltyRewardImpl &&
            (identical(other.id, id) || other.id == id) &&
            (identical(other.customerId, customerId) ||
                other.customerId == customerId) &&
            (identical(other.providerId, providerId) ||
                other.providerId == providerId) &&
            (identical(other.completedCount, completedCount) ||
                other.completedCount == completedCount) &&
            (identical(other.rewardAvailable, rewardAvailable) ||
                other.rewardAvailable == rewardAvailable) &&
            (identical(other.rewardUsedAt, rewardUsedAt) ||
                other.rewardUsedAt == rewardUsedAt) &&
            (identical(other.cycleStartedAt, cycleStartedAt) ||
                other.cycleStartedAt == cycleStartedAt) &&
            (identical(other.updatedAt, updatedAt) ||
                other.updatedAt == updatedAt));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode => Object.hash(
    runtimeType,
    id,
    customerId,
    providerId,
    completedCount,
    rewardAvailable,
    rewardUsedAt,
    cycleStartedAt,
    updatedAt,
  );

  /// Create a copy of SrvLoyaltyReward
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$SrvLoyaltyRewardImplCopyWith<_$SrvLoyaltyRewardImpl> get copyWith =>
      __$$SrvLoyaltyRewardImplCopyWithImpl<_$SrvLoyaltyRewardImpl>(
        this,
        _$identity,
      );

  @override
  Map<String, dynamic> toJson() {
    return _$$SrvLoyaltyRewardImplToJson(this);
  }
}

abstract class _SrvLoyaltyReward implements SrvLoyaltyReward {
  const factory _SrvLoyaltyReward({
    required final String id,
    required final String customerId,
    required final String providerId,
    final int completedCount,
    final bool rewardAvailable,
    final DateTime? rewardUsedAt,
    final DateTime? cycleStartedAt,
    final DateTime? updatedAt,
  }) = _$SrvLoyaltyRewardImpl;

  factory _SrvLoyaltyReward.fromJson(Map<String, dynamic> json) =
      _$SrvLoyaltyRewardImpl.fromJson;

  @override
  String get id;
  @override
  String get customerId;
  @override
  String get providerId;
  @override
  int get completedCount;
  @override
  bool get rewardAvailable;
  @override
  DateTime? get rewardUsedAt;
  @override
  DateTime? get cycleStartedAt;
  @override
  DateTime? get updatedAt;

  /// Create a copy of SrvLoyaltyReward
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$SrvLoyaltyRewardImplCopyWith<_$SrvLoyaltyRewardImpl> get copyWith =>
      throw _privateConstructorUsedError;
}
