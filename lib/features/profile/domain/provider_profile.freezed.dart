// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'provider_profile.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

T _$identity<T>(T value) => value;

final _privateConstructorUsedError = UnsupportedError(
  'It seems like you constructed your class using `MyClass._()`. This constructor is only meant to be used by freezed and you are not supposed to need it nor use it.\nPlease check the documentation here for more information: https://github.com/rrousselGit/freezed#adding-getters-and-methods-to-our-models',
);

ProviderProfile _$ProviderProfileFromJson(Map<String, dynamic> json) {
  return _ProviderProfile.fromJson(json);
}

/// @nodoc
mixin _$ProviderProfile {
  String get id => throw _privateConstructorUsedError;
  String get profileId => throw _privateConstructorUsedError;
  String get categoryId => throw _privateConstructorUsedError;
  String get title => throw _privateConstructorUsedError;
  String? get description => throw _privateConstructorUsedError;
  int get experienceYears => throw _privateConstructorUsedError;
  bool get emergencyService => throw _privateConstructorUsedError;
  double get emergencyRadiusKm => throw _privateConstructorUsedError;
  bool get isVerified => throw _privateConstructorUsedError;
  ProviderVerificationStatus get verificationStatus =>
      throw _privateConstructorUsedError;
  String? get verificationNote => throw _privateConstructorUsedError;
  DateTime? get verifiedAt => throw _privateConstructorUsedError;
  String? get verifiedBy => throw _privateConstructorUsedError;
  double get avgRating => throw _privateConstructorUsedError;
  int get totalJobs => throw _privateConstructorUsedError;
  int get totalReviews => throw _privateConstructorUsedError;
  bool get isAvailable => throw _privateConstructorUsedError;
  List<String> get workingDistricts => throw _privateConstructorUsedError;
  DateTime? get createdAt => throw _privateConstructorUsedError;
  DateTime? get updatedAt => throw _privateConstructorUsedError;

  /// Serializes this ProviderProfile to a JSON map.
  Map<String, dynamic> toJson() => throw _privateConstructorUsedError;

  /// Create a copy of ProviderProfile
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  $ProviderProfileCopyWith<ProviderProfile> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $ProviderProfileCopyWith<$Res> {
  factory $ProviderProfileCopyWith(
    ProviderProfile value,
    $Res Function(ProviderProfile) then,
  ) = _$ProviderProfileCopyWithImpl<$Res, ProviderProfile>;
  @useResult
  $Res call({
    String id,
    String profileId,
    String categoryId,
    String title,
    String? description,
    int experienceYears,
    bool emergencyService,
    double emergencyRadiusKm,
    bool isVerified,
    ProviderVerificationStatus verificationStatus,
    String? verificationNote,
    DateTime? verifiedAt,
    String? verifiedBy,
    double avgRating,
    int totalJobs,
    int totalReviews,
    bool isAvailable,
    List<String> workingDistricts,
    DateTime? createdAt,
    DateTime? updatedAt,
  });
}

/// @nodoc
class _$ProviderProfileCopyWithImpl<$Res, $Val extends ProviderProfile>
    implements $ProviderProfileCopyWith<$Res> {
  _$ProviderProfileCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  /// Create a copy of ProviderProfile
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? id = null,
    Object? profileId = null,
    Object? categoryId = null,
    Object? title = null,
    Object? description = freezed,
    Object? experienceYears = null,
    Object? emergencyService = null,
    Object? emergencyRadiusKm = null,
    Object? isVerified = null,
    Object? verificationStatus = null,
    Object? verificationNote = freezed,
    Object? verifiedAt = freezed,
    Object? verifiedBy = freezed,
    Object? avgRating = null,
    Object? totalJobs = null,
    Object? totalReviews = null,
    Object? isAvailable = null,
    Object? workingDistricts = null,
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
            experienceYears: null == experienceYears
                ? _value.experienceYears
                : experienceYears // ignore: cast_nullable_to_non_nullable
                      as int,
            emergencyService: null == emergencyService
                ? _value.emergencyService
                : emergencyService // ignore: cast_nullable_to_non_nullable
                      as bool,
            emergencyRadiusKm: null == emergencyRadiusKm
                ? _value.emergencyRadiusKm
                : emergencyRadiusKm // ignore: cast_nullable_to_non_nullable
                      as double,
            isVerified: null == isVerified
                ? _value.isVerified
                : isVerified // ignore: cast_nullable_to_non_nullable
                      as bool,
            verificationStatus: null == verificationStatus
                ? _value.verificationStatus
                : verificationStatus // ignore: cast_nullable_to_non_nullable
                      as ProviderVerificationStatus,
            verificationNote: freezed == verificationNote
                ? _value.verificationNote
                : verificationNote // ignore: cast_nullable_to_non_nullable
                      as String?,
            verifiedAt: freezed == verifiedAt
                ? _value.verifiedAt
                : verifiedAt // ignore: cast_nullable_to_non_nullable
                      as DateTime?,
            verifiedBy: freezed == verifiedBy
                ? _value.verifiedBy
                : verifiedBy // ignore: cast_nullable_to_non_nullable
                      as String?,
            avgRating: null == avgRating
                ? _value.avgRating
                : avgRating // ignore: cast_nullable_to_non_nullable
                      as double,
            totalJobs: null == totalJobs
                ? _value.totalJobs
                : totalJobs // ignore: cast_nullable_to_non_nullable
                      as int,
            totalReviews: null == totalReviews
                ? _value.totalReviews
                : totalReviews // ignore: cast_nullable_to_non_nullable
                      as int,
            isAvailable: null == isAvailable
                ? _value.isAvailable
                : isAvailable // ignore: cast_nullable_to_non_nullable
                      as bool,
            workingDistricts: null == workingDistricts
                ? _value.workingDistricts
                : workingDistricts // ignore: cast_nullable_to_non_nullable
                      as List<String>,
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
abstract class _$$ProviderProfileImplCopyWith<$Res>
    implements $ProviderProfileCopyWith<$Res> {
  factory _$$ProviderProfileImplCopyWith(
    _$ProviderProfileImpl value,
    $Res Function(_$ProviderProfileImpl) then,
  ) = __$$ProviderProfileImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call({
    String id,
    String profileId,
    String categoryId,
    String title,
    String? description,
    int experienceYears,
    bool emergencyService,
    double emergencyRadiusKm,
    bool isVerified,
    ProviderVerificationStatus verificationStatus,
    String? verificationNote,
    DateTime? verifiedAt,
    String? verifiedBy,
    double avgRating,
    int totalJobs,
    int totalReviews,
    bool isAvailable,
    List<String> workingDistricts,
    DateTime? createdAt,
    DateTime? updatedAt,
  });
}

/// @nodoc
class __$$ProviderProfileImplCopyWithImpl<$Res>
    extends _$ProviderProfileCopyWithImpl<$Res, _$ProviderProfileImpl>
    implements _$$ProviderProfileImplCopyWith<$Res> {
  __$$ProviderProfileImplCopyWithImpl(
    _$ProviderProfileImpl _value,
    $Res Function(_$ProviderProfileImpl) _then,
  ) : super(_value, _then);

  /// Create a copy of ProviderProfile
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? id = null,
    Object? profileId = null,
    Object? categoryId = null,
    Object? title = null,
    Object? description = freezed,
    Object? experienceYears = null,
    Object? emergencyService = null,
    Object? emergencyRadiusKm = null,
    Object? isVerified = null,
    Object? verificationStatus = null,
    Object? verificationNote = freezed,
    Object? verifiedAt = freezed,
    Object? verifiedBy = freezed,
    Object? avgRating = null,
    Object? totalJobs = null,
    Object? totalReviews = null,
    Object? isAvailable = null,
    Object? workingDistricts = null,
    Object? createdAt = freezed,
    Object? updatedAt = freezed,
  }) {
    return _then(
      _$ProviderProfileImpl(
        id: null == id
            ? _value.id
            : id // ignore: cast_nullable_to_non_nullable
                  as String,
        profileId: null == profileId
            ? _value.profileId
            : profileId // ignore: cast_nullable_to_non_nullable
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
        experienceYears: null == experienceYears
            ? _value.experienceYears
            : experienceYears // ignore: cast_nullable_to_non_nullable
                  as int,
        emergencyService: null == emergencyService
            ? _value.emergencyService
            : emergencyService // ignore: cast_nullable_to_non_nullable
                  as bool,
        emergencyRadiusKm: null == emergencyRadiusKm
            ? _value.emergencyRadiusKm
            : emergencyRadiusKm // ignore: cast_nullable_to_non_nullable
                  as double,
        isVerified: null == isVerified
            ? _value.isVerified
            : isVerified // ignore: cast_nullable_to_non_nullable
                  as bool,
        verificationStatus: null == verificationStatus
            ? _value.verificationStatus
            : verificationStatus // ignore: cast_nullable_to_non_nullable
                  as ProviderVerificationStatus,
        verificationNote: freezed == verificationNote
            ? _value.verificationNote
            : verificationNote // ignore: cast_nullable_to_non_nullable
                  as String?,
        verifiedAt: freezed == verifiedAt
            ? _value.verifiedAt
            : verifiedAt // ignore: cast_nullable_to_non_nullable
                  as DateTime?,
        verifiedBy: freezed == verifiedBy
            ? _value.verifiedBy
            : verifiedBy // ignore: cast_nullable_to_non_nullable
                  as String?,
        avgRating: null == avgRating
            ? _value.avgRating
            : avgRating // ignore: cast_nullable_to_non_nullable
                  as double,
        totalJobs: null == totalJobs
            ? _value.totalJobs
            : totalJobs // ignore: cast_nullable_to_non_nullable
                  as int,
        totalReviews: null == totalReviews
            ? _value.totalReviews
            : totalReviews // ignore: cast_nullable_to_non_nullable
                  as int,
        isAvailable: null == isAvailable
            ? _value.isAvailable
            : isAvailable // ignore: cast_nullable_to_non_nullable
                  as bool,
        workingDistricts: null == workingDistricts
            ? _value._workingDistricts
            : workingDistricts // ignore: cast_nullable_to_non_nullable
                  as List<String>,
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
class _$ProviderProfileImpl implements _ProviderProfile {
  const _$ProviderProfileImpl({
    required this.id,
    required this.profileId,
    required this.categoryId,
    required this.title,
    this.description,
    this.experienceYears = 0,
    this.emergencyService = false,
    this.emergencyRadiusKm = 5,
    this.isVerified = false,
    this.verificationStatus = ProviderVerificationStatus.pending,
    this.verificationNote,
    this.verifiedAt,
    this.verifiedBy,
    this.avgRating = 0,
    this.totalJobs = 0,
    this.totalReviews = 0,
    this.isAvailable = true,
    final List<String> workingDistricts = const <String>[],
    this.createdAt,
    this.updatedAt,
  }) : _workingDistricts = workingDistricts;

  factory _$ProviderProfileImpl.fromJson(Map<String, dynamic> json) =>
      _$$ProviderProfileImplFromJson(json);

  @override
  final String id;
  @override
  final String profileId;
  @override
  final String categoryId;
  @override
  final String title;
  @override
  final String? description;
  @override
  @JsonKey()
  final int experienceYears;
  @override
  @JsonKey()
  final bool emergencyService;
  @override
  @JsonKey()
  final double emergencyRadiusKm;
  @override
  @JsonKey()
  final bool isVerified;
  @override
  @JsonKey()
  final ProviderVerificationStatus verificationStatus;
  @override
  final String? verificationNote;
  @override
  final DateTime? verifiedAt;
  @override
  final String? verifiedBy;
  @override
  @JsonKey()
  final double avgRating;
  @override
  @JsonKey()
  final int totalJobs;
  @override
  @JsonKey()
  final int totalReviews;
  @override
  @JsonKey()
  final bool isAvailable;
  final List<String> _workingDistricts;
  @override
  @JsonKey()
  List<String> get workingDistricts {
    if (_workingDistricts is EqualUnmodifiableListView)
      return _workingDistricts;
    // ignore: implicit_dynamic_type
    return EqualUnmodifiableListView(_workingDistricts);
  }

  @override
  final DateTime? createdAt;
  @override
  final DateTime? updatedAt;

  @override
  String toString() {
    return 'ProviderProfile(id: $id, profileId: $profileId, categoryId: $categoryId, title: $title, description: $description, experienceYears: $experienceYears, emergencyService: $emergencyService, emergencyRadiusKm: $emergencyRadiusKm, isVerified: $isVerified, verificationStatus: $verificationStatus, verificationNote: $verificationNote, verifiedAt: $verifiedAt, verifiedBy: $verifiedBy, avgRating: $avgRating, totalJobs: $totalJobs, totalReviews: $totalReviews, isAvailable: $isAvailable, workingDistricts: $workingDistricts, createdAt: $createdAt, updatedAt: $updatedAt)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$ProviderProfileImpl &&
            (identical(other.id, id) || other.id == id) &&
            (identical(other.profileId, profileId) ||
                other.profileId == profileId) &&
            (identical(other.categoryId, categoryId) ||
                other.categoryId == categoryId) &&
            (identical(other.title, title) || other.title == title) &&
            (identical(other.description, description) ||
                other.description == description) &&
            (identical(other.experienceYears, experienceYears) ||
                other.experienceYears == experienceYears) &&
            (identical(other.emergencyService, emergencyService) ||
                other.emergencyService == emergencyService) &&
            (identical(other.emergencyRadiusKm, emergencyRadiusKm) ||
                other.emergencyRadiusKm == emergencyRadiusKm) &&
            (identical(other.isVerified, isVerified) ||
                other.isVerified == isVerified) &&
            (identical(other.verificationStatus, verificationStatus) ||
                other.verificationStatus == verificationStatus) &&
            (identical(other.verificationNote, verificationNote) ||
                other.verificationNote == verificationNote) &&
            (identical(other.verifiedAt, verifiedAt) ||
                other.verifiedAt == verifiedAt) &&
            (identical(other.verifiedBy, verifiedBy) ||
                other.verifiedBy == verifiedBy) &&
            (identical(other.avgRating, avgRating) ||
                other.avgRating == avgRating) &&
            (identical(other.totalJobs, totalJobs) ||
                other.totalJobs == totalJobs) &&
            (identical(other.totalReviews, totalReviews) ||
                other.totalReviews == totalReviews) &&
            (identical(other.isAvailable, isAvailable) ||
                other.isAvailable == isAvailable) &&
            const DeepCollectionEquality().equals(
              other._workingDistricts,
              _workingDistricts,
            ) &&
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
    profileId,
    categoryId,
    title,
    description,
    experienceYears,
    emergencyService,
    emergencyRadiusKm,
    isVerified,
    verificationStatus,
    verificationNote,
    verifiedAt,
    verifiedBy,
    avgRating,
    totalJobs,
    totalReviews,
    isAvailable,
    const DeepCollectionEquality().hash(_workingDistricts),
    createdAt,
    updatedAt,
  ]);

  /// Create a copy of ProviderProfile
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$ProviderProfileImplCopyWith<_$ProviderProfileImpl> get copyWith =>
      __$$ProviderProfileImplCopyWithImpl<_$ProviderProfileImpl>(
        this,
        _$identity,
      );

  @override
  Map<String, dynamic> toJson() {
    return _$$ProviderProfileImplToJson(this);
  }
}

abstract class _ProviderProfile implements ProviderProfile {
  const factory _ProviderProfile({
    required final String id,
    required final String profileId,
    required final String categoryId,
    required final String title,
    final String? description,
    final int experienceYears,
    final bool emergencyService,
    final double emergencyRadiusKm,
    final bool isVerified,
    final ProviderVerificationStatus verificationStatus,
    final String? verificationNote,
    final DateTime? verifiedAt,
    final String? verifiedBy,
    final double avgRating,
    final int totalJobs,
    final int totalReviews,
    final bool isAvailable,
    final List<String> workingDistricts,
    final DateTime? createdAt,
    final DateTime? updatedAt,
  }) = _$ProviderProfileImpl;

  factory _ProviderProfile.fromJson(Map<String, dynamic> json) =
      _$ProviderProfileImpl.fromJson;

  @override
  String get id;
  @override
  String get profileId;
  @override
  String get categoryId;
  @override
  String get title;
  @override
  String? get description;
  @override
  int get experienceYears;
  @override
  bool get emergencyService;
  @override
  double get emergencyRadiusKm;
  @override
  bool get isVerified;
  @override
  ProviderVerificationStatus get verificationStatus;
  @override
  String? get verificationNote;
  @override
  DateTime? get verifiedAt;
  @override
  String? get verifiedBy;
  @override
  double get avgRating;
  @override
  int get totalJobs;
  @override
  int get totalReviews;
  @override
  bool get isAvailable;
  @override
  List<String> get workingDistricts;
  @override
  DateTime? get createdAt;
  @override
  DateTime? get updatedAt;

  /// Create a copy of ProviderProfile
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$ProviderProfileImplCopyWith<_$ProviderProfileImpl> get copyWith =>
      throw _privateConstructorUsedError;
}
