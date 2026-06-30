// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'job.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

T _$identity<T>(T value) => value;

final _privateConstructorUsedError = UnsupportedError(
  'It seems like you constructed your class using `MyClass._()`. This constructor is only meant to be used by freezed and you are not supposed to need it nor use it.\nPlease check the documentation here for more information: https://github.com/rrousselGit/freezed#adding-getters-and-methods-to-our-models',
);

Job _$JobFromJson(Map<String, dynamic> json) {
  return _Job.fromJson(json);
}

/// @nodoc
mixin _$Job {
  String get id => throw _privateConstructorUsedError;
  String get customerId => throw _privateConstructorUsedError;
  String get categoryId => throw _privateConstructorUsedError;
  String get title => throw _privateConstructorUsedError;
  String? get description => throw _privateConstructorUsedError;
  List<String> get imageUrls => throw _privateConstructorUsedError;
  String? get district => throw _privateConstructorUsedError;
  String? get city => throw _privateConstructorUsedError;
  String? get address => throw _privateConstructorUsedError;
  double? get latitude => throw _privateConstructorUsedError;
  double? get longitude => throw _privateConstructorUsedError;
  JobStatus get status => throw _privateConstructorUsedError;
  DateTime? get preferredDate => throw _privateConstructorUsedError;
  double? get budgetMin => throw _privateConstructorUsedError;
  double? get budgetMax => throw _privateConstructorUsedError;
  bool get isUrgent => throw _privateConstructorUsedError;
  double get emergencyRadiusKm => throw _privateConstructorUsedError;
  bool get liveLocationEnabled => throw _privateConstructorUsedError;
  String? get campaignId => throw _privateConstructorUsedError;
  DateTime? get createdAt => throw _privateConstructorUsedError;
  DateTime? get updatedAt => throw _privateConstructorUsedError;

  /// Serializes this Job to a JSON map.
  Map<String, dynamic> toJson() => throw _privateConstructorUsedError;

  /// Create a copy of Job
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  $JobCopyWith<Job> get copyWith => throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $JobCopyWith<$Res> {
  factory $JobCopyWith(Job value, $Res Function(Job) then) =
      _$JobCopyWithImpl<$Res, Job>;
  @useResult
  $Res call({
    String id,
    String customerId,
    String categoryId,
    String title,
    String? description,
    List<String> imageUrls,
    String? district,
    String? city,
    String? address,
    double? latitude,
    double? longitude,
    JobStatus status,
    DateTime? preferredDate,
    double? budgetMin,
    double? budgetMax,
    bool isUrgent,
    double emergencyRadiusKm,
    bool liveLocationEnabled,
    String? campaignId,
    DateTime? createdAt,
    DateTime? updatedAt,
  });
}

/// @nodoc
class _$JobCopyWithImpl<$Res, $Val extends Job> implements $JobCopyWith<$Res> {
  _$JobCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  /// Create a copy of Job
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? id = null,
    Object? customerId = null,
    Object? categoryId = null,
    Object? title = null,
    Object? description = freezed,
    Object? imageUrls = null,
    Object? district = freezed,
    Object? city = freezed,
    Object? address = freezed,
    Object? latitude = freezed,
    Object? longitude = freezed,
    Object? status = null,
    Object? preferredDate = freezed,
    Object? budgetMin = freezed,
    Object? budgetMax = freezed,
    Object? isUrgent = null,
    Object? emergencyRadiusKm = null,
    Object? liveLocationEnabled = null,
    Object? campaignId = freezed,
    Object? createdAt = freezed,
    Object? updatedAt = freezed,
  }) {
    return _then(
      _value.copyWith(
            id: null == id
                ? _value.id
                : id // ignore: cast_nullable_to_non_nullable
                      as String,
            customerId: null == customerId
                ? _value.customerId
                : customerId // ignore: cast_nullable_to_non_nullable
                      as String,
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
            district: freezed == district
                ? _value.district
                : district // ignore: cast_nullable_to_non_nullable
                      as String?,
            city: freezed == city
                ? _value.city
                : city // ignore: cast_nullable_to_non_nullable
                      as String?,
            address: freezed == address
                ? _value.address
                : address // ignore: cast_nullable_to_non_nullable
                      as String?,
            latitude: freezed == latitude
                ? _value.latitude
                : latitude // ignore: cast_nullable_to_non_nullable
                      as double?,
            longitude: freezed == longitude
                ? _value.longitude
                : longitude // ignore: cast_nullable_to_non_nullable
                      as double?,
            status: null == status
                ? _value.status
                : status // ignore: cast_nullable_to_non_nullable
                      as JobStatus,
            preferredDate: freezed == preferredDate
                ? _value.preferredDate
                : preferredDate // ignore: cast_nullable_to_non_nullable
                      as DateTime?,
            budgetMin: freezed == budgetMin
                ? _value.budgetMin
                : budgetMin // ignore: cast_nullable_to_non_nullable
                      as double?,
            budgetMax: freezed == budgetMax
                ? _value.budgetMax
                : budgetMax // ignore: cast_nullable_to_non_nullable
                      as double?,
            isUrgent: null == isUrgent
                ? _value.isUrgent
                : isUrgent // ignore: cast_nullable_to_non_nullable
                      as bool,
            emergencyRadiusKm: null == emergencyRadiusKm
                ? _value.emergencyRadiusKm
                : emergencyRadiusKm // ignore: cast_nullable_to_non_nullable
                      as double,
            liveLocationEnabled: null == liveLocationEnabled
                ? _value.liveLocationEnabled
                : liveLocationEnabled // ignore: cast_nullable_to_non_nullable
                      as bool,
            campaignId: freezed == campaignId
                ? _value.campaignId
                : campaignId // ignore: cast_nullable_to_non_nullable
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
abstract class _$$JobImplCopyWith<$Res> implements $JobCopyWith<$Res> {
  factory _$$JobImplCopyWith(_$JobImpl value, $Res Function(_$JobImpl) then) =
      __$$JobImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call({
    String id,
    String customerId,
    String categoryId,
    String title,
    String? description,
    List<String> imageUrls,
    String? district,
    String? city,
    String? address,
    double? latitude,
    double? longitude,
    JobStatus status,
    DateTime? preferredDate,
    double? budgetMin,
    double? budgetMax,
    bool isUrgent,
    double emergencyRadiusKm,
    bool liveLocationEnabled,
    String? campaignId,
    DateTime? createdAt,
    DateTime? updatedAt,
  });
}

/// @nodoc
class __$$JobImplCopyWithImpl<$Res> extends _$JobCopyWithImpl<$Res, _$JobImpl>
    implements _$$JobImplCopyWith<$Res> {
  __$$JobImplCopyWithImpl(_$JobImpl _value, $Res Function(_$JobImpl) _then)
    : super(_value, _then);

  /// Create a copy of Job
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? id = null,
    Object? customerId = null,
    Object? categoryId = null,
    Object? title = null,
    Object? description = freezed,
    Object? imageUrls = null,
    Object? district = freezed,
    Object? city = freezed,
    Object? address = freezed,
    Object? latitude = freezed,
    Object? longitude = freezed,
    Object? status = null,
    Object? preferredDate = freezed,
    Object? budgetMin = freezed,
    Object? budgetMax = freezed,
    Object? isUrgent = null,
    Object? emergencyRadiusKm = null,
    Object? liveLocationEnabled = null,
    Object? campaignId = freezed,
    Object? createdAt = freezed,
    Object? updatedAt = freezed,
  }) {
    return _then(
      _$JobImpl(
        id: null == id
            ? _value.id
            : id // ignore: cast_nullable_to_non_nullable
                  as String,
        customerId: null == customerId
            ? _value.customerId
            : customerId // ignore: cast_nullable_to_non_nullable
                  as String,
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
        district: freezed == district
            ? _value.district
            : district // ignore: cast_nullable_to_non_nullable
                  as String?,
        city: freezed == city
            ? _value.city
            : city // ignore: cast_nullable_to_non_nullable
                  as String?,
        address: freezed == address
            ? _value.address
            : address // ignore: cast_nullable_to_non_nullable
                  as String?,
        latitude: freezed == latitude
            ? _value.latitude
            : latitude // ignore: cast_nullable_to_non_nullable
                  as double?,
        longitude: freezed == longitude
            ? _value.longitude
            : longitude // ignore: cast_nullable_to_non_nullable
                  as double?,
        status: null == status
            ? _value.status
            : status // ignore: cast_nullable_to_non_nullable
                  as JobStatus,
        preferredDate: freezed == preferredDate
            ? _value.preferredDate
            : preferredDate // ignore: cast_nullable_to_non_nullable
                  as DateTime?,
        budgetMin: freezed == budgetMin
            ? _value.budgetMin
            : budgetMin // ignore: cast_nullable_to_non_nullable
                  as double?,
        budgetMax: freezed == budgetMax
            ? _value.budgetMax
            : budgetMax // ignore: cast_nullable_to_non_nullable
                  as double?,
        isUrgent: null == isUrgent
            ? _value.isUrgent
            : isUrgent // ignore: cast_nullable_to_non_nullable
                  as bool,
        emergencyRadiusKm: null == emergencyRadiusKm
            ? _value.emergencyRadiusKm
            : emergencyRadiusKm // ignore: cast_nullable_to_non_nullable
                  as double,
        liveLocationEnabled: null == liveLocationEnabled
            ? _value.liveLocationEnabled
            : liveLocationEnabled // ignore: cast_nullable_to_non_nullable
                  as bool,
        campaignId: freezed == campaignId
            ? _value.campaignId
            : campaignId // ignore: cast_nullable_to_non_nullable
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

@JsonSerializable(fieldRename: FieldRename.snake, includeIfNull: false)
class _$JobImpl implements _Job {
  const _$JobImpl({
    required this.id,
    required this.customerId,
    required this.categoryId,
    required this.title,
    this.description,
    final List<String> imageUrls = const <String>[],
    this.district,
    this.city,
    this.address,
    this.latitude,
    this.longitude,
    this.status = JobStatus.pending,
    this.preferredDate,
    this.budgetMin,
    this.budgetMax,
    this.isUrgent = false,
    this.emergencyRadiusKm = 5.0,
    this.liveLocationEnabled = false,
    this.campaignId,
    this.createdAt,
    this.updatedAt,
  }) : _imageUrls = imageUrls;

  factory _$JobImpl.fromJson(Map<String, dynamic> json) =>
      _$$JobImplFromJson(json);

  @override
  final String id;
  @override
  final String customerId;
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
  final String? district;
  @override
  final String? city;
  @override
  final String? address;
  @override
  final double? latitude;
  @override
  final double? longitude;
  @override
  @JsonKey()
  final JobStatus status;
  @override
  final DateTime? preferredDate;
  @override
  final double? budgetMin;
  @override
  final double? budgetMax;
  @override
  @JsonKey()
  final bool isUrgent;
  @override
  @JsonKey()
  final double emergencyRadiusKm;
  @override
  @JsonKey()
  final bool liveLocationEnabled;
  @override
  final String? campaignId;
  @override
  final DateTime? createdAt;
  @override
  final DateTime? updatedAt;

  @override
  String toString() {
    return 'Job(id: $id, customerId: $customerId, categoryId: $categoryId, title: $title, description: $description, imageUrls: $imageUrls, district: $district, city: $city, address: $address, latitude: $latitude, longitude: $longitude, status: $status, preferredDate: $preferredDate, budgetMin: $budgetMin, budgetMax: $budgetMax, isUrgent: $isUrgent, emergencyRadiusKm: $emergencyRadiusKm, liveLocationEnabled: $liveLocationEnabled, campaignId: $campaignId, createdAt: $createdAt, updatedAt: $updatedAt)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$JobImpl &&
            (identical(other.id, id) || other.id == id) &&
            (identical(other.customerId, customerId) ||
                other.customerId == customerId) &&
            (identical(other.categoryId, categoryId) ||
                other.categoryId == categoryId) &&
            (identical(other.title, title) || other.title == title) &&
            (identical(other.description, description) ||
                other.description == description) &&
            const DeepCollectionEquality().equals(
              other._imageUrls,
              _imageUrls,
            ) &&
            (identical(other.district, district) ||
                other.district == district) &&
            (identical(other.city, city) || other.city == city) &&
            (identical(other.address, address) || other.address == address) &&
            (identical(other.latitude, latitude) ||
                other.latitude == latitude) &&
            (identical(other.longitude, longitude) ||
                other.longitude == longitude) &&
            (identical(other.status, status) || other.status == status) &&
            (identical(other.preferredDate, preferredDate) ||
                other.preferredDate == preferredDate) &&
            (identical(other.budgetMin, budgetMin) ||
                other.budgetMin == budgetMin) &&
            (identical(other.budgetMax, budgetMax) ||
                other.budgetMax == budgetMax) &&
            (identical(other.isUrgent, isUrgent) ||
                other.isUrgent == isUrgent) &&
            (identical(other.emergencyRadiusKm, emergencyRadiusKm) ||
                other.emergencyRadiusKm == emergencyRadiusKm) &&
            (identical(other.liveLocationEnabled, liveLocationEnabled) ||
                other.liveLocationEnabled == liveLocationEnabled) &&
            (identical(other.campaignId, campaignId) ||
                other.campaignId == campaignId) &&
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
    customerId,
    categoryId,
    title,
    description,
    const DeepCollectionEquality().hash(_imageUrls),
    district,
    city,
    address,
    latitude,
    longitude,
    status,
    preferredDate,
    budgetMin,
    budgetMax,
    isUrgent,
    emergencyRadiusKm,
    liveLocationEnabled,
    campaignId,
    createdAt,
    updatedAt,
  ]);

  /// Create a copy of Job
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$JobImplCopyWith<_$JobImpl> get copyWith =>
      __$$JobImplCopyWithImpl<_$JobImpl>(this, _$identity);

  @override
  Map<String, dynamic> toJson() {
    return _$$JobImplToJson(this);
  }
}

abstract class _Job implements Job {
  const factory _Job({
    required final String id,
    required final String customerId,
    required final String categoryId,
    required final String title,
    final String? description,
    final List<String> imageUrls,
    final String? district,
    final String? city,
    final String? address,
    final double? latitude,
    final double? longitude,
    final JobStatus status,
    final DateTime? preferredDate,
    final double? budgetMin,
    final double? budgetMax,
    final bool isUrgent,
    final double emergencyRadiusKm,
    final bool liveLocationEnabled,
    final String? campaignId,
    final DateTime? createdAt,
    final DateTime? updatedAt,
  }) = _$JobImpl;

  factory _Job.fromJson(Map<String, dynamic> json) = _$JobImpl.fromJson;

  @override
  String get id;
  @override
  String get customerId;
  @override
  String get categoryId;
  @override
  String get title;
  @override
  String? get description;
  @override
  List<String> get imageUrls;
  @override
  String? get district;
  @override
  String? get city;
  @override
  String? get address;
  @override
  double? get latitude;
  @override
  double? get longitude;
  @override
  JobStatus get status;
  @override
  DateTime? get preferredDate;
  @override
  double? get budgetMin;
  @override
  double? get budgetMax;
  @override
  bool get isUrgent;
  @override
  double get emergencyRadiusKm;
  @override
  bool get liveLocationEnabled;
  @override
  String? get campaignId;
  @override
  DateTime? get createdAt;
  @override
  DateTime? get updatedAt;

  /// Create a copy of Job
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$JobImplCopyWith<_$JobImpl> get copyWith =>
      throw _privateConstructorUsedError;
}
