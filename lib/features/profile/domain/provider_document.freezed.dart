// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'provider_document.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

T _$identity<T>(T value) => value;

final _privateConstructorUsedError = UnsupportedError(
  'It seems like you constructed your class using `MyClass._()`. This constructor is only meant to be used by freezed and you are not supposed to need it nor use it.\nPlease check the documentation here for more information: https://github.com/rrousselGit/freezed#adding-getters-and-methods-to-our-models',
);

ProviderDocument _$ProviderDocumentFromJson(Map<String, dynamic> json) {
  return _ProviderDocument.fromJson(json);
}

/// @nodoc
mixin _$ProviderDocument {
  String get id => throw _privateConstructorUsedError;
  String get providerId => throw _privateConstructorUsedError;
  String get fileUrl => throw _privateConstructorUsedError;
  String? get documentTypeId => throw _privateConstructorUsedError;
  String? get documentType => throw _privateConstructorUsedError;
  String? get title => throw _privateConstructorUsedError;
  ProviderDocumentStatus get status => throw _privateConstructorUsedError;
  String? get adminNote => throw _privateConstructorUsedError;
  String? get reviewedBy => throw _privateConstructorUsedError;
  DateTime? get reviewedAt => throw _privateConstructorUsedError;
  DateTime? get createdAt => throw _privateConstructorUsedError;
  DateTime? get updatedAt => throw _privateConstructorUsedError;

  /// Serializes this ProviderDocument to a JSON map.
  Map<String, dynamic> toJson() => throw _privateConstructorUsedError;

  /// Create a copy of ProviderDocument
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  $ProviderDocumentCopyWith<ProviderDocument> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $ProviderDocumentCopyWith<$Res> {
  factory $ProviderDocumentCopyWith(
    ProviderDocument value,
    $Res Function(ProviderDocument) then,
  ) = _$ProviderDocumentCopyWithImpl<$Res, ProviderDocument>;
  @useResult
  $Res call({
    String id,
    String providerId,
    String fileUrl,
    String? documentTypeId,
    String? documentType,
    String? title,
    ProviderDocumentStatus status,
    String? adminNote,
    String? reviewedBy,
    DateTime? reviewedAt,
    DateTime? createdAt,
    DateTime? updatedAt,
  });
}

/// @nodoc
class _$ProviderDocumentCopyWithImpl<$Res, $Val extends ProviderDocument>
    implements $ProviderDocumentCopyWith<$Res> {
  _$ProviderDocumentCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  /// Create a copy of ProviderDocument
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? id = null,
    Object? providerId = null,
    Object? fileUrl = null,
    Object? documentTypeId = freezed,
    Object? documentType = freezed,
    Object? title = freezed,
    Object? status = null,
    Object? adminNote = freezed,
    Object? reviewedBy = freezed,
    Object? reviewedAt = freezed,
    Object? createdAt = freezed,
    Object? updatedAt = freezed,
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
            fileUrl: null == fileUrl
                ? _value.fileUrl
                : fileUrl // ignore: cast_nullable_to_non_nullable
                      as String,
            documentTypeId: freezed == documentTypeId
                ? _value.documentTypeId
                : documentTypeId // ignore: cast_nullable_to_non_nullable
                      as String?,
            documentType: freezed == documentType
                ? _value.documentType
                : documentType // ignore: cast_nullable_to_non_nullable
                      as String?,
            title: freezed == title
                ? _value.title
                : title // ignore: cast_nullable_to_non_nullable
                      as String?,
            status: null == status
                ? _value.status
                : status // ignore: cast_nullable_to_non_nullable
                      as ProviderDocumentStatus,
            adminNote: freezed == adminNote
                ? _value.adminNote
                : adminNote // ignore: cast_nullable_to_non_nullable
                      as String?,
            reviewedBy: freezed == reviewedBy
                ? _value.reviewedBy
                : reviewedBy // ignore: cast_nullable_to_non_nullable
                      as String?,
            reviewedAt: freezed == reviewedAt
                ? _value.reviewedAt
                : reviewedAt // ignore: cast_nullable_to_non_nullable
                      as DateTime?,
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
abstract class _$$ProviderDocumentImplCopyWith<$Res>
    implements $ProviderDocumentCopyWith<$Res> {
  factory _$$ProviderDocumentImplCopyWith(
    _$ProviderDocumentImpl value,
    $Res Function(_$ProviderDocumentImpl) then,
  ) = __$$ProviderDocumentImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call({
    String id,
    String providerId,
    String fileUrl,
    String? documentTypeId,
    String? documentType,
    String? title,
    ProviderDocumentStatus status,
    String? adminNote,
    String? reviewedBy,
    DateTime? reviewedAt,
    DateTime? createdAt,
    DateTime? updatedAt,
  });
}

/// @nodoc
class __$$ProviderDocumentImplCopyWithImpl<$Res>
    extends _$ProviderDocumentCopyWithImpl<$Res, _$ProviderDocumentImpl>
    implements _$$ProviderDocumentImplCopyWith<$Res> {
  __$$ProviderDocumentImplCopyWithImpl(
    _$ProviderDocumentImpl _value,
    $Res Function(_$ProviderDocumentImpl) _then,
  ) : super(_value, _then);

  /// Create a copy of ProviderDocument
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? id = null,
    Object? providerId = null,
    Object? fileUrl = null,
    Object? documentTypeId = freezed,
    Object? documentType = freezed,
    Object? title = freezed,
    Object? status = null,
    Object? adminNote = freezed,
    Object? reviewedBy = freezed,
    Object? reviewedAt = freezed,
    Object? createdAt = freezed,
    Object? updatedAt = freezed,
  }) {
    return _then(
      _$ProviderDocumentImpl(
        id: null == id
            ? _value.id
            : id // ignore: cast_nullable_to_non_nullable
                  as String,
        providerId: null == providerId
            ? _value.providerId
            : providerId // ignore: cast_nullable_to_non_nullable
                  as String,
        fileUrl: null == fileUrl
            ? _value.fileUrl
            : fileUrl // ignore: cast_nullable_to_non_nullable
                  as String,
        documentTypeId: freezed == documentTypeId
            ? _value.documentTypeId
            : documentTypeId // ignore: cast_nullable_to_non_nullable
                  as String?,
        documentType: freezed == documentType
            ? _value.documentType
            : documentType // ignore: cast_nullable_to_non_nullable
                  as String?,
        title: freezed == title
            ? _value.title
            : title // ignore: cast_nullable_to_non_nullable
                  as String?,
        status: null == status
            ? _value.status
            : status // ignore: cast_nullable_to_non_nullable
                  as ProviderDocumentStatus,
        adminNote: freezed == adminNote
            ? _value.adminNote
            : adminNote // ignore: cast_nullable_to_non_nullable
                  as String?,
        reviewedBy: freezed == reviewedBy
            ? _value.reviewedBy
            : reviewedBy // ignore: cast_nullable_to_non_nullable
                  as String?,
        reviewedAt: freezed == reviewedAt
            ? _value.reviewedAt
            : reviewedAt // ignore: cast_nullable_to_non_nullable
                  as DateTime?,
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
class _$ProviderDocumentImpl implements _ProviderDocument {
  const _$ProviderDocumentImpl({
    required this.id,
    required this.providerId,
    required this.fileUrl,
    this.documentTypeId,
    this.documentType,
    this.title,
    this.status = ProviderDocumentStatus.pending,
    this.adminNote,
    this.reviewedBy,
    this.reviewedAt,
    this.createdAt,
    this.updatedAt,
  });

  factory _$ProviderDocumentImpl.fromJson(Map<String, dynamic> json) =>
      _$$ProviderDocumentImplFromJson(json);

  @override
  final String id;
  @override
  final String providerId;
  @override
  final String fileUrl;
  @override
  final String? documentTypeId;
  @override
  final String? documentType;
  @override
  final String? title;
  @override
  @JsonKey()
  final ProviderDocumentStatus status;
  @override
  final String? adminNote;
  @override
  final String? reviewedBy;
  @override
  final DateTime? reviewedAt;
  @override
  final DateTime? createdAt;
  @override
  final DateTime? updatedAt;

  @override
  String toString() {
    return 'ProviderDocument(id: $id, providerId: $providerId, fileUrl: $fileUrl, documentTypeId: $documentTypeId, documentType: $documentType, title: $title, status: $status, adminNote: $adminNote, reviewedBy: $reviewedBy, reviewedAt: $reviewedAt, createdAt: $createdAt, updatedAt: $updatedAt)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$ProviderDocumentImpl &&
            (identical(other.id, id) || other.id == id) &&
            (identical(other.providerId, providerId) ||
                other.providerId == providerId) &&
            (identical(other.fileUrl, fileUrl) || other.fileUrl == fileUrl) &&
            (identical(other.documentTypeId, documentTypeId) ||
                other.documentTypeId == documentTypeId) &&
            (identical(other.documentType, documentType) ||
                other.documentType == documentType) &&
            (identical(other.title, title) || other.title == title) &&
            (identical(other.status, status) || other.status == status) &&
            (identical(other.adminNote, adminNote) ||
                other.adminNote == adminNote) &&
            (identical(other.reviewedBy, reviewedBy) ||
                other.reviewedBy == reviewedBy) &&
            (identical(other.reviewedAt, reviewedAt) ||
                other.reviewedAt == reviewedAt) &&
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
    providerId,
    fileUrl,
    documentTypeId,
    documentType,
    title,
    status,
    adminNote,
    reviewedBy,
    reviewedAt,
    createdAt,
    updatedAt,
  );

  /// Create a copy of ProviderDocument
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$ProviderDocumentImplCopyWith<_$ProviderDocumentImpl> get copyWith =>
      __$$ProviderDocumentImplCopyWithImpl<_$ProviderDocumentImpl>(
        this,
        _$identity,
      );

  @override
  Map<String, dynamic> toJson() {
    return _$$ProviderDocumentImplToJson(this);
  }
}

abstract class _ProviderDocument implements ProviderDocument {
  const factory _ProviderDocument({
    required final String id,
    required final String providerId,
    required final String fileUrl,
    final String? documentTypeId,
    final String? documentType,
    final String? title,
    final ProviderDocumentStatus status,
    final String? adminNote,
    final String? reviewedBy,
    final DateTime? reviewedAt,
    final DateTime? createdAt,
    final DateTime? updatedAt,
  }) = _$ProviderDocumentImpl;

  factory _ProviderDocument.fromJson(Map<String, dynamic> json) =
      _$ProviderDocumentImpl.fromJson;

  @override
  String get id;
  @override
  String get providerId;
  @override
  String get fileUrl;
  @override
  String? get documentTypeId;
  @override
  String? get documentType;
  @override
  String? get title;
  @override
  ProviderDocumentStatus get status;
  @override
  String? get adminNote;
  @override
  String? get reviewedBy;
  @override
  DateTime? get reviewedAt;
  @override
  DateTime? get createdAt;
  @override
  DateTime? get updatedAt;

  /// Create a copy of ProviderDocument
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$ProviderDocumentImplCopyWith<_$ProviderDocumentImpl> get copyWith =>
      throw _privateConstructorUsedError;
}
