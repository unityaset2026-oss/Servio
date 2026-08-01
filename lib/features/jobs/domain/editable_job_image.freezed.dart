// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'editable_job_image.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

T _$identity<T>(T value) => value;

final _privateConstructorUsedError = UnsupportedError(
  'It seems like you constructed your class using `MyClass._()`. This constructor is only meant to be used by freezed and you are not supposed to need it nor use it.\nPlease check the documentation here for more information: https://github.com/rrousselGit/freezed#adding-getters-and-methods-to-our-models',
);

/// @nodoc
mixin _$EditableJobImage {
  String get id => throw _privateConstructorUsedError;
  EditableJobImageSource get sourceType => throw _privateConstructorUsedError;
  String? get url => throw _privateConstructorUsedError;
  String? get localPath => throw _privateConstructorUsedError;
  String? get objectKey => throw _privateConstructorUsedError;
  bool get isMarkedForDeletion => throw _privateConstructorUsedError;

  /// Create a copy of EditableJobImage
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  $EditableJobImageCopyWith<EditableJobImage> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $EditableJobImageCopyWith<$Res> {
  factory $EditableJobImageCopyWith(
    EditableJobImage value,
    $Res Function(EditableJobImage) then,
  ) = _$EditableJobImageCopyWithImpl<$Res, EditableJobImage>;
  @useResult
  $Res call({
    String id,
    EditableJobImageSource sourceType,
    String? url,
    String? localPath,
    String? objectKey,
    bool isMarkedForDeletion,
  });
}

/// @nodoc
class _$EditableJobImageCopyWithImpl<$Res, $Val extends EditableJobImage>
    implements $EditableJobImageCopyWith<$Res> {
  _$EditableJobImageCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  /// Create a copy of EditableJobImage
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? id = null,
    Object? sourceType = null,
    Object? url = freezed,
    Object? localPath = freezed,
    Object? objectKey = freezed,
    Object? isMarkedForDeletion = null,
  }) {
    return _then(
      _value.copyWith(
            id: null == id
                ? _value.id
                : id // ignore: cast_nullable_to_non_nullable
                      as String,
            sourceType: null == sourceType
                ? _value.sourceType
                : sourceType // ignore: cast_nullable_to_non_nullable
                      as EditableJobImageSource,
            url: freezed == url
                ? _value.url
                : url // ignore: cast_nullable_to_non_nullable
                      as String?,
            localPath: freezed == localPath
                ? _value.localPath
                : localPath // ignore: cast_nullable_to_non_nullable
                      as String?,
            objectKey: freezed == objectKey
                ? _value.objectKey
                : objectKey // ignore: cast_nullable_to_non_nullable
                      as String?,
            isMarkedForDeletion: null == isMarkedForDeletion
                ? _value.isMarkedForDeletion
                : isMarkedForDeletion // ignore: cast_nullable_to_non_nullable
                      as bool,
          )
          as $Val,
    );
  }
}

/// @nodoc
abstract class _$$EditableJobImageImplCopyWith<$Res>
    implements $EditableJobImageCopyWith<$Res> {
  factory _$$EditableJobImageImplCopyWith(
    _$EditableJobImageImpl value,
    $Res Function(_$EditableJobImageImpl) then,
  ) = __$$EditableJobImageImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call({
    String id,
    EditableJobImageSource sourceType,
    String? url,
    String? localPath,
    String? objectKey,
    bool isMarkedForDeletion,
  });
}

/// @nodoc
class __$$EditableJobImageImplCopyWithImpl<$Res>
    extends _$EditableJobImageCopyWithImpl<$Res, _$EditableJobImageImpl>
    implements _$$EditableJobImageImplCopyWith<$Res> {
  __$$EditableJobImageImplCopyWithImpl(
    _$EditableJobImageImpl _value,
    $Res Function(_$EditableJobImageImpl) _then,
  ) : super(_value, _then);

  /// Create a copy of EditableJobImage
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? id = null,
    Object? sourceType = null,
    Object? url = freezed,
    Object? localPath = freezed,
    Object? objectKey = freezed,
    Object? isMarkedForDeletion = null,
  }) {
    return _then(
      _$EditableJobImageImpl(
        id: null == id
            ? _value.id
            : id // ignore: cast_nullable_to_non_nullable
                  as String,
        sourceType: null == sourceType
            ? _value.sourceType
            : sourceType // ignore: cast_nullable_to_non_nullable
                  as EditableJobImageSource,
        url: freezed == url
            ? _value.url
            : url // ignore: cast_nullable_to_non_nullable
                  as String?,
        localPath: freezed == localPath
            ? _value.localPath
            : localPath // ignore: cast_nullable_to_non_nullable
                  as String?,
        objectKey: freezed == objectKey
            ? _value.objectKey
            : objectKey // ignore: cast_nullable_to_non_nullable
                  as String?,
        isMarkedForDeletion: null == isMarkedForDeletion
            ? _value.isMarkedForDeletion
            : isMarkedForDeletion // ignore: cast_nullable_to_non_nullable
                  as bool,
      ),
    );
  }
}

/// @nodoc

class _$EditableJobImageImpl implements _EditableJobImage {
  const _$EditableJobImageImpl({
    required this.id,
    required this.sourceType,
    this.url,
    this.localPath,
    this.objectKey,
    this.isMarkedForDeletion = false,
  });

  @override
  final String id;
  @override
  final EditableJobImageSource sourceType;
  @override
  final String? url;
  @override
  final String? localPath;
  @override
  final String? objectKey;
  @override
  @JsonKey()
  final bool isMarkedForDeletion;

  @override
  String toString() {
    return 'EditableJobImage(id: $id, sourceType: $sourceType, url: $url, localPath: $localPath, objectKey: $objectKey, isMarkedForDeletion: $isMarkedForDeletion)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$EditableJobImageImpl &&
            (identical(other.id, id) || other.id == id) &&
            (identical(other.sourceType, sourceType) ||
                other.sourceType == sourceType) &&
            (identical(other.url, url) || other.url == url) &&
            (identical(other.localPath, localPath) ||
                other.localPath == localPath) &&
            (identical(other.objectKey, objectKey) ||
                other.objectKey == objectKey) &&
            (identical(other.isMarkedForDeletion, isMarkedForDeletion) ||
                other.isMarkedForDeletion == isMarkedForDeletion));
  }

  @override
  int get hashCode => Object.hash(
    runtimeType,
    id,
    sourceType,
    url,
    localPath,
    objectKey,
    isMarkedForDeletion,
  );

  /// Create a copy of EditableJobImage
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$EditableJobImageImplCopyWith<_$EditableJobImageImpl> get copyWith =>
      __$$EditableJobImageImplCopyWithImpl<_$EditableJobImageImpl>(
        this,
        _$identity,
      );
}

abstract class _EditableJobImage implements EditableJobImage {
  const factory _EditableJobImage({
    required final String id,
    required final EditableJobImageSource sourceType,
    final String? url,
    final String? localPath,
    final String? objectKey,
    final bool isMarkedForDeletion,
  }) = _$EditableJobImageImpl;

  @override
  String get id;
  @override
  EditableJobImageSource get sourceType;
  @override
  String? get url;
  @override
  String? get localPath;
  @override
  String? get objectKey;
  @override
  bool get isMarkedForDeletion;

  /// Create a copy of EditableJobImage
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$EditableJobImageImplCopyWith<_$EditableJobImageImpl> get copyWith =>
      throw _privateConstructorUsedError;
}
