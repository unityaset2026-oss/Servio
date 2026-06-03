// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'refund_request.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

T _$identity<T>(T value) => value;

final _privateConstructorUsedError = UnsupportedError(
  'It seems like you constructed your class using `MyClass._()`. This constructor is only meant to be used by freezed and you are not supposed to need it nor use it.\nPlease check the documentation here for more information: https://github.com/rrousselGit/freezed#adding-getters-and-methods-to-our-models',
);

RefundRequest _$RefundRequestFromJson(Map<String, dynamic> json) {
  return _RefundRequest.fromJson(json);
}

/// @nodoc
mixin _$RefundRequest {
  String get id => throw _privateConstructorUsedError;
  String get transactionId => throw _privateConstructorUsedError;
  String get jobId => throw _privateConstructorUsedError;
  String get requestedBy => throw _privateConstructorUsedError;
  String get reason => throw _privateConstructorUsedError;
  double get amount => throw _privateConstructorUsedError;
  RefundStatus get status => throw _privateConstructorUsedError;
  String? get adminNote => throw _privateConstructorUsedError;
  String? get iyzicoRefundId => throw _privateConstructorUsedError;
  DateTime? get processedAt => throw _privateConstructorUsedError;
  DateTime? get createdAt => throw _privateConstructorUsedError;

  /// Serializes this RefundRequest to a JSON map.
  Map<String, dynamic> toJson() => throw _privateConstructorUsedError;

  /// Create a copy of RefundRequest
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  $RefundRequestCopyWith<RefundRequest> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $RefundRequestCopyWith<$Res> {
  factory $RefundRequestCopyWith(
    RefundRequest value,
    $Res Function(RefundRequest) then,
  ) = _$RefundRequestCopyWithImpl<$Res, RefundRequest>;
  @useResult
  $Res call({
    String id,
    String transactionId,
    String jobId,
    String requestedBy,
    String reason,
    double amount,
    RefundStatus status,
    String? adminNote,
    String? iyzicoRefundId,
    DateTime? processedAt,
    DateTime? createdAt,
  });
}

/// @nodoc
class _$RefundRequestCopyWithImpl<$Res, $Val extends RefundRequest>
    implements $RefundRequestCopyWith<$Res> {
  _$RefundRequestCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  /// Create a copy of RefundRequest
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? id = null,
    Object? transactionId = null,
    Object? jobId = null,
    Object? requestedBy = null,
    Object? reason = null,
    Object? amount = null,
    Object? status = null,
    Object? adminNote = freezed,
    Object? iyzicoRefundId = freezed,
    Object? processedAt = freezed,
    Object? createdAt = freezed,
  }) {
    return _then(
      _value.copyWith(
            id: null == id
                ? _value.id
                : id // ignore: cast_nullable_to_non_nullable
                      as String,
            transactionId: null == transactionId
                ? _value.transactionId
                : transactionId // ignore: cast_nullable_to_non_nullable
                      as String,
            jobId: null == jobId
                ? _value.jobId
                : jobId // ignore: cast_nullable_to_non_nullable
                      as String,
            requestedBy: null == requestedBy
                ? _value.requestedBy
                : requestedBy // ignore: cast_nullable_to_non_nullable
                      as String,
            reason: null == reason
                ? _value.reason
                : reason // ignore: cast_nullable_to_non_nullable
                      as String,
            amount: null == amount
                ? _value.amount
                : amount // ignore: cast_nullable_to_non_nullable
                      as double,
            status: null == status
                ? _value.status
                : status // ignore: cast_nullable_to_non_nullable
                      as RefundStatus,
            adminNote: freezed == adminNote
                ? _value.adminNote
                : adminNote // ignore: cast_nullable_to_non_nullable
                      as String?,
            iyzicoRefundId: freezed == iyzicoRefundId
                ? _value.iyzicoRefundId
                : iyzicoRefundId // ignore: cast_nullable_to_non_nullable
                      as String?,
            processedAt: freezed == processedAt
                ? _value.processedAt
                : processedAt // ignore: cast_nullable_to_non_nullable
                      as DateTime?,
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
abstract class _$$RefundRequestImplCopyWith<$Res>
    implements $RefundRequestCopyWith<$Res> {
  factory _$$RefundRequestImplCopyWith(
    _$RefundRequestImpl value,
    $Res Function(_$RefundRequestImpl) then,
  ) = __$$RefundRequestImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call({
    String id,
    String transactionId,
    String jobId,
    String requestedBy,
    String reason,
    double amount,
    RefundStatus status,
    String? adminNote,
    String? iyzicoRefundId,
    DateTime? processedAt,
    DateTime? createdAt,
  });
}

/// @nodoc
class __$$RefundRequestImplCopyWithImpl<$Res>
    extends _$RefundRequestCopyWithImpl<$Res, _$RefundRequestImpl>
    implements _$$RefundRequestImplCopyWith<$Res> {
  __$$RefundRequestImplCopyWithImpl(
    _$RefundRequestImpl _value,
    $Res Function(_$RefundRequestImpl) _then,
  ) : super(_value, _then);

  /// Create a copy of RefundRequest
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? id = null,
    Object? transactionId = null,
    Object? jobId = null,
    Object? requestedBy = null,
    Object? reason = null,
    Object? amount = null,
    Object? status = null,
    Object? adminNote = freezed,
    Object? iyzicoRefundId = freezed,
    Object? processedAt = freezed,
    Object? createdAt = freezed,
  }) {
    return _then(
      _$RefundRequestImpl(
        id: null == id
            ? _value.id
            : id // ignore: cast_nullable_to_non_nullable
                  as String,
        transactionId: null == transactionId
            ? _value.transactionId
            : transactionId // ignore: cast_nullable_to_non_nullable
                  as String,
        jobId: null == jobId
            ? _value.jobId
            : jobId // ignore: cast_nullable_to_non_nullable
                  as String,
        requestedBy: null == requestedBy
            ? _value.requestedBy
            : requestedBy // ignore: cast_nullable_to_non_nullable
                  as String,
        reason: null == reason
            ? _value.reason
            : reason // ignore: cast_nullable_to_non_nullable
                  as String,
        amount: null == amount
            ? _value.amount
            : amount // ignore: cast_nullable_to_non_nullable
                  as double,
        status: null == status
            ? _value.status
            : status // ignore: cast_nullable_to_non_nullable
                  as RefundStatus,
        adminNote: freezed == adminNote
            ? _value.adminNote
            : adminNote // ignore: cast_nullable_to_non_nullable
                  as String?,
        iyzicoRefundId: freezed == iyzicoRefundId
            ? _value.iyzicoRefundId
            : iyzicoRefundId // ignore: cast_nullable_to_non_nullable
                  as String?,
        processedAt: freezed == processedAt
            ? _value.processedAt
            : processedAt // ignore: cast_nullable_to_non_nullable
                  as DateTime?,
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
class _$RefundRequestImpl implements _RefundRequest {
  const _$RefundRequestImpl({
    required this.id,
    required this.transactionId,
    required this.jobId,
    required this.requestedBy,
    required this.reason,
    required this.amount,
    this.status = RefundStatus.pending,
    this.adminNote,
    this.iyzicoRefundId,
    this.processedAt,
    this.createdAt,
  });

  factory _$RefundRequestImpl.fromJson(Map<String, dynamic> json) =>
      _$$RefundRequestImplFromJson(json);

  @override
  final String id;
  @override
  final String transactionId;
  @override
  final String jobId;
  @override
  final String requestedBy;
  @override
  final String reason;
  @override
  final double amount;
  @override
  @JsonKey()
  final RefundStatus status;
  @override
  final String? adminNote;
  @override
  final String? iyzicoRefundId;
  @override
  final DateTime? processedAt;
  @override
  final DateTime? createdAt;

  @override
  String toString() {
    return 'RefundRequest(id: $id, transactionId: $transactionId, jobId: $jobId, requestedBy: $requestedBy, reason: $reason, amount: $amount, status: $status, adminNote: $adminNote, iyzicoRefundId: $iyzicoRefundId, processedAt: $processedAt, createdAt: $createdAt)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$RefundRequestImpl &&
            (identical(other.id, id) || other.id == id) &&
            (identical(other.transactionId, transactionId) ||
                other.transactionId == transactionId) &&
            (identical(other.jobId, jobId) || other.jobId == jobId) &&
            (identical(other.requestedBy, requestedBy) ||
                other.requestedBy == requestedBy) &&
            (identical(other.reason, reason) || other.reason == reason) &&
            (identical(other.amount, amount) || other.amount == amount) &&
            (identical(other.status, status) || other.status == status) &&
            (identical(other.adminNote, adminNote) ||
                other.adminNote == adminNote) &&
            (identical(other.iyzicoRefundId, iyzicoRefundId) ||
                other.iyzicoRefundId == iyzicoRefundId) &&
            (identical(other.processedAt, processedAt) ||
                other.processedAt == processedAt) &&
            (identical(other.createdAt, createdAt) ||
                other.createdAt == createdAt));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode => Object.hash(
    runtimeType,
    id,
    transactionId,
    jobId,
    requestedBy,
    reason,
    amount,
    status,
    adminNote,
    iyzicoRefundId,
    processedAt,
    createdAt,
  );

  /// Create a copy of RefundRequest
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$RefundRequestImplCopyWith<_$RefundRequestImpl> get copyWith =>
      __$$RefundRequestImplCopyWithImpl<_$RefundRequestImpl>(this, _$identity);

  @override
  Map<String, dynamic> toJson() {
    return _$$RefundRequestImplToJson(this);
  }
}

abstract class _RefundRequest implements RefundRequest {
  const factory _RefundRequest({
    required final String id,
    required final String transactionId,
    required final String jobId,
    required final String requestedBy,
    required final String reason,
    required final double amount,
    final RefundStatus status,
    final String? adminNote,
    final String? iyzicoRefundId,
    final DateTime? processedAt,
    final DateTime? createdAt,
  }) = _$RefundRequestImpl;

  factory _RefundRequest.fromJson(Map<String, dynamic> json) =
      _$RefundRequestImpl.fromJson;

  @override
  String get id;
  @override
  String get transactionId;
  @override
  String get jobId;
  @override
  String get requestedBy;
  @override
  String get reason;
  @override
  double get amount;
  @override
  RefundStatus get status;
  @override
  String? get adminNote;
  @override
  String? get iyzicoRefundId;
  @override
  DateTime? get processedAt;
  @override
  DateTime? get createdAt;

  /// Create a copy of RefundRequest
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$RefundRequestImplCopyWith<_$RefundRequestImpl> get copyWith =>
      throw _privateConstructorUsedError;
}
