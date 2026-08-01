// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'offer.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

T _$identity<T>(T value) => value;

final _privateConstructorUsedError = UnsupportedError(
  'It seems like you constructed your class using `MyClass._()`. This constructor is only meant to be used by freezed and you are not supposed to need it nor use it.\nPlease check the documentation here for more information: https://github.com/rrousselGit/freezed#adding-getters-and-methods-to-our-models',
);

Offer _$OfferFromJson(Map<String, dynamic> json) {
  return _Offer.fromJson(json);
}

/// @nodoc
mixin _$Offer {
  String get id => throw _privateConstructorUsedError;
  String get jobId => throw _privateConstructorUsedError;
  String get providerId => throw _privateConstructorUsedError;
  double get price => throw _privateConstructorUsedError;
  String? get description => throw _privateConstructorUsedError;
  String? get estimatedDuration => throw _privateConstructorUsedError;
  OfferStatus get status => throw _privateConstructorUsedError;
  DateTime? get createdAt => throw _privateConstructorUsedError;
  DateTime? get updatedAt => throw _privateConstructorUsedError;
  @JsonKey(includeToJson: false)
  Job? get job => throw _privateConstructorUsedError;
  @JsonKey(name: 'customer_profile', includeToJson: false)
  Profile? get customerProfile => throw _privateConstructorUsedError;
  @JsonKey(includeToJson: false)
  OfferProviderInfo? get providerInfo => throw _privateConstructorUsedError;

  /// Serializes this Offer to a JSON map.
  Map<String, dynamic> toJson() => throw _privateConstructorUsedError;

  /// Create a copy of Offer
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  $OfferCopyWith<Offer> get copyWith => throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $OfferCopyWith<$Res> {
  factory $OfferCopyWith(Offer value, $Res Function(Offer) then) =
      _$OfferCopyWithImpl<$Res, Offer>;
  @useResult
  $Res call({
    String id,
    String jobId,
    String providerId,
    double price,
    String? description,
    String? estimatedDuration,
    OfferStatus status,
    DateTime? createdAt,
    DateTime? updatedAt,
    @JsonKey(includeToJson: false) Job? job,
    @JsonKey(name: 'customer_profile', includeToJson: false)
    Profile? customerProfile,
    @JsonKey(includeToJson: false) OfferProviderInfo? providerInfo,
  });

  $JobCopyWith<$Res>? get job;
  $ProfileCopyWith<$Res>? get customerProfile;
}

/// @nodoc
class _$OfferCopyWithImpl<$Res, $Val extends Offer>
    implements $OfferCopyWith<$Res> {
  _$OfferCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  /// Create a copy of Offer
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? id = null,
    Object? jobId = null,
    Object? providerId = null,
    Object? price = null,
    Object? description = freezed,
    Object? estimatedDuration = freezed,
    Object? status = null,
    Object? createdAt = freezed,
    Object? updatedAt = freezed,
    Object? job = freezed,
    Object? customerProfile = freezed,
    Object? providerInfo = freezed,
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
            providerId: null == providerId
                ? _value.providerId
                : providerId // ignore: cast_nullable_to_non_nullable
                      as String,
            price: null == price
                ? _value.price
                : price // ignore: cast_nullable_to_non_nullable
                      as double,
            description: freezed == description
                ? _value.description
                : description // ignore: cast_nullable_to_non_nullable
                      as String?,
            estimatedDuration: freezed == estimatedDuration
                ? _value.estimatedDuration
                : estimatedDuration // ignore: cast_nullable_to_non_nullable
                      as String?,
            status: null == status
                ? _value.status
                : status // ignore: cast_nullable_to_non_nullable
                      as OfferStatus,
            createdAt: freezed == createdAt
                ? _value.createdAt
                : createdAt // ignore: cast_nullable_to_non_nullable
                      as DateTime?,
            updatedAt: freezed == updatedAt
                ? _value.updatedAt
                : updatedAt // ignore: cast_nullable_to_non_nullable
                      as DateTime?,
            job: freezed == job
                ? _value.job
                : job // ignore: cast_nullable_to_non_nullable
                      as Job?,
            customerProfile: freezed == customerProfile
                ? _value.customerProfile
                : customerProfile // ignore: cast_nullable_to_non_nullable
                      as Profile?,
            providerInfo: freezed == providerInfo
                ? _value.providerInfo
                : providerInfo // ignore: cast_nullable_to_non_nullable
                      as OfferProviderInfo?,
          )
          as $Val,
    );
  }

  /// Create a copy of Offer
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
  $JobCopyWith<$Res>? get job {
    if (_value.job == null) {
      return null;
    }

    return $JobCopyWith<$Res>(_value.job!, (value) {
      return _then(_value.copyWith(job: value) as $Val);
    });
  }

  /// Create a copy of Offer
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
  $ProfileCopyWith<$Res>? get customerProfile {
    if (_value.customerProfile == null) {
      return null;
    }

    return $ProfileCopyWith<$Res>(_value.customerProfile!, (value) {
      return _then(_value.copyWith(customerProfile: value) as $Val);
    });
  }
}

/// @nodoc
abstract class _$$OfferImplCopyWith<$Res> implements $OfferCopyWith<$Res> {
  factory _$$OfferImplCopyWith(
    _$OfferImpl value,
    $Res Function(_$OfferImpl) then,
  ) = __$$OfferImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call({
    String id,
    String jobId,
    String providerId,
    double price,
    String? description,
    String? estimatedDuration,
    OfferStatus status,
    DateTime? createdAt,
    DateTime? updatedAt,
    @JsonKey(includeToJson: false) Job? job,
    @JsonKey(name: 'customer_profile', includeToJson: false)
    Profile? customerProfile,
    @JsonKey(includeToJson: false) OfferProviderInfo? providerInfo,
  });

  @override
  $JobCopyWith<$Res>? get job;
  @override
  $ProfileCopyWith<$Res>? get customerProfile;
}

/// @nodoc
class __$$OfferImplCopyWithImpl<$Res>
    extends _$OfferCopyWithImpl<$Res, _$OfferImpl>
    implements _$$OfferImplCopyWith<$Res> {
  __$$OfferImplCopyWithImpl(
    _$OfferImpl _value,
    $Res Function(_$OfferImpl) _then,
  ) : super(_value, _then);

  /// Create a copy of Offer
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? id = null,
    Object? jobId = null,
    Object? providerId = null,
    Object? price = null,
    Object? description = freezed,
    Object? estimatedDuration = freezed,
    Object? status = null,
    Object? createdAt = freezed,
    Object? updatedAt = freezed,
    Object? job = freezed,
    Object? customerProfile = freezed,
    Object? providerInfo = freezed,
  }) {
    return _then(
      _$OfferImpl(
        id: null == id
            ? _value.id
            : id // ignore: cast_nullable_to_non_nullable
                  as String,
        jobId: null == jobId
            ? _value.jobId
            : jobId // ignore: cast_nullable_to_non_nullable
                  as String,
        providerId: null == providerId
            ? _value.providerId
            : providerId // ignore: cast_nullable_to_non_nullable
                  as String,
        price: null == price
            ? _value.price
            : price // ignore: cast_nullable_to_non_nullable
                  as double,
        description: freezed == description
            ? _value.description
            : description // ignore: cast_nullable_to_non_nullable
                  as String?,
        estimatedDuration: freezed == estimatedDuration
            ? _value.estimatedDuration
            : estimatedDuration // ignore: cast_nullable_to_non_nullable
                  as String?,
        status: null == status
            ? _value.status
            : status // ignore: cast_nullable_to_non_nullable
                  as OfferStatus,
        createdAt: freezed == createdAt
            ? _value.createdAt
            : createdAt // ignore: cast_nullable_to_non_nullable
                  as DateTime?,
        updatedAt: freezed == updatedAt
            ? _value.updatedAt
            : updatedAt // ignore: cast_nullable_to_non_nullable
                  as DateTime?,
        job: freezed == job
            ? _value.job
            : job // ignore: cast_nullable_to_non_nullable
                  as Job?,
        customerProfile: freezed == customerProfile
            ? _value.customerProfile
            : customerProfile // ignore: cast_nullable_to_non_nullable
                  as Profile?,
        providerInfo: freezed == providerInfo
            ? _value.providerInfo
            : providerInfo // ignore: cast_nullable_to_non_nullable
                  as OfferProviderInfo?,
      ),
    );
  }
}

/// @nodoc

@JsonSerializable(fieldRename: FieldRename.snake)
class _$OfferImpl implements _Offer {
  const _$OfferImpl({
    required this.id,
    required this.jobId,
    required this.providerId,
    required this.price,
    this.description,
    this.estimatedDuration,
    this.status = OfferStatus.pending,
    this.createdAt,
    this.updatedAt,
    @JsonKey(includeToJson: false) this.job,
    @JsonKey(name: 'customer_profile', includeToJson: false)
    this.customerProfile,
    @JsonKey(includeToJson: false) this.providerInfo,
  });

  factory _$OfferImpl.fromJson(Map<String, dynamic> json) =>
      _$$OfferImplFromJson(json);

  @override
  final String id;
  @override
  final String jobId;
  @override
  final String providerId;
  @override
  final double price;
  @override
  final String? description;
  @override
  final String? estimatedDuration;
  @override
  @JsonKey()
  final OfferStatus status;
  @override
  final DateTime? createdAt;
  @override
  final DateTime? updatedAt;
  @override
  @JsonKey(includeToJson: false)
  final Job? job;
  @override
  @JsonKey(name: 'customer_profile', includeToJson: false)
  final Profile? customerProfile;
  @override
  @JsonKey(includeToJson: false)
  final OfferProviderInfo? providerInfo;

  @override
  String toString() {
    return 'Offer(id: $id, jobId: $jobId, providerId: $providerId, price: $price, description: $description, estimatedDuration: $estimatedDuration, status: $status, createdAt: $createdAt, updatedAt: $updatedAt, job: $job, customerProfile: $customerProfile, providerInfo: $providerInfo)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$OfferImpl &&
            (identical(other.id, id) || other.id == id) &&
            (identical(other.jobId, jobId) || other.jobId == jobId) &&
            (identical(other.providerId, providerId) ||
                other.providerId == providerId) &&
            (identical(other.price, price) || other.price == price) &&
            (identical(other.description, description) ||
                other.description == description) &&
            (identical(other.estimatedDuration, estimatedDuration) ||
                other.estimatedDuration == estimatedDuration) &&
            (identical(other.status, status) || other.status == status) &&
            (identical(other.createdAt, createdAt) ||
                other.createdAt == createdAt) &&
            (identical(other.updatedAt, updatedAt) ||
                other.updatedAt == updatedAt) &&
            (identical(other.job, job) || other.job == job) &&
            (identical(other.customerProfile, customerProfile) ||
                other.customerProfile == customerProfile) &&
            (identical(other.providerInfo, providerInfo) ||
                other.providerInfo == providerInfo));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode => Object.hash(
    runtimeType,
    id,
    jobId,
    providerId,
    price,
    description,
    estimatedDuration,
    status,
    createdAt,
    updatedAt,
    job,
    customerProfile,
    providerInfo,
  );

  /// Create a copy of Offer
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$OfferImplCopyWith<_$OfferImpl> get copyWith =>
      __$$OfferImplCopyWithImpl<_$OfferImpl>(this, _$identity);

  @override
  Map<String, dynamic> toJson() {
    return _$$OfferImplToJson(this);
  }
}

abstract class _Offer implements Offer {
  const factory _Offer({
    required final String id,
    required final String jobId,
    required final String providerId,
    required final double price,
    final String? description,
    final String? estimatedDuration,
    final OfferStatus status,
    final DateTime? createdAt,
    final DateTime? updatedAt,
    @JsonKey(includeToJson: false) final Job? job,
    @JsonKey(name: 'customer_profile', includeToJson: false)
    final Profile? customerProfile,
    @JsonKey(includeToJson: false) final OfferProviderInfo? providerInfo,
  }) = _$OfferImpl;

  factory _Offer.fromJson(Map<String, dynamic> json) = _$OfferImpl.fromJson;

  @override
  String get id;
  @override
  String get jobId;
  @override
  String get providerId;
  @override
  double get price;
  @override
  String? get description;
  @override
  String? get estimatedDuration;
  @override
  OfferStatus get status;
  @override
  DateTime? get createdAt;
  @override
  DateTime? get updatedAt;
  @override
  @JsonKey(includeToJson: false)
  Job? get job;
  @override
  @JsonKey(name: 'customer_profile', includeToJson: false)
  Profile? get customerProfile;
  @override
  @JsonKey(includeToJson: false)
  OfferProviderInfo? get providerInfo;

  /// Create a copy of Offer
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$OfferImplCopyWith<_$OfferImpl> get copyWith =>
      throw _privateConstructorUsedError;
}
