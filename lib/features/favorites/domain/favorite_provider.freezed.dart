// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'favorite_provider.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

T _$identity<T>(T value) => value;

final _privateConstructorUsedError = UnsupportedError(
  'It seems like you constructed your class using `MyClass._()`. This constructor is only meant to be used by freezed and you are not supposed to need it nor use it.\nPlease check the documentation here for more information: https://github.com/rrousselGit/freezed#adding-getters-and-methods-to-our-models',
);

FavoriteProvider _$FavoriteProviderFromJson(Map<String, dynamic> json) {
  return _FavoriteProvider.fromJson(json);
}

/// @nodoc
mixin _$FavoriteProvider {
  String get id => throw _privateConstructorUsedError;
  String get customerId => throw _privateConstructorUsedError;
  String get providerId => throw _privateConstructorUsedError;
  DateTime? get createdAt => throw _privateConstructorUsedError;

  /// Serializes this FavoriteProvider to a JSON map.
  Map<String, dynamic> toJson() => throw _privateConstructorUsedError;

  /// Create a copy of FavoriteProvider
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  $FavoriteProviderCopyWith<FavoriteProvider> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $FavoriteProviderCopyWith<$Res> {
  factory $FavoriteProviderCopyWith(
    FavoriteProvider value,
    $Res Function(FavoriteProvider) then,
  ) = _$FavoriteProviderCopyWithImpl<$Res, FavoriteProvider>;
  @useResult
  $Res call({
    String id,
    String customerId,
    String providerId,
    DateTime? createdAt,
  });
}

/// @nodoc
class _$FavoriteProviderCopyWithImpl<$Res, $Val extends FavoriteProvider>
    implements $FavoriteProviderCopyWith<$Res> {
  _$FavoriteProviderCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  /// Create a copy of FavoriteProvider
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? id = null,
    Object? customerId = null,
    Object? providerId = null,
    Object? createdAt = freezed,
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
            providerId: null == providerId
                ? _value.providerId
                : providerId // ignore: cast_nullable_to_non_nullable
                      as String,
            createdAt: freezed == createdAt
                ? _value.createdAt
                : createdAt // ignore: cast_nullable_to_non_nullable
                      as DateTime?,
          )
          as $Val,
    );
  }
}

/// @nodoc
abstract class _$$FavoriteProviderImplCopyWith<$Res>
    implements $FavoriteProviderCopyWith<$Res> {
  factory _$$FavoriteProviderImplCopyWith(
    _$FavoriteProviderImpl value,
    $Res Function(_$FavoriteProviderImpl) then,
  ) = __$$FavoriteProviderImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call({
    String id,
    String customerId,
    String providerId,
    DateTime? createdAt,
  });
}

/// @nodoc
class __$$FavoriteProviderImplCopyWithImpl<$Res>
    extends _$FavoriteProviderCopyWithImpl<$Res, _$FavoriteProviderImpl>
    implements _$$FavoriteProviderImplCopyWith<$Res> {
  __$$FavoriteProviderImplCopyWithImpl(
    _$FavoriteProviderImpl _value,
    $Res Function(_$FavoriteProviderImpl) _then,
  ) : super(_value, _then);

  /// Create a copy of FavoriteProvider
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? id = null,
    Object? customerId = null,
    Object? providerId = null,
    Object? createdAt = freezed,
  }) {
    return _then(
      _$FavoriteProviderImpl(
        id: null == id
            ? _value.id
            : id // ignore: cast_nullable_to_non_nullable
                  as String,
        customerId: null == customerId
            ? _value.customerId
            : customerId // ignore: cast_nullable_to_non_nullable
                  as String,
        providerId: null == providerId
            ? _value.providerId
            : providerId // ignore: cast_nullable_to_non_nullable
                  as String,
        createdAt: freezed == createdAt
            ? _value.createdAt
            : createdAt // ignore: cast_nullable_to_non_nullable
                  as DateTime?,
      ),
    );
  }
}

/// @nodoc

@JsonSerializable(fieldRename: FieldRename.snake)
class _$FavoriteProviderImpl implements _FavoriteProvider {
  const _$FavoriteProviderImpl({
    required this.id,
    required this.customerId,
    required this.providerId,
    this.createdAt,
  });

  factory _$FavoriteProviderImpl.fromJson(Map<String, dynamic> json) =>
      _$$FavoriteProviderImplFromJson(json);

  @override
  final String id;
  @override
  final String customerId;
  @override
  final String providerId;
  @override
  final DateTime? createdAt;

  @override
  String toString() {
    return 'FavoriteProvider(id: $id, customerId: $customerId, providerId: $providerId, createdAt: $createdAt)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$FavoriteProviderImpl &&
            (identical(other.id, id) || other.id == id) &&
            (identical(other.customerId, customerId) ||
                other.customerId == customerId) &&
            (identical(other.providerId, providerId) ||
                other.providerId == providerId) &&
            (identical(other.createdAt, createdAt) ||
                other.createdAt == createdAt));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode =>
      Object.hash(runtimeType, id, customerId, providerId, createdAt);

  /// Create a copy of FavoriteProvider
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$FavoriteProviderImplCopyWith<_$FavoriteProviderImpl> get copyWith =>
      __$$FavoriteProviderImplCopyWithImpl<_$FavoriteProviderImpl>(
        this,
        _$identity,
      );

  @override
  Map<String, dynamic> toJson() {
    return _$$FavoriteProviderImplToJson(this);
  }
}

abstract class _FavoriteProvider implements FavoriteProvider {
  const factory _FavoriteProvider({
    required final String id,
    required final String customerId,
    required final String providerId,
    final DateTime? createdAt,
  }) = _$FavoriteProviderImpl;

  factory _FavoriteProvider.fromJson(Map<String, dynamic> json) =
      _$FavoriteProviderImpl.fromJson;

  @override
  String get id;
  @override
  String get customerId;
  @override
  String get providerId;
  @override
  DateTime? get createdAt;

  /// Create a copy of FavoriteProvider
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$FavoriteProviderImplCopyWith<_$FavoriteProviderImpl> get copyWith =>
      throw _privateConstructorUsedError;
}
