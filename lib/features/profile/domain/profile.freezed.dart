// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'profile.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

T _$identity<T>(T value) => value;

final _privateConstructorUsedError = UnsupportedError(
  'It seems like you constructed your class using `MyClass._()`. This constructor is only meant to be used by freezed and you are not supposed to need it nor use it.\nPlease check the documentation here for more information: https://github.com/rrousselGit/freezed#adding-getters-and-methods-to-our-models',
);

Profile _$ProfileFromJson(Map<String, dynamic> json) {
  return _Profile.fromJson(json);
}

/// @nodoc
mixin _$Profile {
  String get id => throw _privateConstructorUsedError;
  String? get phone => throw _privateConstructorUsedError;
  String get fullName => throw _privateConstructorUsedError;
  String? get email => throw _privateConstructorUsedError;
  String? get avatarUrl => throw _privateConstructorUsedError;
  UserRole get role => throw _privateConstructorUsedError;
  String? get customerType => throw _privateConstructorUsedError;
  String? get address => throw _privateConstructorUsedError;
  List<String> get preferredCategoryIds => throw _privateConstructorUsedError;
  String? get district => throw _privateConstructorUsedError;
  String? get city => throw _privateConstructorUsedError;
  double? get latitude => throw _privateConstructorUsedError;
  double? get longitude => throw _privateConstructorUsedError;
  double get customerAvgRating => throw _privateConstructorUsedError;
  int get customerTotalReviews => throw _privateConstructorUsedError;
  String get preferredLanguage => throw _privateConstructorUsedError;
  bool get isActive => throw _privateConstructorUsedError;
  bool get isProfileCompleted => throw _privateConstructorUsedError;
  DateTime? get createdAt => throw _privateConstructorUsedError;
  DateTime? get updatedAt => throw _privateConstructorUsedError;

  /// Serializes this Profile to a JSON map.
  Map<String, dynamic> toJson() => throw _privateConstructorUsedError;

  /// Create a copy of Profile
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  $ProfileCopyWith<Profile> get copyWith => throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $ProfileCopyWith<$Res> {
  factory $ProfileCopyWith(Profile value, $Res Function(Profile) then) =
      _$ProfileCopyWithImpl<$Res, Profile>;
  @useResult
  $Res call({
    String id,
    String? phone,
    String fullName,
    String? email,
    String? avatarUrl,
    UserRole role,
    String? customerType,
    String? address,
    List<String> preferredCategoryIds,
    String? district,
    String? city,
    double? latitude,
    double? longitude,
    double customerAvgRating,
    int customerTotalReviews,
    String preferredLanguage,
    bool isActive,
    bool isProfileCompleted,
    DateTime? createdAt,
    DateTime? updatedAt,
  });
}

/// @nodoc
class _$ProfileCopyWithImpl<$Res, $Val extends Profile>
    implements $ProfileCopyWith<$Res> {
  _$ProfileCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  /// Create a copy of Profile
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? id = null,
    Object? phone = freezed,
    Object? fullName = null,
    Object? email = freezed,
    Object? avatarUrl = freezed,
    Object? role = null,
    Object? customerType = freezed,
    Object? address = freezed,
    Object? preferredCategoryIds = null,
    Object? district = freezed,
    Object? city = freezed,
    Object? latitude = freezed,
    Object? longitude = freezed,
    Object? customerAvgRating = null,
    Object? customerTotalReviews = null,
    Object? preferredLanguage = null,
    Object? isActive = null,
    Object? isProfileCompleted = null,
    Object? createdAt = freezed,
    Object? updatedAt = freezed,
  }) {
    return _then(
      _value.copyWith(
            id: null == id
                ? _value.id
                : id // ignore: cast_nullable_to_non_nullable
                      as String,
            phone: freezed == phone
                ? _value.phone
                : phone // ignore: cast_nullable_to_non_nullable
                      as String?,
            fullName: null == fullName
                ? _value.fullName
                : fullName // ignore: cast_nullable_to_non_nullable
                      as String,
            email: freezed == email
                ? _value.email
                : email // ignore: cast_nullable_to_non_nullable
                      as String?,
            avatarUrl: freezed == avatarUrl
                ? _value.avatarUrl
                : avatarUrl // ignore: cast_nullable_to_non_nullable
                      as String?,
            role: null == role
                ? _value.role
                : role // ignore: cast_nullable_to_non_nullable
                      as UserRole,
            customerType: freezed == customerType
                ? _value.customerType
                : customerType // ignore: cast_nullable_to_non_nullable
                      as String?,
            address: freezed == address
                ? _value.address
                : address // ignore: cast_nullable_to_non_nullable
                      as String?,
            preferredCategoryIds: null == preferredCategoryIds
                ? _value.preferredCategoryIds
                : preferredCategoryIds // ignore: cast_nullable_to_non_nullable
                      as List<String>,
            district: freezed == district
                ? _value.district
                : district // ignore: cast_nullable_to_non_nullable
                      as String?,
            city: freezed == city
                ? _value.city
                : city // ignore: cast_nullable_to_non_nullable
                      as String?,
            latitude: freezed == latitude
                ? _value.latitude
                : latitude // ignore: cast_nullable_to_non_nullable
                      as double?,
            longitude: freezed == longitude
                ? _value.longitude
                : longitude // ignore: cast_nullable_to_non_nullable
                      as double?,
            customerAvgRating: null == customerAvgRating
                ? _value.customerAvgRating
                : customerAvgRating // ignore: cast_nullable_to_non_nullable
                      as double,
            customerTotalReviews: null == customerTotalReviews
                ? _value.customerTotalReviews
                : customerTotalReviews // ignore: cast_nullable_to_non_nullable
                      as int,
            preferredLanguage: null == preferredLanguage
                ? _value.preferredLanguage
                : preferredLanguage // ignore: cast_nullable_to_non_nullable
                      as String,
            isActive: null == isActive
                ? _value.isActive
                : isActive // ignore: cast_nullable_to_non_nullable
                      as bool,
            isProfileCompleted: null == isProfileCompleted
                ? _value.isProfileCompleted
                : isProfileCompleted // ignore: cast_nullable_to_non_nullable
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
abstract class _$$ProfileImplCopyWith<$Res> implements $ProfileCopyWith<$Res> {
  factory _$$ProfileImplCopyWith(
    _$ProfileImpl value,
    $Res Function(_$ProfileImpl) then,
  ) = __$$ProfileImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call({
    String id,
    String? phone,
    String fullName,
    String? email,
    String? avatarUrl,
    UserRole role,
    String? customerType,
    String? address,
    List<String> preferredCategoryIds,
    String? district,
    String? city,
    double? latitude,
    double? longitude,
    double customerAvgRating,
    int customerTotalReviews,
    String preferredLanguage,
    bool isActive,
    bool isProfileCompleted,
    DateTime? createdAt,
    DateTime? updatedAt,
  });
}

/// @nodoc
class __$$ProfileImplCopyWithImpl<$Res>
    extends _$ProfileCopyWithImpl<$Res, _$ProfileImpl>
    implements _$$ProfileImplCopyWith<$Res> {
  __$$ProfileImplCopyWithImpl(
    _$ProfileImpl _value,
    $Res Function(_$ProfileImpl) _then,
  ) : super(_value, _then);

  /// Create a copy of Profile
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? id = null,
    Object? phone = freezed,
    Object? fullName = null,
    Object? email = freezed,
    Object? avatarUrl = freezed,
    Object? role = null,
    Object? customerType = freezed,
    Object? address = freezed,
    Object? preferredCategoryIds = null,
    Object? district = freezed,
    Object? city = freezed,
    Object? latitude = freezed,
    Object? longitude = freezed,
    Object? customerAvgRating = null,
    Object? customerTotalReviews = null,
    Object? preferredLanguage = null,
    Object? isActive = null,
    Object? isProfileCompleted = null,
    Object? createdAt = freezed,
    Object? updatedAt = freezed,
  }) {
    return _then(
      _$ProfileImpl(
        id: null == id
            ? _value.id
            : id // ignore: cast_nullable_to_non_nullable
                  as String,
        phone: freezed == phone
            ? _value.phone
            : phone // ignore: cast_nullable_to_non_nullable
                  as String?,
        fullName: null == fullName
            ? _value.fullName
            : fullName // ignore: cast_nullable_to_non_nullable
                  as String,
        email: freezed == email
            ? _value.email
            : email // ignore: cast_nullable_to_non_nullable
                  as String?,
        avatarUrl: freezed == avatarUrl
            ? _value.avatarUrl
            : avatarUrl // ignore: cast_nullable_to_non_nullable
                  as String?,
        role: null == role
            ? _value.role
            : role // ignore: cast_nullable_to_non_nullable
                  as UserRole,
        customerType: freezed == customerType
            ? _value.customerType
            : customerType // ignore: cast_nullable_to_non_nullable
                  as String?,
        address: freezed == address
            ? _value.address
            : address // ignore: cast_nullable_to_non_nullable
                  as String?,
        preferredCategoryIds: null == preferredCategoryIds
            ? _value._preferredCategoryIds
            : preferredCategoryIds // ignore: cast_nullable_to_non_nullable
                  as List<String>,
        district: freezed == district
            ? _value.district
            : district // ignore: cast_nullable_to_non_nullable
                  as String?,
        city: freezed == city
            ? _value.city
            : city // ignore: cast_nullable_to_non_nullable
                  as String?,
        latitude: freezed == latitude
            ? _value.latitude
            : latitude // ignore: cast_nullable_to_non_nullable
                  as double?,
        longitude: freezed == longitude
            ? _value.longitude
            : longitude // ignore: cast_nullable_to_non_nullable
                  as double?,
        customerAvgRating: null == customerAvgRating
            ? _value.customerAvgRating
            : customerAvgRating // ignore: cast_nullable_to_non_nullable
                  as double,
        customerTotalReviews: null == customerTotalReviews
            ? _value.customerTotalReviews
            : customerTotalReviews // ignore: cast_nullable_to_non_nullable
                  as int,
        preferredLanguage: null == preferredLanguage
            ? _value.preferredLanguage
            : preferredLanguage // ignore: cast_nullable_to_non_nullable
                  as String,
        isActive: null == isActive
            ? _value.isActive
            : isActive // ignore: cast_nullable_to_non_nullable
                  as bool,
        isProfileCompleted: null == isProfileCompleted
            ? _value.isProfileCompleted
            : isProfileCompleted // ignore: cast_nullable_to_non_nullable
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
class _$ProfileImpl implements _Profile {
  const _$ProfileImpl({
    required this.id,
    this.phone,
    required this.fullName,
    this.email,
    this.avatarUrl,
    this.role = UserRole.customer,
    this.customerType,
    this.address,
    final List<String> preferredCategoryIds = const <String>[],
    this.district,
    this.city,
    this.latitude,
    this.longitude,
    this.customerAvgRating = 0,
    this.customerTotalReviews = 0,
    this.preferredLanguage = 'tr',
    this.isActive = true,
    this.isProfileCompleted = false,
    this.createdAt,
    this.updatedAt,
  }) : _preferredCategoryIds = preferredCategoryIds;

  factory _$ProfileImpl.fromJson(Map<String, dynamic> json) =>
      _$$ProfileImplFromJson(json);

  @override
  final String id;
  @override
  final String? phone;
  @override
  final String fullName;
  @override
  final String? email;
  @override
  final String? avatarUrl;
  @override
  @JsonKey()
  final UserRole role;
  @override
  final String? customerType;
  @override
  final String? address;
  final List<String> _preferredCategoryIds;
  @override
  @JsonKey()
  List<String> get preferredCategoryIds {
    if (_preferredCategoryIds is EqualUnmodifiableListView)
      return _preferredCategoryIds;
    // ignore: implicit_dynamic_type
    return EqualUnmodifiableListView(_preferredCategoryIds);
  }

  @override
  final String? district;
  @override
  final String? city;
  @override
  final double? latitude;
  @override
  final double? longitude;
  @override
  @JsonKey()
  final double customerAvgRating;
  @override
  @JsonKey()
  final int customerTotalReviews;
  @override
  @JsonKey()
  final String preferredLanguage;
  @override
  @JsonKey()
  final bool isActive;
  @override
  @JsonKey()
  final bool isProfileCompleted;
  @override
  final DateTime? createdAt;
  @override
  final DateTime? updatedAt;

  @override
  String toString() {
    return 'Profile(id: $id, phone: $phone, fullName: $fullName, email: $email, avatarUrl: $avatarUrl, role: $role, customerType: $customerType, address: $address, preferredCategoryIds: $preferredCategoryIds, district: $district, city: $city, latitude: $latitude, longitude: $longitude, customerAvgRating: $customerAvgRating, customerTotalReviews: $customerTotalReviews, preferredLanguage: $preferredLanguage, isActive: $isActive, isProfileCompleted: $isProfileCompleted, createdAt: $createdAt, updatedAt: $updatedAt)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$ProfileImpl &&
            (identical(other.id, id) || other.id == id) &&
            (identical(other.phone, phone) || other.phone == phone) &&
            (identical(other.fullName, fullName) ||
                other.fullName == fullName) &&
            (identical(other.email, email) || other.email == email) &&
            (identical(other.avatarUrl, avatarUrl) ||
                other.avatarUrl == avatarUrl) &&
            (identical(other.role, role) || other.role == role) &&
            (identical(other.customerType, customerType) ||
                other.customerType == customerType) &&
            (identical(other.address, address) || other.address == address) &&
            const DeepCollectionEquality().equals(
              other._preferredCategoryIds,
              _preferredCategoryIds,
            ) &&
            (identical(other.district, district) ||
                other.district == district) &&
            (identical(other.city, city) || other.city == city) &&
            (identical(other.latitude, latitude) ||
                other.latitude == latitude) &&
            (identical(other.longitude, longitude) ||
                other.longitude == longitude) &&
            (identical(other.customerAvgRating, customerAvgRating) ||
                other.customerAvgRating == customerAvgRating) &&
            (identical(other.customerTotalReviews, customerTotalReviews) ||
                other.customerTotalReviews == customerTotalReviews) &&
            (identical(other.preferredLanguage, preferredLanguage) ||
                other.preferredLanguage == preferredLanguage) &&
            (identical(other.isActive, isActive) ||
                other.isActive == isActive) &&
            (identical(other.isProfileCompleted, isProfileCompleted) ||
                other.isProfileCompleted == isProfileCompleted) &&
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
    phone,
    fullName,
    email,
    avatarUrl,
    role,
    customerType,
    address,
    const DeepCollectionEquality().hash(_preferredCategoryIds),
    district,
    city,
    latitude,
    longitude,
    customerAvgRating,
    customerTotalReviews,
    preferredLanguage,
    isActive,
    isProfileCompleted,
    createdAt,
    updatedAt,
  ]);

  /// Create a copy of Profile
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$ProfileImplCopyWith<_$ProfileImpl> get copyWith =>
      __$$ProfileImplCopyWithImpl<_$ProfileImpl>(this, _$identity);

  @override
  Map<String, dynamic> toJson() {
    return _$$ProfileImplToJson(this);
  }
}

abstract class _Profile implements Profile {
  const factory _Profile({
    required final String id,
    final String? phone,
    required final String fullName,
    final String? email,
    final String? avatarUrl,
    final UserRole role,
    final String? customerType,
    final String? address,
    final List<String> preferredCategoryIds,
    final String? district,
    final String? city,
    final double? latitude,
    final double? longitude,
    final double customerAvgRating,
    final int customerTotalReviews,
    final String preferredLanguage,
    final bool isActive,
    final bool isProfileCompleted,
    final DateTime? createdAt,
    final DateTime? updatedAt,
  }) = _$ProfileImpl;

  factory _Profile.fromJson(Map<String, dynamic> json) = _$ProfileImpl.fromJson;

  @override
  String get id;
  @override
  String? get phone;
  @override
  String get fullName;
  @override
  String? get email;
  @override
  String? get avatarUrl;
  @override
  UserRole get role;
  @override
  String? get customerType;
  @override
  String? get address;
  @override
  List<String> get preferredCategoryIds;
  @override
  String? get district;
  @override
  String? get city;
  @override
  double? get latitude;
  @override
  double? get longitude;
  @override
  double get customerAvgRating;
  @override
  int get customerTotalReviews;
  @override
  String get preferredLanguage;
  @override
  bool get isActive;
  @override
  bool get isProfileCompleted;
  @override
  DateTime? get createdAt;
  @override
  DateTime? get updatedAt;

  /// Create a copy of Profile
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$ProfileImplCopyWith<_$ProfileImpl> get copyWith =>
      throw _privateConstructorUsedError;
}
