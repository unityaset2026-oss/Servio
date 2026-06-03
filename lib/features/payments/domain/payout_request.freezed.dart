// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'payout_request.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

T _$identity<T>(T value) => value;

final _privateConstructorUsedError = UnsupportedError(
  'It seems like you constructed your class using `MyClass._()`. This constructor is only meant to be used by freezed and you are not supposed to need it nor use it.\nPlease check the documentation here for more information: https://github.com/rrousselGit/freezed#adding-getters-and-methods-to-our-models',
);

PayoutRequest _$PayoutRequestFromJson(Map<String, dynamic> json) {
  return _PayoutRequest.fromJson(json);
}

/// @nodoc
mixin _$PayoutRequest {
  String get id => throw _privateConstructorUsedError;
  String get providerId => throw _privateConstructorUsedError;
  double get amount => throw _privateConstructorUsedError;
  PayoutStatus get status => throw _privateConstructorUsedError;
  String? get adminNote => throw _privateConstructorUsedError;
  DateTime? get requestedAt => throw _privateConstructorUsedError;
  DateTime? get processedAt => throw _privateConstructorUsedError;

  /// Serializes this PayoutRequest to a JSON map.
  Map<String, dynamic> toJson() => throw _privateConstructorUsedError;

  /// Create a copy of PayoutRequest
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  $PayoutRequestCopyWith<PayoutRequest> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $PayoutRequestCopyWith<$Res> {
  factory $PayoutRequestCopyWith(
    PayoutRequest value,
    $Res Function(PayoutRequest) then,
  ) = _$PayoutRequestCopyWithImpl<$Res, PayoutRequest>;
  @useResult
  $Res call({
    String id,
    String providerId,
    double amount,
    PayoutStatus status,
    String? adminNote,
    DateTime? requestedAt,
    DateTime? processedAt,
  });
}

/// @nodoc
class _$PayoutRequestCopyWithImpl<$Res, $Val extends PayoutRequest>
    implements $PayoutRequestCopyWith<$Res> {
  _$PayoutRequestCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  /// Create a copy of PayoutRequest
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? id = null,
    Object? providerId = null,
    Object? amount = null,
    Object? status = null,
    Object? adminNote = freezed,
    Object? requestedAt = freezed,
    Object? processedAt = freezed,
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
            amount: null == amount
                ? _value.amount
                : amount // ignore: cast_nullable_to_non_nullable
                      as double,
            status: null == status
                ? _value.status
                : status // ignore: cast_nullable_to_non_nullable
                      as PayoutStatus,
            adminNote: freezed == adminNote
                ? _value.adminNote
                : adminNote // ignore: cast_nullable_to_non_nullable
                      as String?,
            requestedAt: freezed == requestedAt
                ? _value.requestedAt
                : requestedAt // ignore: cast_nullable_to_non_nullable
                      as DateTime?,
            processedAt: freezed == processedAt
                ? _value.processedAt
                : processedAt // ignore: cast_nullable_to_non_nullable
                      as DateTime?,
          )
          as $Val,
    );
  }
}

/// @nodoc
abstract class _$$PayoutRequestImplCopyWith<$Res>
    implements $PayoutRequestCopyWith<$Res> {
  factory _$$PayoutRequestImplCopyWith(
    _$PayoutRequestImpl value,
    $Res Function(_$PayoutRequestImpl) then,
  ) = __$$PayoutRequestImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call({
    String id,
    String providerId,
    double amount,
    PayoutStatus status,
    String? adminNote,
    DateTime? requestedAt,
    DateTime? processedAt,
  });
}

/// @nodoc
class __$$PayoutRequestImplCopyWithImpl<$Res>
    extends _$PayoutRequestCopyWithImpl<$Res, _$PayoutRequestImpl>
    implements _$$PayoutRequestImplCopyWith<$Res> {
  __$$PayoutRequestImplCopyWithImpl(
    _$PayoutRequestImpl _value,
    $Res Function(_$PayoutRequestImpl) _then,
  ) : super(_value, _then);

  /// Create a copy of PayoutRequest
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? id = null,
    Object? providerId = null,
    Object? amount = null,
    Object? status = null,
    Object? adminNote = freezed,
    Object? requestedAt = freezed,
    Object? processedAt = freezed,
  }) {
    return _then(
      _$PayoutRequestImpl(
        id: null == id
            ? _value.id
            : id // ignore: cast_nullable_to_non_nullable
                  as String,
        providerId: null == providerId
            ? _value.providerId
            : providerId // ignore: cast_nullable_to_non_nullable
                  as String,
        amount: null == amount
            ? _value.amount
            : amount // ignore: cast_nullable_to_non_nullable
                  as double,
        status: null == status
            ? _value.status
            : status // ignore: cast_nullable_to_non_nullable
                  as PayoutStatus,
        adminNote: freezed == adminNote
            ? _value.adminNote
            : adminNote // ignore: cast_nullable_to_non_nullable
                  as String?,
        requestedAt: freezed == requestedAt
            ? _value.requestedAt
            : requestedAt // ignore: cast_nullable_to_non_nullable
                  as DateTime?,
        processedAt: freezed == processedAt
            ? _value.processedAt
            : processedAt // ignore: cast_nullable_to_non_nullable
                  as DateTime?,
      ),
    );
  }
}

/// @nodoc

@JsonSerializable(fieldRename: FieldRename.snake)
class _$PayoutRequestImpl implements _PayoutRequest {
  const _$PayoutRequestImpl({
    required this.id,
    required this.providerId,
    required this.amount,
    this.status = PayoutStatus.pending,
    this.adminNote,
    this.requestedAt,
    this.processedAt,
  });

  factory _$PayoutRequestImpl.fromJson(Map<String, dynamic> json) =>
      _$$PayoutRequestImplFromJson(json);

  @override
  final String id;
  @override
  final String providerId;
  @override
  final double amount;
  @override
  @JsonKey()
  final PayoutStatus status;
  @override
  final String? adminNote;
  @override
  final DateTime? requestedAt;
  @override
  final DateTime? processedAt;

  @override
  String toString() {
    return 'PayoutRequest(id: $id, providerId: $providerId, amount: $amount, status: $status, adminNote: $adminNote, requestedAt: $requestedAt, processedAt: $processedAt)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$PayoutRequestImpl &&
            (identical(other.id, id) || other.id == id) &&
            (identical(other.providerId, providerId) ||
                other.providerId == providerId) &&
            (identical(other.amount, amount) || other.amount == amount) &&
            (identical(other.status, status) || other.status == status) &&
            (identical(other.adminNote, adminNote) ||
                other.adminNote == adminNote) &&
            (identical(other.requestedAt, requestedAt) ||
                other.requestedAt == requestedAt) &&
            (identical(other.processedAt, processedAt) ||
                other.processedAt == processedAt));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode => Object.hash(
    runtimeType,
    id,
    providerId,
    amount,
    status,
    adminNote,
    requestedAt,
    processedAt,
  );

  /// Create a copy of PayoutRequest
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$PayoutRequestImplCopyWith<_$PayoutRequestImpl> get copyWith =>
      __$$PayoutRequestImplCopyWithImpl<_$PayoutRequestImpl>(this, _$identity);

  @override
  Map<String, dynamic> toJson() {
    return _$$PayoutRequestImplToJson(this);
  }
}

abstract class _PayoutRequest implements PayoutRequest {
  const factory _PayoutRequest({
    required final String id,
    required final String providerId,
    required final double amount,
    final PayoutStatus status,
    final String? adminNote,
    final DateTime? requestedAt,
    final DateTime? processedAt,
  }) = _$PayoutRequestImpl;

  factory _PayoutRequest.fromJson(Map<String, dynamic> json) =
      _$PayoutRequestImpl.fromJson;

  @override
  String get id;
  @override
  String get providerId;
  @override
  double get amount;
  @override
  PayoutStatus get status;
  @override
  String? get adminNote;
  @override
  DateTime? get requestedAt;
  @override
  DateTime? get processedAt;

  /// Create a copy of PayoutRequest
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$PayoutRequestImplCopyWith<_$PayoutRequestImpl> get copyWith =>
      throw _privateConstructorUsedError;
}
