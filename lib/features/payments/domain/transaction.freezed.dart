// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'transaction.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

T _$identity<T>(T value) => value;

final _privateConstructorUsedError = UnsupportedError(
  'It seems like you constructed your class using `MyClass._()`. This constructor is only meant to be used by freezed and you are not supposed to need it nor use it.\nPlease check the documentation here for more information: https://github.com/rrousselGit/freezed#adding-getters-and-methods-to-our-models',
);

Transaction _$TransactionFromJson(Map<String, dynamic> json) {
  return _Transaction.fromJson(json);
}

/// @nodoc
mixin _$Transaction {
  String get id => throw _privateConstructorUsedError;
  String get jobId => throw _privateConstructorUsedError;
  String get offerId => throw _privateConstructorUsedError;
  String get customerId => throw _privateConstructorUsedError;
  String get providerId => throw _privateConstructorUsedError;
  double get amount => throw _privateConstructorUsedError;
  double get commissionRate => throw _privateConstructorUsedError;
  double get commissionAmount => throw _privateConstructorUsedError;
  double get providerAmount => throw _privateConstructorUsedError;
  String? get paymentId => throw _privateConstructorUsedError;
  String? get paymentTransactionId => throw _privateConstructorUsedError;
  String? get subMerchantKey => throw _privateConstructorUsedError;
  double? get subMerchantPrice => throw _privateConstructorUsedError;
  double get subMerchantPayoutRate => throw _privateConstructorUsedError;
  double? get subMerchantPayoutAmount => throw _privateConstructorUsedError;
  TransactionStatus get paymentStatus => throw _privateConstructorUsedError;
  DateTime? get paidAt => throw _privateConstructorUsedError;
  DateTime? get transferredAt => throw _privateConstructorUsedError;
  DateTime? get refundedAt => throw _privateConstructorUsedError;
  DateTime? get createdAt => throw _privateConstructorUsedError;
  DateTime? get updatedAt => throw _privateConstructorUsedError;

  /// Serializes this Transaction to a JSON map.
  Map<String, dynamic> toJson() => throw _privateConstructorUsedError;

  /// Create a copy of Transaction
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  $TransactionCopyWith<Transaction> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $TransactionCopyWith<$Res> {
  factory $TransactionCopyWith(
    Transaction value,
    $Res Function(Transaction) then,
  ) = _$TransactionCopyWithImpl<$Res, Transaction>;
  @useResult
  $Res call({
    String id,
    String jobId,
    String offerId,
    String customerId,
    String providerId,
    double amount,
    double commissionRate,
    double commissionAmount,
    double providerAmount,
    String? paymentId,
    String? paymentTransactionId,
    String? subMerchantKey,
    double? subMerchantPrice,
    double subMerchantPayoutRate,
    double? subMerchantPayoutAmount,
    TransactionStatus paymentStatus,
    DateTime? paidAt,
    DateTime? transferredAt,
    DateTime? refundedAt,
    DateTime? createdAt,
    DateTime? updatedAt,
  });
}

/// @nodoc
class _$TransactionCopyWithImpl<$Res, $Val extends Transaction>
    implements $TransactionCopyWith<$Res> {
  _$TransactionCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  /// Create a copy of Transaction
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? id = null,
    Object? jobId = null,
    Object? offerId = null,
    Object? customerId = null,
    Object? providerId = null,
    Object? amount = null,
    Object? commissionRate = null,
    Object? commissionAmount = null,
    Object? providerAmount = null,
    Object? paymentId = freezed,
    Object? paymentTransactionId = freezed,
    Object? subMerchantKey = freezed,
    Object? subMerchantPrice = freezed,
    Object? subMerchantPayoutRate = null,
    Object? subMerchantPayoutAmount = freezed,
    Object? paymentStatus = null,
    Object? paidAt = freezed,
    Object? transferredAt = freezed,
    Object? refundedAt = freezed,
    Object? createdAt = freezed,
    Object? updatedAt = freezed,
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
            offerId: null == offerId
                ? _value.offerId
                : offerId // ignore: cast_nullable_to_non_nullable
                      as String,
            customerId: null == customerId
                ? _value.customerId
                : customerId // ignore: cast_nullable_to_non_nullable
                      as String,
            providerId: null == providerId
                ? _value.providerId
                : providerId // ignore: cast_nullable_to_non_nullable
                      as String,
            amount: null == amount
                ? _value.amount
                : amount // ignore: cast_nullable_to_non_nullable
                      as double,
            commissionRate: null == commissionRate
                ? _value.commissionRate
                : commissionRate // ignore: cast_nullable_to_non_nullable
                      as double,
            commissionAmount: null == commissionAmount
                ? _value.commissionAmount
                : commissionAmount // ignore: cast_nullable_to_non_nullable
                      as double,
            providerAmount: null == providerAmount
                ? _value.providerAmount
                : providerAmount // ignore: cast_nullable_to_non_nullable
                      as double,
            paymentId: freezed == paymentId
                ? _value.paymentId
                : paymentId // ignore: cast_nullable_to_non_nullable
                      as String?,
            paymentTransactionId: freezed == paymentTransactionId
                ? _value.paymentTransactionId
                : paymentTransactionId // ignore: cast_nullable_to_non_nullable
                      as String?,
            subMerchantKey: freezed == subMerchantKey
                ? _value.subMerchantKey
                : subMerchantKey // ignore: cast_nullable_to_non_nullable
                      as String?,
            subMerchantPrice: freezed == subMerchantPrice
                ? _value.subMerchantPrice
                : subMerchantPrice // ignore: cast_nullable_to_non_nullable
                      as double?,
            subMerchantPayoutRate: null == subMerchantPayoutRate
                ? _value.subMerchantPayoutRate
                : subMerchantPayoutRate // ignore: cast_nullable_to_non_nullable
                      as double,
            subMerchantPayoutAmount: freezed == subMerchantPayoutAmount
                ? _value.subMerchantPayoutAmount
                : subMerchantPayoutAmount // ignore: cast_nullable_to_non_nullable
                      as double?,
            paymentStatus: null == paymentStatus
                ? _value.paymentStatus
                : paymentStatus // ignore: cast_nullable_to_non_nullable
                      as TransactionStatus,
            paidAt: freezed == paidAt
                ? _value.paidAt
                : paidAt // ignore: cast_nullable_to_non_nullable
                      as DateTime?,
            transferredAt: freezed == transferredAt
                ? _value.transferredAt
                : transferredAt // ignore: cast_nullable_to_non_nullable
                      as DateTime?,
            refundedAt: freezed == refundedAt
                ? _value.refundedAt
                : refundedAt // ignore: cast_nullable_to_non_nullable
                      as DateTime?,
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
abstract class _$$TransactionImplCopyWith<$Res>
    implements $TransactionCopyWith<$Res> {
  factory _$$TransactionImplCopyWith(
    _$TransactionImpl value,
    $Res Function(_$TransactionImpl) then,
  ) = __$$TransactionImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call({
    String id,
    String jobId,
    String offerId,
    String customerId,
    String providerId,
    double amount,
    double commissionRate,
    double commissionAmount,
    double providerAmount,
    String? paymentId,
    String? paymentTransactionId,
    String? subMerchantKey,
    double? subMerchantPrice,
    double subMerchantPayoutRate,
    double? subMerchantPayoutAmount,
    TransactionStatus paymentStatus,
    DateTime? paidAt,
    DateTime? transferredAt,
    DateTime? refundedAt,
    DateTime? createdAt,
    DateTime? updatedAt,
  });
}

/// @nodoc
class __$$TransactionImplCopyWithImpl<$Res>
    extends _$TransactionCopyWithImpl<$Res, _$TransactionImpl>
    implements _$$TransactionImplCopyWith<$Res> {
  __$$TransactionImplCopyWithImpl(
    _$TransactionImpl _value,
    $Res Function(_$TransactionImpl) _then,
  ) : super(_value, _then);

  /// Create a copy of Transaction
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? id = null,
    Object? jobId = null,
    Object? offerId = null,
    Object? customerId = null,
    Object? providerId = null,
    Object? amount = null,
    Object? commissionRate = null,
    Object? commissionAmount = null,
    Object? providerAmount = null,
    Object? paymentId = freezed,
    Object? paymentTransactionId = freezed,
    Object? subMerchantKey = freezed,
    Object? subMerchantPrice = freezed,
    Object? subMerchantPayoutRate = null,
    Object? subMerchantPayoutAmount = freezed,
    Object? paymentStatus = null,
    Object? paidAt = freezed,
    Object? transferredAt = freezed,
    Object? refundedAt = freezed,
    Object? createdAt = freezed,
    Object? updatedAt = freezed,
  }) {
    return _then(
      _$TransactionImpl(
        id: null == id
            ? _value.id
            : id // ignore: cast_nullable_to_non_nullable
                  as String,
        jobId: null == jobId
            ? _value.jobId
            : jobId // ignore: cast_nullable_to_non_nullable
                  as String,
        offerId: null == offerId
            ? _value.offerId
            : offerId // ignore: cast_nullable_to_non_nullable
                  as String,
        customerId: null == customerId
            ? _value.customerId
            : customerId // ignore: cast_nullable_to_non_nullable
                  as String,
        providerId: null == providerId
            ? _value.providerId
            : providerId // ignore: cast_nullable_to_non_nullable
                  as String,
        amount: null == amount
            ? _value.amount
            : amount // ignore: cast_nullable_to_non_nullable
                  as double,
        commissionRate: null == commissionRate
            ? _value.commissionRate
            : commissionRate // ignore: cast_nullable_to_non_nullable
                  as double,
        commissionAmount: null == commissionAmount
            ? _value.commissionAmount
            : commissionAmount // ignore: cast_nullable_to_non_nullable
                  as double,
        providerAmount: null == providerAmount
            ? _value.providerAmount
            : providerAmount // ignore: cast_nullable_to_non_nullable
                  as double,
        paymentId: freezed == paymentId
            ? _value.paymentId
            : paymentId // ignore: cast_nullable_to_non_nullable
                  as String?,
        paymentTransactionId: freezed == paymentTransactionId
            ? _value.paymentTransactionId
            : paymentTransactionId // ignore: cast_nullable_to_non_nullable
                  as String?,
        subMerchantKey: freezed == subMerchantKey
            ? _value.subMerchantKey
            : subMerchantKey // ignore: cast_nullable_to_non_nullable
                  as String?,
        subMerchantPrice: freezed == subMerchantPrice
            ? _value.subMerchantPrice
            : subMerchantPrice // ignore: cast_nullable_to_non_nullable
                  as double?,
        subMerchantPayoutRate: null == subMerchantPayoutRate
            ? _value.subMerchantPayoutRate
            : subMerchantPayoutRate // ignore: cast_nullable_to_non_nullable
                  as double,
        subMerchantPayoutAmount: freezed == subMerchantPayoutAmount
            ? _value.subMerchantPayoutAmount
            : subMerchantPayoutAmount // ignore: cast_nullable_to_non_nullable
                  as double?,
        paymentStatus: null == paymentStatus
            ? _value.paymentStatus
            : paymentStatus // ignore: cast_nullable_to_non_nullable
                  as TransactionStatus,
        paidAt: freezed == paidAt
            ? _value.paidAt
            : paidAt // ignore: cast_nullable_to_non_nullable
                  as DateTime?,
        transferredAt: freezed == transferredAt
            ? _value.transferredAt
            : transferredAt // ignore: cast_nullable_to_non_nullable
                  as DateTime?,
        refundedAt: freezed == refundedAt
            ? _value.refundedAt
            : refundedAt // ignore: cast_nullable_to_non_nullable
                  as DateTime?,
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
class _$TransactionImpl implements _Transaction {
  const _$TransactionImpl({
    required this.id,
    required this.jobId,
    required this.offerId,
    required this.customerId,
    required this.providerId,
    required this.amount,
    this.commissionRate = 15,
    required this.commissionAmount,
    required this.providerAmount,
    this.paymentId,
    this.paymentTransactionId,
    this.subMerchantKey,
    this.subMerchantPrice,
    this.subMerchantPayoutRate = 85,
    this.subMerchantPayoutAmount,
    this.paymentStatus = TransactionStatus.pending,
    this.paidAt,
    this.transferredAt,
    this.refundedAt,
    this.createdAt,
    this.updatedAt,
  });

  factory _$TransactionImpl.fromJson(Map<String, dynamic> json) =>
      _$$TransactionImplFromJson(json);

  @override
  final String id;
  @override
  final String jobId;
  @override
  final String offerId;
  @override
  final String customerId;
  @override
  final String providerId;
  @override
  final double amount;
  @override
  @JsonKey()
  final double commissionRate;
  @override
  final double commissionAmount;
  @override
  final double providerAmount;
  @override
  final String? paymentId;
  @override
  final String? paymentTransactionId;
  @override
  final String? subMerchantKey;
  @override
  final double? subMerchantPrice;
  @override
  @JsonKey()
  final double subMerchantPayoutRate;
  @override
  final double? subMerchantPayoutAmount;
  @override
  @JsonKey()
  final TransactionStatus paymentStatus;
  @override
  final DateTime? paidAt;
  @override
  final DateTime? transferredAt;
  @override
  final DateTime? refundedAt;
  @override
  final DateTime? createdAt;
  @override
  final DateTime? updatedAt;

  @override
  String toString() {
    return 'Transaction(id: $id, jobId: $jobId, offerId: $offerId, customerId: $customerId, providerId: $providerId, amount: $amount, commissionRate: $commissionRate, commissionAmount: $commissionAmount, providerAmount: $providerAmount, paymentId: $paymentId, paymentTransactionId: $paymentTransactionId, subMerchantKey: $subMerchantKey, subMerchantPrice: $subMerchantPrice, subMerchantPayoutRate: $subMerchantPayoutRate, subMerchantPayoutAmount: $subMerchantPayoutAmount, paymentStatus: $paymentStatus, paidAt: $paidAt, transferredAt: $transferredAt, refundedAt: $refundedAt, createdAt: $createdAt, updatedAt: $updatedAt)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$TransactionImpl &&
            (identical(other.id, id) || other.id == id) &&
            (identical(other.jobId, jobId) || other.jobId == jobId) &&
            (identical(other.offerId, offerId) || other.offerId == offerId) &&
            (identical(other.customerId, customerId) ||
                other.customerId == customerId) &&
            (identical(other.providerId, providerId) ||
                other.providerId == providerId) &&
            (identical(other.amount, amount) || other.amount == amount) &&
            (identical(other.commissionRate, commissionRate) ||
                other.commissionRate == commissionRate) &&
            (identical(other.commissionAmount, commissionAmount) ||
                other.commissionAmount == commissionAmount) &&
            (identical(other.providerAmount, providerAmount) ||
                other.providerAmount == providerAmount) &&
            (identical(other.paymentId, paymentId) ||
                other.paymentId == paymentId) &&
            (identical(other.paymentTransactionId, paymentTransactionId) ||
                other.paymentTransactionId == paymentTransactionId) &&
            (identical(other.subMerchantKey, subMerchantKey) ||
                other.subMerchantKey == subMerchantKey) &&
            (identical(other.subMerchantPrice, subMerchantPrice) ||
                other.subMerchantPrice == subMerchantPrice) &&
            (identical(other.subMerchantPayoutRate, subMerchantPayoutRate) ||
                other.subMerchantPayoutRate == subMerchantPayoutRate) &&
            (identical(
                  other.subMerchantPayoutAmount,
                  subMerchantPayoutAmount,
                ) ||
                other.subMerchantPayoutAmount == subMerchantPayoutAmount) &&
            (identical(other.paymentStatus, paymentStatus) ||
                other.paymentStatus == paymentStatus) &&
            (identical(other.paidAt, paidAt) || other.paidAt == paidAt) &&
            (identical(other.transferredAt, transferredAt) ||
                other.transferredAt == transferredAt) &&
            (identical(other.refundedAt, refundedAt) ||
                other.refundedAt == refundedAt) &&
            (identical(other.createdAt, createdAt) ||
                other.createdAt == createdAt) &&
            (identical(other.updatedAt, updatedAt) ||
                other.updatedAt == updatedAt));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode => Object.hashAll([
    runtimeType,
    id,
    jobId,
    offerId,
    customerId,
    providerId,
    amount,
    commissionRate,
    commissionAmount,
    providerAmount,
    paymentId,
    paymentTransactionId,
    subMerchantKey,
    subMerchantPrice,
    subMerchantPayoutRate,
    subMerchantPayoutAmount,
    paymentStatus,
    paidAt,
    transferredAt,
    refundedAt,
    createdAt,
    updatedAt,
  ]);

  /// Create a copy of Transaction
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$TransactionImplCopyWith<_$TransactionImpl> get copyWith =>
      __$$TransactionImplCopyWithImpl<_$TransactionImpl>(this, _$identity);

  @override
  Map<String, dynamic> toJson() {
    return _$$TransactionImplToJson(this);
  }
}

abstract class _Transaction implements Transaction {
  const factory _Transaction({
    required final String id,
    required final String jobId,
    required final String offerId,
    required final String customerId,
    required final String providerId,
    required final double amount,
    final double commissionRate,
    required final double commissionAmount,
    required final double providerAmount,
    final String? paymentId,
    final String? paymentTransactionId,
    final String? subMerchantKey,
    final double? subMerchantPrice,
    final double subMerchantPayoutRate,
    final double? subMerchantPayoutAmount,
    final TransactionStatus paymentStatus,
    final DateTime? paidAt,
    final DateTime? transferredAt,
    final DateTime? refundedAt,
    final DateTime? createdAt,
    final DateTime? updatedAt,
  }) = _$TransactionImpl;

  factory _Transaction.fromJson(Map<String, dynamic> json) =
      _$TransactionImpl.fromJson;

  @override
  String get id;
  @override
  String get jobId;
  @override
  String get offerId;
  @override
  String get customerId;
  @override
  String get providerId;
  @override
  double get amount;
  @override
  double get commissionRate;
  @override
  double get commissionAmount;
  @override
  double get providerAmount;
  @override
  String? get paymentId;
  @override
  String? get paymentTransactionId;
  @override
  String? get subMerchantKey;
  @override
  double? get subMerchantPrice;
  @override
  double get subMerchantPayoutRate;
  @override
  double? get subMerchantPayoutAmount;
  @override
  TransactionStatus get paymentStatus;
  @override
  DateTime? get paidAt;
  @override
  DateTime? get transferredAt;
  @override
  DateTime? get refundedAt;
  @override
  DateTime? get createdAt;
  @override
  DateTime? get updatedAt;

  /// Create a copy of Transaction
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$TransactionImplCopyWith<_$TransactionImpl> get copyWith =>
      throw _privateConstructorUsedError;
}
