// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'training_breakdown_data.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

T _$identity<T>(T value) => value;

final _privateConstructorUsedError = UnsupportedError(
    'It seems like you constructed your class using `MyClass._()`. This constructor is only meant to be used by freezed and you are not supposed to need it nor use it.\nPlease check the documentation here for more information: https://github.com/rrousselGit/freezed#adding-getters-and-methods-to-our-models');

/// @nodoc
mixin _$TrainingBreakdownData {
  /// Exercise type distribution (Strength, Cardio, HIIT, etc.)
  List<ExerciseTypeBreakdown> get exerciseTypes =>
      throw _privateConstructorUsedError;

  /// Muscle group distribution
  List<MuscleGroupBreakdown> get muscleGroups =>
      throw _privateConstructorUsedError;

  /// Focus areas for the week with recommendations
  List<FocusArea> get focusAreas => throw _privateConstructorUsedError;

  /// Overall training balance score (0-100%)
  double get balanceScore => throw _privateConstructorUsedError;

  /// Balance status message
  String get balanceStatus => throw _privateConstructorUsedError;

  /// Create a copy of TrainingBreakdownData
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  $TrainingBreakdownDataCopyWith<TrainingBreakdownData> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $TrainingBreakdownDataCopyWith<$Res> {
  factory $TrainingBreakdownDataCopyWith(TrainingBreakdownData value,
          $Res Function(TrainingBreakdownData) then) =
      _$TrainingBreakdownDataCopyWithImpl<$Res, TrainingBreakdownData>;
  @useResult
  $Res call(
      {List<ExerciseTypeBreakdown> exerciseTypes,
      List<MuscleGroupBreakdown> muscleGroups,
      List<FocusArea> focusAreas,
      double balanceScore,
      String balanceStatus});
}

/// @nodoc
class _$TrainingBreakdownDataCopyWithImpl<$Res,
        $Val extends TrainingBreakdownData>
    implements $TrainingBreakdownDataCopyWith<$Res> {
  _$TrainingBreakdownDataCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  /// Create a copy of TrainingBreakdownData
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? exerciseTypes = null,
    Object? muscleGroups = null,
    Object? focusAreas = null,
    Object? balanceScore = null,
    Object? balanceStatus = null,
  }) {
    return _then(_value.copyWith(
      exerciseTypes: null == exerciseTypes
          ? _value.exerciseTypes
          : exerciseTypes // ignore: cast_nullable_to_non_nullable
              as List<ExerciseTypeBreakdown>,
      muscleGroups: null == muscleGroups
          ? _value.muscleGroups
          : muscleGroups // ignore: cast_nullable_to_non_nullable
              as List<MuscleGroupBreakdown>,
      focusAreas: null == focusAreas
          ? _value.focusAreas
          : focusAreas // ignore: cast_nullable_to_non_nullable
              as List<FocusArea>,
      balanceScore: null == balanceScore
          ? _value.balanceScore
          : balanceScore // ignore: cast_nullable_to_non_nullable
              as double,
      balanceStatus: null == balanceStatus
          ? _value.balanceStatus
          : balanceStatus // ignore: cast_nullable_to_non_nullable
              as String,
    ) as $Val);
  }
}

/// @nodoc
abstract class _$$TrainingBreakdownDataImplCopyWith<$Res>
    implements $TrainingBreakdownDataCopyWith<$Res> {
  factory _$$TrainingBreakdownDataImplCopyWith(
          _$TrainingBreakdownDataImpl value,
          $Res Function(_$TrainingBreakdownDataImpl) then) =
      __$$TrainingBreakdownDataImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call(
      {List<ExerciseTypeBreakdown> exerciseTypes,
      List<MuscleGroupBreakdown> muscleGroups,
      List<FocusArea> focusAreas,
      double balanceScore,
      String balanceStatus});
}

/// @nodoc
class __$$TrainingBreakdownDataImplCopyWithImpl<$Res>
    extends _$TrainingBreakdownDataCopyWithImpl<$Res,
        _$TrainingBreakdownDataImpl>
    implements _$$TrainingBreakdownDataImplCopyWith<$Res> {
  __$$TrainingBreakdownDataImplCopyWithImpl(_$TrainingBreakdownDataImpl _value,
      $Res Function(_$TrainingBreakdownDataImpl) _then)
      : super(_value, _then);

  /// Create a copy of TrainingBreakdownData
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? exerciseTypes = null,
    Object? muscleGroups = null,
    Object? focusAreas = null,
    Object? balanceScore = null,
    Object? balanceStatus = null,
  }) {
    return _then(_$TrainingBreakdownDataImpl(
      exerciseTypes: null == exerciseTypes
          ? _value._exerciseTypes
          : exerciseTypes // ignore: cast_nullable_to_non_nullable
              as List<ExerciseTypeBreakdown>,
      muscleGroups: null == muscleGroups
          ? _value._muscleGroups
          : muscleGroups // ignore: cast_nullable_to_non_nullable
              as List<MuscleGroupBreakdown>,
      focusAreas: null == focusAreas
          ? _value._focusAreas
          : focusAreas // ignore: cast_nullable_to_non_nullable
              as List<FocusArea>,
      balanceScore: null == balanceScore
          ? _value.balanceScore
          : balanceScore // ignore: cast_nullable_to_non_nullable
              as double,
      balanceStatus: null == balanceStatus
          ? _value.balanceStatus
          : balanceStatus // ignore: cast_nullable_to_non_nullable
              as String,
    ));
  }
}

/// @nodoc

class _$TrainingBreakdownDataImpl implements _TrainingBreakdownData {
  const _$TrainingBreakdownDataImpl(
      {required final List<ExerciseTypeBreakdown> exerciseTypes,
      required final List<MuscleGroupBreakdown> muscleGroups,
      required final List<FocusArea> focusAreas,
      required this.balanceScore,
      required this.balanceStatus})
      : _exerciseTypes = exerciseTypes,
        _muscleGroups = muscleGroups,
        _focusAreas = focusAreas;

  /// Exercise type distribution (Strength, Cardio, HIIT, etc.)
  final List<ExerciseTypeBreakdown> _exerciseTypes;

  /// Exercise type distribution (Strength, Cardio, HIIT, etc.)
  @override
  List<ExerciseTypeBreakdown> get exerciseTypes {
    if (_exerciseTypes is EqualUnmodifiableListView) return _exerciseTypes;
    // ignore: implicit_dynamic_type
    return EqualUnmodifiableListView(_exerciseTypes);
  }

  /// Muscle group distribution
  final List<MuscleGroupBreakdown> _muscleGroups;

  /// Muscle group distribution
  @override
  List<MuscleGroupBreakdown> get muscleGroups {
    if (_muscleGroups is EqualUnmodifiableListView) return _muscleGroups;
    // ignore: implicit_dynamic_type
    return EqualUnmodifiableListView(_muscleGroups);
  }

  /// Focus areas for the week with recommendations
  final List<FocusArea> _focusAreas;

  /// Focus areas for the week with recommendations
  @override
  List<FocusArea> get focusAreas {
    if (_focusAreas is EqualUnmodifiableListView) return _focusAreas;
    // ignore: implicit_dynamic_type
    return EqualUnmodifiableListView(_focusAreas);
  }

  /// Overall training balance score (0-100%)
  @override
  final double balanceScore;

  /// Balance status message
  @override
  final String balanceStatus;

  @override
  String toString() {
    return 'TrainingBreakdownData(exerciseTypes: $exerciseTypes, muscleGroups: $muscleGroups, focusAreas: $focusAreas, balanceScore: $balanceScore, balanceStatus: $balanceStatus)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$TrainingBreakdownDataImpl &&
            const DeepCollectionEquality()
                .equals(other._exerciseTypes, _exerciseTypes) &&
            const DeepCollectionEquality()
                .equals(other._muscleGroups, _muscleGroups) &&
            const DeepCollectionEquality()
                .equals(other._focusAreas, _focusAreas) &&
            (identical(other.balanceScore, balanceScore) ||
                other.balanceScore == balanceScore) &&
            (identical(other.balanceStatus, balanceStatus) ||
                other.balanceStatus == balanceStatus));
  }

  @override
  int get hashCode => Object.hash(
      runtimeType,
      const DeepCollectionEquality().hash(_exerciseTypes),
      const DeepCollectionEquality().hash(_muscleGroups),
      const DeepCollectionEquality().hash(_focusAreas),
      balanceScore,
      balanceStatus);

  /// Create a copy of TrainingBreakdownData
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$TrainingBreakdownDataImplCopyWith<_$TrainingBreakdownDataImpl>
      get copyWith => __$$TrainingBreakdownDataImplCopyWithImpl<
          _$TrainingBreakdownDataImpl>(this, _$identity);
}

abstract class _TrainingBreakdownData implements TrainingBreakdownData {
  const factory _TrainingBreakdownData(
      {required final List<ExerciseTypeBreakdown> exerciseTypes,
      required final List<MuscleGroupBreakdown> muscleGroups,
      required final List<FocusArea> focusAreas,
      required final double balanceScore,
      required final String balanceStatus}) = _$TrainingBreakdownDataImpl;

  /// Exercise type distribution (Strength, Cardio, HIIT, etc.)
  @override
  List<ExerciseTypeBreakdown> get exerciseTypes;

  /// Muscle group distribution
  @override
  List<MuscleGroupBreakdown> get muscleGroups;

  /// Focus areas for the week with recommendations
  @override
  List<FocusArea> get focusAreas;

  /// Overall training balance score (0-100%)
  @override
  double get balanceScore;

  /// Balance status message
  @override
  String get balanceStatus;

  /// Create a copy of TrainingBreakdownData
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$TrainingBreakdownDataImplCopyWith<_$TrainingBreakdownDataImpl>
      get copyWith => throw _privateConstructorUsedError;
}

/// @nodoc
mixin _$ExerciseTypeBreakdown {
  /// Type name (e.g., "Strength", "Cardio", "HIIT")
  String get typeName => throw _privateConstructorUsedError;

  /// Percentage of total workouts (0-100)
  double get percentage => throw _privateConstructorUsedError;

  /// Number of exercises of this type
  int get exerciseCount => throw _privateConstructorUsedError;

  /// Color for visualization
  String get colorHex => throw _privateConstructorUsedError;

  /// Create a copy of ExerciseTypeBreakdown
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  $ExerciseTypeBreakdownCopyWith<ExerciseTypeBreakdown> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $ExerciseTypeBreakdownCopyWith<$Res> {
  factory $ExerciseTypeBreakdownCopyWith(ExerciseTypeBreakdown value,
          $Res Function(ExerciseTypeBreakdown) then) =
      _$ExerciseTypeBreakdownCopyWithImpl<$Res, ExerciseTypeBreakdown>;
  @useResult
  $Res call(
      {String typeName, double percentage, int exerciseCount, String colorHex});
}

/// @nodoc
class _$ExerciseTypeBreakdownCopyWithImpl<$Res,
        $Val extends ExerciseTypeBreakdown>
    implements $ExerciseTypeBreakdownCopyWith<$Res> {
  _$ExerciseTypeBreakdownCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  /// Create a copy of ExerciseTypeBreakdown
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? typeName = null,
    Object? percentage = null,
    Object? exerciseCount = null,
    Object? colorHex = null,
  }) {
    return _then(_value.copyWith(
      typeName: null == typeName
          ? _value.typeName
          : typeName // ignore: cast_nullable_to_non_nullable
              as String,
      percentage: null == percentage
          ? _value.percentage
          : percentage // ignore: cast_nullable_to_non_nullable
              as double,
      exerciseCount: null == exerciseCount
          ? _value.exerciseCount
          : exerciseCount // ignore: cast_nullable_to_non_nullable
              as int,
      colorHex: null == colorHex
          ? _value.colorHex
          : colorHex // ignore: cast_nullable_to_non_nullable
              as String,
    ) as $Val);
  }
}

/// @nodoc
abstract class _$$ExerciseTypeBreakdownImplCopyWith<$Res>
    implements $ExerciseTypeBreakdownCopyWith<$Res> {
  factory _$$ExerciseTypeBreakdownImplCopyWith(
          _$ExerciseTypeBreakdownImpl value,
          $Res Function(_$ExerciseTypeBreakdownImpl) then) =
      __$$ExerciseTypeBreakdownImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call(
      {String typeName, double percentage, int exerciseCount, String colorHex});
}

/// @nodoc
class __$$ExerciseTypeBreakdownImplCopyWithImpl<$Res>
    extends _$ExerciseTypeBreakdownCopyWithImpl<$Res,
        _$ExerciseTypeBreakdownImpl>
    implements _$$ExerciseTypeBreakdownImplCopyWith<$Res> {
  __$$ExerciseTypeBreakdownImplCopyWithImpl(_$ExerciseTypeBreakdownImpl _value,
      $Res Function(_$ExerciseTypeBreakdownImpl) _then)
      : super(_value, _then);

  /// Create a copy of ExerciseTypeBreakdown
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? typeName = null,
    Object? percentage = null,
    Object? exerciseCount = null,
    Object? colorHex = null,
  }) {
    return _then(_$ExerciseTypeBreakdownImpl(
      typeName: null == typeName
          ? _value.typeName
          : typeName // ignore: cast_nullable_to_non_nullable
              as String,
      percentage: null == percentage
          ? _value.percentage
          : percentage // ignore: cast_nullable_to_non_nullable
              as double,
      exerciseCount: null == exerciseCount
          ? _value.exerciseCount
          : exerciseCount // ignore: cast_nullable_to_non_nullable
              as int,
      colorHex: null == colorHex
          ? _value.colorHex
          : colorHex // ignore: cast_nullable_to_non_nullable
              as String,
    ));
  }
}

/// @nodoc

class _$ExerciseTypeBreakdownImpl implements _ExerciseTypeBreakdown {
  const _$ExerciseTypeBreakdownImpl(
      {required this.typeName,
      required this.percentage,
      required this.exerciseCount,
      required this.colorHex});

  /// Type name (e.g., "Strength", "Cardio", "HIIT")
  @override
  final String typeName;

  /// Percentage of total workouts (0-100)
  @override
  final double percentage;

  /// Number of exercises of this type
  @override
  final int exerciseCount;

  /// Color for visualization
  @override
  final String colorHex;

  @override
  String toString() {
    return 'ExerciseTypeBreakdown(typeName: $typeName, percentage: $percentage, exerciseCount: $exerciseCount, colorHex: $colorHex)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$ExerciseTypeBreakdownImpl &&
            (identical(other.typeName, typeName) ||
                other.typeName == typeName) &&
            (identical(other.percentage, percentage) ||
                other.percentage == percentage) &&
            (identical(other.exerciseCount, exerciseCount) ||
                other.exerciseCount == exerciseCount) &&
            (identical(other.colorHex, colorHex) ||
                other.colorHex == colorHex));
  }

  @override
  int get hashCode =>
      Object.hash(runtimeType, typeName, percentage, exerciseCount, colorHex);

  /// Create a copy of ExerciseTypeBreakdown
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$ExerciseTypeBreakdownImplCopyWith<_$ExerciseTypeBreakdownImpl>
      get copyWith => __$$ExerciseTypeBreakdownImplCopyWithImpl<
          _$ExerciseTypeBreakdownImpl>(this, _$identity);
}

abstract class _ExerciseTypeBreakdown implements ExerciseTypeBreakdown {
  const factory _ExerciseTypeBreakdown(
      {required final String typeName,
      required final double percentage,
      required final int exerciseCount,
      required final String colorHex}) = _$ExerciseTypeBreakdownImpl;

  /// Type name (e.g., "Strength", "Cardio", "HIIT")
  @override
  String get typeName;

  /// Percentage of total workouts (0-100)
  @override
  double get percentage;

  /// Number of exercises of this type
  @override
  int get exerciseCount;

  /// Color for visualization
  @override
  String get colorHex;

  /// Create a copy of ExerciseTypeBreakdown
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$ExerciseTypeBreakdownImplCopyWith<_$ExerciseTypeBreakdownImpl>
      get copyWith => throw _privateConstructorUsedError;
}

/// @nodoc
mixin _$MuscleGroupBreakdown {
  /// Muscle group name (e.g., "Chest", "Legs", "Back")
  String get groupName => throw _privateConstructorUsedError;

  /// Percentage of total volume (0-100)
  double get percentage => throw _privateConstructorUsedError;

  /// Number of sets for this muscle group
  int get setCount => throw _privateConstructorUsedError;

  /// Color for donut chart
  String get colorHex => throw _privateConstructorUsedError;

  /// Create a copy of MuscleGroupBreakdown
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  $MuscleGroupBreakdownCopyWith<MuscleGroupBreakdown> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $MuscleGroupBreakdownCopyWith<$Res> {
  factory $MuscleGroupBreakdownCopyWith(MuscleGroupBreakdown value,
          $Res Function(MuscleGroupBreakdown) then) =
      _$MuscleGroupBreakdownCopyWithImpl<$Res, MuscleGroupBreakdown>;
  @useResult
  $Res call(
      {String groupName, double percentage, int setCount, String colorHex});
}

/// @nodoc
class _$MuscleGroupBreakdownCopyWithImpl<$Res,
        $Val extends MuscleGroupBreakdown>
    implements $MuscleGroupBreakdownCopyWith<$Res> {
  _$MuscleGroupBreakdownCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  /// Create a copy of MuscleGroupBreakdown
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? groupName = null,
    Object? percentage = null,
    Object? setCount = null,
    Object? colorHex = null,
  }) {
    return _then(_value.copyWith(
      groupName: null == groupName
          ? _value.groupName
          : groupName // ignore: cast_nullable_to_non_nullable
              as String,
      percentage: null == percentage
          ? _value.percentage
          : percentage // ignore: cast_nullable_to_non_nullable
              as double,
      setCount: null == setCount
          ? _value.setCount
          : setCount // ignore: cast_nullable_to_non_nullable
              as int,
      colorHex: null == colorHex
          ? _value.colorHex
          : colorHex // ignore: cast_nullable_to_non_nullable
              as String,
    ) as $Val);
  }
}

/// @nodoc
abstract class _$$MuscleGroupBreakdownImplCopyWith<$Res>
    implements $MuscleGroupBreakdownCopyWith<$Res> {
  factory _$$MuscleGroupBreakdownImplCopyWith(_$MuscleGroupBreakdownImpl value,
          $Res Function(_$MuscleGroupBreakdownImpl) then) =
      __$$MuscleGroupBreakdownImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call(
      {String groupName, double percentage, int setCount, String colorHex});
}

/// @nodoc
class __$$MuscleGroupBreakdownImplCopyWithImpl<$Res>
    extends _$MuscleGroupBreakdownCopyWithImpl<$Res, _$MuscleGroupBreakdownImpl>
    implements _$$MuscleGroupBreakdownImplCopyWith<$Res> {
  __$$MuscleGroupBreakdownImplCopyWithImpl(_$MuscleGroupBreakdownImpl _value,
      $Res Function(_$MuscleGroupBreakdownImpl) _then)
      : super(_value, _then);

  /// Create a copy of MuscleGroupBreakdown
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? groupName = null,
    Object? percentage = null,
    Object? setCount = null,
    Object? colorHex = null,
  }) {
    return _then(_$MuscleGroupBreakdownImpl(
      groupName: null == groupName
          ? _value.groupName
          : groupName // ignore: cast_nullable_to_non_nullable
              as String,
      percentage: null == percentage
          ? _value.percentage
          : percentage // ignore: cast_nullable_to_non_nullable
              as double,
      setCount: null == setCount
          ? _value.setCount
          : setCount // ignore: cast_nullable_to_non_nullable
              as int,
      colorHex: null == colorHex
          ? _value.colorHex
          : colorHex // ignore: cast_nullable_to_non_nullable
              as String,
    ));
  }
}

/// @nodoc

class _$MuscleGroupBreakdownImpl implements _MuscleGroupBreakdown {
  const _$MuscleGroupBreakdownImpl(
      {required this.groupName,
      required this.percentage,
      required this.setCount,
      required this.colorHex});

  /// Muscle group name (e.g., "Chest", "Legs", "Back")
  @override
  final String groupName;

  /// Percentage of total volume (0-100)
  @override
  final double percentage;

  /// Number of sets for this muscle group
  @override
  final int setCount;

  /// Color for donut chart
  @override
  final String colorHex;

  @override
  String toString() {
    return 'MuscleGroupBreakdown(groupName: $groupName, percentage: $percentage, setCount: $setCount, colorHex: $colorHex)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$MuscleGroupBreakdownImpl &&
            (identical(other.groupName, groupName) ||
                other.groupName == groupName) &&
            (identical(other.percentage, percentage) ||
                other.percentage == percentage) &&
            (identical(other.setCount, setCount) ||
                other.setCount == setCount) &&
            (identical(other.colorHex, colorHex) ||
                other.colorHex == colorHex));
  }

  @override
  int get hashCode =>
      Object.hash(runtimeType, groupName, percentage, setCount, colorHex);

  /// Create a copy of MuscleGroupBreakdown
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$MuscleGroupBreakdownImplCopyWith<_$MuscleGroupBreakdownImpl>
      get copyWith =>
          __$$MuscleGroupBreakdownImplCopyWithImpl<_$MuscleGroupBreakdownImpl>(
              this, _$identity);
}

abstract class _MuscleGroupBreakdown implements MuscleGroupBreakdown {
  const factory _MuscleGroupBreakdown(
      {required final String groupName,
      required final double percentage,
      required final int setCount,
      required final String colorHex}) = _$MuscleGroupBreakdownImpl;

  /// Muscle group name (e.g., "Chest", "Legs", "Back")
  @override
  String get groupName;

  /// Percentage of total volume (0-100)
  @override
  double get percentage;

  /// Number of sets for this muscle group
  @override
  int get setCount;

  /// Color for donut chart
  @override
  String get colorHex;

  /// Create a copy of MuscleGroupBreakdown
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$MuscleGroupBreakdownImplCopyWith<_$MuscleGroupBreakdownImpl>
      get copyWith => throw _privateConstructorUsedError;
}

/// @nodoc
mixin _$FocusArea {
  /// Area name (e.g., "Chest & Triceps", "Back & Biceps")
  String get areaName => throw _privateConstructorUsedError;

  /// Status: well_trained, undertrained, overtrained
  FocusAreaStatus get status => throw _privateConstructorUsedError;

  /// Number of exercises this week
  int get exerciseCount => throw _privateConstructorUsedError;

  /// Number of sessions this week
  int get sessionCount => throw _privateConstructorUsedError;

  /// Recommendation message
  String get recommendation => throw _privateConstructorUsedError;

  /// Create a copy of FocusArea
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  $FocusAreaCopyWith<FocusArea> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $FocusAreaCopyWith<$Res> {
  factory $FocusAreaCopyWith(FocusArea value, $Res Function(FocusArea) then) =
      _$FocusAreaCopyWithImpl<$Res, FocusArea>;
  @useResult
  $Res call(
      {String areaName,
      FocusAreaStatus status,
      int exerciseCount,
      int sessionCount,
      String recommendation});
}

/// @nodoc
class _$FocusAreaCopyWithImpl<$Res, $Val extends FocusArea>
    implements $FocusAreaCopyWith<$Res> {
  _$FocusAreaCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  /// Create a copy of FocusArea
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? areaName = null,
    Object? status = null,
    Object? exerciseCount = null,
    Object? sessionCount = null,
    Object? recommendation = null,
  }) {
    return _then(_value.copyWith(
      areaName: null == areaName
          ? _value.areaName
          : areaName // ignore: cast_nullable_to_non_nullable
              as String,
      status: null == status
          ? _value.status
          : status // ignore: cast_nullable_to_non_nullable
              as FocusAreaStatus,
      exerciseCount: null == exerciseCount
          ? _value.exerciseCount
          : exerciseCount // ignore: cast_nullable_to_non_nullable
              as int,
      sessionCount: null == sessionCount
          ? _value.sessionCount
          : sessionCount // ignore: cast_nullable_to_non_nullable
              as int,
      recommendation: null == recommendation
          ? _value.recommendation
          : recommendation // ignore: cast_nullable_to_non_nullable
              as String,
    ) as $Val);
  }
}

/// @nodoc
abstract class _$$FocusAreaImplCopyWith<$Res>
    implements $FocusAreaCopyWith<$Res> {
  factory _$$FocusAreaImplCopyWith(
          _$FocusAreaImpl value, $Res Function(_$FocusAreaImpl) then) =
      __$$FocusAreaImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call(
      {String areaName,
      FocusAreaStatus status,
      int exerciseCount,
      int sessionCount,
      String recommendation});
}

/// @nodoc
class __$$FocusAreaImplCopyWithImpl<$Res>
    extends _$FocusAreaCopyWithImpl<$Res, _$FocusAreaImpl>
    implements _$$FocusAreaImplCopyWith<$Res> {
  __$$FocusAreaImplCopyWithImpl(
      _$FocusAreaImpl _value, $Res Function(_$FocusAreaImpl) _then)
      : super(_value, _then);

  /// Create a copy of FocusArea
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? areaName = null,
    Object? status = null,
    Object? exerciseCount = null,
    Object? sessionCount = null,
    Object? recommendation = null,
  }) {
    return _then(_$FocusAreaImpl(
      areaName: null == areaName
          ? _value.areaName
          : areaName // ignore: cast_nullable_to_non_nullable
              as String,
      status: null == status
          ? _value.status
          : status // ignore: cast_nullable_to_non_nullable
              as FocusAreaStatus,
      exerciseCount: null == exerciseCount
          ? _value.exerciseCount
          : exerciseCount // ignore: cast_nullable_to_non_nullable
              as int,
      sessionCount: null == sessionCount
          ? _value.sessionCount
          : sessionCount // ignore: cast_nullable_to_non_nullable
              as int,
      recommendation: null == recommendation
          ? _value.recommendation
          : recommendation // ignore: cast_nullable_to_non_nullable
              as String,
    ));
  }
}

/// @nodoc

class _$FocusAreaImpl implements _FocusArea {
  const _$FocusAreaImpl(
      {required this.areaName,
      required this.status,
      required this.exerciseCount,
      required this.sessionCount,
      required this.recommendation});

  /// Area name (e.g., "Chest & Triceps", "Back & Biceps")
  @override
  final String areaName;

  /// Status: well_trained, undertrained, overtrained
  @override
  final FocusAreaStatus status;

  /// Number of exercises this week
  @override
  final int exerciseCount;

  /// Number of sessions this week
  @override
  final int sessionCount;

  /// Recommendation message
  @override
  final String recommendation;

  @override
  String toString() {
    return 'FocusArea(areaName: $areaName, status: $status, exerciseCount: $exerciseCount, sessionCount: $sessionCount, recommendation: $recommendation)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$FocusAreaImpl &&
            (identical(other.areaName, areaName) ||
                other.areaName == areaName) &&
            (identical(other.status, status) || other.status == status) &&
            (identical(other.exerciseCount, exerciseCount) ||
                other.exerciseCount == exerciseCount) &&
            (identical(other.sessionCount, sessionCount) ||
                other.sessionCount == sessionCount) &&
            (identical(other.recommendation, recommendation) ||
                other.recommendation == recommendation));
  }

  @override
  int get hashCode => Object.hash(runtimeType, areaName, status, exerciseCount,
      sessionCount, recommendation);

  /// Create a copy of FocusArea
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$FocusAreaImplCopyWith<_$FocusAreaImpl> get copyWith =>
      __$$FocusAreaImplCopyWithImpl<_$FocusAreaImpl>(this, _$identity);
}

abstract class _FocusArea implements FocusArea {
  const factory _FocusArea(
      {required final String areaName,
      required final FocusAreaStatus status,
      required final int exerciseCount,
      required final int sessionCount,
      required final String recommendation}) = _$FocusAreaImpl;

  /// Area name (e.g., "Chest & Triceps", "Back & Biceps")
  @override
  String get areaName;

  /// Status: well_trained, undertrained, overtrained
  @override
  FocusAreaStatus get status;

  /// Number of exercises this week
  @override
  int get exerciseCount;

  /// Number of sessions this week
  @override
  int get sessionCount;

  /// Recommendation message
  @override
  String get recommendation;

  /// Create a copy of FocusArea
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$FocusAreaImplCopyWith<_$FocusAreaImpl> get copyWith =>
      throw _privateConstructorUsedError;
}
