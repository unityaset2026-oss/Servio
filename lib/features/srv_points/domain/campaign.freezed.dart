// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'campaign.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

T _$identity<T>(T value) => value;

final _privateConstructorUsedError = UnsupportedError(
  'It seems like you constructed your class using `MyClass._()`. This constructor is only meant to be used by freezed and you are not supposed to need it nor use it.\nPlease check the documentation here for more information: https://github.com/rrousselGit/freezed#adding-getters-and-methods-to-our-models',
);

Campaign _$CampaignFromJson(Map<String, dynamic> json) {
  return _Campaign.fromJson(json);
}

/// @nodoc
mixin _$Campaign {
  String get id => throw _privateConstructorUsedError;
  String get providerId => throw _privateConstructorUsedError;
  String get title => throw _privateConstructorUsedError;
  String? get description => throw _privateConstructorUsedError;
  double get discountRate => throw _privateConstructorUsedError;
  String? get categoryId => throw _privateConstructorUsedError;
  String? get city => throw _privateConstructorUsedError;
  List<String>? get districts => throw _privateConstructorUsedError;
  String? get imageUrl => throw _privateConstructorUsedError;
  String? get terms => throw _privateConstructorUsedError;
  DateTime get startDate => throw _privateConstructorUsedError;
  DateTime get endDate => throw _privateConstructorUsedError;
  CampaignStatus get status => throw _privateConstructorUsedError;
  bool get isBoosted => throw _privateConstructorUsedError;
  DateTime? get boostStart => throw _privateConstructorUsedError;
  DateTime? get boostEnd => throw _privateConstructorUsedError;
  DateTime? get createdAt => throw _privateConstructorUsedError;
  DateTime? get updatedAt => throw _privateConstructorUsedError;
  @JsonKey(name: 'provider_info')
  Map<String, dynamic>? get providerInfo => throw _privateConstructorUsedError;

  /// Serializes this Campaign to a JSON map.
  Map<String, dynamic> toJson() => throw _privateConstructorUsedError;

  /// Create a copy of Campaign
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  $CampaignCopyWith<Campaign> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $CampaignCopyWith<$Res> {
  factory $CampaignCopyWith(Campaign value, $Res Function(Campaign) then) =
      _$CampaignCopyWithImpl<$Res, Campaign>;
  @useResult
  $Res call({
    String id,
    String providerId,
    String title,
    String? description,
    double discountRate,
    String? categoryId,
    String? city,
    List<String>? districts,
    String? imageUrl,
    String? terms,
    DateTime startDate,
    DateTime endDate,
    CampaignStatus status,
    bool isBoosted,
    DateTime? boostStart,
    DateTime? boostEnd,
    DateTime? createdAt,
    DateTime? updatedAt,
    @JsonKey(name: 'provider_info') Map<String, dynamic>? providerInfo,
  });
}

/// @nodoc
class _$CampaignCopyWithImpl<$Res, $Val extends Campaign>
    implements $CampaignCopyWith<$Res> {
  _$CampaignCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  /// Create a copy of Campaign
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? id = null,
    Object? providerId = null,
    Object? title = null,
    Object? description = freezed,
    Object? discountRate = null,
    Object? categoryId = freezed,
    Object? city = freezed,
    Object? districts = freezed,
    Object? imageUrl = freezed,
    Object? terms = freezed,
    Object? startDate = null,
    Object? endDate = null,
    Object? status = null,
    Object? isBoosted = null,
    Object? boostStart = freezed,
    Object? boostEnd = freezed,
    Object? createdAt = freezed,
    Object? updatedAt = freezed,
    Object? providerInfo = freezed,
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
            title: null == title
                ? _value.title
                : title // ignore: cast_nullable_to_non_nullable
                      as String,
            description: freezed == description
                ? _value.description
                : description // ignore: cast_nullable_to_non_nullable
                      as String?,
            discountRate: null == discountRate
                ? _value.discountRate
                : discountRate // ignore: cast_nullable_to_non_nullable
                      as double,
            categoryId: freezed == categoryId
                ? _value.categoryId
                : categoryId // ignore: cast_nullable_to_non_nullable
                      as String?,
            city: freezed == city
                ? _value.city
                : city // ignore: cast_nullable_to_non_nullable
                      as String?,
            districts: freezed == districts
                ? _value.districts
                : districts // ignore: cast_nullable_to_non_nullable
                      as List<String>?,
            imageUrl: freezed == imageUrl
                ? _value.imageUrl
                : imageUrl // ignore: cast_nullable_to_non_nullable
                      as String?,
            terms: freezed == terms
                ? _value.terms
                : terms // ignore: cast_nullable_to_non_nullable
                      as String?,
            startDate: null == startDate
                ? _value.startDate
                : startDate // ignore: cast_nullable_to_non_nullable
                      as DateTime,
            endDate: null == endDate
                ? _value.endDate
                : endDate // ignore: cast_nullable_to_non_nullable
                      as DateTime,
            status: null == status
                ? _value.status
                : status // ignore: cast_nullable_to_non_nullable
                      as CampaignStatus,
            isBoosted: null == isBoosted
                ? _value.isBoosted
                : isBoosted // ignore: cast_nullable_to_non_nullable
                      as bool,
            boostStart: freezed == boostStart
                ? _value.boostStart
                : boostStart // ignore: cast_nullable_to_non_nullable
                      as DateTime?,
            boostEnd: freezed == boostEnd
                ? _value.boostEnd
                : boostEnd // ignore: cast_nullable_to_non_nullable
                      as DateTime?,
            createdAt: freezed == createdAt
                ? _value.createdAt
                : createdAt // ignore: cast_nullable_to_non_nullable
                      as DateTime?,
            updatedAt: freezed == updatedAt
                ? _value.updatedAt
                : updatedAt // ignore: cast_nullable_to_non_nullable
                      as DateTime?,
            providerInfo: freezed == providerInfo
                ? _value.providerInfo
                : providerInfo // ignore: cast_nullable_to_non_nullable
                      as Map<String, dynamic>?,
          )
          as $Val,
    );
  }
}

/// @nodoc
abstract class _$$CampaignImplCopyWith<$Res>
    implements $CampaignCopyWith<$Res> {
  factory _$$CampaignImplCopyWith(
    _$CampaignImpl value,
    $Res Function(_$CampaignImpl) then,
  ) = __$$CampaignImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call({
    String id,
    String providerId,
    String title,
    String? description,
    double discountRate,
    String? categoryId,
    String? city,
    List<String>? districts,
    String? imageUrl,
    String? terms,
    DateTime startDate,
    DateTime endDate,
    CampaignStatus status,
    bool isBoosted,
    DateTime? boostStart,
    DateTime? boostEnd,
    DateTime? createdAt,
    DateTime? updatedAt,
    @JsonKey(name: 'provider_info') Map<String, dynamic>? providerInfo,
  });
}

/// @nodoc
class __$$CampaignImplCopyWithImpl<$Res>
    extends _$CampaignCopyWithImpl<$Res, _$CampaignImpl>
    implements _$$CampaignImplCopyWith<$Res> {
  __$$CampaignImplCopyWithImpl(
    _$CampaignImpl _value,
    $Res Function(_$CampaignImpl) _then,
  ) : super(_value, _then);

  /// Create a copy of Campaign
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? id = null,
    Object? providerId = null,
    Object? title = null,
    Object? description = freezed,
    Object? discountRate = null,
    Object? categoryId = freezed,
    Object? city = freezed,
    Object? districts = freezed,
    Object? imageUrl = freezed,
    Object? terms = freezed,
    Object? startDate = null,
    Object? endDate = null,
    Object? status = null,
    Object? isBoosted = null,
    Object? boostStart = freezed,
    Object? boostEnd = freezed,
    Object? createdAt = freezed,
    Object? updatedAt = freezed,
    Object? providerInfo = freezed,
  }) {
    return _then(
      _$CampaignImpl(
        id: null == id
            ? _value.id
            : id // ignore: cast_nullable_to_non_nullable
                  as String,
        providerId: null == providerId
            ? _value.providerId
            : providerId // ignore: cast_nullable_to_non_nullable
                  as String,
        title: null == title
            ? _value.title
            : title // ignore: cast_nullable_to_non_nullable
                  as String,
        description: freezed == description
            ? _value.description
            : description // ignore: cast_nullable_to_non_nullable
                  as String?,
        discountRate: null == discountRate
            ? _value.discountRate
            : discountRate // ignore: cast_nullable_to_non_nullable
                  as double,
        categoryId: freezed == categoryId
            ? _value.categoryId
            : categoryId // ignore: cast_nullable_to_non_nullable
                  as String?,
        city: freezed == city
            ? _value.city
            : city // ignore: cast_nullable_to_non_nullable
                  as String?,
        districts: freezed == districts
            ? _value._districts
            : districts // ignore: cast_nullable_to_non_nullable
                  as List<String>?,
        imageUrl: freezed == imageUrl
            ? _value.imageUrl
            : imageUrl // ignore: cast_nullable_to_non_nullable
                  as String?,
        terms: freezed == terms
            ? _value.terms
            : terms // ignore: cast_nullable_to_non_nullable
                  as String?,
        startDate: null == startDate
            ? _value.startDate
            : startDate // ignore: cast_nullable_to_non_nullable
                  as DateTime,
        endDate: null == endDate
            ? _value.endDate
            : endDate // ignore: cast_nullable_to_non_nullable
                  as DateTime,
        status: null == status
            ? _value.status
            : status // ignore: cast_nullable_to_non_nullable
                  as CampaignStatus,
        isBoosted: null == isBoosted
            ? _value.isBoosted
            : isBoosted // ignore: cast_nullable_to_non_nullable
                  as bool,
        boostStart: freezed == boostStart
            ? _value.boostStart
            : boostStart // ignore: cast_nullable_to_non_nullable
                  as DateTime?,
        boostEnd: freezed == boostEnd
            ? _value.boostEnd
            : boostEnd // ignore: cast_nullable_to_non_nullable
                  as DateTime?,
        createdAt: freezed == createdAt
            ? _value.createdAt
            : createdAt // ignore: cast_nullable_to_non_nullable
                  as DateTime?,
        updatedAt: freezed == updatedAt
            ? _value.updatedAt
            : updatedAt // ignore: cast_nullable_to_non_nullable
                  as DateTime?,
        providerInfo: freezed == providerInfo
            ? _value._providerInfo
            : providerInfo // ignore: cast_nullable_to_non_nullable
                  as Map<String, dynamic>?,
      ),
    );
  }
}

/// @nodoc

@JsonSerializable(fieldRename: FieldRename.snake)
class _$CampaignImpl implements _Campaign {
  const _$CampaignImpl({
    required this.id,
    required this.providerId,
    required this.title,
    this.description,
    required this.discountRate,
    this.categoryId,
    this.city,
    final List<String>? districts,
    this.imageUrl,
    this.terms,
    required this.startDate,
    required this.endDate,
    this.status = CampaignStatus.draft,
    this.isBoosted = false,
    this.boostStart,
    this.boostEnd,
    this.createdAt,
    this.updatedAt,
    @JsonKey(name: 'provider_info') final Map<String, dynamic>? providerInfo,
  }) : _districts = districts,
       _providerInfo = providerInfo;

  factory _$CampaignImpl.fromJson(Map<String, dynamic> json) =>
      _$$CampaignImplFromJson(json);

  @override
  final String id;
  @override
  final String providerId;
  @override
  final String title;
  @override
  final String? description;
  @override
  final double discountRate;
  @override
  final String? categoryId;
  @override
  final String? city;
  final List<String>? _districts;
  @override
  List<String>? get districts {
    final value = _districts;
    if (value == null) return null;
    if (_districts is EqualUnmodifiableListView) return _districts;
    // ignore: implicit_dynamic_type
    return EqualUnmodifiableListView(value);
  }

  @override
  final String? imageUrl;
  @override
  final String? terms;
  @override
  final DateTime startDate;
  @override
  final DateTime endDate;
  @override
  @JsonKey()
  final CampaignStatus status;
  @override
  @JsonKey()
  final bool isBoosted;
  @override
  final DateTime? boostStart;
  @override
  final DateTime? boostEnd;
  @override
  final DateTime? createdAt;
  @override
  final DateTime? updatedAt;
  final Map<String, dynamic>? _providerInfo;
  @override
  @JsonKey(name: 'provider_info')
  Map<String, dynamic>? get providerInfo {
    final value = _providerInfo;
    if (value == null) return null;
    if (_providerInfo is EqualUnmodifiableMapView) return _providerInfo;
    // ignore: implicit_dynamic_type
    return EqualUnmodifiableMapView(value);
  }

  @override
  String toString() {
    return 'Campaign(id: $id, providerId: $providerId, title: $title, description: $description, discountRate: $discountRate, categoryId: $categoryId, city: $city, districts: $districts, imageUrl: $imageUrl, terms: $terms, startDate: $startDate, endDate: $endDate, status: $status, isBoosted: $isBoosted, boostStart: $boostStart, boostEnd: $boostEnd, createdAt: $createdAt, updatedAt: $updatedAt, providerInfo: $providerInfo)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$CampaignImpl &&
            (identical(other.id, id) || other.id == id) &&
            (identical(other.providerId, providerId) ||
                other.providerId == providerId) &&
            (identical(other.title, title) || other.title == title) &&
            (identical(other.description, description) ||
                other.description == description) &&
            (identical(other.discountRate, discountRate) ||
                other.discountRate == discountRate) &&
            (identical(other.categoryId, categoryId) ||
                other.categoryId == categoryId) &&
            (identical(other.city, city) || other.city == city) &&
            const DeepCollectionEquality().equals(
              other._districts,
              _districts,
            ) &&
            (identical(other.imageUrl, imageUrl) ||
                other.imageUrl == imageUrl) &&
            (identical(other.terms, terms) || other.terms == terms) &&
            (identical(other.startDate, startDate) ||
                other.startDate == startDate) &&
            (identical(other.endDate, endDate) || other.endDate == endDate) &&
            (identical(other.status, status) || other.status == status) &&
            (identical(other.isBoosted, isBoosted) ||
                other.isBoosted == isBoosted) &&
            (identical(other.boostStart, boostStart) ||
                other.boostStart == boostStart) &&
            (identical(other.boostEnd, boostEnd) ||
                other.boostEnd == boostEnd) &&
            (identical(other.createdAt, createdAt) ||
                other.createdAt == createdAt) &&
            (identical(other.updatedAt, updatedAt) ||
                other.updatedAt == updatedAt) &&
            const DeepCollectionEquality().equals(
              other._providerInfo,
              _providerInfo,
            ));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode => Object.hashAll([
    runtimeType,
    id,
    providerId,
    title,
    description,
    discountRate,
    categoryId,
    city,
    const DeepCollectionEquality().hash(_districts),
    imageUrl,
    terms,
    startDate,
    endDate,
    status,
    isBoosted,
    boostStart,
    boostEnd,
    createdAt,
    updatedAt,
    const DeepCollectionEquality().hash(_providerInfo),
  ]);

  /// Create a copy of Campaign
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$CampaignImplCopyWith<_$CampaignImpl> get copyWith =>
      __$$CampaignImplCopyWithImpl<_$CampaignImpl>(this, _$identity);

  @override
  Map<String, dynamic> toJson() {
    return _$$CampaignImplToJson(this);
  }
}

abstract class _Campaign implements Campaign {
  const factory _Campaign({
    required final String id,
    required final String providerId,
    required final String title,
    final String? description,
    required final double discountRate,
    final String? categoryId,
    final String? city,
    final List<String>? districts,
    final String? imageUrl,
    final String? terms,
    required final DateTime startDate,
    required final DateTime endDate,
    final CampaignStatus status,
    final bool isBoosted,
    final DateTime? boostStart,
    final DateTime? boostEnd,
    final DateTime? createdAt,
    final DateTime? updatedAt,
    @JsonKey(name: 'provider_info') final Map<String, dynamic>? providerInfo,
  }) = _$CampaignImpl;

  factory _Campaign.fromJson(Map<String, dynamic> json) =
      _$CampaignImpl.fromJson;

  @override
  String get id;
  @override
  String get providerId;
  @override
  String get title;
  @override
  String? get description;
  @override
  double get discountRate;
  @override
  String? get categoryId;
  @override
  String? get city;
  @override
  List<String>? get districts;
  @override
  String? get imageUrl;
  @override
  String? get terms;
  @override
  DateTime get startDate;
  @override
  DateTime get endDate;
  @override
  CampaignStatus get status;
  @override
  bool get isBoosted;
  @override
  DateTime? get boostStart;
  @override
  DateTime? get boostEnd;
  @override
  DateTime? get createdAt;
  @override
  DateTime? get updatedAt;
  @override
  @JsonKey(name: 'provider_info')
  Map<String, dynamic>? get providerInfo;

  /// Create a copy of Campaign
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$CampaignImplCopyWith<_$CampaignImpl> get copyWith =>
      throw _privateConstructorUsedError;
}
