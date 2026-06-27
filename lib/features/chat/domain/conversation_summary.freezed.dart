// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'conversation_summary.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

T _$identity<T>(T value) => value;

final _privateConstructorUsedError = UnsupportedError(
  'It seems like you constructed your class using `MyClass._()`. This constructor is only meant to be used by freezed and you are not supposed to need it nor use it.\nPlease check the documentation here for more information: https://github.com/rrousselGit/freezed#adding-getters-and-methods-to-our-models',
);

ConversationSummary _$ConversationSummaryFromJson(Map<String, dynamic> json) {
  return _ConversationSummary.fromJson(json);
}

/// @nodoc
mixin _$ConversationSummary {
  String get id => throw _privateConstructorUsedError;
  String? get jobId => throw _privateConstructorUsedError;
  String get customerId => throw _privateConstructorUsedError;
  String get providerId => throw _privateConstructorUsedError;
  @JsonKey(name: 'other_party_name')
  String get otherPartyName => throw _privateConstructorUsedError;
  String? get otherPartyAvatarUrl => throw _privateConstructorUsedError;
  String? get lastMessageText => throw _privateConstructorUsedError;
  DateTime? get lastMessageAt => throw _privateConstructorUsedError;
  int get unreadCount => throw _privateConstructorUsedError;
  DateTime? get createdAt => throw _privateConstructorUsedError;
  String? get jobTitle => throw _privateConstructorUsedError;
  String? get jobStatus => throw _privateConstructorUsedError;
  String? get jobCity => throw _privateConstructorUsedError;
  String? get jobDistrict => throw _privateConstructorUsedError;
  double? get jobLatitude => throw _privateConstructorUsedError;
  double? get jobLongitude => throw _privateConstructorUsedError;
  String? get acceptedOfferId => throw _privateConstructorUsedError;
  String? get latestOfferId => throw _privateConstructorUsedError;
  String? get latestOfferStatus => throw _privateConstructorUsedError;
  double? get latestOfferPrice => throw _privateConstructorUsedError;
  DateTime? get appointmentStartAt => throw _privateConstructorUsedError;
  String? get appointmentStatus => throw _privateConstructorUsedError;
  String? get paymentStatus => throw _privateConstructorUsedError;

  /// Serializes this ConversationSummary to a JSON map.
  Map<String, dynamic> toJson() => throw _privateConstructorUsedError;

  /// Create a copy of ConversationSummary
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  $ConversationSummaryCopyWith<ConversationSummary> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $ConversationSummaryCopyWith<$Res> {
  factory $ConversationSummaryCopyWith(
    ConversationSummary value,
    $Res Function(ConversationSummary) then,
  ) = _$ConversationSummaryCopyWithImpl<$Res, ConversationSummary>;
  @useResult
  $Res call({
    String id,
    String? jobId,
    String customerId,
    String providerId,
    @JsonKey(name: 'other_party_name') String otherPartyName,
    String? otherPartyAvatarUrl,
    String? lastMessageText,
    DateTime? lastMessageAt,
    int unreadCount,
    DateTime? createdAt,
    String? jobTitle,
    String? jobStatus,
    String? jobCity,
    String? jobDistrict,
    double? jobLatitude,
    double? jobLongitude,
    String? acceptedOfferId,
    String? latestOfferId,
    String? latestOfferStatus,
    double? latestOfferPrice,
    DateTime? appointmentStartAt,
    String? appointmentStatus,
    String? paymentStatus,
  });
}

/// @nodoc
class _$ConversationSummaryCopyWithImpl<$Res, $Val extends ConversationSummary>
    implements $ConversationSummaryCopyWith<$Res> {
  _$ConversationSummaryCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  /// Create a copy of ConversationSummary
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? id = null,
    Object? jobId = freezed,
    Object? customerId = null,
    Object? providerId = null,
    Object? otherPartyName = null,
    Object? otherPartyAvatarUrl = freezed,
    Object? lastMessageText = freezed,
    Object? lastMessageAt = freezed,
    Object? unreadCount = null,
    Object? createdAt = freezed,
    Object? jobTitle = freezed,
    Object? jobStatus = freezed,
    Object? jobCity = freezed,
    Object? jobDistrict = freezed,
    Object? jobLatitude = freezed,
    Object? jobLongitude = freezed,
    Object? acceptedOfferId = freezed,
    Object? latestOfferId = freezed,
    Object? latestOfferStatus = freezed,
    Object? latestOfferPrice = freezed,
    Object? appointmentStartAt = freezed,
    Object? appointmentStatus = freezed,
    Object? paymentStatus = freezed,
  }) {
    return _then(
      _value.copyWith(
            id: null == id
                ? _value.id
                : id // ignore: cast_nullable_to_non_nullable
                      as String,
            jobId: freezed == jobId
                ? _value.jobId
                : jobId // ignore: cast_nullable_to_non_nullable
                      as String?,
            customerId: null == customerId
                ? _value.customerId
                : customerId // ignore: cast_nullable_to_non_nullable
                      as String,
            providerId: null == providerId
                ? _value.providerId
                : providerId // ignore: cast_nullable_to_non_nullable
                      as String,
            otherPartyName: null == otherPartyName
                ? _value.otherPartyName
                : otherPartyName // ignore: cast_nullable_to_non_nullable
                      as String,
            otherPartyAvatarUrl: freezed == otherPartyAvatarUrl
                ? _value.otherPartyAvatarUrl
                : otherPartyAvatarUrl // ignore: cast_nullable_to_non_nullable
                      as String?,
            lastMessageText: freezed == lastMessageText
                ? _value.lastMessageText
                : lastMessageText // ignore: cast_nullable_to_non_nullable
                      as String?,
            lastMessageAt: freezed == lastMessageAt
                ? _value.lastMessageAt
                : lastMessageAt // ignore: cast_nullable_to_non_nullable
                      as DateTime?,
            unreadCount: null == unreadCount
                ? _value.unreadCount
                : unreadCount // ignore: cast_nullable_to_non_nullable
                      as int,
            createdAt: freezed == createdAt
                ? _value.createdAt
                : createdAt // ignore: cast_nullable_to_non_nullable
                      as DateTime?,
            jobTitle: freezed == jobTitle
                ? _value.jobTitle
                : jobTitle // ignore: cast_nullable_to_non_nullable
                      as String?,
            jobStatus: freezed == jobStatus
                ? _value.jobStatus
                : jobStatus // ignore: cast_nullable_to_non_nullable
                      as String?,
            jobCity: freezed == jobCity
                ? _value.jobCity
                : jobCity // ignore: cast_nullable_to_non_nullable
                      as String?,
            jobDistrict: freezed == jobDistrict
                ? _value.jobDistrict
                : jobDistrict // ignore: cast_nullable_to_non_nullable
                      as String?,
            jobLatitude: freezed == jobLatitude
                ? _value.jobLatitude
                : jobLatitude // ignore: cast_nullable_to_non_nullable
                      as double?,
            jobLongitude: freezed == jobLongitude
                ? _value.jobLongitude
                : jobLongitude // ignore: cast_nullable_to_non_nullable
                      as double?,
            acceptedOfferId: freezed == acceptedOfferId
                ? _value.acceptedOfferId
                : acceptedOfferId // ignore: cast_nullable_to_non_nullable
                      as String?,
            latestOfferId: freezed == latestOfferId
                ? _value.latestOfferId
                : latestOfferId // ignore: cast_nullable_to_non_nullable
                      as String?,
            latestOfferStatus: freezed == latestOfferStatus
                ? _value.latestOfferStatus
                : latestOfferStatus // ignore: cast_nullable_to_non_nullable
                      as String?,
            latestOfferPrice: freezed == latestOfferPrice
                ? _value.latestOfferPrice
                : latestOfferPrice // ignore: cast_nullable_to_non_nullable
                      as double?,
            appointmentStartAt: freezed == appointmentStartAt
                ? _value.appointmentStartAt
                : appointmentStartAt // ignore: cast_nullable_to_non_nullable
                      as DateTime?,
            appointmentStatus: freezed == appointmentStatus
                ? _value.appointmentStatus
                : appointmentStatus // ignore: cast_nullable_to_non_nullable
                      as String?,
            paymentStatus: freezed == paymentStatus
                ? _value.paymentStatus
                : paymentStatus // ignore: cast_nullable_to_non_nullable
                      as String?,
          )
          as $Val,
    );
  }
}

/// @nodoc
abstract class _$$ConversationSummaryImplCopyWith<$Res>
    implements $ConversationSummaryCopyWith<$Res> {
  factory _$$ConversationSummaryImplCopyWith(
    _$ConversationSummaryImpl value,
    $Res Function(_$ConversationSummaryImpl) then,
  ) = __$$ConversationSummaryImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call({
    String id,
    String? jobId,
    String customerId,
    String providerId,
    @JsonKey(name: 'other_party_name') String otherPartyName,
    String? otherPartyAvatarUrl,
    String? lastMessageText,
    DateTime? lastMessageAt,
    int unreadCount,
    DateTime? createdAt,
    String? jobTitle,
    String? jobStatus,
    String? jobCity,
    String? jobDistrict,
    double? jobLatitude,
    double? jobLongitude,
    String? acceptedOfferId,
    String? latestOfferId,
    String? latestOfferStatus,
    double? latestOfferPrice,
    DateTime? appointmentStartAt,
    String? appointmentStatus,
    String? paymentStatus,
  });
}

/// @nodoc
class __$$ConversationSummaryImplCopyWithImpl<$Res>
    extends _$ConversationSummaryCopyWithImpl<$Res, _$ConversationSummaryImpl>
    implements _$$ConversationSummaryImplCopyWith<$Res> {
  __$$ConversationSummaryImplCopyWithImpl(
    _$ConversationSummaryImpl _value,
    $Res Function(_$ConversationSummaryImpl) _then,
  ) : super(_value, _then);

  /// Create a copy of ConversationSummary
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? id = null,
    Object? jobId = freezed,
    Object? customerId = null,
    Object? providerId = null,
    Object? otherPartyName = null,
    Object? otherPartyAvatarUrl = freezed,
    Object? lastMessageText = freezed,
    Object? lastMessageAt = freezed,
    Object? unreadCount = null,
    Object? createdAt = freezed,
    Object? jobTitle = freezed,
    Object? jobStatus = freezed,
    Object? jobCity = freezed,
    Object? jobDistrict = freezed,
    Object? jobLatitude = freezed,
    Object? jobLongitude = freezed,
    Object? acceptedOfferId = freezed,
    Object? latestOfferId = freezed,
    Object? latestOfferStatus = freezed,
    Object? latestOfferPrice = freezed,
    Object? appointmentStartAt = freezed,
    Object? appointmentStatus = freezed,
    Object? paymentStatus = freezed,
  }) {
    return _then(
      _$ConversationSummaryImpl(
        id: null == id
            ? _value.id
            : id // ignore: cast_nullable_to_non_nullable
                  as String,
        jobId: freezed == jobId
            ? _value.jobId
            : jobId // ignore: cast_nullable_to_non_nullable
                  as String?,
        customerId: null == customerId
            ? _value.customerId
            : customerId // ignore: cast_nullable_to_non_nullable
                  as String,
        providerId: null == providerId
            ? _value.providerId
            : providerId // ignore: cast_nullable_to_non_nullable
                  as String,
        otherPartyName: null == otherPartyName
            ? _value.otherPartyName
            : otherPartyName // ignore: cast_nullable_to_non_nullable
                  as String,
        otherPartyAvatarUrl: freezed == otherPartyAvatarUrl
            ? _value.otherPartyAvatarUrl
            : otherPartyAvatarUrl // ignore: cast_nullable_to_non_nullable
                  as String?,
        lastMessageText: freezed == lastMessageText
            ? _value.lastMessageText
            : lastMessageText // ignore: cast_nullable_to_non_nullable
                  as String?,
        lastMessageAt: freezed == lastMessageAt
            ? _value.lastMessageAt
            : lastMessageAt // ignore: cast_nullable_to_non_nullable
                  as DateTime?,
        unreadCount: null == unreadCount
            ? _value.unreadCount
            : unreadCount // ignore: cast_nullable_to_non_nullable
                  as int,
        createdAt: freezed == createdAt
            ? _value.createdAt
            : createdAt // ignore: cast_nullable_to_non_nullable
                  as DateTime?,
        jobTitle: freezed == jobTitle
            ? _value.jobTitle
            : jobTitle // ignore: cast_nullable_to_non_nullable
                  as String?,
        jobStatus: freezed == jobStatus
            ? _value.jobStatus
            : jobStatus // ignore: cast_nullable_to_non_nullable
                  as String?,
        jobCity: freezed == jobCity
            ? _value.jobCity
            : jobCity // ignore: cast_nullable_to_non_nullable
                  as String?,
        jobDistrict: freezed == jobDistrict
            ? _value.jobDistrict
            : jobDistrict // ignore: cast_nullable_to_non_nullable
                  as String?,
        jobLatitude: freezed == jobLatitude
            ? _value.jobLatitude
            : jobLatitude // ignore: cast_nullable_to_non_nullable
                  as double?,
        jobLongitude: freezed == jobLongitude
            ? _value.jobLongitude
            : jobLongitude // ignore: cast_nullable_to_non_nullable
                  as double?,
        acceptedOfferId: freezed == acceptedOfferId
            ? _value.acceptedOfferId
            : acceptedOfferId // ignore: cast_nullable_to_non_nullable
                  as String?,
        latestOfferId: freezed == latestOfferId
            ? _value.latestOfferId
            : latestOfferId // ignore: cast_nullable_to_non_nullable
                  as String?,
        latestOfferStatus: freezed == latestOfferStatus
            ? _value.latestOfferStatus
            : latestOfferStatus // ignore: cast_nullable_to_non_nullable
                  as String?,
        latestOfferPrice: freezed == latestOfferPrice
            ? _value.latestOfferPrice
            : latestOfferPrice // ignore: cast_nullable_to_non_nullable
                  as double?,
        appointmentStartAt: freezed == appointmentStartAt
            ? _value.appointmentStartAt
            : appointmentStartAt // ignore: cast_nullable_to_non_nullable
                  as DateTime?,
        appointmentStatus: freezed == appointmentStatus
            ? _value.appointmentStatus
            : appointmentStatus // ignore: cast_nullable_to_non_nullable
                  as String?,
        paymentStatus: freezed == paymentStatus
            ? _value.paymentStatus
            : paymentStatus // ignore: cast_nullable_to_non_nullable
                  as String?,
      ),
    );
  }
}

/// @nodoc

@JsonSerializable(fieldRename: FieldRename.snake)
class _$ConversationSummaryImpl implements _ConversationSummary {
  const _$ConversationSummaryImpl({
    required this.id,
    this.jobId,
    required this.customerId,
    required this.providerId,
    @JsonKey(name: 'other_party_name')
    this.otherPartyName = 'Bilinmeyen Kullanıcı',
    this.otherPartyAvatarUrl,
    this.lastMessageText,
    this.lastMessageAt,
    this.unreadCount = 0,
    this.createdAt,
    this.jobTitle,
    this.jobStatus,
    this.jobCity,
    this.jobDistrict,
    this.jobLatitude,
    this.jobLongitude,
    this.acceptedOfferId,
    this.latestOfferId,
    this.latestOfferStatus,
    this.latestOfferPrice,
    this.appointmentStartAt,
    this.appointmentStatus,
    this.paymentStatus,
  });

  factory _$ConversationSummaryImpl.fromJson(Map<String, dynamic> json) =>
      _$$ConversationSummaryImplFromJson(json);

  @override
  final String id;
  @override
  final String? jobId;
  @override
  final String customerId;
  @override
  final String providerId;
  @override
  @JsonKey(name: 'other_party_name')
  final String otherPartyName;
  @override
  final String? otherPartyAvatarUrl;
  @override
  final String? lastMessageText;
  @override
  final DateTime? lastMessageAt;
  @override
  @JsonKey()
  final int unreadCount;
  @override
  final DateTime? createdAt;
  @override
  final String? jobTitle;
  @override
  final String? jobStatus;
  @override
  final String? jobCity;
  @override
  final String? jobDistrict;
  @override
  final double? jobLatitude;
  @override
  final double? jobLongitude;
  @override
  final String? acceptedOfferId;
  @override
  final String? latestOfferId;
  @override
  final String? latestOfferStatus;
  @override
  final double? latestOfferPrice;
  @override
  final DateTime? appointmentStartAt;
  @override
  final String? appointmentStatus;
  @override
  final String? paymentStatus;

  @override
  String toString() {
    return 'ConversationSummary(id: $id, jobId: $jobId, customerId: $customerId, providerId: $providerId, otherPartyName: $otherPartyName, otherPartyAvatarUrl: $otherPartyAvatarUrl, lastMessageText: $lastMessageText, lastMessageAt: $lastMessageAt, unreadCount: $unreadCount, createdAt: $createdAt, jobTitle: $jobTitle, jobStatus: $jobStatus, jobCity: $jobCity, jobDistrict: $jobDistrict, jobLatitude: $jobLatitude, jobLongitude: $jobLongitude, acceptedOfferId: $acceptedOfferId, latestOfferId: $latestOfferId, latestOfferStatus: $latestOfferStatus, latestOfferPrice: $latestOfferPrice, appointmentStartAt: $appointmentStartAt, appointmentStatus: $appointmentStatus, paymentStatus: $paymentStatus)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$ConversationSummaryImpl &&
            (identical(other.id, id) || other.id == id) &&
            (identical(other.jobId, jobId) || other.jobId == jobId) &&
            (identical(other.customerId, customerId) ||
                other.customerId == customerId) &&
            (identical(other.providerId, providerId) ||
                other.providerId == providerId) &&
            (identical(other.otherPartyName, otherPartyName) ||
                other.otherPartyName == otherPartyName) &&
            (identical(other.otherPartyAvatarUrl, otherPartyAvatarUrl) ||
                other.otherPartyAvatarUrl == otherPartyAvatarUrl) &&
            (identical(other.lastMessageText, lastMessageText) ||
                other.lastMessageText == lastMessageText) &&
            (identical(other.lastMessageAt, lastMessageAt) ||
                other.lastMessageAt == lastMessageAt) &&
            (identical(other.unreadCount, unreadCount) ||
                other.unreadCount == unreadCount) &&
            (identical(other.createdAt, createdAt) ||
                other.createdAt == createdAt) &&
            (identical(other.jobTitle, jobTitle) ||
                other.jobTitle == jobTitle) &&
            (identical(other.jobStatus, jobStatus) ||
                other.jobStatus == jobStatus) &&
            (identical(other.jobCity, jobCity) || other.jobCity == jobCity) &&
            (identical(other.jobDistrict, jobDistrict) ||
                other.jobDistrict == jobDistrict) &&
            (identical(other.jobLatitude, jobLatitude) ||
                other.jobLatitude == jobLatitude) &&
            (identical(other.jobLongitude, jobLongitude) ||
                other.jobLongitude == jobLongitude) &&
            (identical(other.acceptedOfferId, acceptedOfferId) ||
                other.acceptedOfferId == acceptedOfferId) &&
            (identical(other.latestOfferId, latestOfferId) ||
                other.latestOfferId == latestOfferId) &&
            (identical(other.latestOfferStatus, latestOfferStatus) ||
                other.latestOfferStatus == latestOfferStatus) &&
            (identical(other.latestOfferPrice, latestOfferPrice) ||
                other.latestOfferPrice == latestOfferPrice) &&
            (identical(other.appointmentStartAt, appointmentStartAt) ||
                other.appointmentStartAt == appointmentStartAt) &&
            (identical(other.appointmentStatus, appointmentStatus) ||
                other.appointmentStatus == appointmentStatus) &&
            (identical(other.paymentStatus, paymentStatus) ||
                other.paymentStatus == paymentStatus));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode => Object.hashAll([
    runtimeType,
    id,
    jobId,
    customerId,
    providerId,
    otherPartyName,
    otherPartyAvatarUrl,
    lastMessageText,
    lastMessageAt,
    unreadCount,
    createdAt,
    jobTitle,
    jobStatus,
    jobCity,
    jobDistrict,
    jobLatitude,
    jobLongitude,
    acceptedOfferId,
    latestOfferId,
    latestOfferStatus,
    latestOfferPrice,
    appointmentStartAt,
    appointmentStatus,
    paymentStatus,
  ]);

  /// Create a copy of ConversationSummary
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$ConversationSummaryImplCopyWith<_$ConversationSummaryImpl> get copyWith =>
      __$$ConversationSummaryImplCopyWithImpl<_$ConversationSummaryImpl>(
        this,
        _$identity,
      );

  @override
  Map<String, dynamic> toJson() {
    return _$$ConversationSummaryImplToJson(this);
  }
}

abstract class _ConversationSummary implements ConversationSummary {
  const factory _ConversationSummary({
    required final String id,
    final String? jobId,
    required final String customerId,
    required final String providerId,
    @JsonKey(name: 'other_party_name') final String otherPartyName,
    final String? otherPartyAvatarUrl,
    final String? lastMessageText,
    final DateTime? lastMessageAt,
    final int unreadCount,
    final DateTime? createdAt,
    final String? jobTitle,
    final String? jobStatus,
    final String? jobCity,
    final String? jobDistrict,
    final double? jobLatitude,
    final double? jobLongitude,
    final String? acceptedOfferId,
    final String? latestOfferId,
    final String? latestOfferStatus,
    final double? latestOfferPrice,
    final DateTime? appointmentStartAt,
    final String? appointmentStatus,
    final String? paymentStatus,
  }) = _$ConversationSummaryImpl;

  factory _ConversationSummary.fromJson(Map<String, dynamic> json) =
      _$ConversationSummaryImpl.fromJson;

  @override
  String get id;
  @override
  String? get jobId;
  @override
  String get customerId;
  @override
  String get providerId;
  @override
  @JsonKey(name: 'other_party_name')
  String get otherPartyName;
  @override
  String? get otherPartyAvatarUrl;
  @override
  String? get lastMessageText;
  @override
  DateTime? get lastMessageAt;
  @override
  int get unreadCount;
  @override
  DateTime? get createdAt;
  @override
  String? get jobTitle;
  @override
  String? get jobStatus;
  @override
  String? get jobCity;
  @override
  String? get jobDistrict;
  @override
  double? get jobLatitude;
  @override
  double? get jobLongitude;
  @override
  String? get acceptedOfferId;
  @override
  String? get latestOfferId;
  @override
  String? get latestOfferStatus;
  @override
  double? get latestOfferPrice;
  @override
  DateTime? get appointmentStartAt;
  @override
  String? get appointmentStatus;
  @override
  String? get paymentStatus;

  /// Create a copy of ConversationSummary
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$ConversationSummaryImplCopyWith<_$ConversationSummaryImpl> get copyWith =>
      throw _privateConstructorUsedError;
}
