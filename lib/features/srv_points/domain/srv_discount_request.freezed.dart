// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'srv_discount_request.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

T _$identity<T>(T value) => value;

final _privateConstructorUsedError = UnsupportedError(
  'It seems like you constructed your class using `MyClass._()`. This constructor is only meant to be used by freezed and you are not supposed to need it nor use it.\nPlease check the documentation here for more information: https://github.com/rrousselGit/freezed#adding-getters-and-methods-to-our-models',
);

SrvDiscountRequest _$SrvDiscountRequestFromJson(Map<String, dynamic> json) {
  return _SrvDiscountRequest.fromJson(json);
}

/// @nodoc
mixin _$SrvDiscountRequest {
  String get id => throw _privateConstructorUsedError;
  String get jobId => throw _privateConstructorUsedError;
  String get offerId => throw _privateConstructorUsedError;
  String get customerId => throw _privateConstructorUsedError;
  String get providerId => throw _privateConstructorUsedError;
  int get pointsAmount => throw _privateConstructorUsedError;
  double get discountRate => throw _privateConstructorUsedError;
  String get status => throw _privateConstructorUsedError;
  String? get holdTransactionId => throw _privateConstructorUsedError;
  @JsonKey(includeToJson: false)
  String? get customerName => throw _privateConstructorUsedError;
  @JsonKey(includeToJson: false)
  String? get jobTitle => throw _privateConstructorUsedError;
  @JsonKey(includeToJson: false)
  double? get offerPrice => throw _privateConstructorUsedError;
  DateTime? get createdAt => throw _privateConstructorUsedError;
  DateTime? get respondedAt => throw _privateConstructorUsedError;
  DateTime? get releasedAt => throw _privateConstructorUsedError;

  /// Serializes this SrvDiscountRequest to a JSON map.
  Map<String, dynamic> toJson() => throw _privateConstructorUsedError;

  /// Create a copy of SrvDiscountRequest
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  $SrvDiscountRequestCopyWith<SrvDiscountRequest> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $SrvDiscountRequestCopyWith<$Res> {
  factory $SrvDiscountRequestCopyWith(
    SrvDiscountRequest value,
    $Res Function(SrvDiscountRequest) then,
  ) = _$SrvDiscountRequestCopyWithImpl<$Res, SrvDiscountRequest>;
  @useResult
  $Res call({
    String id,
    String jobId,
    String offerId,
    String customerId,
    String providerId,
    int pointsAmount,
    double discountRate,
    String status,
    String? holdTransactionId,
    @JsonKey(includeToJson: false) String? customerName,
    @JsonKey(includeToJson: false) String? jobTitle,
    @JsonKey(includeToJson: false) double? offerPrice,
    DateTime? createdAt,
    DateTime? respondedAt,
    DateTime? releasedAt,
  });
}

/// @nodoc
class _$SrvDiscountRequestCopyWithImpl<$Res, $Val extends SrvDiscountRequest>
    implements $SrvDiscountRequestCopyWith<$Res> {
  _$SrvDiscountRequestCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  /// Create a copy of SrvDiscountRequest
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? id = null,
    Object? jobId = null,
    Object? offerId = null,
    Object? customerId = null,
    Object? providerId = null,
    Object? pointsAmount = null,
    Object? discountRate = null,
    Object? status = null,
    Object? holdTransactionId = freezed,
    Object? customerName = freezed,
    Object? jobTitle = freezed,
    Object? offerPrice = freezed,
    Object? createdAt = freezed,
    Object? respondedAt = freezed,
    Object? releasedAt = freezed,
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
            pointsAmount: null == pointsAmount
                ? _value.pointsAmount
                : pointsAmount // ignore: cast_nullable_to_non_nullable
                      as int,
            discountRate: null == discountRate
                ? _value.discountRate
                : discountRate // ignore: cast_nullable_to_non_nullable
                      as double,
            status: null == status
                ? _value.status
                : status // ignore: cast_nullable_to_non_nullable
                      as String,
            holdTransactionId: freezed == holdTransactionId
                ? _value.holdTransactionId
                : holdTransactionId // ignore: cast_nullable_to_non_nullable
                      as String?,
            customerName: freezed == customerName
                ? _value.customerName
                : customerName // ignore: cast_nullable_to_non_nullable
                      as String?,
            jobTitle: freezed == jobTitle
                ? _value.jobTitle
                : jobTitle // ignore: cast_nullable_to_non_nullable
                      as String?,
            offerPrice: freezed == offerPrice
                ? _value.offerPrice
                : offerPrice // ignore: cast_nullable_to_non_nullable
                      as double?,
            createdAt: freezed == createdAt
                ? _value.createdAt
                : createdAt // ignore: cast_nullable_to_non_nullable
                      as DateTime?,
            respondedAt: freezed == respondedAt
                ? _value.respondedAt
                : respondedAt // ignore: cast_nullable_to_non_nullable
                      as DateTime?,
            releasedAt: freezed == releasedAt
                ? _value.releasedAt
                : releasedAt // ignore: cast_nullable_to_non_nullable
                      as DateTime?,
          )
          as $Val,
    );
  }
}

/// @nodoc
abstract class _$$SrvDiscountRequestImplCopyWith<$Res>
    implements $SrvDiscountRequestCopyWith<$Res> {
  factory _$$SrvDiscountRequestImplCopyWith(
    _$SrvDiscountRequestImpl value,
    $Res Function(_$SrvDiscountRequestImpl) then,
  ) = __$$SrvDiscountRequestImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call({
    String id,
    String jobId,
    String offerId,
    String customerId,
    String providerId,
    int pointsAmount,
    double discountRate,
    String status,
    String? holdTransactionId,
    @JsonKey(includeToJson: false) String? customerName,
    @JsonKey(includeToJson: false) String? jobTitle,
    @JsonKey(includeToJson: false) double? offerPrice,
    DateTime? createdAt,
    DateTime? respondedAt,
    DateTime? releasedAt,
  });
}

/// @nodoc
class __$$SrvDiscountRequestImplCopyWithImpl<$Res>
    extends _$SrvDiscountRequestCopyWithImpl<$Res, _$SrvDiscountRequestImpl>
    implements _$$SrvDiscountRequestImplCopyWith<$Res> {
  __$$SrvDiscountRequestImplCopyWithImpl(
    _$SrvDiscountRequestImpl _value,
    $Res Function(_$SrvDiscountRequestImpl) _then,
  ) : super(_value, _then);

  /// Create a copy of SrvDiscountRequest
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? id = null,
    Object? jobId = null,
    Object? offerId = null,
    Object? customerId = null,
    Object? providerId = null,
    Object? pointsAmount = null,
    Object? discountRate = null,
    Object? status = null,
    Object? holdTransactionId = freezed,
    Object? customerName = freezed,
    Object? jobTitle = freezed,
    Object? offerPrice = freezed,
    Object? createdAt = freezed,
    Object? respondedAt = freezed,
    Object? releasedAt = freezed,
  }) {
    return _then(
      _$SrvDiscountRequestImpl(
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
        pointsAmount: null == pointsAmount
            ? _value.pointsAmount
            : pointsAmount // ignore: cast_nullable_to_non_nullable
                  as int,
        discountRate: null == discountRate
            ? _value.discountRate
            : discountRate // ignore: cast_nullable_to_non_nullable
                  as double,
        status: null == status
            ? _value.status
            : status // ignore: cast_nullable_to_non_nullable
                  as String,
        holdTransactionId: freezed == holdTransactionId
            ? _value.holdTransactionId
            : holdTransactionId // ignore: cast_nullable_to_non_nullable
                  as String?,
        customerName: freezed == customerName
            ? _value.customerName
            : customerName // ignore: cast_nullable_to_non_nullable
                  as String?,
        jobTitle: freezed == jobTitle
            ? _value.jobTitle
            : jobTitle // ignore: cast_nullable_to_non_nullable
                  as String?,
        offerPrice: freezed == offerPrice
            ? _value.offerPrice
            : offerPrice // ignore: cast_nullable_to_non_nullable
                  as double?,
        createdAt: freezed == createdAt
            ? _value.createdAt
            : createdAt // ignore: cast_nullable_to_non_nullable
                  as DateTime?,
        respondedAt: freezed == respondedAt
            ? _value.respondedAt
            : respondedAt // ignore: cast_nullable_to_non_nullable
                  as DateTime?,
        releasedAt: freezed == releasedAt
            ? _value.releasedAt
            : releasedAt // ignore: cast_nullable_to_non_nullable
                  as DateTime?,
      ),
    );
  }
}

/// @nodoc

@JsonSerializable(fieldRename: FieldRename.snake)
class _$SrvDiscountRequestImpl implements _SrvDiscountRequest {
  const _$SrvDiscountRequestImpl({
    required this.id,
    required this.jobId,
    required this.offerId,
    required this.customerId,
    required this.providerId,
    required this.pointsAmount,
    required this.discountRate,
    this.status = 'pending',
    this.holdTransactionId,
    @JsonKey(includeToJson: false) this.customerName,
    @JsonKey(includeToJson: false) this.jobTitle,
    @JsonKey(includeToJson: false) this.offerPrice,
    this.createdAt,
    this.respondedAt,
    this.releasedAt,
  });

  factory _$SrvDiscountRequestImpl.fromJson(Map<String, dynamic> json) =>
      _$$SrvDiscountRequestImplFromJson(json);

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
  final int pointsAmount;
  @override
  final double discountRate;
  @override
  @JsonKey()
  final String status;
  @override
  final String? holdTransactionId;
  @override
  @JsonKey(includeToJson: false)
  final String? customerName;
  @override
  @JsonKey(includeToJson: false)
  final String? jobTitle;
  @override
  @JsonKey(includeToJson: false)
  final double? offerPrice;
  @override
  final DateTime? createdAt;
  @override
  final DateTime? respondedAt;
  @override
  final DateTime? releasedAt;

  @override
  String toString() {
    return 'SrvDiscountRequest(id: $id, jobId: $jobId, offerId: $offerId, customerId: $customerId, providerId: $providerId, pointsAmount: $pointsAmount, discountRate: $discountRate, status: $status, holdTransactionId: $holdTransactionId, customerName: $customerName, jobTitle: $jobTitle, offerPrice: $offerPrice, createdAt: $createdAt, respondedAt: $respondedAt, releasedAt: $releasedAt)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$SrvDiscountRequestImpl &&
            (identical(other.id, id) || other.id == id) &&
            (identical(other.jobId, jobId) || other.jobId == jobId) &&
            (identical(other.offerId, offerId) || other.offerId == offerId) &&
            (identical(other.customerId, customerId) ||
                other.customerId == customerId) &&
            (identical(other.providerId, providerId) ||
                other.providerId == providerId) &&
            (identical(other.pointsAmount, pointsAmount) ||
                other.pointsAmount == pointsAmount) &&
            (identical(other.discountRate, discountRate) ||
                other.discountRate == discountRate) &&
            (identical(other.status, status) || other.status == status) &&
            (identical(other.holdTransactionId, holdTransactionId) ||
                other.holdTransactionId == holdTransactionId) &&
            (identical(other.customerName, customerName) ||
                other.customerName == customerName) &&
            (identical(other.jobTitle, jobTitle) ||
                other.jobTitle == jobTitle) &&
            (identical(other.offerPrice, offerPrice) ||
                other.offerPrice == offerPrice) &&
            (identical(other.createdAt, createdAt) ||
                other.createdAt == createdAt) &&
            (identical(other.respondedAt, respondedAt) ||
                other.respondedAt == respondedAt) &&
            (identical(other.releasedAt, releasedAt) ||
                other.releasedAt == releasedAt));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode => Object.hash(
    runtimeType,
    id,
    jobId,
    offerId,
    customerId,
    providerId,
    pointsAmount,
    discountRate,
    status,
    holdTransactionId,
    customerName,
    jobTitle,
    offerPrice,
    createdAt,
    respondedAt,
    releasedAt,
  );

  /// Create a copy of SrvDiscountRequest
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$SrvDiscountRequestImplCopyWith<_$SrvDiscountRequestImpl> get copyWith =>
      __$$SrvDiscountRequestImplCopyWithImpl<_$SrvDiscountRequestImpl>(
        this,
        _$identity,
      );

  @override
  Map<String, dynamic> toJson() {
    return _$$SrvDiscountRequestImplToJson(this);
  }
}

abstract class _SrvDiscountRequest implements SrvDiscountRequest {
  const factory _SrvDiscountRequest({
    required final String id,
    required final String jobId,
    required final String offerId,
    required final String customerId,
    required final String providerId,
    required final int pointsAmount,
    required final double discountRate,
    final String status,
    final String? holdTransactionId,
    @JsonKey(includeToJson: false) final String? customerName,
    @JsonKey(includeToJson: false) final String? jobTitle,
    @JsonKey(includeToJson: false) final double? offerPrice,
    final DateTime? createdAt,
    final DateTime? respondedAt,
    final DateTime? releasedAt,
  }) = _$SrvDiscountRequestImpl;

  factory _SrvDiscountRequest.fromJson(Map<String, dynamic> json) =
      _$SrvDiscountRequestImpl.fromJson;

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
  int get pointsAmount;
  @override
  double get discountRate;
  @override
  String get status;
  @override
  String? get holdTransactionId;
  @override
  @JsonKey(includeToJson: false)
  String? get customerName;
  @override
  @JsonKey(includeToJson: false)
  String? get jobTitle;
  @override
  @JsonKey(includeToJson: false)
  double? get offerPrice;
  @override
  DateTime? get createdAt;
  @override
  DateTime? get respondedAt;
  @override
  DateTime? get releasedAt;

  /// Create a copy of SrvDiscountRequest
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$SrvDiscountRequestImplCopyWith<_$SrvDiscountRequestImpl> get copyWith =>
      throw _privateConstructorUsedError;
}
