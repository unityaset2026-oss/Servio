// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'srv_wallet.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

T _$identity<T>(T value) => value;

final _privateConstructorUsedError = UnsupportedError(
  'It seems like you constructed your class using `MyClass._()`. This constructor is only meant to be used by freezed and you are not supposed to need it nor use it.\nPlease check the documentation here for more information: https://github.com/rrousselGit/freezed#adding-getters-and-methods-to-our-models',
);

SrvWallet _$SrvWalletFromJson(Map<String, dynamic> json) {
  return _SrvWallet.fromJson(json);
}

/// @nodoc
mixin _$SrvWallet {
  String get id => throw _privateConstructorUsedError;
  String get profileId => throw _privateConstructorUsedError;
  String? get providerId => throw _privateConstructorUsedError;
  String get role => throw _privateConstructorUsedError;
  int get totalPoints => throw _privateConstructorUsedError;
  int get availablePoints => throw _privateConstructorUsedError;
  int get pendingPoints => throw _privateConstructorUsedError;
  int get spentPoints => throw _privateConstructorUsedError;
  int get frozenPoints => throw _privateConstructorUsedError;
  DateTime? get createdAt => throw _privateConstructorUsedError;
  DateTime? get updatedAt => throw _privateConstructorUsedError;

  /// Serializes this SrvWallet to a JSON map.
  Map<String, dynamic> toJson() => throw _privateConstructorUsedError;

  /// Create a copy of SrvWallet
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  $SrvWalletCopyWith<SrvWallet> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $SrvWalletCopyWith<$Res> {
  factory $SrvWalletCopyWith(SrvWallet value, $Res Function(SrvWallet) then) =
      _$SrvWalletCopyWithImpl<$Res, SrvWallet>;
  @useResult
  $Res call({
    String id,
    String profileId,
    String? providerId,
    String role,
    int totalPoints,
    int availablePoints,
    int pendingPoints,
    int spentPoints,
    int frozenPoints,
    DateTime? createdAt,
    DateTime? updatedAt,
  });
}

/// @nodoc
class _$SrvWalletCopyWithImpl<$Res, $Val extends SrvWallet>
    implements $SrvWalletCopyWith<$Res> {
  _$SrvWalletCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  /// Create a copy of SrvWallet
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? id = null,
    Object? profileId = null,
    Object? providerId = freezed,
    Object? role = null,
    Object? totalPoints = null,
    Object? availablePoints = null,
    Object? pendingPoints = null,
    Object? spentPoints = null,
    Object? frozenPoints = null,
    Object? createdAt = freezed,
    Object? updatedAt = freezed,
  }) {
    return _then(
      _value.copyWith(
            id: null == id
                ? _value.id
                : id // ignore: cast_nullable_to_non_nullable
                      as String,
            profileId: null == profileId
                ? _value.profileId
                : profileId // ignore: cast_nullable_to_non_nullable
                      as String,
            providerId: freezed == providerId
                ? _value.providerId
                : providerId // ignore: cast_nullable_to_non_nullable
                      as String?,
            role: null == role
                ? _value.role
                : role // ignore: cast_nullable_to_non_nullable
                      as String,
            totalPoints: null == totalPoints
                ? _value.totalPoints
                : totalPoints // ignore: cast_nullable_to_non_nullable
                      as int,
            availablePoints: null == availablePoints
                ? _value.availablePoints
                : availablePoints // ignore: cast_nullable_to_non_nullable
                      as int,
            pendingPoints: null == pendingPoints
                ? _value.pendingPoints
                : pendingPoints // ignore: cast_nullable_to_non_nullable
                      as int,
            spentPoints: null == spentPoints
                ? _value.spentPoints
                : spentPoints // ignore: cast_nullable_to_non_nullable
                      as int,
            frozenPoints: null == frozenPoints
                ? _value.frozenPoints
                : frozenPoints // ignore: cast_nullable_to_non_nullable
                      as int,
            createdAt: freezed == createdAt
                ? _value.createdAt
                : createdAt // ignore: cast_nullable_to_non_nullable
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
abstract class _$$SrvWalletImplCopyWith<$Res>
    implements $SrvWalletCopyWith<$Res> {
  factory _$$SrvWalletImplCopyWith(
    _$SrvWalletImpl value,
    $Res Function(_$SrvWalletImpl) then,
  ) = __$$SrvWalletImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call({
    String id,
    String profileId,
    String? providerId,
    String role,
    int totalPoints,
    int availablePoints,
    int pendingPoints,
    int spentPoints,
    int frozenPoints,
    DateTime? createdAt,
    DateTime? updatedAt,
  });
}

/// @nodoc
class __$$SrvWalletImplCopyWithImpl<$Res>
    extends _$SrvWalletCopyWithImpl<$Res, _$SrvWalletImpl>
    implements _$$SrvWalletImplCopyWith<$Res> {
  __$$SrvWalletImplCopyWithImpl(
    _$SrvWalletImpl _value,
    $Res Function(_$SrvWalletImpl) _then,
  ) : super(_value, _then);

  /// Create a copy of SrvWallet
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? id = null,
    Object? profileId = null,
    Object? providerId = freezed,
    Object? role = null,
    Object? totalPoints = null,
    Object? availablePoints = null,
    Object? pendingPoints = null,
    Object? spentPoints = null,
    Object? frozenPoints = null,
    Object? createdAt = freezed,
    Object? updatedAt = freezed,
  }) {
    return _then(
      _$SrvWalletImpl(
        id: null == id
            ? _value.id
            : id // ignore: cast_nullable_to_non_nullable
                  as String,
        profileId: null == profileId
            ? _value.profileId
            : profileId // ignore: cast_nullable_to_non_nullable
                  as String,
        providerId: freezed == providerId
            ? _value.providerId
            : providerId // ignore: cast_nullable_to_non_nullable
                  as String?,
        role: null == role
            ? _value.role
            : role // ignore: cast_nullable_to_non_nullable
                  as String,
        totalPoints: null == totalPoints
            ? _value.totalPoints
            : totalPoints // ignore: cast_nullable_to_non_nullable
                  as int,
        availablePoints: null == availablePoints
            ? _value.availablePoints
            : availablePoints // ignore: cast_nullable_to_non_nullable
                  as int,
        pendingPoints: null == pendingPoints
            ? _value.pendingPoints
            : pendingPoints // ignore: cast_nullable_to_non_nullable
                  as int,
        spentPoints: null == spentPoints
            ? _value.spentPoints
            : spentPoints // ignore: cast_nullable_to_non_nullable
                  as int,
        frozenPoints: null == frozenPoints
            ? _value.frozenPoints
            : frozenPoints // ignore: cast_nullable_to_non_nullable
                  as int,
        createdAt: freezed == createdAt
            ? _value.createdAt
            : createdAt // ignore: cast_nullable_to_non_nullable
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
class _$SrvWalletImpl implements _SrvWallet {
  const _$SrvWalletImpl({
    required this.id,
    required this.profileId,
    this.providerId,
    required this.role,
    this.totalPoints = 0,
    this.availablePoints = 0,
    this.pendingPoints = 0,
    this.spentPoints = 0,
    this.frozenPoints = 0,
    this.createdAt,
    this.updatedAt,
  });

  factory _$SrvWalletImpl.fromJson(Map<String, dynamic> json) =>
      _$$SrvWalletImplFromJson(json);

  @override
  final String id;
  @override
  final String profileId;
  @override
  final String? providerId;
  @override
  final String role;
  @override
  @JsonKey()
  final int totalPoints;
  @override
  @JsonKey()
  final int availablePoints;
  @override
  @JsonKey()
  final int pendingPoints;
  @override
  @JsonKey()
  final int spentPoints;
  @override
  @JsonKey()
  final int frozenPoints;
  @override
  final DateTime? createdAt;
  @override
  final DateTime? updatedAt;

  @override
  String toString() {
    return 'SrvWallet(id: $id, profileId: $profileId, providerId: $providerId, role: $role, totalPoints: $totalPoints, availablePoints: $availablePoints, pendingPoints: $pendingPoints, spentPoints: $spentPoints, frozenPoints: $frozenPoints, createdAt: $createdAt, updatedAt: $updatedAt)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$SrvWalletImpl &&
            (identical(other.id, id) || other.id == id) &&
            (identical(other.profileId, profileId) ||
                other.profileId == profileId) &&
            (identical(other.providerId, providerId) ||
                other.providerId == providerId) &&
            (identical(other.role, role) || other.role == role) &&
            (identical(other.totalPoints, totalPoints) ||
                other.totalPoints == totalPoints) &&
            (identical(other.availablePoints, availablePoints) ||
                other.availablePoints == availablePoints) &&
            (identical(other.pendingPoints, pendingPoints) ||
                other.pendingPoints == pendingPoints) &&
            (identical(other.spentPoints, spentPoints) ||
                other.spentPoints == spentPoints) &&
            (identical(other.frozenPoints, frozenPoints) ||
                other.frozenPoints == frozenPoints) &&
            (identical(other.createdAt, createdAt) ||
                other.createdAt == createdAt) &&
            (identical(other.updatedAt, updatedAt) ||
                other.updatedAt == updatedAt));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode => Object.hash(
    runtimeType,
    id,
    profileId,
    providerId,
    role,
    totalPoints,
    availablePoints,
    pendingPoints,
    spentPoints,
    frozenPoints,
    createdAt,
    updatedAt,
  );

  /// Create a copy of SrvWallet
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$SrvWalletImplCopyWith<_$SrvWalletImpl> get copyWith =>
      __$$SrvWalletImplCopyWithImpl<_$SrvWalletImpl>(this, _$identity);

  @override
  Map<String, dynamic> toJson() {
    return _$$SrvWalletImplToJson(this);
  }
}

abstract class _SrvWallet implements SrvWallet {
  const factory _SrvWallet({
    required final String id,
    required final String profileId,
    final String? providerId,
    required final String role,
    final int totalPoints,
    final int availablePoints,
    final int pendingPoints,
    final int spentPoints,
    final int frozenPoints,
    final DateTime? createdAt,
    final DateTime? updatedAt,
  }) = _$SrvWalletImpl;

  factory _SrvWallet.fromJson(Map<String, dynamic> json) =
      _$SrvWalletImpl.fromJson;

  @override
  String get id;
  @override
  String get profileId;
  @override
  String? get providerId;
  @override
  String get role;
  @override
  int get totalPoints;
  @override
  int get availablePoints;
  @override
  int get pendingPoints;
  @override
  int get spentPoints;
  @override
  int get frozenPoints;
  @override
  DateTime? get createdAt;
  @override
  DateTime? get updatedAt;

  /// Create a copy of SrvWallet
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$SrvWalletImplCopyWith<_$SrvWalletImpl> get copyWith =>
      throw _privateConstructorUsedError;
}
