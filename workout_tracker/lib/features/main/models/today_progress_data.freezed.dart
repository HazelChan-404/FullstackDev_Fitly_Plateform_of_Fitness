// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'today_progress_data.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

T _$identity<T>(T value) => value;

final _privateConstructorUsedError = UnsupportedError(
    'It seems like you constructed your class using `MyClass._()`. This constructor is only meant to be used by freezed and you are not supposed to need it nor use it.\nPlease check the documentation here for more information: https://github.com/rrousselGit/freezed#adding-getters-and-methods-to-our-models');

/// @nodoc
mixin _$TodayProgressData {
  /// Number of workout sessions completed today
  int get sessionCount => throw _privateConstructorUsedError;

  /// Total duration of all workouts today
  Duration get totalDuration => throw _privateConstructorUsedError;

  /// Total calories burned across all workouts today
  int get totalCalories => throw _privateConstructorUsedError;

  /// Total number of exercises completed across all workouts today
  int get exerciseCount => throw _privateConstructorUsedError;

  /// Create a copy of TodayProgressData
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  $TodayProgressDataCopyWith<TodayProgressData> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $TodayProgressDataCopyWith<$Res> {
  factory $TodayProgressDataCopyWith(
          TodayProgressData value, $Res Function(TodayProgressData) then) =
      _$TodayProgressDataCopyWithImpl<$Res, TodayProgressData>;
  @useResult
  $Res call(
      {int sessionCount,
      Duration totalDuration,
      int totalCalories,
      int exerciseCount});
}

/// @nodoc
class _$TodayProgressDataCopyWithImpl<$Res, $Val extends TodayProgressData>
    implements $TodayProgressDataCopyWith<$Res> {
  _$TodayProgressDataCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  /// Create a copy of TodayProgressData
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? sessionCount = null,
    Object? totalDuration = null,
    Object? totalCalories = null,
    Object? exerciseCount = null,
  }) {
    return _then(_value.copyWith(
      sessionCount: null == sessionCount
          ? _value.sessionCount
          : sessionCount // ignore: cast_nullable_to_non_nullable
              as int,
      totalDuration: null == totalDuration
          ? _value.totalDuration
          : totalDuration // ignore: cast_nullable_to_non_nullable
              as Duration,
      totalCalories: null == totalCalories
          ? _value.totalCalories
          : totalCalories // ignore: cast_nullable_to_non_nullable
              as int,
      exerciseCount: null == exerciseCount
          ? _value.exerciseCount
          : exerciseCount // ignore: cast_nullable_to_non_nullable
              as int,
    ) as $Val);
  }
}

/// @nodoc
abstract class _$$TodayProgressDataImplCopyWith<$Res>
    implements $TodayProgressDataCopyWith<$Res> {
  factory _$$TodayProgressDataImplCopyWith(_$TodayProgressDataImpl value,
          $Res Function(_$TodayProgressDataImpl) then) =
      __$$TodayProgressDataImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call(
      {int sessionCount,
      Duration totalDuration,
      int totalCalories,
      int exerciseCount});
}

/// @nodoc
class __$$TodayProgressDataImplCopyWithImpl<$Res>
    extends _$TodayProgressDataCopyWithImpl<$Res, _$TodayProgressDataImpl>
    implements _$$TodayProgressDataImplCopyWith<$Res> {
  __$$TodayProgressDataImplCopyWithImpl(_$TodayProgressDataImpl _value,
      $Res Function(_$TodayProgressDataImpl) _then)
      : super(_value, _then);

  /// Create a copy of TodayProgressData
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? sessionCount = null,
    Object? totalDuration = null,
    Object? totalCalories = null,
    Object? exerciseCount = null,
  }) {
    return _then(_$TodayProgressDataImpl(
      sessionCount: null == sessionCount
          ? _value.sessionCount
          : sessionCount // ignore: cast_nullable_to_non_nullable
              as int,
      totalDuration: null == totalDuration
          ? _value.totalDuration
          : totalDuration // ignore: cast_nullable_to_non_nullable
              as Duration,
      totalCalories: null == totalCalories
          ? _value.totalCalories
          : totalCalories // ignore: cast_nullable_to_non_nullable
              as int,
      exerciseCount: null == exerciseCount
          ? _value.exerciseCount
          : exerciseCount // ignore: cast_nullable_to_non_nullable
              as int,
    ));
  }
}

/// @nodoc

class _$TodayProgressDataImpl implements _TodayProgressData {
  const _$TodayProgressDataImpl(
      {required this.sessionCount,
      required this.totalDuration,
      required this.totalCalories,
      required this.exerciseCount});

  /// Number of workout sessions completed today
  @override
  final int sessionCount;

  /// Total duration of all workouts today
  @override
  final Duration totalDuration;

  /// Total calories burned across all workouts today
  @override
  final int totalCalories;

  /// Total number of exercises completed across all workouts today
  @override
  final int exerciseCount;

  @override
  String toString() {
    return 'TodayProgressData(sessionCount: $sessionCount, totalDuration: $totalDuration, totalCalories: $totalCalories, exerciseCount: $exerciseCount)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$TodayProgressDataImpl &&
            (identical(other.sessionCount, sessionCount) ||
                other.sessionCount == sessionCount) &&
            (identical(other.totalDuration, totalDuration) ||
                other.totalDuration == totalDuration) &&
            (identical(other.totalCalories, totalCalories) ||
                other.totalCalories == totalCalories) &&
            (identical(other.exerciseCount, exerciseCount) ||
                other.exerciseCount == exerciseCount));
  }

  @override
  int get hashCode => Object.hash(
      runtimeType, sessionCount, totalDuration, totalCalories, exerciseCount);

  /// Create a copy of TodayProgressData
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$TodayProgressDataImplCopyWith<_$TodayProgressDataImpl> get copyWith =>
      __$$TodayProgressDataImplCopyWithImpl<_$TodayProgressDataImpl>(
          this, _$identity);
}

abstract class _TodayProgressData implements TodayProgressData {
  const factory _TodayProgressData(
      {required final int sessionCount,
      required final Duration totalDuration,
      required final int totalCalories,
      required final int exerciseCount}) = _$TodayProgressDataImpl;

  /// Number of workout sessions completed today
  @override
  int get sessionCount;

  /// Total duration of all workouts today
  @override
  Duration get totalDuration;

  /// Total calories burned across all workouts today
  @override
  int get totalCalories;

  /// Total number of exercises completed across all workouts today
  @override
  int get exerciseCount;

  /// Create a copy of TodayProgressData
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$TodayProgressDataImplCopyWith<_$TodayProgressDataImpl> get copyWith =>
      throw _privateConstructorUsedError;
}
