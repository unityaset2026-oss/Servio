// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'srv_transaction.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

T _$identity<T>(T value) => value;

final _privateConstructorUsedError = UnsupportedError(
  'It seems like you constructed your class using `MyClass._()`. This constructor is only meant to be used by freezed and you are not supposed to need it nor use it.\nPlease check the documentation here for more information: https://github.com/rrousselGit/freezed#adding-getters-and-methods-to-our-models',
);

SrvTransaction _$SrvTransactionFromJson(Map<String, dynamic> json) {
  return _SrvTransaction.fromJson(json);
}

/// @nodoc
mixin _$SrvTransaction {
  String get id => throw _privateConstructorUsedError;
  String? get jobId => throw _privateConstructorUsedError;
  String? get appointmentId => throw _privateConstructorUsedError;
  String? get offerId => throw _privateConstructorUsedError;
  String? get fromProfileId => throw _privateConstructorUsedError;
  String? get toProfileId => throw _privateConstructorUsedError;
  String? get fromProviderId => throw _privateConstructorUsedError;
  String? get toProviderId => throw _privateConstructorUsedError;
  SrvTransactionType get transactionType => throw _privateConstructorUsedError;
  int get pointsAmount => throw _privateConstructorUsedError;
  SrvTransactionStatus get status => throw _privateConstructorUsedError;
  bool get riskFlag => throw _privateConstructorUsedError;
  String? get riskReason => throw _privateConstructorUsedError;
  String? get adminNote => throw _privateConstructorUsedError;
  String get createdBy => throw _privateConstructorUsedError;
  DateTime? get createdAt => throw _privateConstructorUsedError;
  DateTime? get confirmedAt => throw _privateConstructorUsedError;

  /// Serializes this SrvTransaction to a JSON map.
  Map<String, dynamic> toJson() => throw _privateConstructorUsedError;

  /// Create a copy of SrvTransaction
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  $SrvTransactionCopyWith<SrvTransaction> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $SrvTransactionCopyWith<$Res> {
  factory $SrvTransactionCopyWith(
    SrvTransaction value,
    $Res Function(SrvTransaction) then,
  ) = _$SrvTransactionCopyWithImpl<$Res, SrvTransaction>;
  @useResult
  $Res call({
    String id,
    String? jobId,
    String? appointmentId,
    String? offerId,
    String? fromProfileId,
    String? toProfileId,
    String? fromProviderId,
    String? toProviderId,
    SrvTransactionType transactionType,
    int pointsAmount,
    SrvTransactionStatus status,
    bool riskFlag,
    String? riskReason,
    String? adminNote,
    String createdBy,
    DateTime? createdAt,
    DateTime? confirmedAt,
  });
}

/// @nodoc
class _$SrvTransactionCopyWithImpl<$Res, $Val extends SrvTransaction>
    implements $SrvTransactionCopyWith<$Res> {
  _$SrvTransactionCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  /// Create a copy of SrvTransaction
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? id = null,
    Object? jobId = freezed,
    Object? appointmentId = freezed,
    Object? offerId = freezed,
    Object? fromProfileId = freezed,
    Object? toProfileId = freezed,
    Object? fromProviderId = freezed,
    Object? toProviderId = freezed,
    Object? transactionType = null,
    Object? pointsAmount = null,
    Object? status = null,
    Object? riskFlag = null,
    Object? riskReason = freezed,
    Object? adminNote = freezed,
    Object? createdBy = null,
    Object? createdAt = freezed,
    Object? confirmedAt = freezed,
  }) {
    return _then(
      _value.copyWith(
            id: null == id
                ? _value.id
                : id // ignore: cast_nullable_to_non_nullable
                      as String,
            jobId: freezed == jobId
                ? _value.jobId
                : jobId // ignore: cast_nullable_to_non_nullable
                      as String?,
            appointmentId: freezed == appointmentId
                ? _value.appointmentId
                : appointmentId // ignore: cast_nullable_to_non_nullable
                      as String?,
            offerId: freezed == offerId
                ? _value.offerId
                : offerId // ignore: cast_nullable_to_non_nullable
                      as String?,
            fromProfileId: freezed == fromProfileId
                ? _value.fromProfileId
                : fromProfileId // ignore: cast_nullable_to_non_nullable
                      as String?,
            toProfileId: freezed == toProfileId
                ? _value.toProfileId
                : toProfileId // ignore: cast_nullable_to_non_nullable
                      as String?,
            fromProviderId: freezed == fromProviderId
                ? _value.fromProviderId
                : fromProviderId // ignore: cast_nullable_to_non_nullable
                      as String?,
            toProviderId: freezed == toProviderId
                ? _value.toProviderId
                : toProviderId // ignore: cast_nullable_to_non_nullable
                      as String?,
            transactionType: null == transactionType
                ? _value.transactionType
                : transactionType // ignore: cast_nullable_to_non_nullable
                      as SrvTransactionType,
            pointsAmount: null == pointsAmount
                ? _value.pointsAmount
                : pointsAmount // ignore: cast_nullable_to_non_nullable
                      as int,
            status: null == status
                ? _value.status
                : status // ignore: cast_nullable_to_non_nullable
                      as SrvTransactionStatus,
            riskFlag: null == riskFlag
                ? _value.riskFlag
                : riskFlag // ignore: cast_nullable_to_non_nullable
                      as bool,
            riskReason: freezed == riskReason
                ? _value.riskReason
                : riskReason // ignore: cast_nullable_to_non_nullable
                      as String?,
            adminNote: freezed == adminNote
                ? _value.adminNote
                : adminNote // ignore: cast_nullable_to_non_nullable
                      as String?,
            createdBy: null == createdBy
                ? _value.createdBy
                : createdBy // ignore: cast_nullable_to_non_nullable
                      as String,
            createdAt: freezed == createdAt
                ? _value.createdAt
                : createdAt // ignore: cast_nullable_to_non_nullable
                      as DateTime?,
            confirmedAt: freezed == confirmedAt
                ? _value.confirmedAt
                : confirmedAt // ignore: cast_nullable_to_non_nullable
                      as DateTime?,
          )
          as $Val,
    );
  }
}

/// @nodoc
abstract class _$$SrvTransactionImplCopyWith<$Res>
    implements $SrvTransactionCopyWith<$Res> {
  factory _$$SrvTransactionImplCopyWith(
    _$SrvTransactionImpl value,
    $Res Function(_$SrvTransactionImpl) then,
  ) = __$$SrvTransactionImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call({
    String id,
    String? jobId,
    String? appointmentId,
    String? offerId,
    String? fromProfileId,
    String? toProfileId,
    String? fromProviderId,
    String? toProviderId,
    SrvTransactionType transactionType,
    int pointsAmount,
    SrvTransactionStatus status,
    bool riskFlag,
    String? riskReason,
    String? adminNote,
    String createdBy,
    DateTime? createdAt,
    DateTime? confirmedAt,
  });
}

/// @nodoc
class __$$SrvTransactionImplCopyWithImpl<$Res>
    extends _$SrvTransactionCopyWithImpl<$Res, _$SrvTransactionImpl>
    implements _$$SrvTransactionImplCopyWith<$Res> {
  __$$SrvTransactionImplCopyWithImpl(
    _$SrvTransactionImpl _value,
    $Res Function(_$SrvTransactionImpl) _then,
  ) : super(_value, _then);

  /// Create a copy of SrvTransaction
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? id = null,
    Object? jobId = freezed,
    Object? appointmentId = freezed,
    Object? offerId = freezed,
    Object? fromProfileId = freezed,
    Object? toProfileId = freezed,
    Object? fromProviderId = freezed,
    Object? toProviderId = freezed,
    Object? transactionType = null,
    Object? pointsAmount = null,
    Object? status = null,
    Object? riskFlag = null,
    Object? riskReason = freezed,
    Object? adminNote = freezed,
    Object? createdBy = null,
    Object? createdAt = freezed,
    Object? confirmedAt = freezed,
  }) {
    return _then(
      _$SrvTransactionImpl(
        id: null == id
            ? _value.id
            : id // ignore: cast_nullable_to_non_nullable
                  as String,
        jobId: freezed == jobId
            ? _value.jobId
            : jobId // ignore: cast_nullable_to_non_nullable
                  as String?,
        appointmentId: freezed == appointmentId
            ? _value.appointmentId
            : appointmentId // ignore: cast_nullable_to_non_nullable
                  as String?,
        offerId: freezed == offerId
            ? _value.offerId
            : offerId // ignore: cast_nullable_to_non_nullable
                  as String?,
        fromProfileId: freezed == fromProfileId
            ? _value.fromProfileId
            : fromProfileId // ignore: cast_nullable_to_non_nullable
                  as String?,
        toProfileId: freezed == toProfileId
            ? _value.toProfileId
            : toProfileId // ignore: cast_nullable_to_non_nullable
                  as String?,
        fromProviderId: freezed == fromProviderId
            ? _value.fromProviderId
            : fromProviderId // ignore: cast_nullable_to_non_nullable
                  as String?,
        toProviderId: freezed == toProviderId
            ? _value.toProviderId
            : toProviderId // ignore: cast_nullable_to_non_nullable
                  as String?,
        transactionType: null == transactionType
            ? _value.transactionType
            : transactionType // ignore: cast_nullable_to_non_nullable
                  as SrvTransactionType,
        pointsAmount: null == pointsAmount
            ? _value.pointsAmount
            : pointsAmount // ignore: cast_nullable_to_non_nullable
                  as int,
        status: null == status
            ? _value.status
            : status // ignore: cast_nullable_to_non_nullable
                  as SrvTransactionStatus,
        riskFlag: null == riskFlag
            ? _value.riskFlag
            : riskFlag // ignore: cast_nullable_to_non_nullable
                  as bool,
        riskReason: freezed == riskReason
            ? _value.riskReason
            : riskReason // ignore: cast_nullable_to_non_nullable
                  as String?,
        adminNote: freezed == adminNote
            ? _value.adminNote
            : adminNote // ignore: cast_nullable_to_non_nullable
                  as String?,
        createdBy: null == createdBy
            ? _value.createdBy
            : createdBy // ignore: cast_nullable_to_non_nullable
                  as String,
        createdAt: freezed == createdAt
            ? _value.createdAt
            : createdAt // ignore: cast_nullable_to_non_nullable
                  as DateTime?,
        confirmedAt: freezed == confirmedAt
            ? _value.confirmedAt
            : confirmedAt // ignore: cast_nullable_to_non_nullable
                  as DateTime?,
      ),
    );
  }
}

/// @nodoc

@JsonSerializable(fieldRename: FieldRename.snake)
class _$SrvTransactionImpl implements _SrvTransaction {
  const _$SrvTransactionImpl({
    required this.id,
    this.jobId,
    this.appointmentId,
    this.offerId,
    this.fromProfileId,
    this.toProfileId,
    this.fromProviderId,
    this.toProviderId,
    required this.transactionType,
    required this.pointsAmount,
    this.status = SrvTransactionStatus.approved,
    this.riskFlag = false,
    this.riskReason,
    this.adminNote,
    this.createdBy = 'system',
    this.createdAt,
    this.confirmedAt,
  });

  factory _$SrvTransactionImpl.fromJson(Map<String, dynamic> json) =>
      _$$SrvTransactionImplFromJson(json);

  @override
  final String id;
  @override
  final String? jobId;
  @override
  final String? appointmentId;
  @override
  final String? offerId;
  @override
  final String? fromProfileId;
  @override
  final String? toProfileId;
  @override
  final String? fromProviderId;
  @override
  final String? toProviderId;
  @override
  final SrvTransactionType transactionType;
  @override
  final int pointsAmount;
  @override
  @JsonKey()
  final SrvTransactionStatus status;
  @override
  @JsonKey()
  final bool riskFlag;
  @override
  final String? riskReason;
  @override
  final String? adminNote;
  @override
  @JsonKey()
  final String createdBy;
  @override
  final DateTime? createdAt;
  @override
  final DateTime? confirmedAt;

  @override
  String toString() {
    return 'SrvTransaction(id: $id, jobId: $jobId, appointmentId: $appointmentId, offerId: $offerId, fromProfileId: $fromProfileId, toProfileId: $toProfileId, fromProviderId: $fromProviderId, toProviderId: $toProviderId, transactionType: $transactionType, pointsAmount: $pointsAmount, status: $status, riskFlag: $riskFlag, riskReason: $riskReason, adminNote: $adminNote, createdBy: $createdBy, createdAt: $createdAt, confirmedAt: $confirmedAt)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$SrvTransactionImpl &&
            (identical(other.id, id) || other.id == id) &&
            (identical(other.jobId, jobId) || other.jobId == jobId) &&
            (identical(other.appointmentId, appointmentId) ||
                other.appointmentId == appointmentId) &&
            (identical(other.offerId, offerId) || other.offerId == offerId) &&
            (identical(other.fromProfileId, fromProfileId) ||
                other.fromProfileId == fromProfileId) &&
            (identical(other.toProfileId, toProfileId) ||
                other.toProfileId == toProfileId) &&
            (identical(other.fromProviderId, fromProviderId) ||
                other.fromProviderId == fromProviderId) &&
            (identical(other.toProviderId, toProviderId) ||
                other.toProviderId == toProviderId) &&
            (identical(other.transactionType, transactionType) ||
                other.transactionType == transactionType) &&
            (identical(other.pointsAmount, pointsAmount) ||
                other.pointsAmount == pointsAmount) &&
            (identical(other.status, status) || other.status == status) &&
            (identical(other.riskFlag, riskFlag) ||
                other.riskFlag == riskFlag) &&
            (identical(other.riskReason, riskReason) ||
                other.riskReason == riskReason) &&
            (identical(other.adminNote, adminNote) ||
                other.adminNote == adminNote) &&
            (identical(other.createdBy, createdBy) ||
                other.createdBy == createdBy) &&
            (identical(other.createdAt, createdAt) ||
                other.createdAt == createdAt) &&
            (identical(other.confirmedAt, confirmedAt) ||
                other.confirmedAt == confirmedAt));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode => Object.hash(
    runtimeType,
    id,
    jobId,
    appointmentId,
    offerId,
    fromProfileId,
    toProfileId,
    fromProviderId,
    toProviderId,
    transactionType,
    pointsAmount,
    status,
    riskFlag,
    riskReason,
    adminNote,
    createdBy,
    createdAt,
    confirmedAt,
  );

  /// Create a copy of SrvTransaction
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$SrvTransactionImplCopyWith<_$SrvTransactionImpl> get copyWith =>
      __$$SrvTransactionImplCopyWithImpl<_$SrvTransactionImpl>(
        this,
        _$identity,
      );

  @override
  Map<String, dynamic> toJson() {
    return _$$SrvTransactionImplToJson(this);
  }
}

abstract class _SrvTransaction implements SrvTransaction {
  const factory _SrvTransaction({
    required final String id,
    final String? jobId,
    final String? appointmentId,
    final String? offerId,
    final String? fromProfileId,
    final String? toProfileId,
    final String? fromProviderId,
    final String? toProviderId,
    required final SrvTransactionType transactionType,
    required final int pointsAmount,
    final SrvTransactionStatus status,
    final bool riskFlag,
    final String? riskReason,
    final String? adminNote,
    final String createdBy,
    final DateTime? createdAt,
    final DateTime? confirmedAt,
  }) = _$SrvTransactionImpl;

  factory _SrvTransaction.fromJson(Map<String, dynamic> json) =
      _$SrvTransactionImpl.fromJson;

  @override
  String get id;
  @override
  String? get jobId;
  @override
  String? get appointmentId;
  @override
  String? get offerId;
  @override
  String? get fromProfileId;
  @override
  String? get toProfileId;
  @override
  String? get fromProviderId;
  @override
  String? get toProviderId;
  @override
  SrvTransactionType get transactionType;
  @override
  int get pointsAmount;
  @override
  SrvTransactionStatus get status;
  @override
  bool get riskFlag;
  @override
  String? get riskReason;
  @override
  String? get adminNote;
  @override
  String get createdBy;
  @override
  DateTime? get createdAt;
  @override
  DateTime? get confirmedAt;

  /// Create a copy of SrvTransaction
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$SrvTransactionImplCopyWith<_$SrvTransactionImpl> get copyWith =>
      throw _privateConstructorUsedError;
}
