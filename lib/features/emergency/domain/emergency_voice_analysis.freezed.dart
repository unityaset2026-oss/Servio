// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'emergency_voice_analysis.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

T _$identity<T>(T value) => value;

final _privateConstructorUsedError = UnsupportedError(
  'It seems like you constructed your class using `MyClass._()`. This constructor is only meant to be used by freezed and you are not supposed to need it nor use it.\nPlease check the documentation here for more information: https://github.com/rrousselGit/freezed#adding-getters-and-methods-to-our-models',
);

EmergencyVoiceAnalysis _$EmergencyVoiceAnalysisFromJson(
  Map<String, dynamic> json,
) {
  return _EmergencyVoiceAnalysis.fromJson(json);
}

/// @nodoc
mixin _$EmergencyVoiceAnalysis {
  String get transcript => throw _privateConstructorUsedError;
  String get title => throw _privateConstructorUsedError;
  String get description => throw _privateConstructorUsedError;
  String? get categoryId => throw _privateConstructorUsedError;
  String? get categoryName => throw _privateConstructorUsedError;
  double get categoryConfidence => throw _privateConstructorUsedError;
  double? get budgetMin => throw _privateConstructorUsedError;
  double? get budgetMax => throw _privateConstructorUsedError;
  double get budgetConfidence => throw _privateConstructorUsedError;
  bool get needsBudget => throw _privateConstructorUsedError;
  bool get needsCategoryConfirmation => throw _privateConstructorUsedError;
  List<String> get warnings => throw _privateConstructorUsedError;

  /// Serializes this EmergencyVoiceAnalysis to a JSON map.
  Map<String, dynamic> toJson() => throw _privateConstructorUsedError;

  /// Create a copy of EmergencyVoiceAnalysis
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  $EmergencyVoiceAnalysisCopyWith<EmergencyVoiceAnalysis> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $EmergencyVoiceAnalysisCopyWith<$Res> {
  factory $EmergencyVoiceAnalysisCopyWith(
    EmergencyVoiceAnalysis value,
    $Res Function(EmergencyVoiceAnalysis) then,
  ) = _$EmergencyVoiceAnalysisCopyWithImpl<$Res, EmergencyVoiceAnalysis>;
  @useResult
  $Res call({
    String transcript,
    String title,
    String description,
    String? categoryId,
    String? categoryName,
    double categoryConfidence,
    double? budgetMin,
    double? budgetMax,
    double budgetConfidence,
    bool needsBudget,
    bool needsCategoryConfirmation,
    List<String> warnings,
  });
}

/// @nodoc
class _$EmergencyVoiceAnalysisCopyWithImpl<
  $Res,
  $Val extends EmergencyVoiceAnalysis
>
    implements $EmergencyVoiceAnalysisCopyWith<$Res> {
  _$EmergencyVoiceAnalysisCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  /// Create a copy of EmergencyVoiceAnalysis
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? transcript = null,
    Object? title = null,
    Object? description = null,
    Object? categoryId = freezed,
    Object? categoryName = freezed,
    Object? categoryConfidence = null,
    Object? budgetMin = freezed,
    Object? budgetMax = freezed,
    Object? budgetConfidence = null,
    Object? needsBudget = null,
    Object? needsCategoryConfirmation = null,
    Object? warnings = null,
  }) {
    return _then(
      _value.copyWith(
            transcript: null == transcript
                ? _value.transcript
                : transcript // ignore: cast_nullable_to_non_nullable
                      as String,
            title: null == title
                ? _value.title
                : title // ignore: cast_nullable_to_non_nullable
                      as String,
            description: null == description
                ? _value.description
                : description // ignore: cast_nullable_to_non_nullable
                      as String,
            categoryId: freezed == categoryId
                ? _value.categoryId
                : categoryId // ignore: cast_nullable_to_non_nullable
                      as String?,
            categoryName: freezed == categoryName
                ? _value.categoryName
                : categoryName // ignore: cast_nullable_to_non_nullable
                      as String?,
            categoryConfidence: null == categoryConfidence
                ? _value.categoryConfidence
                : categoryConfidence // ignore: cast_nullable_to_non_nullable
                      as double,
            budgetMin: freezed == budgetMin
                ? _value.budgetMin
                : budgetMin // ignore: cast_nullable_to_non_nullable
                      as double?,
            budgetMax: freezed == budgetMax
                ? _value.budgetMax
                : budgetMax // ignore: cast_nullable_to_non_nullable
                      as double?,
            budgetConfidence: null == budgetConfidence
                ? _value.budgetConfidence
                : budgetConfidence // ignore: cast_nullable_to_non_nullable
                      as double,
            needsBudget: null == needsBudget
                ? _value.needsBudget
                : needsBudget // ignore: cast_nullable_to_non_nullable
                      as bool,
            needsCategoryConfirmation: null == needsCategoryConfirmation
                ? _value.needsCategoryConfirmation
                : needsCategoryConfirmation // ignore: cast_nullable_to_non_nullable
                      as bool,
            warnings: null == warnings
                ? _value.warnings
                : warnings // ignore: cast_nullable_to_non_nullable
                      as List<String>,
          )
          as $Val,
    );
  }
}

/// @nodoc
abstract class _$$EmergencyVoiceAnalysisImplCopyWith<$Res>
    implements $EmergencyVoiceAnalysisCopyWith<$Res> {
  factory _$$EmergencyVoiceAnalysisImplCopyWith(
    _$EmergencyVoiceAnalysisImpl value,
    $Res Function(_$EmergencyVoiceAnalysisImpl) then,
  ) = __$$EmergencyVoiceAnalysisImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call({
    String transcript,
    String title,
    String description,
    String? categoryId,
    String? categoryName,
    double categoryConfidence,
    double? budgetMin,
    double? budgetMax,
    double budgetConfidence,
    bool needsBudget,
    bool needsCategoryConfirmation,
    List<String> warnings,
  });
}

/// @nodoc
class __$$EmergencyVoiceAnalysisImplCopyWithImpl<$Res>
    extends
        _$EmergencyVoiceAnalysisCopyWithImpl<$Res, _$EmergencyVoiceAnalysisImpl>
    implements _$$EmergencyVoiceAnalysisImplCopyWith<$Res> {
  __$$EmergencyVoiceAnalysisImplCopyWithImpl(
    _$EmergencyVoiceAnalysisImpl _value,
    $Res Function(_$EmergencyVoiceAnalysisImpl) _then,
  ) : super(_value, _then);

  /// Create a copy of EmergencyVoiceAnalysis
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? transcript = null,
    Object? title = null,
    Object? description = null,
    Object? categoryId = freezed,
    Object? categoryName = freezed,
    Object? categoryConfidence = null,
    Object? budgetMin = freezed,
    Object? budgetMax = freezed,
    Object? budgetConfidence = null,
    Object? needsBudget = null,
    Object? needsCategoryConfirmation = null,
    Object? warnings = null,
  }) {
    return _then(
      _$EmergencyVoiceAnalysisImpl(
        transcript: null == transcript
            ? _value.transcript
            : transcript // ignore: cast_nullable_to_non_nullable
                  as String,
        title: null == title
            ? _value.title
            : title // ignore: cast_nullable_to_non_nullable
                  as String,
        description: null == description
            ? _value.description
            : description // ignore: cast_nullable_to_non_nullable
                  as String,
        categoryId: freezed == categoryId
            ? _value.categoryId
            : categoryId // ignore: cast_nullable_to_non_nullable
                  as String?,
        categoryName: freezed == categoryName
            ? _value.categoryName
            : categoryName // ignore: cast_nullable_to_non_nullable
                  as String?,
        categoryConfidence: null == categoryConfidence
            ? _value.categoryConfidence
            : categoryConfidence // ignore: cast_nullable_to_non_nullable
                  as double,
        budgetMin: freezed == budgetMin
            ? _value.budgetMin
            : budgetMin // ignore: cast_nullable_to_non_nullable
                  as double?,
        budgetMax: freezed == budgetMax
            ? _value.budgetMax
            : budgetMax // ignore: cast_nullable_to_non_nullable
                  as double?,
        budgetConfidence: null == budgetConfidence
            ? _value.budgetConfidence
            : budgetConfidence // ignore: cast_nullable_to_non_nullable
                  as double,
        needsBudget: null == needsBudget
            ? _value.needsBudget
            : needsBudget // ignore: cast_nullable_to_non_nullable
                  as bool,
        needsCategoryConfirmation: null == needsCategoryConfirmation
            ? _value.needsCategoryConfirmation
            : needsCategoryConfirmation // ignore: cast_nullable_to_non_nullable
                  as bool,
        warnings: null == warnings
            ? _value._warnings
            : warnings // ignore: cast_nullable_to_non_nullable
                  as List<String>,
      ),
    );
  }
}

/// @nodoc

@JsonSerializable(fieldRename: FieldRename.snake)
class _$EmergencyVoiceAnalysisImpl implements _EmergencyVoiceAnalysis {
  const _$EmergencyVoiceAnalysisImpl({
    required this.transcript,
    required this.title,
    required this.description,
    this.categoryId,
    this.categoryName,
    this.categoryConfidence = 0.0,
    this.budgetMin,
    this.budgetMax,
    this.budgetConfidence = 0.0,
    this.needsBudget = false,
    this.needsCategoryConfirmation = false,
    final List<String> warnings = const <String>[],
  }) : _warnings = warnings;

  factory _$EmergencyVoiceAnalysisImpl.fromJson(Map<String, dynamic> json) =>
      _$$EmergencyVoiceAnalysisImplFromJson(json);

  @override
  final String transcript;
  @override
  final String title;
  @override
  final String description;
  @override
  final String? categoryId;
  @override
  final String? categoryName;
  @override
  @JsonKey()
  final double categoryConfidence;
  @override
  final double? budgetMin;
  @override
  final double? budgetMax;
  @override
  @JsonKey()
  final double budgetConfidence;
  @override
  @JsonKey()
  final bool needsBudget;
  @override
  @JsonKey()
  final bool needsCategoryConfirmation;
  final List<String> _warnings;
  @override
  @JsonKey()
  List<String> get warnings {
    if (_warnings is EqualUnmodifiableListView) return _warnings;
    // ignore: implicit_dynamic_type
    return EqualUnmodifiableListView(_warnings);
  }

  @override
  String toString() {
    return 'EmergencyVoiceAnalysis(transcript: $transcript, title: $title, description: $description, categoryId: $categoryId, categoryName: $categoryName, categoryConfidence: $categoryConfidence, budgetMin: $budgetMin, budgetMax: $budgetMax, budgetConfidence: $budgetConfidence, needsBudget: $needsBudget, needsCategoryConfirmation: $needsCategoryConfirmation, warnings: $warnings)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$EmergencyVoiceAnalysisImpl &&
            (identical(other.transcript, transcript) ||
                other.transcript == transcript) &&
            (identical(other.title, title) || other.title == title) &&
            (identical(other.description, description) ||
                other.description == description) &&
            (identical(other.categoryId, categoryId) ||
                other.categoryId == categoryId) &&
            (identical(other.categoryName, categoryName) ||
                other.categoryName == categoryName) &&
            (identical(other.categoryConfidence, categoryConfidence) ||
                other.categoryConfidence == categoryConfidence) &&
            (identical(other.budgetMin, budgetMin) ||
                other.budgetMin == budgetMin) &&
            (identical(other.budgetMax, budgetMax) ||
                other.budgetMax == budgetMax) &&
            (identical(other.budgetConfidence, budgetConfidence) ||
                other.budgetConfidence == budgetConfidence) &&
            (identical(other.needsBudget, needsBudget) ||
                other.needsBudget == needsBudget) &&
            (identical(
                  other.needsCategoryConfirmation,
                  needsCategoryConfirmation,
                ) ||
                other.needsCategoryConfirmation == needsCategoryConfirmation) &&
            const DeepCollectionEquality().equals(other._warnings, _warnings));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode => Object.hash(
    runtimeType,
    transcript,
    title,
    description,
    categoryId,
    categoryName,
    categoryConfidence,
    budgetMin,
    budgetMax,
    budgetConfidence,
    needsBudget,
    needsCategoryConfirmation,
    const DeepCollectionEquality().hash(_warnings),
  );

  /// Create a copy of EmergencyVoiceAnalysis
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$EmergencyVoiceAnalysisImplCopyWith<_$EmergencyVoiceAnalysisImpl>
  get copyWith =>
      __$$EmergencyVoiceAnalysisImplCopyWithImpl<_$EmergencyVoiceAnalysisImpl>(
        this,
        _$identity,
      );

  @override
  Map<String, dynamic> toJson() {
    return _$$EmergencyVoiceAnalysisImplToJson(this);
  }
}

abstract class _EmergencyVoiceAnalysis implements EmergencyVoiceAnalysis {
  const factory _EmergencyVoiceAnalysis({
    required final String transcript,
    required final String title,
    required final String description,
    final String? categoryId,
    final String? categoryName,
    final double categoryConfidence,
    final double? budgetMin,
    final double? budgetMax,
    final double budgetConfidence,
    final bool needsBudget,
    final bool needsCategoryConfirmation,
    final List<String> warnings,
  }) = _$EmergencyVoiceAnalysisImpl;

  factory _EmergencyVoiceAnalysis.fromJson(Map<String, dynamic> json) =
      _$EmergencyVoiceAnalysisImpl.fromJson;

  @override
  String get transcript;
  @override
  String get title;
  @override
  String get description;
  @override
  String? get categoryId;
  @override
  String? get categoryName;
  @override
  double get categoryConfidence;
  @override
  double? get budgetMin;
  @override
  double? get budgetMax;
  @override
  double get budgetConfidence;
  @override
  bool get needsBudget;
  @override
  bool get needsCategoryConfirmation;
  @override
  List<String> get warnings;

  /// Create a copy of EmergencyVoiceAnalysis
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$EmergencyVoiceAnalysisImplCopyWith<_$EmergencyVoiceAnalysisImpl>
  get copyWith => throw _privateConstructorUsedError;
}
