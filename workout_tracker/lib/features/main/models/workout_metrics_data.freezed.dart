// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'workout_metrics_data.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

T _$identity<T>(T value) => value;

final _privateConstructorUsedError = UnsupportedError(
    'It seems like you constructed your class using `MyClass._()`. This constructor is only meant to be used by freezed and you are not supposed to need it nor use it.\nPlease check the documentation here for more information: https://github.com/rrousselGit/freezed#adding-getters-and-methods-to-our-models');

/// @nodoc
mixin _$WorkoutMetricsData {
  /// Count of completed workouts in time range
  int get totalWorkouts => throw _privateConstructorUsedError;

  /// Sum of (weight × reps) from strength/bodyweight sets only (kg or lbs)
  double get totalVolume => throw _privateConstructorUsedError;

  /// Sum of all exercise durations across all categories
  Duration get totalDuration => throw _privateConstructorUsedError;

  /// Tracked calories (cardio) + estimated calories (strength)
  int get caloriesBurned => throw _privateConstructorUsedError;

  /// Number of consecutive days with at least 1 workout
  int get currentStreak => throw _privateConstructorUsedError;

  /// Historical maximum streak (all-time)
  int get longestStreak => throw _privateConstructorUsedError;

  /// Number of PRs achieved in time range
  int get personalRecordsCount => throw _privateConstructorUsedError;

  /// Average workouts per week
  double get workoutFrequency => throw _privateConstructorUsedError;

  /// Muscle group with highest set count
  String get mostTrainedMuscleGroup => throw _privateConstructorUsedError;

  /// Count of unique exercises performed
  int get totalExercises => throw _privateConstructorUsedError;

  /// Timestamp of most recent completed workout
  DateTime? get lastWorkoutDate => throw _privateConstructorUsedError;

  /// Selected time range for metrics
  MetricTimeRange get timeRange => throw _privateConstructorUsedError;

  /// Create a copy of WorkoutMetricsData
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  $WorkoutMetricsDataCopyWith<WorkoutMetricsData> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $WorkoutMetricsDataCopyWith<$Res> {
  factory $WorkoutMetricsDataCopyWith(
          WorkoutMetricsData value, $Res Function(WorkoutMetricsData) then) =
      _$WorkoutMetricsDataCopyWithImpl<$Res, WorkoutMetricsData>;
  @useResult
  $Res call(
      {int totalWorkouts,
      double totalVolume,
      Duration totalDuration,
      int caloriesBurned,
      int currentStreak,
      int longestStreak,
      int personalRecordsCount,
      double workoutFrequency,
      String mostTrainedMuscleGroup,
      int totalExercises,
      DateTime? lastWorkoutDate,
      MetricTimeRange timeRange});
}

/// @nodoc
class _$WorkoutMetricsDataCopyWithImpl<$Res, $Val extends WorkoutMetricsData>
    implements $WorkoutMetricsDataCopyWith<$Res> {
  _$WorkoutMetricsDataCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  /// Create a copy of WorkoutMetricsData
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? totalWorkouts = null,
    Object? totalVolume = null,
    Object? totalDuration = null,
    Object? caloriesBurned = null,
    Object? currentStreak = null,
    Object? longestStreak = null,
    Object? personalRecordsCount = null,
    Object? workoutFrequency = null,
    Object? mostTrainedMuscleGroup = null,
    Object? totalExercises = null,
    Object? lastWorkoutDate = freezed,
    Object? timeRange = null,
  }) {
    return _then(_value.copyWith(
      totalWorkouts: null == totalWorkouts
          ? _value.totalWorkouts
          : totalWorkouts // ignore: cast_nullable_to_non_nullable
              as int,
      totalVolume: null == totalVolume
          ? _value.totalVolume
          : totalVolume // ignore: cast_nullable_to_non_nullable
              as double,
      totalDuration: null == totalDuration
          ? _value.totalDuration
          : totalDuration // ignore: cast_nullable_to_non_nullable
              as Duration,
      caloriesBurned: null == caloriesBurned
          ? _value.caloriesBurned
          : caloriesBurned // ignore: cast_nullable_to_non_nullable
              as int,
      currentStreak: null == currentStreak
          ? _value.currentStreak
          : currentStreak // ignore: cast_nullable_to_non_nullable
              as int,
      longestStreak: null == longestStreak
          ? _value.longestStreak
          : longestStreak // ignore: cast_nullable_to_non_nullable
              as int,
      personalRecordsCount: null == personalRecordsCount
          ? _value.personalRecordsCount
          : personalRecordsCount // ignore: cast_nullable_to_non_nullable
              as int,
      workoutFrequency: null == workoutFrequency
          ? _value.workoutFrequency
          : workoutFrequency // ignore: cast_nullable_to_non_nullable
              as double,
      mostTrainedMuscleGroup: null == mostTrainedMuscleGroup
          ? _value.mostTrainedMuscleGroup
          : mostTrainedMuscleGroup // ignore: cast_nullable_to_non_nullable
              as String,
      totalExercises: null == totalExercises
          ? _value.totalExercises
          : totalExercises // ignore: cast_nullable_to_non_nullable
              as int,
      lastWorkoutDate: freezed == lastWorkoutDate
          ? _value.lastWorkoutDate
          : lastWorkoutDate // ignore: cast_nullable_to_non_nullable
              as DateTime?,
      timeRange: null == timeRange
          ? _value.timeRange
          : timeRange // ignore: cast_nullable_to_non_nullable
              as MetricTimeRange,
    ) as $Val);
  }
}

/// @nodoc
abstract class _$$WorkoutMetricsDataImplCopyWith<$Res>
    implements $WorkoutMetricsDataCopyWith<$Res> {
  factory _$$WorkoutMetricsDataImplCopyWith(_$WorkoutMetricsDataImpl value,
          $Res Function(_$WorkoutMetricsDataImpl) then) =
      __$$WorkoutMetricsDataImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call(
      {int totalWorkouts,
      double totalVolume,
      Duration totalDuration,
      int caloriesBurned,
      int currentStreak,
      int longestStreak,
      int personalRecordsCount,
      double workoutFrequency,
      String mostTrainedMuscleGroup,
      int totalExercises,
      DateTime? lastWorkoutDate,
      MetricTimeRange timeRange});
}

/// @nodoc
class __$$WorkoutMetricsDataImplCopyWithImpl<$Res>
    extends _$WorkoutMetricsDataCopyWithImpl<$Res, _$WorkoutMetricsDataImpl>
    implements _$$WorkoutMetricsDataImplCopyWith<$Res> {
  __$$WorkoutMetricsDataImplCopyWithImpl(_$WorkoutMetricsDataImpl _value,
      $Res Function(_$WorkoutMetricsDataImpl) _then)
      : super(_value, _then);

  /// Create a copy of WorkoutMetricsData
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? totalWorkouts = null,
    Object? totalVolume = null,
    Object? totalDuration = null,
    Object? caloriesBurned = null,
    Object? currentStreak = null,
    Object? longestStreak = null,
    Object? personalRecordsCount = null,
    Object? workoutFrequency = null,
    Object? mostTrainedMuscleGroup = null,
    Object? totalExercises = null,
    Object? lastWorkoutDate = freezed,
    Object? timeRange = null,
  }) {
    return _then(_$WorkoutMetricsDataImpl(
      totalWorkouts: null == totalWorkouts
          ? _value.totalWorkouts
          : totalWorkouts // ignore: cast_nullable_to_non_nullable
              as int,
      totalVolume: null == totalVolume
          ? _value.totalVolume
          : totalVolume // ignore: cast_nullable_to_non_nullable
              as double,
      totalDuration: null == totalDuration
          ? _value.totalDuration
          : totalDuration // ignore: cast_nullable_to_non_nullable
              as Duration,
      caloriesBurned: null == caloriesBurned
          ? _value.caloriesBurned
          : caloriesBurned // ignore: cast_nullable_to_non_nullable
              as int,
      currentStreak: null == currentStreak
          ? _value.currentStreak
          : currentStreak // ignore: cast_nullable_to_non_nullable
              as int,
      longestStreak: null == longestStreak
          ? _value.longestStreak
          : longestStreak // ignore: cast_nullable_to_non_nullable
              as int,
      personalRecordsCount: null == personalRecordsCount
          ? _value.personalRecordsCount
          : personalRecordsCount // ignore: cast_nullable_to_non_nullable
              as int,
      workoutFrequency: null == workoutFrequency
          ? _value.workoutFrequency
          : workoutFrequency // ignore: cast_nullable_to_non_nullable
              as double,
      mostTrainedMuscleGroup: null == mostTrainedMuscleGroup
          ? _value.mostTrainedMuscleGroup
          : mostTrainedMuscleGroup // ignore: cast_nullable_to_non_nullable
              as String,
      totalExercises: null == totalExercises
          ? _value.totalExercises
          : totalExercises // ignore: cast_nullable_to_non_nullable
              as int,
      lastWorkoutDate: freezed == lastWorkoutDate
          ? _value.lastWorkoutDate
          : lastWorkoutDate // ignore: cast_nullable_to_non_nullable
              as DateTime?,
      timeRange: null == timeRange
          ? _value.timeRange
          : timeRange // ignore: cast_nullable_to_non_nullable
              as MetricTimeRange,
    ));
  }
}

/// @nodoc

class _$WorkoutMetricsDataImpl extends _WorkoutMetricsData {
  const _$WorkoutMetricsDataImpl(
      {required this.totalWorkouts,
      required this.totalVolume,
      required this.totalDuration,
      required this.caloriesBurned,
      required this.currentStreak,
      required this.longestStreak,
      required this.personalRecordsCount,
      required this.workoutFrequency,
      required this.mostTrainedMuscleGroup,
      required this.totalExercises,
      required this.lastWorkoutDate,
      required this.timeRange})
      : super._();

  /// Count of completed workouts in time range
  @override
  final int totalWorkouts;

  /// Sum of (weight × reps) from strength/bodyweight sets only (kg or lbs)
  @override
  final double totalVolume;

  /// Sum of all exercise durations across all categories
  @override
  final Duration totalDuration;

  /// Tracked calories (cardio) + estimated calories (strength)
  @override
  final int caloriesBurned;

  /// Number of consecutive days with at least 1 workout
  @override
  final int currentStreak;

  /// Historical maximum streak (all-time)
  @override
  final int longestStreak;

  /// Number of PRs achieved in time range
  @override
  final int personalRecordsCount;

  /// Average workouts per week
  @override
  final double workoutFrequency;

  /// Muscle group with highest set count
  @override
  final String mostTrainedMuscleGroup;

  /// Count of unique exercises performed
  @override
  final int totalExercises;

  /// Timestamp of most recent completed workout
  @override
  final DateTime? lastWorkoutDate;

  /// Selected time range for metrics
  @override
  final MetricTimeRange timeRange;

  @override
  String toString() {
    return 'WorkoutMetricsData(totalWorkouts: $totalWorkouts, totalVolume: $totalVolume, totalDuration: $totalDuration, caloriesBurned: $caloriesBurned, currentStreak: $currentStreak, longestStreak: $longestStreak, personalRecordsCount: $personalRecordsCount, workoutFrequency: $workoutFrequency, mostTrainedMuscleGroup: $mostTrainedMuscleGroup, totalExercises: $totalExercises, lastWorkoutDate: $lastWorkoutDate, timeRange: $timeRange)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$WorkoutMetricsDataImpl &&
            (identical(other.totalWorkouts, totalWorkouts) ||
                other.totalWorkouts == totalWorkouts) &&
            (identical(other.totalVolume, totalVolume) ||
                other.totalVolume == totalVolume) &&
            (identical(other.totalDuration, totalDuration) ||
                other.totalDuration == totalDuration) &&
            (identical(other.caloriesBurned, caloriesBurned) ||
                other.caloriesBurned == caloriesBurned) &&
            (identical(other.currentStreak, currentStreak) ||
                other.currentStreak == currentStreak) &&
            (identical(other.longestStreak, longestStreak) ||
                other.longestStreak == longestStreak) &&
            (identical(other.personalRecordsCount, personalRecordsCount) ||
                other.personalRecordsCount == personalRecordsCount) &&
            (identical(other.workoutFrequency, workoutFrequency) ||
                other.workoutFrequency == workoutFrequency) &&
            (identical(other.mostTrainedMuscleGroup, mostTrainedMuscleGroup) ||
                other.mostTrainedMuscleGroup == mostTrainedMuscleGroup) &&
            (identical(other.totalExercises, totalExercises) ||
                other.totalExercises == totalExercises) &&
            (identical(other.lastWorkoutDate, lastWorkoutDate) ||
                other.lastWorkoutDate == lastWorkoutDate) &&
            (identical(other.timeRange, timeRange) ||
                other.timeRange == timeRange));
  }

  @override
  int get hashCode => Object.hash(
      runtimeType,
      totalWorkouts,
      totalVolume,
      totalDuration,
      caloriesBurned,
      currentStreak,
      longestStreak,
      personalRecordsCount,
      workoutFrequency,
      mostTrainedMuscleGroup,
      totalExercises,
      lastWorkoutDate,
      timeRange);

  /// Create a copy of WorkoutMetricsData
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$WorkoutMetricsDataImplCopyWith<_$WorkoutMetricsDataImpl> get copyWith =>
      __$$WorkoutMetricsDataImplCopyWithImpl<_$WorkoutMetricsDataImpl>(
          this, _$identity);
}

abstract class _WorkoutMetricsData extends WorkoutMetricsData {
  const factory _WorkoutMetricsData(
      {required final int totalWorkouts,
      required final double totalVolume,
      required final Duration totalDuration,
      required final int caloriesBurned,
      required final int currentStreak,
      required final int longestStreak,
      required final int personalRecordsCount,
      required final double workoutFrequency,
      required final String mostTrainedMuscleGroup,
      required final int totalExercises,
      required final DateTime? lastWorkoutDate,
      required final MetricTimeRange timeRange}) = _$WorkoutMetricsDataImpl;
  const _WorkoutMetricsData._() : super._();

  /// Count of completed workouts in time range
  @override
  int get totalWorkouts;

  /// Sum of (weight × reps) from strength/bodyweight sets only (kg or lbs)
  @override
  double get totalVolume;

  /// Sum of all exercise durations across all categories
  @override
  Duration get totalDuration;

  /// Tracked calories (cardio) + estimated calories (strength)
  @override
  int get caloriesBurned;

  /// Number of consecutive days with at least 1 workout
  @override
  int get currentStreak;

  /// Historical maximum streak (all-time)
  @override
  int get longestStreak;

  /// Number of PRs achieved in time range
  @override
  int get personalRecordsCount;

  /// Average workouts per week
  @override
  double get workoutFrequency;

  /// Muscle group with highest set count
  @override
  String get mostTrainedMuscleGroup;

  /// Count of unique exercises performed
  @override
  int get totalExercises;

  /// Timestamp of most recent completed workout
  @override
  DateTime? get lastWorkoutDate;

  /// Selected time range for metrics
  @override
  MetricTimeRange get timeRange;

  /// Create a copy of WorkoutMetricsData
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$WorkoutMetricsDataImplCopyWith<_$WorkoutMetricsDataImpl> get copyWith =>
      throw _privateConstructorUsedError;
}
