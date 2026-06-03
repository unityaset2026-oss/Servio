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
  String get transactionId => throw _privateConstructorUsedError;
  double get amount => throw _privateConstructorUsedError;
  String get iban => throw _privateConstructorUsedError;
  PayoutStatus get status => throw _privateConstructorUsedError;
  String? get iyzicoPayoutId => throw _privateConstructorUsedError;
  DateTime? get completedAt => throw _privateConstructorUsedError;
  DateTime? get createdAt => throw _privateConstructorUsedError;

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
    String transactionId,
    double amount,
    String iban,
    PayoutStatus status,
    String? iyzicoPayoutId,
    DateTime? completedAt,
    DateTime? createdAt,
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
    Object? transactionId = null,
    Object? amount = null,
    Object? iban = null,
    Object? status = null,
    Object? iyzicoPayoutId = freezed,
    Object? completedAt = freezed,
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
            transactionId: null == transactionId
                ? _value.transactionId
                : transactionId // ignore: cast_nullable_to_non_nullable
                      as String,
            amount: null == amount
                ? _value.amount
                : amount // ignore: cast_nullable_to_non_nullable
                      as double,
            iban: null == iban
                ? _value.iban
                : iban // ignore: cast_nullable_to_non_nullable
                      as String,
            status: null == status
                ? _value.status
                : status // ignore: cast_nullable_to_non_nullable
                      as PayoutStatus,
            iyzicoPayoutId: freezed == iyzicoPayoutId
                ? _value.iyzicoPayoutId
                : iyzicoPayoutId // ignore: cast_nullable_to_non_nullable
                      as String?,
            completedAt: freezed == completedAt
                ? _value.completedAt
                : completedAt // ignore: cast_nullable_to_non_nullable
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
    String transactionId,
    double amount,
    String iban,
    PayoutStatus status,
    String? iyzicoPayoutId,
    DateTime? completedAt,
    DateTime? createdAt,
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
    Object? transactionId = null,
    Object? amount = null,
    Object? iban = null,
    Object? status = null,
    Object? iyzicoPayoutId = freezed,
    Object? completedAt = freezed,
    Object? createdAt = freezed,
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
        transactionId: null == transactionId
            ? _value.transactionId
            : transactionId // ignore: cast_nullable_to_non_nullable
                  as String,
        amount: null == amount
            ? _value.amount
            : amount // ignore: cast_nullable_to_non_nullable
                  as double,
        iban: null == iban
            ? _value.iban
            : iban // ignore: cast_nullable_to_non_nullable
                  as String,
        status: null == status
            ? _value.status
            : status // ignore: cast_nullable_to_non_nullable
                  as PayoutStatus,
        iyzicoPayoutId: freezed == iyzicoPayoutId
            ? _value.iyzicoPayoutId
            : iyzicoPayoutId // ignore: cast_nullable_to_non_nullable
                  as String?,
        completedAt: freezed == completedAt
            ? _value.completedAt
            : completedAt // ignore: cast_nullable_to_non_nullable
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
class _$PayoutRequestImpl implements _PayoutRequest {
  const _$PayoutRequestImpl({
    required this.id,
    required this.providerId,
    required this.transactionId,
    required this.amount,
    required this.iban,
    this.status = PayoutStatus.pending,
    this.iyzicoPayoutId,
    this.completedAt,
    this.createdAt,
  });

  factory _$PayoutRequestImpl.fromJson(Map<String, dynamic> json) =>
      _$$PayoutRequestImplFromJson(json);

  @override
  final String id;
  @override
  final String providerId;
  @override
  final String transactionId;
  @override
  final double amount;
  @override
  final String iban;
  @override
  @JsonKey()
  final PayoutStatus status;
  @override
  final String? iyzicoPayoutId;
  @override
  final DateTime? completedAt;
  @override
  final DateTime? createdAt;

  @override
  String toString() {
    return 'PayoutRequest(id: $id, providerId: $providerId, transactionId: $transactionId, amount: $amount, iban: $iban, status: $status, iyzicoPayoutId: $iyzicoPayoutId, completedAt: $completedAt, createdAt: $createdAt)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$PayoutRequestImpl &&
            (identical(other.id, id) || other.id == id) &&
            (identical(other.providerId, providerId) ||
                other.providerId == providerId) &&
            (identical(other.transactionId, transactionId) ||
                other.transactionId == transactionId) &&
            (identical(other.amount, amount) || other.amount == amount) &&
            (identical(other.iban, iban) || other.iban == iban) &&
            (identical(other.status, status) || other.status == status) &&
            (identical(other.iyzicoPayoutId, iyzicoPayoutId) ||
                other.iyzicoPayoutId == iyzicoPayoutId) &&
            (identical(other.completedAt, completedAt) ||
                other.completedAt == completedAt) &&
            (identical(other.createdAt, createdAt) ||
                other.createdAt == createdAt));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode => Object.hash(
    runtimeType,
    id,
    providerId,
    transactionId,
    amount,
    iban,
    status,
    iyzicoPayoutId,
    completedAt,
    createdAt,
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
    required final String transactionId,
    required final double amount,
    required final String iban,
    final PayoutStatus status,
    final String? iyzicoPayoutId,
    final DateTime? completedAt,
    final DateTime? createdAt,
  }) = _$PayoutRequestImpl;

  factory _PayoutRequest.fromJson(Map<String, dynamic> json) =
      _$PayoutRequestImpl.fromJson;

  @override
  String get id;
  @override
  String get providerId;
  @override
  String get transactionId;
  @override
  double get amount;
  @override
  String get iban;
  @override
  PayoutStatus get status;
  @override
  String? get iyzicoPayoutId;
  @override
  DateTime? get completedAt;
  @override
  DateTime? get createdAt;

  /// Create a copy of PayoutRequest
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$PayoutRequestImplCopyWith<_$PayoutRequestImpl> get copyWith =>
      throw _privateConstructorUsedError;
}
