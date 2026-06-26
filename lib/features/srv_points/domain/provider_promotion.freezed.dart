// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'provider_promotion.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

T _$identity<T>(T value) => value;

final _privateConstructorUsedError = UnsupportedError(
  'It seems like you constructed your class using `MyClass._()`. This constructor is only meant to be used by freezed and you are not supposed to need it nor use it.\nPlease check the documentation here for more information: https://github.com/rrousselGit/freezed#adding-getters-and-methods-to-our-models',
);

ProviderPromotion _$ProviderPromotionFromJson(Map<String, dynamic> json) {
  return _ProviderPromotion.fromJson(json);
}

/// @nodoc
mixin _$ProviderPromotion {
  String get id => throw _privateConstructorUsedError;
  String get providerId => throw _privateConstructorUsedError;
  String get promotionType => throw _privateConstructorUsedError;
  String? get campaignId => throw _privateConstructorUsedError;
  int get pointsSpent => throw _privateConstructorUsedError;
  DateTime get startTime => throw _privateConstructorUsedError;
  DateTime get endTime => throw _privateConstructorUsedError;
  ProviderPromotionStatus get status => throw _privateConstructorUsedError;
  DateTime? get createdAt => throw _privateConstructorUsedError;

  /// Serializes this ProviderPromotion to a JSON map.
  Map<String, dynamic> toJson() => throw _privateConstructorUsedError;

  /// Create a copy of ProviderPromotion
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  $ProviderPromotionCopyWith<ProviderPromotion> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $ProviderPromotionCopyWith<$Res> {
  factory $ProviderPromotionCopyWith(
    ProviderPromotion value,
    $Res Function(ProviderPromotion) then,
  ) = _$ProviderPromotionCopyWithImpl<$Res, ProviderPromotion>;
  @useResult
  $Res call({
    String id,
    String providerId,
    String promotionType,
    String? campaignId,
    int pointsSpent,
    DateTime startTime,
    DateTime endTime,
    ProviderPromotionStatus status,
    DateTime? createdAt,
  });
}

/// @nodoc
class _$ProviderPromotionCopyWithImpl<$Res, $Val extends ProviderPromotion>
    implements $ProviderPromotionCopyWith<$Res> {
  _$ProviderPromotionCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  /// Create a copy of ProviderPromotion
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? id = null,
    Object? providerId = null,
    Object? promotionType = null,
    Object? campaignId = freezed,
    Object? pointsSpent = null,
    Object? startTime = null,
    Object? endTime = null,
    Object? status = null,
    Object? createdAt = freezed,
  }) {
    return _then(
      _value.copyWith(
            id: null == id
                ? _value.id
                : id // ignore: cast_nullable_to_non_nullable
                      as String,
            providerId: null == providerId
                ? _value.providerId
                : providerId // ignore: cast_nullable_to_non_nullable
                      as String,
            promotionType: null == promotionType
                ? _value.promotionType
                : promotionType // ignore: cast_nullable_to_non_nullable
                      as String,
            campaignId: freezed == campaignId
                ? _value.campaignId
                : campaignId // ignore: cast_nullable_to_non_nullable
                      as String?,
            pointsSpent: null == pointsSpent
                ? _value.pointsSpent
                : pointsSpent // ignore: cast_nullable_to_non_nullable
                      as int,
            startTime: null == startTime
                ? _value.startTime
                : startTime // ignore: cast_nullable_to_non_nullable
                      as DateTime,
            endTime: null == endTime
                ? _value.endTime
                : endTime // ignore: cast_nullable_to_non_nullable
                      as DateTime,
            status: null == status
                ? _value.status
                : status // ignore: cast_nullable_to_non_nullable
                      as ProviderPromotionStatus,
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
abstract class _$$ProviderPromotionImplCopyWith<$Res>
    implements $ProviderPromotionCopyWith<$Res> {
  factory _$$ProviderPromotionImplCopyWith(
    _$ProviderPromotionImpl value,
    $Res Function(_$ProviderPromotionImpl) then,
  ) = __$$ProviderPromotionImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call({
    String id,
    String providerId,
    String promotionType,
    String? campaignId,
    int pointsSpent,
    DateTime startTime,
    DateTime endTime,
    ProviderPromotionStatus status,
    DateTime? createdAt,
  });
}

/// @nodoc
class __$$ProviderPromotionImplCopyWithImpl<$Res>
    extends _$ProviderPromotionCopyWithImpl<$Res, _$ProviderPromotionImpl>
    implements _$$ProviderPromotionImplCopyWith<$Res> {
  __$$ProviderPromotionImplCopyWithImpl(
    _$ProviderPromotionImpl _value,
    $Res Function(_$ProviderPromotionImpl) _then,
  ) : super(_value, _then);

  /// Create a copy of ProviderPromotion
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? id = null,
    Object? providerId = null,
    Object? promotionType = null,
    Object? campaignId = freezed,
    Object? pointsSpent = null,
    Object? startTime = null,
    Object? endTime = null,
    Object? status = null,
    Object? createdAt = freezed,
  }) {
    return _then(
      _$ProviderPromotionImpl(
        id: null == id
            ? _value.id
            : id // ignore: cast_nullable_to_non_nullable
                  as String,
        providerId: null == providerId
            ? _value.providerId
            : providerId // ignore: cast_nullable_to_non_nullable
                  as String,
        promotionType: null == promotionType
            ? _value.promotionType
            : promotionType // ignore: cast_nullable_to_non_nullable
                  as String,
        campaignId: freezed == campaignId
            ? _value.campaignId
            : campaignId // ignore: cast_nullable_to_non_nullable
                  as String?,
        pointsSpent: null == pointsSpent
            ? _value.pointsSpent
            : pointsSpent // ignore: cast_nullable_to_non_nullable
                  as int,
        startTime: null == startTime
            ? _value.startTime
            : startTime // ignore: cast_nullable_to_non_nullable
                  as DateTime,
        endTime: null == endTime
            ? _value.endTime
            : endTime // ignore: cast_nullable_to_non_nullable
                  as DateTime,
        status: null == status
            ? _value.status
            : status // ignore: cast_nullable_to_non_nullable
                  as ProviderPromotionStatus,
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
class _$ProviderPromotionImpl implements _ProviderPromotion {
  const _$ProviderPromotionImpl({
    required this.id,
    required this.providerId,
    required this.promotionType,
    this.campaignId,
    required this.pointsSpent,
    required this.startTime,
    required this.endTime,
    this.status = ProviderPromotionStatus.active,
    this.createdAt,
  });

  factory _$ProviderPromotionImpl.fromJson(Map<String, dynamic> json) =>
      _$$ProviderPromotionImplFromJson(json);

  @override
  final String id;
  @override
  final String providerId;
  @override
  final String promotionType;
  @override
  final String? campaignId;
  @override
  final int pointsSpent;
  @override
  final DateTime startTime;
  @override
  final DateTime endTime;
  @override
  @JsonKey()
  final ProviderPromotionStatus status;
  @override
  final DateTime? createdAt;

  @override
  String toString() {
    return 'ProviderPromotion(id: $id, providerId: $providerId, promotionType: $promotionType, campaignId: $campaignId, pointsSpent: $pointsSpent, startTime: $startTime, endTime: $endTime, status: $status, createdAt: $createdAt)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$ProviderPromotionImpl &&
            (identical(other.id, id) || other.id == id) &&
            (identical(other.providerId, providerId) ||
                other.providerId == providerId) &&
            (identical(other.promotionType, promotionType) ||
                other.promotionType == promotionType) &&
            (identical(other.campaignId, campaignId) ||
                other.campaignId == campaignId) &&
            (identical(other.pointsSpent, pointsSpent) ||
                other.pointsSpent == pointsSpent) &&
            (identical(other.startTime, startTime) ||
                other.startTime == startTime) &&
            (identical(other.endTime, endTime) || other.endTime == endTime) &&
            (identical(other.status, status) || other.status == status) &&
            (identical(other.createdAt, createdAt) ||
                other.createdAt == createdAt));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode => Object.hash(
    runtimeType,
    id,
    providerId,
    promotionType,
    campaignId,
    pointsSpent,
    startTime,
    endTime,
    status,
    createdAt,
  );

  /// Create a copy of ProviderPromotion
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$ProviderPromotionImplCopyWith<_$ProviderPromotionImpl> get copyWith =>
      __$$ProviderPromotionImplCopyWithImpl<_$ProviderPromotionImpl>(
        this,
        _$identity,
      );

  @override
  Map<String, dynamic> toJson() {
    return _$$ProviderPromotionImplToJson(this);
  }
}

abstract class _ProviderPromotion implements ProviderPromotion {
  const factory _ProviderPromotion({
    required final String id,
    required final String providerId,
    required final String promotionType,
    final String? campaignId,
    required final int pointsSpent,
    required final DateTime startTime,
    required final DateTime endTime,
    final ProviderPromotionStatus status,
    final DateTime? createdAt,
  }) = _$ProviderPromotionImpl;

  factory _ProviderPromotion.fromJson(Map<String, dynamic> json) =
      _$ProviderPromotionImpl.fromJson;

  @override
  String get id;
  @override
  String get providerId;
  @override
  String get promotionType;
  @override
  String? get campaignId;
  @override
  int get pointsSpent;
  @override
  DateTime get startTime;
  @override
  DateTime get endTime;
  @override
  ProviderPromotionStatus get status;
  @override
  DateTime? get createdAt;

  /// Create a copy of ProviderPromotion
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$ProviderPromotionImplCopyWith<_$ProviderPromotionImpl> get copyWith =>
      throw _privateConstructorUsedError;
}
