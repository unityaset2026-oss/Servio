// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'provider_payment_details.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

T _$identity<T>(T value) => value;

final _privateConstructorUsedError = UnsupportedError(
  'It seems like you constructed your class using `MyClass._()`. This constructor is only meant to be used by freezed and you are not supposed to need it nor use it.\nPlease check the documentation here for more information: https://github.com/rrousselGit/freezed#adding-getters-and-methods-to-our-models',
);

ProviderPaymentDetails _$ProviderPaymentDetailsFromJson(
  Map<String, dynamic> json,
) {
  return _ProviderPaymentDetails.fromJson(json);
}

/// @nodoc
mixin _$ProviderPaymentDetails {
  String get id => throw _privateConstructorUsedError;
  String get profileId => throw _privateConstructorUsedError;
  String? get providerProfileId => throw _privateConstructorUsedError;
  String? get accountHolderName => throw _privateConstructorUsedError;
  String? get iban => throw _privateConstructorUsedError;
  String? get identityNumber => throw _privateConstructorUsedError;
  String? get taxNumber => throw _privateConstructorUsedError;
  DateTime? get createdAt => throw _privateConstructorUsedError;
  DateTime? get updatedAt => throw _privateConstructorUsedError;

  /// Serializes this ProviderPaymentDetails to a JSON map.
  Map<String, dynamic> toJson() => throw _privateConstructorUsedError;

  /// Create a copy of ProviderPaymentDetails
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  $ProviderPaymentDetailsCopyWith<ProviderPaymentDetails> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $ProviderPaymentDetailsCopyWith<$Res> {
  factory $ProviderPaymentDetailsCopyWith(
    ProviderPaymentDetails value,
    $Res Function(ProviderPaymentDetails) then,
  ) = _$ProviderPaymentDetailsCopyWithImpl<$Res, ProviderPaymentDetails>;
  @useResult
  $Res call({
    String id,
    String profileId,
    String? providerProfileId,
    String? accountHolderName,
    String? iban,
    String? identityNumber,
    String? taxNumber,
    DateTime? createdAt,
    DateTime? updatedAt,
  });
}

/// @nodoc
class _$ProviderPaymentDetailsCopyWithImpl<
  $Res,
  $Val extends ProviderPaymentDetails
>
    implements $ProviderPaymentDetailsCopyWith<$Res> {
  _$ProviderPaymentDetailsCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  /// Create a copy of ProviderPaymentDetails
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? id = null,
    Object? profileId = null,
    Object? providerProfileId = freezed,
    Object? accountHolderName = freezed,
    Object? iban = freezed,
    Object? identityNumber = freezed,
    Object? taxNumber = freezed,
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
            providerProfileId: freezed == providerProfileId
                ? _value.providerProfileId
                : providerProfileId // ignore: cast_nullable_to_non_nullable
                      as String?,
            accountHolderName: freezed == accountHolderName
                ? _value.accountHolderName
                : accountHolderName // ignore: cast_nullable_to_non_nullable
                      as String?,
            iban: freezed == iban
                ? _value.iban
                : iban // ignore: cast_nullable_to_non_nullable
                      as String?,
            identityNumber: freezed == identityNumber
                ? _value.identityNumber
                : identityNumber // ignore: cast_nullable_to_non_nullable
                      as String?,
            taxNumber: freezed == taxNumber
                ? _value.taxNumber
                : taxNumber // ignore: cast_nullable_to_non_nullable
                      as String?,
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
abstract class _$$ProviderPaymentDetailsImplCopyWith<$Res>
    implements $ProviderPaymentDetailsCopyWith<$Res> {
  factory _$$ProviderPaymentDetailsImplCopyWith(
    _$ProviderPaymentDetailsImpl value,
    $Res Function(_$ProviderPaymentDetailsImpl) then,
  ) = __$$ProviderPaymentDetailsImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call({
    String id,
    String profileId,
    String? providerProfileId,
    String? accountHolderName,
    String? iban,
    String? identityNumber,
    String? taxNumber,
    DateTime? createdAt,
    DateTime? updatedAt,
  });
}

/// @nodoc
class __$$ProviderPaymentDetailsImplCopyWithImpl<$Res>
    extends
        _$ProviderPaymentDetailsCopyWithImpl<$Res, _$ProviderPaymentDetailsImpl>
    implements _$$ProviderPaymentDetailsImplCopyWith<$Res> {
  __$$ProviderPaymentDetailsImplCopyWithImpl(
    _$ProviderPaymentDetailsImpl _value,
    $Res Function(_$ProviderPaymentDetailsImpl) _then,
  ) : super(_value, _then);

  /// Create a copy of ProviderPaymentDetails
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? id = null,
    Object? profileId = null,
    Object? providerProfileId = freezed,
    Object? accountHolderName = freezed,
    Object? iban = freezed,
    Object? identityNumber = freezed,
    Object? taxNumber = freezed,
    Object? createdAt = freezed,
    Object? updatedAt = freezed,
  }) {
    return _then(
      _$ProviderPaymentDetailsImpl(
        id: null == id
            ? _value.id
            : id // ignore: cast_nullable_to_non_nullable
                  as String,
        profileId: null == profileId
            ? _value.profileId
            : profileId // ignore: cast_nullable_to_non_nullable
                  as String,
        providerProfileId: freezed == providerProfileId
            ? _value.providerProfileId
            : providerProfileId // ignore: cast_nullable_to_non_nullable
                  as String?,
        accountHolderName: freezed == accountHolderName
            ? _value.accountHolderName
            : accountHolderName // ignore: cast_nullable_to_non_nullable
                  as String?,
        iban: freezed == iban
            ? _value.iban
            : iban // ignore: cast_nullable_to_non_nullable
                  as String?,
        identityNumber: freezed == identityNumber
            ? _value.identityNumber
            : identityNumber // ignore: cast_nullable_to_non_nullable
                  as String?,
        taxNumber: freezed == taxNumber
            ? _value.taxNumber
            : taxNumber // ignore: cast_nullable_to_non_nullable
                  as String?,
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
class _$ProviderPaymentDetailsImpl implements _ProviderPaymentDetails {
  const _$ProviderPaymentDetailsImpl({
    required this.id,
    required this.profileId,
    this.providerProfileId,
    this.accountHolderName,
    this.iban,
    this.identityNumber,
    this.taxNumber,
    this.createdAt,
    this.updatedAt,
  });

  factory _$ProviderPaymentDetailsImpl.fromJson(Map<String, dynamic> json) =>
      _$$ProviderPaymentDetailsImplFromJson(json);

  @override
  final String id;
  @override
  final String profileId;
  @override
  final String? providerProfileId;
  @override
  final String? accountHolderName;
  @override
  final String? iban;
  @override
  final String? identityNumber;
  @override
  final String? taxNumber;
  @override
  final DateTime? createdAt;
  @override
  final DateTime? updatedAt;

  @override
  String toString() {
    return 'ProviderPaymentDetails(id: $id, profileId: $profileId, providerProfileId: $providerProfileId, accountHolderName: $accountHolderName, iban: $iban, identityNumber: $identityNumber, taxNumber: $taxNumber, createdAt: $createdAt, updatedAt: $updatedAt)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$ProviderPaymentDetailsImpl &&
            (identical(other.id, id) || other.id == id) &&
            (identical(other.profileId, profileId) ||
                other.profileId == profileId) &&
            (identical(other.providerProfileId, providerProfileId) ||
                other.providerProfileId == providerProfileId) &&
            (identical(other.accountHolderName, accountHolderName) ||
                other.accountHolderName == accountHolderName) &&
            (identical(other.iban, iban) || other.iban == iban) &&
            (identical(other.identityNumber, identityNumber) ||
                other.identityNumber == identityNumber) &&
            (identical(other.taxNumber, taxNumber) ||
                other.taxNumber == taxNumber) &&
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
    providerProfileId,
    accountHolderName,
    iban,
    identityNumber,
    taxNumber,
    createdAt,
    updatedAt,
  );

  /// Create a copy of ProviderPaymentDetails
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$ProviderPaymentDetailsImplCopyWith<_$ProviderPaymentDetailsImpl>
  get copyWith =>
      __$$ProviderPaymentDetailsImplCopyWithImpl<_$ProviderPaymentDetailsImpl>(
        this,
        _$identity,
      );

  @override
  Map<String, dynamic> toJson() {
    return _$$ProviderPaymentDetailsImplToJson(this);
  }
}

abstract class _ProviderPaymentDetails implements ProviderPaymentDetails {
  const factory _ProviderPaymentDetails({
    required final String id,
    required final String profileId,
    final String? providerProfileId,
    final String? accountHolderName,
    final String? iban,
    final String? identityNumber,
    final String? taxNumber,
    final DateTime? createdAt,
    final DateTime? updatedAt,
  }) = _$ProviderPaymentDetailsImpl;

  factory _ProviderPaymentDetails.fromJson(Map<String, dynamic> json) =
      _$ProviderPaymentDetailsImpl.fromJson;

  @override
  String get id;
  @override
  String get profileId;
  @override
  String? get providerProfileId;
  @override
  String? get accountHolderName;
  @override
  String? get iban;
  @override
  String? get identityNumber;
  @override
  String? get taxNumber;
  @override
  DateTime? get createdAt;
  @override
  DateTime? get updatedAt;

  /// Create a copy of ProviderPaymentDetails
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$ProviderPaymentDetailsImplCopyWith<_$ProviderPaymentDetailsImpl>
  get copyWith => throw _privateConstructorUsedError;
}
