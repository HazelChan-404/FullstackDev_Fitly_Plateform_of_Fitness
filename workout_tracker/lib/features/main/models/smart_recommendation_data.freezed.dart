// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'smart_recommendation_data.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

T _$identity<T>(T value) => value;

final _privateConstructorUsedError = UnsupportedError(
    'It seems like you constructed your class using `MyClass._()`. This constructor is only meant to be used by freezed and you are not supposed to need it nor use it.\nPlease check the documentation here for more information: https://github.com/rrousselGit/freezed#adding-getters-and-methods-to-our-models');

/// @nodoc
mixin _$SmartRecommendationData {
  /// List of active recommendations
  List<Recommendation> get recommendations =>
      throw _privateConstructorUsedError;

  /// Create a copy of SmartRecommendationData
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  $SmartRecommendationDataCopyWith<SmartRecommendationData> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $SmartRecommendationDataCopyWith<$Res> {
  factory $SmartRecommendationDataCopyWith(SmartRecommendationData value,
          $Res Function(SmartRecommendationData) then) =
      _$SmartRecommendationDataCopyWithImpl<$Res, SmartRecommendationData>;
  @useResult
  $Res call({List<Recommendation> recommendations});
}

/// @nodoc
class _$SmartRecommendationDataCopyWithImpl<$Res,
        $Val extends SmartRecommendationData>
    implements $SmartRecommendationDataCopyWith<$Res> {
  _$SmartRecommendationDataCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  /// Create a copy of SmartRecommendationData
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? recommendations = null,
  }) {
    return _then(_value.copyWith(
      recommendations: null == recommendations
          ? _value.recommendations
          : recommendations // ignore: cast_nullable_to_non_nullable
              as List<Recommendation>,
    ) as $Val);
  }
}

/// @nodoc
abstract class _$$SmartRecommendationDataImplCopyWith<$Res>
    implements $SmartRecommendationDataCopyWith<$Res> {
  factory _$$SmartRecommendationDataImplCopyWith(
          _$SmartRecommendationDataImpl value,
          $Res Function(_$SmartRecommendationDataImpl) then) =
      __$$SmartRecommendationDataImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call({List<Recommendation> recommendations});
}

/// @nodoc
class __$$SmartRecommendationDataImplCopyWithImpl<$Res>
    extends _$SmartRecommendationDataCopyWithImpl<$Res,
        _$SmartRecommendationDataImpl>
    implements _$$SmartRecommendationDataImplCopyWith<$Res> {
  __$$SmartRecommendationDataImplCopyWithImpl(
      _$SmartRecommendationDataImpl _value,
      $Res Function(_$SmartRecommendationDataImpl) _then)
      : super(_value, _then);

  /// Create a copy of SmartRecommendationData
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? recommendations = null,
  }) {
    return _then(_$SmartRecommendationDataImpl(
      recommendations: null == recommendations
          ? _value._recommendations
          : recommendations // ignore: cast_nullable_to_non_nullable
              as List<Recommendation>,
    ));
  }
}

/// @nodoc

class _$SmartRecommendationDataImpl implements _SmartRecommendationData {
  const _$SmartRecommendationDataImpl(
      {required final List<Recommendation> recommendations})
      : _recommendations = recommendations;

  /// List of active recommendations
  final List<Recommendation> _recommendations;

  /// List of active recommendations
  @override
  List<Recommendation> get recommendations {
    if (_recommendations is EqualUnmodifiableListView) return _recommendations;
    // ignore: implicit_dynamic_type
    return EqualUnmodifiableListView(_recommendations);
  }

  @override
  String toString() {
    return 'SmartRecommendationData(recommendations: $recommendations)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$SmartRecommendationDataImpl &&
            const DeepCollectionEquality()
                .equals(other._recommendations, _recommendations));
  }

  @override
  int get hashCode => Object.hash(
      runtimeType, const DeepCollectionEquality().hash(_recommendations));

  /// Create a copy of SmartRecommendationData
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$SmartRecommendationDataImplCopyWith<_$SmartRecommendationDataImpl>
      get copyWith => __$$SmartRecommendationDataImplCopyWithImpl<
          _$SmartRecommendationDataImpl>(this, _$identity);
}

abstract class _SmartRecommendationData implements SmartRecommendationData {
  const factory _SmartRecommendationData(
          {required final List<Recommendation> recommendations}) =
      _$SmartRecommendationDataImpl;

  /// List of active recommendations
  @override
  List<Recommendation> get recommendations;

  /// Create a copy of SmartRecommendationData
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$SmartRecommendationDataImplCopyWith<_$SmartRecommendationDataImpl>
      get copyWith => throw _privateConstructorUsedError;
}

/// @nodoc
mixin _$Recommendation {
  /// Recommendation type
  RecommendationType get type => throw _privateConstructorUsedError;

  /// Title of the recommendation
  String get title => throw _privateConstructorUsedError;

  /// Detailed message
  String get message => throw _privateConstructorUsedError;

  /// Primary action label
  String get primaryAction => throw _privateConstructorUsedError;

  /// Secondary action label (optional)
  String? get secondaryAction => throw _privateConstructorUsedError;

  /// Icon for the recommendation
  String get icon => throw _privateConstructorUsedError;

  /// Priority (1-5, where 1 is highest)
  int get priority => throw _privateConstructorUsedError;

  /// Create a copy of Recommendation
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  $RecommendationCopyWith<Recommendation> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $RecommendationCopyWith<$Res> {
  factory $RecommendationCopyWith(
          Recommendation value, $Res Function(Recommendation) then) =
      _$RecommendationCopyWithImpl<$Res, Recommendation>;
  @useResult
  $Res call(
      {RecommendationType type,
      String title,
      String message,
      String primaryAction,
      String? secondaryAction,
      String icon,
      int priority});
}

/// @nodoc
class _$RecommendationCopyWithImpl<$Res, $Val extends Recommendation>
    implements $RecommendationCopyWith<$Res> {
  _$RecommendationCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  /// Create a copy of Recommendation
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? type = null,
    Object? title = null,
    Object? message = null,
    Object? primaryAction = null,
    Object? secondaryAction = freezed,
    Object? icon = null,
    Object? priority = null,
  }) {
    return _then(_value.copyWith(
      type: null == type
          ? _value.type
          : type // ignore: cast_nullable_to_non_nullable
              as RecommendationType,
      title: null == title
          ? _value.title
          : title // ignore: cast_nullable_to_non_nullable
              as String,
      message: null == message
          ? _value.message
          : message // ignore: cast_nullable_to_non_nullable
              as String,
      primaryAction: null == primaryAction
          ? _value.primaryAction
          : primaryAction // ignore: cast_nullable_to_non_nullable
              as String,
      secondaryAction: freezed == secondaryAction
          ? _value.secondaryAction
          : secondaryAction // ignore: cast_nullable_to_non_nullable
              as String?,
      icon: null == icon
          ? _value.icon
          : icon // ignore: cast_nullable_to_non_nullable
              as String,
      priority: null == priority
          ? _value.priority
          : priority // ignore: cast_nullable_to_non_nullable
              as int,
    ) as $Val);
  }
}

/// @nodoc
abstract class _$$RecommendationImplCopyWith<$Res>
    implements $RecommendationCopyWith<$Res> {
  factory _$$RecommendationImplCopyWith(_$RecommendationImpl value,
          $Res Function(_$RecommendationImpl) then) =
      __$$RecommendationImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call(
      {RecommendationType type,
      String title,
      String message,
      String primaryAction,
      String? secondaryAction,
      String icon,
      int priority});
}

/// @nodoc
class __$$RecommendationImplCopyWithImpl<$Res>
    extends _$RecommendationCopyWithImpl<$Res, _$RecommendationImpl>
    implements _$$RecommendationImplCopyWith<$Res> {
  __$$RecommendationImplCopyWithImpl(
      _$RecommendationImpl _value, $Res Function(_$RecommendationImpl) _then)
      : super(_value, _then);

  /// Create a copy of Recommendation
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? type = null,
    Object? title = null,
    Object? message = null,
    Object? primaryAction = null,
    Object? secondaryAction = freezed,
    Object? icon = null,
    Object? priority = null,
  }) {
    return _then(_$RecommendationImpl(
      type: null == type
          ? _value.type
          : type // ignore: cast_nullable_to_non_nullable
              as RecommendationType,
      title: null == title
          ? _value.title
          : title // ignore: cast_nullable_to_non_nullable
              as String,
      message: null == message
          ? _value.message
          : message // ignore: cast_nullable_to_non_nullable
              as String,
      primaryAction: null == primaryAction
          ? _value.primaryAction
          : primaryAction // ignore: cast_nullable_to_non_nullable
              as String,
      secondaryAction: freezed == secondaryAction
          ? _value.secondaryAction
          : secondaryAction // ignore: cast_nullable_to_non_nullable
              as String?,
      icon: null == icon
          ? _value.icon
          : icon // ignore: cast_nullable_to_non_nullable
              as String,
      priority: null == priority
          ? _value.priority
          : priority // ignore: cast_nullable_to_non_nullable
              as int,
    ));
  }
}

/// @nodoc

class _$RecommendationImpl implements _Recommendation {
  const _$RecommendationImpl(
      {required this.type,
      required this.title,
      required this.message,
      required this.primaryAction,
      this.secondaryAction,
      required this.icon,
      required this.priority});

  /// Recommendation type
  @override
  final RecommendationType type;

  /// Title of the recommendation
  @override
  final String title;

  /// Detailed message
  @override
  final String message;

  /// Primary action label
  @override
  final String primaryAction;

  /// Secondary action label (optional)
  @override
  final String? secondaryAction;

  /// Icon for the recommendation
  @override
  final String icon;

  /// Priority (1-5, where 1 is highest)
  @override
  final int priority;

  @override
  String toString() {
    return 'Recommendation(type: $type, title: $title, message: $message, primaryAction: $primaryAction, secondaryAction: $secondaryAction, icon: $icon, priority: $priority)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$RecommendationImpl &&
            (identical(other.type, type) || other.type == type) &&
            (identical(other.title, title) || other.title == title) &&
            (identical(other.message, message) || other.message == message) &&
            (identical(other.primaryAction, primaryAction) ||
                other.primaryAction == primaryAction) &&
            (identical(other.secondaryAction, secondaryAction) ||
                other.secondaryAction == secondaryAction) &&
            (identical(other.icon, icon) || other.icon == icon) &&
            (identical(other.priority, priority) ||
                other.priority == priority));
  }

  @override
  int get hashCode => Object.hash(runtimeType, type, title, message,
      primaryAction, secondaryAction, icon, priority);

  /// Create a copy of Recommendation
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$RecommendationImplCopyWith<_$RecommendationImpl> get copyWith =>
      __$$RecommendationImplCopyWithImpl<_$RecommendationImpl>(
          this, _$identity);
}

abstract class _Recommendation implements Recommendation {
  const factory _Recommendation(
      {required final RecommendationType type,
      required final String title,
      required final String message,
      required final String primaryAction,
      final String? secondaryAction,
      required final String icon,
      required final int priority}) = _$RecommendationImpl;

  /// Recommendation type
  @override
  RecommendationType get type;

  /// Title of the recommendation
  @override
  String get title;

  /// Detailed message
  @override
  String get message;

  /// Primary action label
  @override
  String get primaryAction;

  /// Secondary action label (optional)
  @override
  String? get secondaryAction;

  /// Icon for the recommendation
  @override
  String get icon;

  /// Priority (1-5, where 1 is highest)
  @override
  int get priority;

  /// Create a copy of Recommendation
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$RecommendationImplCopyWith<_$RecommendationImpl> get copyWith =>
      throw _privateConstructorUsedError;
}
