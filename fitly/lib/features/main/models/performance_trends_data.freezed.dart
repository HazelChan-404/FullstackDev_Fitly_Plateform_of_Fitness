// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'performance_trends_data.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

T _$identity<T>(T value) => value;

final _privateConstructorUsedError = UnsupportedError(
    'It seems like you constructed your class using `MyClass._()`. This constructor is only meant to be used by freezed and you are not supposed to need it nor use it.\nPlease check the documentation here for more information: https://github.com/rrousselGit/freezed#adding-getters-and-methods-to-our-models');

/// @nodoc
mixin _$PerformanceTrendsData {
  /// Number of workouts per time period (week/month)
  int get activityFrequency => throw _privateConstructorUsedError;

  /// Consistency score based on workout regularity (0-100%)
  double get consistencyScore => throw _privateConstructorUsedError;

  /// Overall progress trend (up/down/stable)
  ProgressTrend get overallProgressTrend => throw _privateConstructorUsedError;

  /// Time range for the data (week/month)
  MetricTimeRange get timeRange => throw _privateConstructorUsedError;

  /// Create a copy of PerformanceTrendsData
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  $PerformanceTrendsDataCopyWith<PerformanceTrendsData> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $PerformanceTrendsDataCopyWith<$Res> {
  factory $PerformanceTrendsDataCopyWith(PerformanceTrendsData value,
          $Res Function(PerformanceTrendsData) then) =
      _$PerformanceTrendsDataCopyWithImpl<$Res, PerformanceTrendsData>;
  @useResult
  $Res call(
      {int activityFrequency,
      double consistencyScore,
      ProgressTrend overallProgressTrend,
      MetricTimeRange timeRange});
}

/// @nodoc
class _$PerformanceTrendsDataCopyWithImpl<$Res,
        $Val extends PerformanceTrendsData>
    implements $PerformanceTrendsDataCopyWith<$Res> {
  _$PerformanceTrendsDataCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  /// Create a copy of PerformanceTrendsData
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? activityFrequency = null,
    Object? consistencyScore = null,
    Object? overallProgressTrend = null,
    Object? timeRange = null,
  }) {
    return _then(_value.copyWith(
      activityFrequency: null == activityFrequency
          ? _value.activityFrequency
          : activityFrequency // ignore: cast_nullable_to_non_nullable
              as int,
      consistencyScore: null == consistencyScore
          ? _value.consistencyScore
          : consistencyScore // ignore: cast_nullable_to_non_nullable
              as double,
      overallProgressTrend: null == overallProgressTrend
          ? _value.overallProgressTrend
          : overallProgressTrend // ignore: cast_nullable_to_non_nullable
              as ProgressTrend,
      timeRange: null == timeRange
          ? _value.timeRange
          : timeRange // ignore: cast_nullable_to_non_nullable
              as MetricTimeRange,
    ) as $Val);
  }
}

/// @nodoc
abstract class _$$PerformanceTrendsDataImplCopyWith<$Res>
    implements $PerformanceTrendsDataCopyWith<$Res> {
  factory _$$PerformanceTrendsDataImplCopyWith(
          _$PerformanceTrendsDataImpl value,
          $Res Function(_$PerformanceTrendsDataImpl) then) =
      __$$PerformanceTrendsDataImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call(
      {int activityFrequency,
      double consistencyScore,
      ProgressTrend overallProgressTrend,
      MetricTimeRange timeRange});
}

/// @nodoc
class __$$PerformanceTrendsDataImplCopyWithImpl<$Res>
    extends _$PerformanceTrendsDataCopyWithImpl<$Res,
        _$PerformanceTrendsDataImpl>
    implements _$$PerformanceTrendsDataImplCopyWith<$Res> {
  __$$PerformanceTrendsDataImplCopyWithImpl(_$PerformanceTrendsDataImpl _value,
      $Res Function(_$PerformanceTrendsDataImpl) _then)
      : super(_value, _then);

  /// Create a copy of PerformanceTrendsData
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? activityFrequency = null,
    Object? consistencyScore = null,
    Object? overallProgressTrend = null,
    Object? timeRange = null,
  }) {
    return _then(_$PerformanceTrendsDataImpl(
      activityFrequency: null == activityFrequency
          ? _value.activityFrequency
          : activityFrequency // ignore: cast_nullable_to_non_nullable
              as int,
      consistencyScore: null == consistencyScore
          ? _value.consistencyScore
          : consistencyScore // ignore: cast_nullable_to_non_nullable
              as double,
      overallProgressTrend: null == overallProgressTrend
          ? _value.overallProgressTrend
          : overallProgressTrend // ignore: cast_nullable_to_non_nullable
              as ProgressTrend,
      timeRange: null == timeRange
          ? _value.timeRange
          : timeRange // ignore: cast_nullable_to_non_nullable
              as MetricTimeRange,
    ));
  }
}

/// @nodoc

class _$PerformanceTrendsDataImpl implements _PerformanceTrendsData {
  const _$PerformanceTrendsDataImpl(
      {required this.activityFrequency,
      required this.consistencyScore,
      required this.overallProgressTrend,
      required this.timeRange});

  /// Number of workouts per time period (week/month)
  @override
  final int activityFrequency;

  /// Consistency score based on workout regularity (0-100%)
  @override
  final double consistencyScore;

  /// Overall progress trend (up/down/stable)
  @override
  final ProgressTrend overallProgressTrend;

  /// Time range for the data (week/month)
  @override
  final MetricTimeRange timeRange;

  @override
  String toString() {
    return 'PerformanceTrendsData(activityFrequency: $activityFrequency, consistencyScore: $consistencyScore, overallProgressTrend: $overallProgressTrend, timeRange: $timeRange)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$PerformanceTrendsDataImpl &&
            (identical(other.activityFrequency, activityFrequency) ||
                other.activityFrequency == activityFrequency) &&
            (identical(other.consistencyScore, consistencyScore) ||
                other.consistencyScore == consistencyScore) &&
            (identical(other.overallProgressTrend, overallProgressTrend) ||
                other.overallProgressTrend == overallProgressTrend) &&
            (identical(other.timeRange, timeRange) ||
                other.timeRange == timeRange));
  }

  @override
  int get hashCode => Object.hash(runtimeType, activityFrequency,
      consistencyScore, overallProgressTrend, timeRange);

  /// Create a copy of PerformanceTrendsData
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$PerformanceTrendsDataImplCopyWith<_$PerformanceTrendsDataImpl>
      get copyWith => __$$PerformanceTrendsDataImplCopyWithImpl<
          _$PerformanceTrendsDataImpl>(this, _$identity);
}

abstract class _PerformanceTrendsData implements PerformanceTrendsData {
  const factory _PerformanceTrendsData(
      {required final int activityFrequency,
      required final double consistencyScore,
      required final ProgressTrend overallProgressTrend,
      required final MetricTimeRange timeRange}) = _$PerformanceTrendsDataImpl;

  /// Number of workouts per time period (week/month)
  @override
  int get activityFrequency;

  /// Consistency score based on workout regularity (0-100%)
  @override
  double get consistencyScore;

  /// Overall progress trend (up/down/stable)
  @override
  ProgressTrend get overallProgressTrend;

  /// Time range for the data (week/month)
  @override
  MetricTimeRange get timeRange;

  /// Create a copy of PerformanceTrendsData
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$PerformanceTrendsDataImplCopyWith<_$PerformanceTrendsDataImpl>
      get copyWith => throw _privateConstructorUsedError;
}
