// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'corporate_profile.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

T _$identity<T>(T value) => value;

final _privateConstructorUsedError = UnsupportedError(
  'It seems like you constructed your class using `MyClass._()`. This constructor is only meant to be used by freezed and you are not supposed to need it nor use it.\nPlease check the documentation here for more information: https://github.com/rrousselGit/freezed#adding-getters-and-methods-to-our-models',
);

CorporateProfile _$CorporateProfileFromJson(Map<String, dynamic> json) {
  return _CorporateProfile.fromJson(json);
}

/// @nodoc
mixin _$CorporateProfile {
  String get id => throw _privateConstructorUsedError;
  String get profileId => throw _privateConstructorUsedError;
  String get companyName => throw _privateConstructorUsedError;
  String? get taxOffice => throw _privateConstructorUsedError;
  String? get taxNumber => throw _privateConstructorUsedError;
  String? get sector => throw _privateConstructorUsedError;
  String? get authorizedPersonName => throw _privateConstructorUsedError;
  String? get authorizedPersonTitle => throw _privateConstructorUsedError;
  String? get address => throw _privateConstructorUsedError;
  String? get district => throw _privateConstructorUsedError;
  String? get city => throw _privateConstructorUsedError;
  bool get isVerified => throw _privateConstructorUsedError;
  DateTime? get createdAt => throw _privateConstructorUsedError;
  DateTime? get updatedAt => throw _privateConstructorUsedError;

  /// Serializes this CorporateProfile to a JSON map.
  Map<String, dynamic> toJson() => throw _privateConstructorUsedError;

  /// Create a copy of CorporateProfile
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  $CorporateProfileCopyWith<CorporateProfile> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $CorporateProfileCopyWith<$Res> {
  factory $CorporateProfileCopyWith(
    CorporateProfile value,
    $Res Function(CorporateProfile) then,
  ) = _$CorporateProfileCopyWithImpl<$Res, CorporateProfile>;
  @useResult
  $Res call({
    String id,
    String profileId,
    String companyName,
    String? taxOffice,
    String? taxNumber,
    String? sector,
    String? authorizedPersonName,
    String? authorizedPersonTitle,
    String? address,
    String? district,
    String? city,
    bool isVerified,
    DateTime? createdAt,
    DateTime? updatedAt,
  });
}

/// @nodoc
class _$CorporateProfileCopyWithImpl<$Res, $Val extends CorporateProfile>
    implements $CorporateProfileCopyWith<$Res> {
  _$CorporateProfileCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  /// Create a copy of CorporateProfile
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? id = null,
    Object? profileId = null,
    Object? companyName = null,
    Object? taxOffice = freezed,
    Object? taxNumber = freezed,
    Object? sector = freezed,
    Object? authorizedPersonName = freezed,
    Object? authorizedPersonTitle = freezed,
    Object? address = freezed,
    Object? district = freezed,
    Object? city = freezed,
    Object? isVerified = null,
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
            companyName: null == companyName
                ? _value.companyName
                : companyName // ignore: cast_nullable_to_non_nullable
                      as String,
            taxOffice: freezed == taxOffice
                ? _value.taxOffice
                : taxOffice // ignore: cast_nullable_to_non_nullable
                      as String?,
            taxNumber: freezed == taxNumber
                ? _value.taxNumber
                : taxNumber // ignore: cast_nullable_to_non_nullable
                      as String?,
            sector: freezed == sector
                ? _value.sector
                : sector // ignore: cast_nullable_to_non_nullable
                      as String?,
            authorizedPersonName: freezed == authorizedPersonName
                ? _value.authorizedPersonName
                : authorizedPersonName // ignore: cast_nullable_to_non_nullable
                      as String?,
            authorizedPersonTitle: freezed == authorizedPersonTitle
                ? _value.authorizedPersonTitle
                : authorizedPersonTitle // ignore: cast_nullable_to_non_nullable
                      as String?,
            address: freezed == address
                ? _value.address
                : address // ignore: cast_nullable_to_non_nullable
                      as String?,
            district: freezed == district
                ? _value.district
                : district // ignore: cast_nullable_to_non_nullable
                      as String?,
            city: freezed == city
                ? _value.city
                : city // ignore: cast_nullable_to_non_nullable
                      as String?,
            isVerified: null == isVerified
                ? _value.isVerified
                : isVerified // ignore: cast_nullable_to_non_nullable
                      as bool,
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
abstract class _$$CorporateProfileImplCopyWith<$Res>
    implements $CorporateProfileCopyWith<$Res> {
  factory _$$CorporateProfileImplCopyWith(
    _$CorporateProfileImpl value,
    $Res Function(_$CorporateProfileImpl) then,
  ) = __$$CorporateProfileImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call({
    String id,
    String profileId,
    String companyName,
    String? taxOffice,
    String? taxNumber,
    String? sector,
    String? authorizedPersonName,
    String? authorizedPersonTitle,
    String? address,
    String? district,
    String? city,
    bool isVerified,
    DateTime? createdAt,
    DateTime? updatedAt,
  });
}

/// @nodoc
class __$$CorporateProfileImplCopyWithImpl<$Res>
    extends _$CorporateProfileCopyWithImpl<$Res, _$CorporateProfileImpl>
    implements _$$CorporateProfileImplCopyWith<$Res> {
  __$$CorporateProfileImplCopyWithImpl(
    _$CorporateProfileImpl _value,
    $Res Function(_$CorporateProfileImpl) _then,
  ) : super(_value, _then);

  /// Create a copy of CorporateProfile
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? id = null,
    Object? profileId = null,
    Object? companyName = null,
    Object? taxOffice = freezed,
    Object? taxNumber = freezed,
    Object? sector = freezed,
    Object? authorizedPersonName = freezed,
    Object? authorizedPersonTitle = freezed,
    Object? address = freezed,
    Object? district = freezed,
    Object? city = freezed,
    Object? isVerified = null,
    Object? createdAt = freezed,
    Object? updatedAt = freezed,
  }) {
    return _then(
      _$CorporateProfileImpl(
        id: null == id
            ? _value.id
            : id // ignore: cast_nullable_to_non_nullable
                  as String,
        profileId: null == profileId
            ? _value.profileId
            : profileId // ignore: cast_nullable_to_non_nullable
                  as String,
        companyName: null == companyName
            ? _value.companyName
            : companyName // ignore: cast_nullable_to_non_nullable
                  as String,
        taxOffice: freezed == taxOffice
            ? _value.taxOffice
            : taxOffice // ignore: cast_nullable_to_non_nullable
                  as String?,
        taxNumber: freezed == taxNumber
            ? _value.taxNumber
            : taxNumber // ignore: cast_nullable_to_non_nullable
                  as String?,
        sector: freezed == sector
            ? _value.sector
            : sector // ignore: cast_nullable_to_non_nullable
                  as String?,
        authorizedPersonName: freezed == authorizedPersonName
            ? _value.authorizedPersonName
            : authorizedPersonName // ignore: cast_nullable_to_non_nullable
                  as String?,
        authorizedPersonTitle: freezed == authorizedPersonTitle
            ? _value.authorizedPersonTitle
            : authorizedPersonTitle // ignore: cast_nullable_to_non_nullable
                  as String?,
        address: freezed == address
            ? _value.address
            : address // ignore: cast_nullable_to_non_nullable
                  as String?,
        district: freezed == district
            ? _value.district
            : district // ignore: cast_nullable_to_non_nullable
                  as String?,
        city: freezed == city
            ? _value.city
            : city // ignore: cast_nullable_to_non_nullable
                  as String?,
        isVerified: null == isVerified
            ? _value.isVerified
            : isVerified // ignore: cast_nullable_to_non_nullable
                  as bool,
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
class _$CorporateProfileImpl implements _CorporateProfile {
  const _$CorporateProfileImpl({
    required this.id,
    required this.profileId,
    required this.companyName,
    this.taxOffice,
    this.taxNumber,
    this.sector,
    this.authorizedPersonName,
    this.authorizedPersonTitle,
    this.address,
    this.district,
    this.city,
    this.isVerified = false,
    this.createdAt,
    this.updatedAt,
  });

  factory _$CorporateProfileImpl.fromJson(Map<String, dynamic> json) =>
      _$$CorporateProfileImplFromJson(json);

  @override
  final String id;
  @override
  final String profileId;
  @override
  final String companyName;
  @override
  final String? taxOffice;
  @override
  final String? taxNumber;
  @override
  final String? sector;
  @override
  final String? authorizedPersonName;
  @override
  final String? authorizedPersonTitle;
  @override
  final String? address;
  @override
  final String? district;
  @override
  final String? city;
  @override
  @JsonKey()
  final bool isVerified;
  @override
  final DateTime? createdAt;
  @override
  final DateTime? updatedAt;

  @override
  String toString() {
    return 'CorporateProfile(id: $id, profileId: $profileId, companyName: $companyName, taxOffice: $taxOffice, taxNumber: $taxNumber, sector: $sector, authorizedPersonName: $authorizedPersonName, authorizedPersonTitle: $authorizedPersonTitle, address: $address, district: $district, city: $city, isVerified: $isVerified, createdAt: $createdAt, updatedAt: $updatedAt)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$CorporateProfileImpl &&
            (identical(other.id, id) || other.id == id) &&
            (identical(other.profileId, profileId) ||
                other.profileId == profileId) &&
            (identical(other.companyName, companyName) ||
                other.companyName == companyName) &&
            (identical(other.taxOffice, taxOffice) ||
                other.taxOffice == taxOffice) &&
            (identical(other.taxNumber, taxNumber) ||
                other.taxNumber == taxNumber) &&
            (identical(other.sector, sector) || other.sector == sector) &&
            (identical(other.authorizedPersonName, authorizedPersonName) ||
                other.authorizedPersonName == authorizedPersonName) &&
            (identical(other.authorizedPersonTitle, authorizedPersonTitle) ||
                other.authorizedPersonTitle == authorizedPersonTitle) &&
            (identical(other.address, address) || other.address == address) &&
            (identical(other.district, district) ||
                other.district == district) &&
            (identical(other.city, city) || other.city == city) &&
            (identical(other.isVerified, isVerified) ||
                other.isVerified == isVerified) &&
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
    companyName,
    taxOffice,
    taxNumber,
    sector,
    authorizedPersonName,
    authorizedPersonTitle,
    address,
    district,
    city,
    isVerified,
    createdAt,
    updatedAt,
  );

  /// Create a copy of CorporateProfile
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$CorporateProfileImplCopyWith<_$CorporateProfileImpl> get copyWith =>
      __$$CorporateProfileImplCopyWithImpl<_$CorporateProfileImpl>(
        this,
        _$identity,
      );

  @override
  Map<String, dynamic> toJson() {
    return _$$CorporateProfileImplToJson(this);
  }
}

abstract class _CorporateProfile implements CorporateProfile {
  const factory _CorporateProfile({
    required final String id,
    required final String profileId,
    required final String companyName,
    final String? taxOffice,
    final String? taxNumber,
    final String? sector,
    final String? authorizedPersonName,
    final String? authorizedPersonTitle,
    final String? address,
    final String? district,
    final String? city,
    final bool isVerified,
    final DateTime? createdAt,
    final DateTime? updatedAt,
  }) = _$CorporateProfileImpl;

  factory _CorporateProfile.fromJson(Map<String, dynamic> json) =
      _$CorporateProfileImpl.fromJson;

  @override
  String get id;
  @override
  String get profileId;
  @override
  String get companyName;
  @override
  String? get taxOffice;
  @override
  String? get taxNumber;
  @override
  String? get sector;
  @override
  String? get authorizedPersonName;
  @override
  String? get authorizedPersonTitle;
  @override
  String? get address;
  @override
  String? get district;
  @override
  String? get city;
  @override
  bool get isVerified;
  @override
  DateTime? get createdAt;
  @override
  DateTime? get updatedAt;

  /// Create a copy of CorporateProfile
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$CorporateProfileImplCopyWith<_$CorporateProfileImpl> get copyWith =>
      throw _privateConstructorUsedError;
}
