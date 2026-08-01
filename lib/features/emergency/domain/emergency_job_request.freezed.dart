// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'emergency_job_request.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

T _$identity<T>(T value) => value;

final _privateConstructorUsedError = UnsupportedError(
  'It seems like you constructed your class using `MyClass._()`. This constructor is only meant to be used by freezed and you are not supposed to need it nor use it.\nPlease check the documentation here for more information: https://github.com/rrousselGit/freezed#adding-getters-and-methods-to-our-models',
);

EmergencyJobRequest _$EmergencyJobRequestFromJson(Map<String, dynamic> json) {
  return _EmergencyJobRequest.fromJson(json);
}

/// @nodoc
mixin _$EmergencyJobRequest {
  String get categoryId => throw _privateConstructorUsedError;
  String get title => throw _privateConstructorUsedError;
  String? get description => throw _privateConstructorUsedError;
  List<String> get imageUrls => throw _privateConstructorUsedError;
  double get latitude => throw _privateConstructorUsedError;
  double get longitude => throw _privateConstructorUsedError;
  String? get city => throw _privateConstructorUsedError;
  String? get district => throw _privateConstructorUsedError;
  String? get address => throw _privateConstructorUsedError;
  double get emergencyRadiusKm => throw _privateConstructorUsedError;
  bool get liveLocationEnabled => throw _privateConstructorUsedError;
  double? get budgetMin => throw _privateConstructorUsedError;
  double? get budgetMax => throw _privateConstructorUsedError;

  /// Serializes this EmergencyJobRequest to a JSON map.
  Map<String, dynamic> toJson() => throw _privateConstructorUsedError;

  /// Create a copy of EmergencyJobRequest
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  $EmergencyJobRequestCopyWith<EmergencyJobRequest> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $EmergencyJobRequestCopyWith<$Res> {
  factory $EmergencyJobRequestCopyWith(
    EmergencyJobRequest value,
    $Res Function(EmergencyJobRequest) then,
  ) = _$EmergencyJobRequestCopyWithImpl<$Res, EmergencyJobRequest>;
  @useResult
  $Res call({
    String categoryId,
    String title,
    String? description,
    List<String> imageUrls,
    double latitude,
    double longitude,
    String? city,
    String? district,
    String? address,
    double emergencyRadiusKm,
    bool liveLocationEnabled,
    double? budgetMin,
    double? budgetMax,
  });
}

/// @nodoc
class _$EmergencyJobRequestCopyWithImpl<$Res, $Val extends EmergencyJobRequest>
    implements $EmergencyJobRequestCopyWith<$Res> {
  _$EmergencyJobRequestCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  /// Create a copy of EmergencyJobRequest
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? categoryId = null,
    Object? title = null,
    Object? description = freezed,
    Object? imageUrls = null,
    Object? latitude = null,
    Object? longitude = null,
    Object? city = freezed,
    Object? district = freezed,
    Object? address = freezed,
    Object? emergencyRadiusKm = null,
    Object? liveLocationEnabled = null,
    Object? budgetMin = freezed,
    Object? budgetMax = freezed,
  }) {
    return _then(
      _value.copyWith(
            categoryId: null == categoryId
                ? _value.categoryId
                : categoryId // ignore: cast_nullable_to_non_nullable
                      as String,
            title: null == title
                ? _value.title
                : title // ignore: cast_nullable_to_non_nullable
                      as String,
            description: freezed == description
                ? _value.description
                : description // ignore: cast_nullable_to_non_nullable
                      as String?,
            imageUrls: null == imageUrls
                ? _value.imageUrls
                : imageUrls // ignore: cast_nullable_to_non_nullable
                      as List<String>,
            latitude: null == latitude
                ? _value.latitude
                : latitude // ignore: cast_nullable_to_non_nullable
                      as double,
            longitude: null == longitude
                ? _value.longitude
                : longitude // ignore: cast_nullable_to_non_nullable
                      as double,
            city: freezed == city
                ? _value.city
                : city // ignore: cast_nullable_to_non_nullable
                      as String?,
            district: freezed == district
                ? _value.district
                : district // ignore: cast_nullable_to_non_nullable
                      as String?,
            address: freezed == address
                ? _value.address
                : address // ignore: cast_nullable_to_non_nullable
                      as String?,
            emergencyRadiusKm: null == emergencyRadiusKm
                ? _value.emergencyRadiusKm
                : emergencyRadiusKm // ignore: cast_nullable_to_non_nullable
                      as double,
            liveLocationEnabled: null == liveLocationEnabled
                ? _value.liveLocationEnabled
                : liveLocationEnabled // ignore: cast_nullable_to_non_nullable
                      as bool,
            budgetMin: freezed == budgetMin
                ? _value.budgetMin
                : budgetMin // ignore: cast_nullable_to_non_nullable
                      as double?,
            budgetMax: freezed == budgetMax
                ? _value.budgetMax
                : budgetMax // ignore: cast_nullable_to_non_nullable
                      as double?,
          )
          as $Val,
    );
  }
}

/// @nodoc
abstract class _$$EmergencyJobRequestImplCopyWith<$Res>
    implements $EmergencyJobRequestCopyWith<$Res> {
  factory _$$EmergencyJobRequestImplCopyWith(
    _$EmergencyJobRequestImpl value,
    $Res Function(_$EmergencyJobRequestImpl) then,
  ) = __$$EmergencyJobRequestImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call({
    String categoryId,
    String title,
    String? description,
    List<String> imageUrls,
    double latitude,
    double longitude,
    String? city,
    String? district,
    String? address,
    double emergencyRadiusKm,
    bool liveLocationEnabled,
    double? budgetMin,
    double? budgetMax,
  });
}

/// @nodoc
class __$$EmergencyJobRequestImplCopyWithImpl<$Res>
    extends _$EmergencyJobRequestCopyWithImpl<$Res, _$EmergencyJobRequestImpl>
    implements _$$EmergencyJobRequestImplCopyWith<$Res> {
  __$$EmergencyJobRequestImplCopyWithImpl(
    _$EmergencyJobRequestImpl _value,
    $Res Function(_$EmergencyJobRequestImpl) _then,
  ) : super(_value, _then);

  /// Create a copy of EmergencyJobRequest
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? categoryId = null,
    Object? title = null,
    Object? description = freezed,
    Object? imageUrls = null,
    Object? latitude = null,
    Object? longitude = null,
    Object? city = freezed,
    Object? district = freezed,
    Object? address = freezed,
    Object? emergencyRadiusKm = null,
    Object? liveLocationEnabled = null,
    Object? budgetMin = freezed,
    Object? budgetMax = freezed,
  }) {
    return _then(
      _$EmergencyJobRequestImpl(
        categoryId: null == categoryId
            ? _value.categoryId
            : categoryId // ignore: cast_nullable_to_non_nullable
                  as String,
        title: null == title
            ? _value.title
            : title // ignore: cast_nullable_to_non_nullable
                  as String,
        description: freezed == description
            ? _value.description
            : description // ignore: cast_nullable_to_non_nullable
                  as String?,
        imageUrls: null == imageUrls
            ? _value._imageUrls
            : imageUrls // ignore: cast_nullable_to_non_nullable
                  as List<String>,
        latitude: null == latitude
            ? _value.latitude
            : latitude // ignore: cast_nullable_to_non_nullable
                  as double,
        longitude: null == longitude
            ? _value.longitude
            : longitude // ignore: cast_nullable_to_non_nullable
                  as double,
        city: freezed == city
            ? _value.city
            : city // ignore: cast_nullable_to_non_nullable
                  as String?,
        district: freezed == district
            ? _value.district
            : district // ignore: cast_nullable_to_non_nullable
                  as String?,
        address: freezed == address
            ? _value.address
            : address // ignore: cast_nullable_to_non_nullable
                  as String?,
        emergencyRadiusKm: null == emergencyRadiusKm
            ? _value.emergencyRadiusKm
            : emergencyRadiusKm // ignore: cast_nullable_to_non_nullable
                  as double,
        liveLocationEnabled: null == liveLocationEnabled
            ? _value.liveLocationEnabled
            : liveLocationEnabled // ignore: cast_nullable_to_non_nullable
                  as bool,
        budgetMin: freezed == budgetMin
            ? _value.budgetMin
            : budgetMin // ignore: cast_nullable_to_non_nullable
                  as double?,
        budgetMax: freezed == budgetMax
            ? _value.budgetMax
            : budgetMax // ignore: cast_nullable_to_non_nullable
                  as double?,
      ),
    );
  }
}

/// @nodoc

@JsonSerializable(fieldRename: FieldRename.snake)
class _$EmergencyJobRequestImpl implements _EmergencyJobRequest {
  const _$EmergencyJobRequestImpl({
    required this.categoryId,
    required this.title,
    this.description,
    final List<String> imageUrls = const <String>[],
    required this.latitude,
    required this.longitude,
    this.city,
    this.district,
    this.address,
    this.emergencyRadiusKm = 5.0,
    this.liveLocationEnabled = true,
    this.budgetMin,
    this.budgetMax,
  }) : _imageUrls = imageUrls;

  factory _$EmergencyJobRequestImpl.fromJson(Map<String, dynamic> json) =>
      _$$EmergencyJobRequestImplFromJson(json);

  @override
  final String categoryId;
  @override
  final String title;
  @override
  final String? description;
  final List<String> _imageUrls;
  @override
  @JsonKey()
  List<String> get imageUrls {
    if (_imageUrls is EqualUnmodifiableListView) return _imageUrls;
    // ignore: implicit_dynamic_type
    return EqualUnmodifiableListView(_imageUrls);
  }

  @override
  final double latitude;
  @override
  final double longitude;
  @override
  final String? city;
  @override
  final String? district;
  @override
  final String? address;
  @override
  @JsonKey()
  final double emergencyRadiusKm;
  @override
  @JsonKey()
  final bool liveLocationEnabled;
  @override
  final double? budgetMin;
  @override
  final double? budgetMax;

  @override
  String toString() {
    return 'EmergencyJobRequest(categoryId: $categoryId, title: $title, description: $description, imageUrls: $imageUrls, latitude: $latitude, longitude: $longitude, city: $city, district: $district, address: $address, emergencyRadiusKm: $emergencyRadiusKm, liveLocationEnabled: $liveLocationEnabled, budgetMin: $budgetMin, budgetMax: $budgetMax)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$EmergencyJobRequestImpl &&
            (identical(other.categoryId, categoryId) ||
                other.categoryId == categoryId) &&
            (identical(other.title, title) || other.title == title) &&
            (identical(other.description, description) ||
                other.description == description) &&
            const DeepCollectionEquality().equals(
              other._imageUrls,
              _imageUrls,
            ) &&
            (identical(other.latitude, latitude) ||
                other.latitude == latitude) &&
            (identical(other.longitude, longitude) ||
                other.longitude == longitude) &&
            (identical(other.city, city) || other.city == city) &&
            (identical(other.district, district) ||
                other.district == district) &&
            (identical(other.address, address) || other.address == address) &&
            (identical(other.emergencyRadiusKm, emergencyRadiusKm) ||
                other.emergencyRadiusKm == emergencyRadiusKm) &&
            (identical(other.liveLocationEnabled, liveLocationEnabled) ||
                other.liveLocationEnabled == liveLocationEnabled) &&
            (identical(other.budgetMin, budgetMin) ||
                other.budgetMin == budgetMin) &&
            (identical(other.budgetMax, budgetMax) ||
                other.budgetMax == budgetMax));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode => Object.hash(
    runtimeType,
    categoryId,
    title,
    description,
    const DeepCollectionEquality().hash(_imageUrls),
    latitude,
    longitude,
    city,
    district,
    address,
    emergencyRadiusKm,
    liveLocationEnabled,
    budgetMin,
    budgetMax,
  );

  /// Create a copy of EmergencyJobRequest
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$EmergencyJobRequestImplCopyWith<_$EmergencyJobRequestImpl> get copyWith =>
      __$$EmergencyJobRequestImplCopyWithImpl<_$EmergencyJobRequestImpl>(
        this,
        _$identity,
      );

  @override
  Map<String, dynamic> toJson() {
    return _$$EmergencyJobRequestImplToJson(this);
  }
}

abstract class _EmergencyJobRequest implements EmergencyJobRequest {
  const factory _EmergencyJobRequest({
    required final String categoryId,
    required final String title,
    final String? description,
    final List<String> imageUrls,
    required final double latitude,
    required final double longitude,
    final String? city,
    final String? district,
    final String? address,
    final double emergencyRadiusKm,
    final bool liveLocationEnabled,
    final double? budgetMin,
    final double? budgetMax,
  }) = _$EmergencyJobRequestImpl;

  factory _EmergencyJobRequest.fromJson(Map<String, dynamic> json) =
      _$EmergencyJobRequestImpl.fromJson;

  @override
  String get categoryId;
  @override
  String get title;
  @override
  String? get description;
  @override
  List<String> get imageUrls;
  @override
  double get latitude;
  @override
  double get longitude;
  @override
  String? get city;
  @override
  String? get district;
  @override
  String? get address;
  @override
  double get emergencyRadiusKm;
  @override
  bool get liveLocationEnabled;
  @override
  double? get budgetMin;
  @override
  double? get budgetMax;

  /// Create a copy of EmergencyJobRequest
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$EmergencyJobRequestImplCopyWith<_$EmergencyJobRequestImpl> get copyWith =>
      throw _privateConstructorUsedError;
}
