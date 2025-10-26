// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'cloud_backup_model.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

T _$identity<T>(T value) => value;

final _privateConstructorUsedError = UnsupportedError(
    'It seems like you constructed your class using `MyClass._()`. This constructor is only meant to be used by freezed and you are not supposed to need it nor use it.\nPlease check the documentation here for more information: https://github.com/rrousselGit/freezed#adding-getters-and-methods-to-our-models');

CloudBackupStatus _$CloudBackupStatusFromJson(Map<String, dynamic> json) {
  return _CloudBackupStatus.fromJson(json);
}

/// @nodoc
mixin _$CloudBackupStatus {
  bool get isEnabled => throw _privateConstructorUsedError;
  CloudBackupState get state => throw _privateConstructorUsedError;
  DateTime? get lastBackupTime => throw _privateConstructorUsedError;
  DateTime? get nextScheduledBackup => throw _privateConstructorUsedError;
  String? get errorMessage => throw _privateConstructorUsedError;
  int get totalBackups => throw _privateConstructorUsedError;
  int get successfulBackups => throw _privateConstructorUsedError;
  int get failedBackups => throw _privateConstructorUsedError;
  double get backupProgress => throw _privateConstructorUsedError;
  String? get currentOperation => throw _privateConstructorUsedError;

  /// Serializes this CloudBackupStatus to a JSON map.
  Map<String, dynamic> toJson() => throw _privateConstructorUsedError;

  /// Create a copy of CloudBackupStatus
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  $CloudBackupStatusCopyWith<CloudBackupStatus> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $CloudBackupStatusCopyWith<$Res> {
  factory $CloudBackupStatusCopyWith(
          CloudBackupStatus value, $Res Function(CloudBackupStatus) then) =
      _$CloudBackupStatusCopyWithImpl<$Res, CloudBackupStatus>;
  @useResult
  $Res call(
      {bool isEnabled,
      CloudBackupState state,
      DateTime? lastBackupTime,
      DateTime? nextScheduledBackup,
      String? errorMessage,
      int totalBackups,
      int successfulBackups,
      int failedBackups,
      double backupProgress,
      String? currentOperation});
}

/// @nodoc
class _$CloudBackupStatusCopyWithImpl<$Res, $Val extends CloudBackupStatus>
    implements $CloudBackupStatusCopyWith<$Res> {
  _$CloudBackupStatusCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  /// Create a copy of CloudBackupStatus
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? isEnabled = null,
    Object? state = null,
    Object? lastBackupTime = freezed,
    Object? nextScheduledBackup = freezed,
    Object? errorMessage = freezed,
    Object? totalBackups = null,
    Object? successfulBackups = null,
    Object? failedBackups = null,
    Object? backupProgress = null,
    Object? currentOperation = freezed,
  }) {
    return _then(_value.copyWith(
      isEnabled: null == isEnabled
          ? _value.isEnabled
          : isEnabled // ignore: cast_nullable_to_non_nullable
              as bool,
      state: null == state
          ? _value.state
          : state // ignore: cast_nullable_to_non_nullable
              as CloudBackupState,
      lastBackupTime: freezed == lastBackupTime
          ? _value.lastBackupTime
          : lastBackupTime // ignore: cast_nullable_to_non_nullable
              as DateTime?,
      nextScheduledBackup: freezed == nextScheduledBackup
          ? _value.nextScheduledBackup
          : nextScheduledBackup // ignore: cast_nullable_to_non_nullable
              as DateTime?,
      errorMessage: freezed == errorMessage
          ? _value.errorMessage
          : errorMessage // ignore: cast_nullable_to_non_nullable
              as String?,
      totalBackups: null == totalBackups
          ? _value.totalBackups
          : totalBackups // ignore: cast_nullable_to_non_nullable
              as int,
      successfulBackups: null == successfulBackups
          ? _value.successfulBackups
          : successfulBackups // ignore: cast_nullable_to_non_nullable
              as int,
      failedBackups: null == failedBackups
          ? _value.failedBackups
          : failedBackups // ignore: cast_nullable_to_non_nullable
              as int,
      backupProgress: null == backupProgress
          ? _value.backupProgress
          : backupProgress // ignore: cast_nullable_to_non_nullable
              as double,
      currentOperation: freezed == currentOperation
          ? _value.currentOperation
          : currentOperation // ignore: cast_nullable_to_non_nullable
              as String?,
    ) as $Val);
  }
}

/// @nodoc
abstract class _$$CloudBackupStatusImplCopyWith<$Res>
    implements $CloudBackupStatusCopyWith<$Res> {
  factory _$$CloudBackupStatusImplCopyWith(_$CloudBackupStatusImpl value,
          $Res Function(_$CloudBackupStatusImpl) then) =
      __$$CloudBackupStatusImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call(
      {bool isEnabled,
      CloudBackupState state,
      DateTime? lastBackupTime,
      DateTime? nextScheduledBackup,
      String? errorMessage,
      int totalBackups,
      int successfulBackups,
      int failedBackups,
      double backupProgress,
      String? currentOperation});
}

/// @nodoc
class __$$CloudBackupStatusImplCopyWithImpl<$Res>
    extends _$CloudBackupStatusCopyWithImpl<$Res, _$CloudBackupStatusImpl>
    implements _$$CloudBackupStatusImplCopyWith<$Res> {
  __$$CloudBackupStatusImplCopyWithImpl(_$CloudBackupStatusImpl _value,
      $Res Function(_$CloudBackupStatusImpl) _then)
      : super(_value, _then);

  /// Create a copy of CloudBackupStatus
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? isEnabled = null,
    Object? state = null,
    Object? lastBackupTime = freezed,
    Object? nextScheduledBackup = freezed,
    Object? errorMessage = freezed,
    Object? totalBackups = null,
    Object? successfulBackups = null,
    Object? failedBackups = null,
    Object? backupProgress = null,
    Object? currentOperation = freezed,
  }) {
    return _then(_$CloudBackupStatusImpl(
      isEnabled: null == isEnabled
          ? _value.isEnabled
          : isEnabled // ignore: cast_nullable_to_non_nullable
              as bool,
      state: null == state
          ? _value.state
          : state // ignore: cast_nullable_to_non_nullable
              as CloudBackupState,
      lastBackupTime: freezed == lastBackupTime
          ? _value.lastBackupTime
          : lastBackupTime // ignore: cast_nullable_to_non_nullable
              as DateTime?,
      nextScheduledBackup: freezed == nextScheduledBackup
          ? _value.nextScheduledBackup
          : nextScheduledBackup // ignore: cast_nullable_to_non_nullable
              as DateTime?,
      errorMessage: freezed == errorMessage
          ? _value.errorMessage
          : errorMessage // ignore: cast_nullable_to_non_nullable
              as String?,
      totalBackups: null == totalBackups
          ? _value.totalBackups
          : totalBackups // ignore: cast_nullable_to_non_nullable
              as int,
      successfulBackups: null == successfulBackups
          ? _value.successfulBackups
          : successfulBackups // ignore: cast_nullable_to_non_nullable
              as int,
      failedBackups: null == failedBackups
          ? _value.failedBackups
          : failedBackups // ignore: cast_nullable_to_non_nullable
              as int,
      backupProgress: null == backupProgress
          ? _value.backupProgress
          : backupProgress // ignore: cast_nullable_to_non_nullable
              as double,
      currentOperation: freezed == currentOperation
          ? _value.currentOperation
          : currentOperation // ignore: cast_nullable_to_non_nullable
              as String?,
    ));
  }
}

/// @nodoc
@JsonSerializable()
class _$CloudBackupStatusImpl extends _CloudBackupStatus {
  const _$CloudBackupStatusImpl(
      {required this.isEnabled,
      required this.state,
      this.lastBackupTime,
      this.nextScheduledBackup,
      this.errorMessage,
      this.totalBackups = 0,
      this.successfulBackups = 0,
      this.failedBackups = 0,
      this.backupProgress = 0.0,
      this.currentOperation})
      : super._();

  factory _$CloudBackupStatusImpl.fromJson(Map<String, dynamic> json) =>
      _$$CloudBackupStatusImplFromJson(json);

  @override
  final bool isEnabled;
  @override
  final CloudBackupState state;
  @override
  final DateTime? lastBackupTime;
  @override
  final DateTime? nextScheduledBackup;
  @override
  final String? errorMessage;
  @override
  @JsonKey()
  final int totalBackups;
  @override
  @JsonKey()
  final int successfulBackups;
  @override
  @JsonKey()
  final int failedBackups;
  @override
  @JsonKey()
  final double backupProgress;
  @override
  final String? currentOperation;

  @override
  String toString() {
    return 'CloudBackupStatus(isEnabled: $isEnabled, state: $state, lastBackupTime: $lastBackupTime, nextScheduledBackup: $nextScheduledBackup, errorMessage: $errorMessage, totalBackups: $totalBackups, successfulBackups: $successfulBackups, failedBackups: $failedBackups, backupProgress: $backupProgress, currentOperation: $currentOperation)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$CloudBackupStatusImpl &&
            (identical(other.isEnabled, isEnabled) ||
                other.isEnabled == isEnabled) &&
            (identical(other.state, state) || other.state == state) &&
            (identical(other.lastBackupTime, lastBackupTime) ||
                other.lastBackupTime == lastBackupTime) &&
            (identical(other.nextScheduledBackup, nextScheduledBackup) ||
                other.nextScheduledBackup == nextScheduledBackup) &&
            (identical(other.errorMessage, errorMessage) ||
                other.errorMessage == errorMessage) &&
            (identical(other.totalBackups, totalBackups) ||
                other.totalBackups == totalBackups) &&
            (identical(other.successfulBackups, successfulBackups) ||
                other.successfulBackups == successfulBackups) &&
            (identical(other.failedBackups, failedBackups) ||
                other.failedBackups == failedBackups) &&
            (identical(other.backupProgress, backupProgress) ||
                other.backupProgress == backupProgress) &&
            (identical(other.currentOperation, currentOperation) ||
                other.currentOperation == currentOperation));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode => Object.hash(
      runtimeType,
      isEnabled,
      state,
      lastBackupTime,
      nextScheduledBackup,
      errorMessage,
      totalBackups,
      successfulBackups,
      failedBackups,
      backupProgress,
      currentOperation);

  /// Create a copy of CloudBackupStatus
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$CloudBackupStatusImplCopyWith<_$CloudBackupStatusImpl> get copyWith =>
      __$$CloudBackupStatusImplCopyWithImpl<_$CloudBackupStatusImpl>(
          this, _$identity);

  @override
  Map<String, dynamic> toJson() {
    return _$$CloudBackupStatusImplToJson(
      this,
    );
  }
}

abstract class _CloudBackupStatus extends CloudBackupStatus {
  const factory _CloudBackupStatus(
      {required final bool isEnabled,
      required final CloudBackupState state,
      final DateTime? lastBackupTime,
      final DateTime? nextScheduledBackup,
      final String? errorMessage,
      final int totalBackups,
      final int successfulBackups,
      final int failedBackups,
      final double backupProgress,
      final String? currentOperation}) = _$CloudBackupStatusImpl;
  const _CloudBackupStatus._() : super._();

  factory _CloudBackupStatus.fromJson(Map<String, dynamic> json) =
      _$CloudBackupStatusImpl.fromJson;

  @override
  bool get isEnabled;
  @override
  CloudBackupState get state;
  @override
  DateTime? get lastBackupTime;
  @override
  DateTime? get nextScheduledBackup;
  @override
  String? get errorMessage;
  @override
  int get totalBackups;
  @override
  int get successfulBackups;
  @override
  int get failedBackups;
  @override
  double get backupProgress;
  @override
  String? get currentOperation;

  /// Create a copy of CloudBackupStatus
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$CloudBackupStatusImplCopyWith<_$CloudBackupStatusImpl> get copyWith =>
      throw _privateConstructorUsedError;
}

CloudBackupConfig _$CloudBackupConfigFromJson(Map<String, dynamic> json) {
  return _CloudBackupConfig.fromJson(json);
}

/// @nodoc
mixin _$CloudBackupConfig {
  bool get isEnabled => throw _privateConstructorUsedError;
  CloudBackupFrequency get frequency => throw _privateConstructorUsedError;
  bool get includeWorkouts => throw _privateConstructorUsedError;
  bool get includeExercises => throw _privateConstructorUsedError;
  bool get includeMeasurements => throw _privateConstructorUsedError;
  bool get includeUserProfile => throw _privateConstructorUsedError;
  bool get includeSensitiveData => throw _privateConstructorUsedError;
  bool get autoBackup => throw _privateConstructorUsedError;
  String? get customBackupPath => throw _privateConstructorUsedError;
  int get retentionDays => throw _privateConstructorUsedError;
  bool get compressBackups => throw _privateConstructorUsedError;
  bool get encryptBackups => throw _privateConstructorUsedError;

  /// Serializes this CloudBackupConfig to a JSON map.
  Map<String, dynamic> toJson() => throw _privateConstructorUsedError;

  /// Create a copy of CloudBackupConfig
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  $CloudBackupConfigCopyWith<CloudBackupConfig> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $CloudBackupConfigCopyWith<$Res> {
  factory $CloudBackupConfigCopyWith(
          CloudBackupConfig value, $Res Function(CloudBackupConfig) then) =
      _$CloudBackupConfigCopyWithImpl<$Res, CloudBackupConfig>;
  @useResult
  $Res call(
      {bool isEnabled,
      CloudBackupFrequency frequency,
      bool includeWorkouts,
      bool includeExercises,
      bool includeMeasurements,
      bool includeUserProfile,
      bool includeSensitiveData,
      bool autoBackup,
      String? customBackupPath,
      int retentionDays,
      bool compressBackups,
      bool encryptBackups});

  $CloudBackupFrequencyCopyWith<$Res> get frequency;
}

/// @nodoc
class _$CloudBackupConfigCopyWithImpl<$Res, $Val extends CloudBackupConfig>
    implements $CloudBackupConfigCopyWith<$Res> {
  _$CloudBackupConfigCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  /// Create a copy of CloudBackupConfig
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? isEnabled = null,
    Object? frequency = null,
    Object? includeWorkouts = null,
    Object? includeExercises = null,
    Object? includeMeasurements = null,
    Object? includeUserProfile = null,
    Object? includeSensitiveData = null,
    Object? autoBackup = null,
    Object? customBackupPath = freezed,
    Object? retentionDays = null,
    Object? compressBackups = null,
    Object? encryptBackups = null,
  }) {
    return _then(_value.copyWith(
      isEnabled: null == isEnabled
          ? _value.isEnabled
          : isEnabled // ignore: cast_nullable_to_non_nullable
              as bool,
      frequency: null == frequency
          ? _value.frequency
          : frequency // ignore: cast_nullable_to_non_nullable
              as CloudBackupFrequency,
      includeWorkouts: null == includeWorkouts
          ? _value.includeWorkouts
          : includeWorkouts // ignore: cast_nullable_to_non_nullable
              as bool,
      includeExercises: null == includeExercises
          ? _value.includeExercises
          : includeExercises // ignore: cast_nullable_to_non_nullable
              as bool,
      includeMeasurements: null == includeMeasurements
          ? _value.includeMeasurements
          : includeMeasurements // ignore: cast_nullable_to_non_nullable
              as bool,
      includeUserProfile: null == includeUserProfile
          ? _value.includeUserProfile
          : includeUserProfile // ignore: cast_nullable_to_non_nullable
              as bool,
      includeSensitiveData: null == includeSensitiveData
          ? _value.includeSensitiveData
          : includeSensitiveData // ignore: cast_nullable_to_non_nullable
              as bool,
      autoBackup: null == autoBackup
          ? _value.autoBackup
          : autoBackup // ignore: cast_nullable_to_non_nullable
              as bool,
      customBackupPath: freezed == customBackupPath
          ? _value.customBackupPath
          : customBackupPath // ignore: cast_nullable_to_non_nullable
              as String?,
      retentionDays: null == retentionDays
          ? _value.retentionDays
          : retentionDays // ignore: cast_nullable_to_non_nullable
              as int,
      compressBackups: null == compressBackups
          ? _value.compressBackups
          : compressBackups // ignore: cast_nullable_to_non_nullable
              as bool,
      encryptBackups: null == encryptBackups
          ? _value.encryptBackups
          : encryptBackups // ignore: cast_nullable_to_non_nullable
              as bool,
    ) as $Val);
  }

  /// Create a copy of CloudBackupConfig
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
  $CloudBackupFrequencyCopyWith<$Res> get frequency {
    return $CloudBackupFrequencyCopyWith<$Res>(_value.frequency, (value) {
      return _then(_value.copyWith(frequency: value) as $Val);
    });
  }
}

/// @nodoc
abstract class _$$CloudBackupConfigImplCopyWith<$Res>
    implements $CloudBackupConfigCopyWith<$Res> {
  factory _$$CloudBackupConfigImplCopyWith(_$CloudBackupConfigImpl value,
          $Res Function(_$CloudBackupConfigImpl) then) =
      __$$CloudBackupConfigImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call(
      {bool isEnabled,
      CloudBackupFrequency frequency,
      bool includeWorkouts,
      bool includeExercises,
      bool includeMeasurements,
      bool includeUserProfile,
      bool includeSensitiveData,
      bool autoBackup,
      String? customBackupPath,
      int retentionDays,
      bool compressBackups,
      bool encryptBackups});

  @override
  $CloudBackupFrequencyCopyWith<$Res> get frequency;
}

/// @nodoc
class __$$CloudBackupConfigImplCopyWithImpl<$Res>
    extends _$CloudBackupConfigCopyWithImpl<$Res, _$CloudBackupConfigImpl>
    implements _$$CloudBackupConfigImplCopyWith<$Res> {
  __$$CloudBackupConfigImplCopyWithImpl(_$CloudBackupConfigImpl _value,
      $Res Function(_$CloudBackupConfigImpl) _then)
      : super(_value, _then);

  /// Create a copy of CloudBackupConfig
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? isEnabled = null,
    Object? frequency = null,
    Object? includeWorkouts = null,
    Object? includeExercises = null,
    Object? includeMeasurements = null,
    Object? includeUserProfile = null,
    Object? includeSensitiveData = null,
    Object? autoBackup = null,
    Object? customBackupPath = freezed,
    Object? retentionDays = null,
    Object? compressBackups = null,
    Object? encryptBackups = null,
  }) {
    return _then(_$CloudBackupConfigImpl(
      isEnabled: null == isEnabled
          ? _value.isEnabled
          : isEnabled // ignore: cast_nullable_to_non_nullable
              as bool,
      frequency: null == frequency
          ? _value.frequency
          : frequency // ignore: cast_nullable_to_non_nullable
              as CloudBackupFrequency,
      includeWorkouts: null == includeWorkouts
          ? _value.includeWorkouts
          : includeWorkouts // ignore: cast_nullable_to_non_nullable
              as bool,
      includeExercises: null == includeExercises
          ? _value.includeExercises
          : includeExercises // ignore: cast_nullable_to_non_nullable
              as bool,
      includeMeasurements: null == includeMeasurements
          ? _value.includeMeasurements
          : includeMeasurements // ignore: cast_nullable_to_non_nullable
              as bool,
      includeUserProfile: null == includeUserProfile
          ? _value.includeUserProfile
          : includeUserProfile // ignore: cast_nullable_to_non_nullable
              as bool,
      includeSensitiveData: null == includeSensitiveData
          ? _value.includeSensitiveData
          : includeSensitiveData // ignore: cast_nullable_to_non_nullable
              as bool,
      autoBackup: null == autoBackup
          ? _value.autoBackup
          : autoBackup // ignore: cast_nullable_to_non_nullable
              as bool,
      customBackupPath: freezed == customBackupPath
          ? _value.customBackupPath
          : customBackupPath // ignore: cast_nullable_to_non_nullable
              as String?,
      retentionDays: null == retentionDays
          ? _value.retentionDays
          : retentionDays // ignore: cast_nullable_to_non_nullable
              as int,
      compressBackups: null == compressBackups
          ? _value.compressBackups
          : compressBackups // ignore: cast_nullable_to_non_nullable
              as bool,
      encryptBackups: null == encryptBackups
          ? _value.encryptBackups
          : encryptBackups // ignore: cast_nullable_to_non_nullable
              as bool,
    ));
  }
}

/// @nodoc
@JsonSerializable()
class _$CloudBackupConfigImpl extends _CloudBackupConfig {
  const _$CloudBackupConfigImpl(
      {required this.isEnabled,
      required this.frequency,
      this.includeWorkouts = true,
      this.includeExercises = true,
      this.includeMeasurements = true,
      this.includeUserProfile = true,
      this.includeSensitiveData = false,
      this.autoBackup = true,
      this.customBackupPath,
      this.retentionDays = 30,
      this.compressBackups = true,
      this.encryptBackups = true})
      : super._();

  factory _$CloudBackupConfigImpl.fromJson(Map<String, dynamic> json) =>
      _$$CloudBackupConfigImplFromJson(json);

  @override
  final bool isEnabled;
  @override
  final CloudBackupFrequency frequency;
  @override
  @JsonKey()
  final bool includeWorkouts;
  @override
  @JsonKey()
  final bool includeExercises;
  @override
  @JsonKey()
  final bool includeMeasurements;
  @override
  @JsonKey()
  final bool includeUserProfile;
  @override
  @JsonKey()
  final bool includeSensitiveData;
  @override
  @JsonKey()
  final bool autoBackup;
  @override
  final String? customBackupPath;
  @override
  @JsonKey()
  final int retentionDays;
  @override
  @JsonKey()
  final bool compressBackups;
  @override
  @JsonKey()
  final bool encryptBackups;

  @override
  String toString() {
    return 'CloudBackupConfig(isEnabled: $isEnabled, frequency: $frequency, includeWorkouts: $includeWorkouts, includeExercises: $includeExercises, includeMeasurements: $includeMeasurements, includeUserProfile: $includeUserProfile, includeSensitiveData: $includeSensitiveData, autoBackup: $autoBackup, customBackupPath: $customBackupPath, retentionDays: $retentionDays, compressBackups: $compressBackups, encryptBackups: $encryptBackups)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$CloudBackupConfigImpl &&
            (identical(other.isEnabled, isEnabled) ||
                other.isEnabled == isEnabled) &&
            (identical(other.frequency, frequency) ||
                other.frequency == frequency) &&
            (identical(other.includeWorkouts, includeWorkouts) ||
                other.includeWorkouts == includeWorkouts) &&
            (identical(other.includeExercises, includeExercises) ||
                other.includeExercises == includeExercises) &&
            (identical(other.includeMeasurements, includeMeasurements) ||
                other.includeMeasurements == includeMeasurements) &&
            (identical(other.includeUserProfile, includeUserProfile) ||
                other.includeUserProfile == includeUserProfile) &&
            (identical(other.includeSensitiveData, includeSensitiveData) ||
                other.includeSensitiveData == includeSensitiveData) &&
            (identical(other.autoBackup, autoBackup) ||
                other.autoBackup == autoBackup) &&
            (identical(other.customBackupPath, customBackupPath) ||
                other.customBackupPath == customBackupPath) &&
            (identical(other.retentionDays, retentionDays) ||
                other.retentionDays == retentionDays) &&
            (identical(other.compressBackups, compressBackups) ||
                other.compressBackups == compressBackups) &&
            (identical(other.encryptBackups, encryptBackups) ||
                other.encryptBackups == encryptBackups));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode => Object.hash(
      runtimeType,
      isEnabled,
      frequency,
      includeWorkouts,
      includeExercises,
      includeMeasurements,
      includeUserProfile,
      includeSensitiveData,
      autoBackup,
      customBackupPath,
      retentionDays,
      compressBackups,
      encryptBackups);

  /// Create a copy of CloudBackupConfig
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$CloudBackupConfigImplCopyWith<_$CloudBackupConfigImpl> get copyWith =>
      __$$CloudBackupConfigImplCopyWithImpl<_$CloudBackupConfigImpl>(
          this, _$identity);

  @override
  Map<String, dynamic> toJson() {
    return _$$CloudBackupConfigImplToJson(
      this,
    );
  }
}

abstract class _CloudBackupConfig extends CloudBackupConfig {
  const factory _CloudBackupConfig(
      {required final bool isEnabled,
      required final CloudBackupFrequency frequency,
      final bool includeWorkouts,
      final bool includeExercises,
      final bool includeMeasurements,
      final bool includeUserProfile,
      final bool includeSensitiveData,
      final bool autoBackup,
      final String? customBackupPath,
      final int retentionDays,
      final bool compressBackups,
      final bool encryptBackups}) = _$CloudBackupConfigImpl;
  const _CloudBackupConfig._() : super._();

  factory _CloudBackupConfig.fromJson(Map<String, dynamic> json) =
      _$CloudBackupConfigImpl.fromJson;

  @override
  bool get isEnabled;
  @override
  CloudBackupFrequency get frequency;
  @override
  bool get includeWorkouts;
  @override
  bool get includeExercises;
  @override
  bool get includeMeasurements;
  @override
  bool get includeUserProfile;
  @override
  bool get includeSensitiveData;
  @override
  bool get autoBackup;
  @override
  String? get customBackupPath;
  @override
  int get retentionDays;
  @override
  bool get compressBackups;
  @override
  bool get encryptBackups;

  /// Create a copy of CloudBackupConfig
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$CloudBackupConfigImplCopyWith<_$CloudBackupConfigImpl> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
mixin _$CloudBackupFrequency {
  @optionalTypeArgs
  TResult when<TResult extends Object?>({
    required TResult Function() daily,
    required TResult Function(int dayOfWeek) weekly,
    required TResult Function(int dayOfMonth) monthly,
    required TResult Function(int intervalDays) custom,
  }) =>
      throw _privateConstructorUsedError;
  @optionalTypeArgs
  TResult? whenOrNull<TResult extends Object?>({
    TResult? Function()? daily,
    TResult? Function(int dayOfWeek)? weekly,
    TResult? Function(int dayOfMonth)? monthly,
    TResult? Function(int intervalDays)? custom,
  }) =>
      throw _privateConstructorUsedError;
  @optionalTypeArgs
  TResult maybeWhen<TResult extends Object?>({
    TResult Function()? daily,
    TResult Function(int dayOfWeek)? weekly,
    TResult Function(int dayOfMonth)? monthly,
    TResult Function(int intervalDays)? custom,
    required TResult orElse(),
  }) =>
      throw _privateConstructorUsedError;
  @optionalTypeArgs
  TResult map<TResult extends Object?>({
    required TResult Function(_Daily value) daily,
    required TResult Function(_Weekly value) weekly,
    required TResult Function(_Monthly value) monthly,
    required TResult Function(_Custom value) custom,
  }) =>
      throw _privateConstructorUsedError;
  @optionalTypeArgs
  TResult? mapOrNull<TResult extends Object?>({
    TResult? Function(_Daily value)? daily,
    TResult? Function(_Weekly value)? weekly,
    TResult? Function(_Monthly value)? monthly,
    TResult? Function(_Custom value)? custom,
  }) =>
      throw _privateConstructorUsedError;
  @optionalTypeArgs
  TResult maybeMap<TResult extends Object?>({
    TResult Function(_Daily value)? daily,
    TResult Function(_Weekly value)? weekly,
    TResult Function(_Monthly value)? monthly,
    TResult Function(_Custom value)? custom,
    required TResult orElse(),
  }) =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $CloudBackupFrequencyCopyWith<$Res> {
  factory $CloudBackupFrequencyCopyWith(CloudBackupFrequency value,
          $Res Function(CloudBackupFrequency) then) =
      _$CloudBackupFrequencyCopyWithImpl<$Res, CloudBackupFrequency>;
}

/// @nodoc
class _$CloudBackupFrequencyCopyWithImpl<$Res,
        $Val extends CloudBackupFrequency>
    implements $CloudBackupFrequencyCopyWith<$Res> {
  _$CloudBackupFrequencyCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  /// Create a copy of CloudBackupFrequency
  /// with the given fields replaced by the non-null parameter values.
}

/// @nodoc
abstract class _$$DailyImplCopyWith<$Res> {
  factory _$$DailyImplCopyWith(
          _$DailyImpl value, $Res Function(_$DailyImpl) then) =
      __$$DailyImplCopyWithImpl<$Res>;
}

/// @nodoc
class __$$DailyImplCopyWithImpl<$Res>
    extends _$CloudBackupFrequencyCopyWithImpl<$Res, _$DailyImpl>
    implements _$$DailyImplCopyWith<$Res> {
  __$$DailyImplCopyWithImpl(
      _$DailyImpl _value, $Res Function(_$DailyImpl) _then)
      : super(_value, _then);

  /// Create a copy of CloudBackupFrequency
  /// with the given fields replaced by the non-null parameter values.
}

/// @nodoc

class _$DailyImpl extends _Daily {
  const _$DailyImpl() : super._();

  @override
  String toString() {
    return 'CloudBackupFrequency.daily()';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType && other is _$DailyImpl);
  }

  @override
  int get hashCode => runtimeType.hashCode;

  @override
  @optionalTypeArgs
  TResult when<TResult extends Object?>({
    required TResult Function() daily,
    required TResult Function(int dayOfWeek) weekly,
    required TResult Function(int dayOfMonth) monthly,
    required TResult Function(int intervalDays) custom,
  }) {
    return daily();
  }

  @override
  @optionalTypeArgs
  TResult? whenOrNull<TResult extends Object?>({
    TResult? Function()? daily,
    TResult? Function(int dayOfWeek)? weekly,
    TResult? Function(int dayOfMonth)? monthly,
    TResult? Function(int intervalDays)? custom,
  }) {
    return daily?.call();
  }

  @override
  @optionalTypeArgs
  TResult maybeWhen<TResult extends Object?>({
    TResult Function()? daily,
    TResult Function(int dayOfWeek)? weekly,
    TResult Function(int dayOfMonth)? monthly,
    TResult Function(int intervalDays)? custom,
    required TResult orElse(),
  }) {
    if (daily != null) {
      return daily();
    }
    return orElse();
  }

  @override
  @optionalTypeArgs
  TResult map<TResult extends Object?>({
    required TResult Function(_Daily value) daily,
    required TResult Function(_Weekly value) weekly,
    required TResult Function(_Monthly value) monthly,
    required TResult Function(_Custom value) custom,
  }) {
    return daily(this);
  }

  @override
  @optionalTypeArgs
  TResult? mapOrNull<TResult extends Object?>({
    TResult? Function(_Daily value)? daily,
    TResult? Function(_Weekly value)? weekly,
    TResult? Function(_Monthly value)? monthly,
    TResult? Function(_Custom value)? custom,
  }) {
    return daily?.call(this);
  }

  @override
  @optionalTypeArgs
  TResult maybeMap<TResult extends Object?>({
    TResult Function(_Daily value)? daily,
    TResult Function(_Weekly value)? weekly,
    TResult Function(_Monthly value)? monthly,
    TResult Function(_Custom value)? custom,
    required TResult orElse(),
  }) {
    if (daily != null) {
      return daily(this);
    }
    return orElse();
  }
}

abstract class _Daily extends CloudBackupFrequency {
  const factory _Daily() = _$DailyImpl;
  const _Daily._() : super._();
}

/// @nodoc
abstract class _$$WeeklyImplCopyWith<$Res> {
  factory _$$WeeklyImplCopyWith(
          _$WeeklyImpl value, $Res Function(_$WeeklyImpl) then) =
      __$$WeeklyImplCopyWithImpl<$Res>;
  @useResult
  $Res call({int dayOfWeek});
}

/// @nodoc
class __$$WeeklyImplCopyWithImpl<$Res>
    extends _$CloudBackupFrequencyCopyWithImpl<$Res, _$WeeklyImpl>
    implements _$$WeeklyImplCopyWith<$Res> {
  __$$WeeklyImplCopyWithImpl(
      _$WeeklyImpl _value, $Res Function(_$WeeklyImpl) _then)
      : super(_value, _then);

  /// Create a copy of CloudBackupFrequency
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? dayOfWeek = null,
  }) {
    return _then(_$WeeklyImpl(
      dayOfWeek: null == dayOfWeek
          ? _value.dayOfWeek
          : dayOfWeek // ignore: cast_nullable_to_non_nullable
              as int,
    ));
  }
}

/// @nodoc

class _$WeeklyImpl extends _Weekly {
  const _$WeeklyImpl({this.dayOfWeek = 1}) : super._();

  @override
  @JsonKey()
  final int dayOfWeek;

  @override
  String toString() {
    return 'CloudBackupFrequency.weekly(dayOfWeek: $dayOfWeek)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$WeeklyImpl &&
            (identical(other.dayOfWeek, dayOfWeek) ||
                other.dayOfWeek == dayOfWeek));
  }

  @override
  int get hashCode => Object.hash(runtimeType, dayOfWeek);

  /// Create a copy of CloudBackupFrequency
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$WeeklyImplCopyWith<_$WeeklyImpl> get copyWith =>
      __$$WeeklyImplCopyWithImpl<_$WeeklyImpl>(this, _$identity);

  @override
  @optionalTypeArgs
  TResult when<TResult extends Object?>({
    required TResult Function() daily,
    required TResult Function(int dayOfWeek) weekly,
    required TResult Function(int dayOfMonth) monthly,
    required TResult Function(int intervalDays) custom,
  }) {
    return weekly(dayOfWeek);
  }

  @override
  @optionalTypeArgs
  TResult? whenOrNull<TResult extends Object?>({
    TResult? Function()? daily,
    TResult? Function(int dayOfWeek)? weekly,
    TResult? Function(int dayOfMonth)? monthly,
    TResult? Function(int intervalDays)? custom,
  }) {
    return weekly?.call(dayOfWeek);
  }

  @override
  @optionalTypeArgs
  TResult maybeWhen<TResult extends Object?>({
    TResult Function()? daily,
    TResult Function(int dayOfWeek)? weekly,
    TResult Function(int dayOfMonth)? monthly,
    TResult Function(int intervalDays)? custom,
    required TResult orElse(),
  }) {
    if (weekly != null) {
      return weekly(dayOfWeek);
    }
    return orElse();
  }

  @override
  @optionalTypeArgs
  TResult map<TResult extends Object?>({
    required TResult Function(_Daily value) daily,
    required TResult Function(_Weekly value) weekly,
    required TResult Function(_Monthly value) monthly,
    required TResult Function(_Custom value) custom,
  }) {
    return weekly(this);
  }

  @override
  @optionalTypeArgs
  TResult? mapOrNull<TResult extends Object?>({
    TResult? Function(_Daily value)? daily,
    TResult? Function(_Weekly value)? weekly,
    TResult? Function(_Monthly value)? monthly,
    TResult? Function(_Custom value)? custom,
  }) {
    return weekly?.call(this);
  }

  @override
  @optionalTypeArgs
  TResult maybeMap<TResult extends Object?>({
    TResult Function(_Daily value)? daily,
    TResult Function(_Weekly value)? weekly,
    TResult Function(_Monthly value)? monthly,
    TResult Function(_Custom value)? custom,
    required TResult orElse(),
  }) {
    if (weekly != null) {
      return weekly(this);
    }
    return orElse();
  }
}

abstract class _Weekly extends CloudBackupFrequency {
  const factory _Weekly({final int dayOfWeek}) = _$WeeklyImpl;
  const _Weekly._() : super._();

  int get dayOfWeek;

  /// Create a copy of CloudBackupFrequency
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$WeeklyImplCopyWith<_$WeeklyImpl> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class _$$MonthlyImplCopyWith<$Res> {
  factory _$$MonthlyImplCopyWith(
          _$MonthlyImpl value, $Res Function(_$MonthlyImpl) then) =
      __$$MonthlyImplCopyWithImpl<$Res>;
  @useResult
  $Res call({int dayOfMonth});
}

/// @nodoc
class __$$MonthlyImplCopyWithImpl<$Res>
    extends _$CloudBackupFrequencyCopyWithImpl<$Res, _$MonthlyImpl>
    implements _$$MonthlyImplCopyWith<$Res> {
  __$$MonthlyImplCopyWithImpl(
      _$MonthlyImpl _value, $Res Function(_$MonthlyImpl) _then)
      : super(_value, _then);

  /// Create a copy of CloudBackupFrequency
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? dayOfMonth = null,
  }) {
    return _then(_$MonthlyImpl(
      dayOfMonth: null == dayOfMonth
          ? _value.dayOfMonth
          : dayOfMonth // ignore: cast_nullable_to_non_nullable
              as int,
    ));
  }
}

/// @nodoc

class _$MonthlyImpl extends _Monthly {
  const _$MonthlyImpl({this.dayOfMonth = 1}) : super._();

  @override
  @JsonKey()
  final int dayOfMonth;

  @override
  String toString() {
    return 'CloudBackupFrequency.monthly(dayOfMonth: $dayOfMonth)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$MonthlyImpl &&
            (identical(other.dayOfMonth, dayOfMonth) ||
                other.dayOfMonth == dayOfMonth));
  }

  @override
  int get hashCode => Object.hash(runtimeType, dayOfMonth);

  /// Create a copy of CloudBackupFrequency
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$MonthlyImplCopyWith<_$MonthlyImpl> get copyWith =>
      __$$MonthlyImplCopyWithImpl<_$MonthlyImpl>(this, _$identity);

  @override
  @optionalTypeArgs
  TResult when<TResult extends Object?>({
    required TResult Function() daily,
    required TResult Function(int dayOfWeek) weekly,
    required TResult Function(int dayOfMonth) monthly,
    required TResult Function(int intervalDays) custom,
  }) {
    return monthly(dayOfMonth);
  }

  @override
  @optionalTypeArgs
  TResult? whenOrNull<TResult extends Object?>({
    TResult? Function()? daily,
    TResult? Function(int dayOfWeek)? weekly,
    TResult? Function(int dayOfMonth)? monthly,
    TResult? Function(int intervalDays)? custom,
  }) {
    return monthly?.call(dayOfMonth);
  }

  @override
  @optionalTypeArgs
  TResult maybeWhen<TResult extends Object?>({
    TResult Function()? daily,
    TResult Function(int dayOfWeek)? weekly,
    TResult Function(int dayOfMonth)? monthly,
    TResult Function(int intervalDays)? custom,
    required TResult orElse(),
  }) {
    if (monthly != null) {
      return monthly(dayOfMonth);
    }
    return orElse();
  }

  @override
  @optionalTypeArgs
  TResult map<TResult extends Object?>({
    required TResult Function(_Daily value) daily,
    required TResult Function(_Weekly value) weekly,
    required TResult Function(_Monthly value) monthly,
    required TResult Function(_Custom value) custom,
  }) {
    return monthly(this);
  }

  @override
  @optionalTypeArgs
  TResult? mapOrNull<TResult extends Object?>({
    TResult? Function(_Daily value)? daily,
    TResult? Function(_Weekly value)? weekly,
    TResult? Function(_Monthly value)? monthly,
    TResult? Function(_Custom value)? custom,
  }) {
    return monthly?.call(this);
  }

  @override
  @optionalTypeArgs
  TResult maybeMap<TResult extends Object?>({
    TResult Function(_Daily value)? daily,
    TResult Function(_Weekly value)? weekly,
    TResult Function(_Monthly value)? monthly,
    TResult Function(_Custom value)? custom,
    required TResult orElse(),
  }) {
    if (monthly != null) {
      return monthly(this);
    }
    return orElse();
  }
}

abstract class _Monthly extends CloudBackupFrequency {
  const factory _Monthly({final int dayOfMonth}) = _$MonthlyImpl;
  const _Monthly._() : super._();

  int get dayOfMonth;

  /// Create a copy of CloudBackupFrequency
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$MonthlyImplCopyWith<_$MonthlyImpl> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class _$$CustomImplCopyWith<$Res> {
  factory _$$CustomImplCopyWith(
          _$CustomImpl value, $Res Function(_$CustomImpl) then) =
      __$$CustomImplCopyWithImpl<$Res>;
  @useResult
  $Res call({int intervalDays});
}

/// @nodoc
class __$$CustomImplCopyWithImpl<$Res>
    extends _$CloudBackupFrequencyCopyWithImpl<$Res, _$CustomImpl>
    implements _$$CustomImplCopyWith<$Res> {
  __$$CustomImplCopyWithImpl(
      _$CustomImpl _value, $Res Function(_$CustomImpl) _then)
      : super(_value, _then);

  /// Create a copy of CloudBackupFrequency
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? intervalDays = null,
  }) {
    return _then(_$CustomImpl(
      intervalDays: null == intervalDays
          ? _value.intervalDays
          : intervalDays // ignore: cast_nullable_to_non_nullable
              as int,
    ));
  }
}

/// @nodoc

class _$CustomImpl extends _Custom {
  const _$CustomImpl({required this.intervalDays}) : super._();

  @override
  final int intervalDays;

  @override
  String toString() {
    return 'CloudBackupFrequency.custom(intervalDays: $intervalDays)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$CustomImpl &&
            (identical(other.intervalDays, intervalDays) ||
                other.intervalDays == intervalDays));
  }

  @override
  int get hashCode => Object.hash(runtimeType, intervalDays);

  /// Create a copy of CloudBackupFrequency
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$CustomImplCopyWith<_$CustomImpl> get copyWith =>
      __$$CustomImplCopyWithImpl<_$CustomImpl>(this, _$identity);

  @override
  @optionalTypeArgs
  TResult when<TResult extends Object?>({
    required TResult Function() daily,
    required TResult Function(int dayOfWeek) weekly,
    required TResult Function(int dayOfMonth) monthly,
    required TResult Function(int intervalDays) custom,
  }) {
    return custom(intervalDays);
  }

  @override
  @optionalTypeArgs
  TResult? whenOrNull<TResult extends Object?>({
    TResult? Function()? daily,
    TResult? Function(int dayOfWeek)? weekly,
    TResult? Function(int dayOfMonth)? monthly,
    TResult? Function(int intervalDays)? custom,
  }) {
    return custom?.call(intervalDays);
  }

  @override
  @optionalTypeArgs
  TResult maybeWhen<TResult extends Object?>({
    TResult Function()? daily,
    TResult Function(int dayOfWeek)? weekly,
    TResult Function(int dayOfMonth)? monthly,
    TResult Function(int intervalDays)? custom,
    required TResult orElse(),
  }) {
    if (custom != null) {
      return custom(intervalDays);
    }
    return orElse();
  }

  @override
  @optionalTypeArgs
  TResult map<TResult extends Object?>({
    required TResult Function(_Daily value) daily,
    required TResult Function(_Weekly value) weekly,
    required TResult Function(_Monthly value) monthly,
    required TResult Function(_Custom value) custom,
  }) {
    return custom(this);
  }

  @override
  @optionalTypeArgs
  TResult? mapOrNull<TResult extends Object?>({
    TResult? Function(_Daily value)? daily,
    TResult? Function(_Weekly value)? weekly,
    TResult? Function(_Monthly value)? monthly,
    TResult? Function(_Custom value)? custom,
  }) {
    return custom?.call(this);
  }

  @override
  @optionalTypeArgs
  TResult maybeMap<TResult extends Object?>({
    TResult Function(_Daily value)? daily,
    TResult Function(_Weekly value)? weekly,
    TResult Function(_Monthly value)? monthly,
    TResult Function(_Custom value)? custom,
    required TResult orElse(),
  }) {
    if (custom != null) {
      return custom(this);
    }
    return orElse();
  }
}

abstract class _Custom extends CloudBackupFrequency {
  const factory _Custom({required final int intervalDays}) = _$CustomImpl;
  const _Custom._() : super._();

  int get intervalDays;

  /// Create a copy of CloudBackupFrequency
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$CustomImplCopyWith<_$CustomImpl> get copyWith =>
      throw _privateConstructorUsedError;
}

CloudBackupEntry _$CloudBackupEntryFromJson(Map<String, dynamic> json) {
  return _CloudBackupEntry.fromJson(json);
}

/// @nodoc
mixin _$CloudBackupEntry {
  String get id => throw _privateConstructorUsedError;
  DateTime get createdAt => throw _privateConstructorUsedError;
  DateTime get completedAt => throw _privateConstructorUsedError;
  int get sizeBytes => throw _privateConstructorUsedError;
  CloudBackupStatus get status => throw _privateConstructorUsedError;
  List<String> get categories => throw _privateConstructorUsedError;
  String get fileName => throw _privateConstructorUsedError;
  bool get isAutomatic => throw _privateConstructorUsedError;
  bool get isEncrypted => throw _privateConstructorUsedError;
  bool get isCompressed => throw _privateConstructorUsedError;
  String? get errorMessage => throw _privateConstructorUsedError;

  /// Serializes this CloudBackupEntry to a JSON map.
  Map<String, dynamic> toJson() => throw _privateConstructorUsedError;

  /// Create a copy of CloudBackupEntry
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  $CloudBackupEntryCopyWith<CloudBackupEntry> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $CloudBackupEntryCopyWith<$Res> {
  factory $CloudBackupEntryCopyWith(
          CloudBackupEntry value, $Res Function(CloudBackupEntry) then) =
      _$CloudBackupEntryCopyWithImpl<$Res, CloudBackupEntry>;
  @useResult
  $Res call(
      {String id,
      DateTime createdAt,
      DateTime completedAt,
      int sizeBytes,
      CloudBackupStatus status,
      List<String> categories,
      String fileName,
      bool isAutomatic,
      bool isEncrypted,
      bool isCompressed,
      String? errorMessage});

  $CloudBackupStatusCopyWith<$Res> get status;
}

/// @nodoc
class _$CloudBackupEntryCopyWithImpl<$Res, $Val extends CloudBackupEntry>
    implements $CloudBackupEntryCopyWith<$Res> {
  _$CloudBackupEntryCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  /// Create a copy of CloudBackupEntry
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? id = null,
    Object? createdAt = null,
    Object? completedAt = null,
    Object? sizeBytes = null,
    Object? status = null,
    Object? categories = null,
    Object? fileName = null,
    Object? isAutomatic = null,
    Object? isEncrypted = null,
    Object? isCompressed = null,
    Object? errorMessage = freezed,
  }) {
    return _then(_value.copyWith(
      id: null == id
          ? _value.id
          : id // ignore: cast_nullable_to_non_nullable
              as String,
      createdAt: null == createdAt
          ? _value.createdAt
          : createdAt // ignore: cast_nullable_to_non_nullable
              as DateTime,
      completedAt: null == completedAt
          ? _value.completedAt
          : completedAt // ignore: cast_nullable_to_non_nullable
              as DateTime,
      sizeBytes: null == sizeBytes
          ? _value.sizeBytes
          : sizeBytes // ignore: cast_nullable_to_non_nullable
              as int,
      status: null == status
          ? _value.status
          : status // ignore: cast_nullable_to_non_nullable
              as CloudBackupStatus,
      categories: null == categories
          ? _value.categories
          : categories // ignore: cast_nullable_to_non_nullable
              as List<String>,
      fileName: null == fileName
          ? _value.fileName
          : fileName // ignore: cast_nullable_to_non_nullable
              as String,
      isAutomatic: null == isAutomatic
          ? _value.isAutomatic
          : isAutomatic // ignore: cast_nullable_to_non_nullable
              as bool,
      isEncrypted: null == isEncrypted
          ? _value.isEncrypted
          : isEncrypted // ignore: cast_nullable_to_non_nullable
              as bool,
      isCompressed: null == isCompressed
          ? _value.isCompressed
          : isCompressed // ignore: cast_nullable_to_non_nullable
              as bool,
      errorMessage: freezed == errorMessage
          ? _value.errorMessage
          : errorMessage // ignore: cast_nullable_to_non_nullable
              as String?,
    ) as $Val);
  }

  /// Create a copy of CloudBackupEntry
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
  $CloudBackupStatusCopyWith<$Res> get status {
    return $CloudBackupStatusCopyWith<$Res>(_value.status, (value) {
      return _then(_value.copyWith(status: value) as $Val);
    });
  }
}

/// @nodoc
abstract class _$$CloudBackupEntryImplCopyWith<$Res>
    implements $CloudBackupEntryCopyWith<$Res> {
  factory _$$CloudBackupEntryImplCopyWith(_$CloudBackupEntryImpl value,
          $Res Function(_$CloudBackupEntryImpl) then) =
      __$$CloudBackupEntryImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call(
      {String id,
      DateTime createdAt,
      DateTime completedAt,
      int sizeBytes,
      CloudBackupStatus status,
      List<String> categories,
      String fileName,
      bool isAutomatic,
      bool isEncrypted,
      bool isCompressed,
      String? errorMessage});

  @override
  $CloudBackupStatusCopyWith<$Res> get status;
}

/// @nodoc
class __$$CloudBackupEntryImplCopyWithImpl<$Res>
    extends _$CloudBackupEntryCopyWithImpl<$Res, _$CloudBackupEntryImpl>
    implements _$$CloudBackupEntryImplCopyWith<$Res> {
  __$$CloudBackupEntryImplCopyWithImpl(_$CloudBackupEntryImpl _value,
      $Res Function(_$CloudBackupEntryImpl) _then)
      : super(_value, _then);

  /// Create a copy of CloudBackupEntry
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? id = null,
    Object? createdAt = null,
    Object? completedAt = null,
    Object? sizeBytes = null,
    Object? status = null,
    Object? categories = null,
    Object? fileName = null,
    Object? isAutomatic = null,
    Object? isEncrypted = null,
    Object? isCompressed = null,
    Object? errorMessage = freezed,
  }) {
    return _then(_$CloudBackupEntryImpl(
      id: null == id
          ? _value.id
          : id // ignore: cast_nullable_to_non_nullable
              as String,
      createdAt: null == createdAt
          ? _value.createdAt
          : createdAt // ignore: cast_nullable_to_non_nullable
              as DateTime,
      completedAt: null == completedAt
          ? _value.completedAt
          : completedAt // ignore: cast_nullable_to_non_nullable
              as DateTime,
      sizeBytes: null == sizeBytes
          ? _value.sizeBytes
          : sizeBytes // ignore: cast_nullable_to_non_nullable
              as int,
      status: null == status
          ? _value.status
          : status // ignore: cast_nullable_to_non_nullable
              as CloudBackupStatus,
      categories: null == categories
          ? _value._categories
          : categories // ignore: cast_nullable_to_non_nullable
              as List<String>,
      fileName: null == fileName
          ? _value.fileName
          : fileName // ignore: cast_nullable_to_non_nullable
              as String,
      isAutomatic: null == isAutomatic
          ? _value.isAutomatic
          : isAutomatic // ignore: cast_nullable_to_non_nullable
              as bool,
      isEncrypted: null == isEncrypted
          ? _value.isEncrypted
          : isEncrypted // ignore: cast_nullable_to_non_nullable
              as bool,
      isCompressed: null == isCompressed
          ? _value.isCompressed
          : isCompressed // ignore: cast_nullable_to_non_nullable
              as bool,
      errorMessage: freezed == errorMessage
          ? _value.errorMessage
          : errorMessage // ignore: cast_nullable_to_non_nullable
              as String?,
    ));
  }
}

/// @nodoc
@JsonSerializable()
class _$CloudBackupEntryImpl extends _CloudBackupEntry {
  const _$CloudBackupEntryImpl(
      {required this.id,
      required this.createdAt,
      required this.completedAt,
      required this.sizeBytes,
      required this.status,
      required final List<String> categories,
      required this.fileName,
      this.isAutomatic = false,
      this.isEncrypted = false,
      this.isCompressed = false,
      this.errorMessage})
      : _categories = categories,
        super._();

  factory _$CloudBackupEntryImpl.fromJson(Map<String, dynamic> json) =>
      _$$CloudBackupEntryImplFromJson(json);

  @override
  final String id;
  @override
  final DateTime createdAt;
  @override
  final DateTime completedAt;
  @override
  final int sizeBytes;
  @override
  final CloudBackupStatus status;
  final List<String> _categories;
  @override
  List<String> get categories {
    if (_categories is EqualUnmodifiableListView) return _categories;
    // ignore: implicit_dynamic_type
    return EqualUnmodifiableListView(_categories);
  }

  @override
  final String fileName;
  @override
  @JsonKey()
  final bool isAutomatic;
  @override
  @JsonKey()
  final bool isEncrypted;
  @override
  @JsonKey()
  final bool isCompressed;
  @override
  final String? errorMessage;

  @override
  String toString() {
    return 'CloudBackupEntry(id: $id, createdAt: $createdAt, completedAt: $completedAt, sizeBytes: $sizeBytes, status: $status, categories: $categories, fileName: $fileName, isAutomatic: $isAutomatic, isEncrypted: $isEncrypted, isCompressed: $isCompressed, errorMessage: $errorMessage)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$CloudBackupEntryImpl &&
            (identical(other.id, id) || other.id == id) &&
            (identical(other.createdAt, createdAt) ||
                other.createdAt == createdAt) &&
            (identical(other.completedAt, completedAt) ||
                other.completedAt == completedAt) &&
            (identical(other.sizeBytes, sizeBytes) ||
                other.sizeBytes == sizeBytes) &&
            (identical(other.status, status) || other.status == status) &&
            const DeepCollectionEquality()
                .equals(other._categories, _categories) &&
            (identical(other.fileName, fileName) ||
                other.fileName == fileName) &&
            (identical(other.isAutomatic, isAutomatic) ||
                other.isAutomatic == isAutomatic) &&
            (identical(other.isEncrypted, isEncrypted) ||
                other.isEncrypted == isEncrypted) &&
            (identical(other.isCompressed, isCompressed) ||
                other.isCompressed == isCompressed) &&
            (identical(other.errorMessage, errorMessage) ||
                other.errorMessage == errorMessage));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode => Object.hash(
      runtimeType,
      id,
      createdAt,
      completedAt,
      sizeBytes,
      status,
      const DeepCollectionEquality().hash(_categories),
      fileName,
      isAutomatic,
      isEncrypted,
      isCompressed,
      errorMessage);

  /// Create a copy of CloudBackupEntry
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$CloudBackupEntryImplCopyWith<_$CloudBackupEntryImpl> get copyWith =>
      __$$CloudBackupEntryImplCopyWithImpl<_$CloudBackupEntryImpl>(
          this, _$identity);

  @override
  Map<String, dynamic> toJson() {
    return _$$CloudBackupEntryImplToJson(
      this,
    );
  }
}

abstract class _CloudBackupEntry extends CloudBackupEntry {
  const factory _CloudBackupEntry(
      {required final String id,
      required final DateTime createdAt,
      required final DateTime completedAt,
      required final int sizeBytes,
      required final CloudBackupStatus status,
      required final List<String> categories,
      required final String fileName,
      final bool isAutomatic,
      final bool isEncrypted,
      final bool isCompressed,
      final String? errorMessage}) = _$CloudBackupEntryImpl;
  const _CloudBackupEntry._() : super._();

  factory _CloudBackupEntry.fromJson(Map<String, dynamic> json) =
      _$CloudBackupEntryImpl.fromJson;

  @override
  String get id;
  @override
  DateTime get createdAt;
  @override
  DateTime get completedAt;
  @override
  int get sizeBytes;
  @override
  CloudBackupStatus get status;
  @override
  List<String> get categories;
  @override
  String get fileName;
  @override
  bool get isAutomatic;
  @override
  bool get isEncrypted;
  @override
  bool get isCompressed;
  @override
  String? get errorMessage;

  /// Create a copy of CloudBackupEntry
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$CloudBackupEntryImplCopyWith<_$CloudBackupEntryImpl> get copyWith =>
      throw _privateConstructorUsedError;
}

CloudBackupRestoreConfig _$CloudBackupRestoreConfigFromJson(
    Map<String, dynamic> json) {
  return _CloudBackupRestoreConfig.fromJson(json);
}

/// @nodoc
mixin _$CloudBackupRestoreConfig {
  String get backupId => throw _privateConstructorUsedError;
  bool get includeWorkouts => throw _privateConstructorUsedError;
  bool get includeExercises => throw _privateConstructorUsedError;
  bool get includeMeasurements => throw _privateConstructorUsedError;
  bool get includeUserProfile => throw _privateConstructorUsedError;
  bool get mergeWithExisting => throw _privateConstructorUsedError;
  bool get overwriteExisting => throw _privateConstructorUsedError;
  bool get validateBeforeRestore => throw _privateConstructorUsedError;

  /// Serializes this CloudBackupRestoreConfig to a JSON map.
  Map<String, dynamic> toJson() => throw _privateConstructorUsedError;

  /// Create a copy of CloudBackupRestoreConfig
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  $CloudBackupRestoreConfigCopyWith<CloudBackupRestoreConfig> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $CloudBackupRestoreConfigCopyWith<$Res> {
  factory $CloudBackupRestoreConfigCopyWith(CloudBackupRestoreConfig value,
          $Res Function(CloudBackupRestoreConfig) then) =
      _$CloudBackupRestoreConfigCopyWithImpl<$Res, CloudBackupRestoreConfig>;
  @useResult
  $Res call(
      {String backupId,
      bool includeWorkouts,
      bool includeExercises,
      bool includeMeasurements,
      bool includeUserProfile,
      bool mergeWithExisting,
      bool overwriteExisting,
      bool validateBeforeRestore});
}

/// @nodoc
class _$CloudBackupRestoreConfigCopyWithImpl<$Res,
        $Val extends CloudBackupRestoreConfig>
    implements $CloudBackupRestoreConfigCopyWith<$Res> {
  _$CloudBackupRestoreConfigCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  /// Create a copy of CloudBackupRestoreConfig
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? backupId = null,
    Object? includeWorkouts = null,
    Object? includeExercises = null,
    Object? includeMeasurements = null,
    Object? includeUserProfile = null,
    Object? mergeWithExisting = null,
    Object? overwriteExisting = null,
    Object? validateBeforeRestore = null,
  }) {
    return _then(_value.copyWith(
      backupId: null == backupId
          ? _value.backupId
          : backupId // ignore: cast_nullable_to_non_nullable
              as String,
      includeWorkouts: null == includeWorkouts
          ? _value.includeWorkouts
          : includeWorkouts // ignore: cast_nullable_to_non_nullable
              as bool,
      includeExercises: null == includeExercises
          ? _value.includeExercises
          : includeExercises // ignore: cast_nullable_to_non_nullable
              as bool,
      includeMeasurements: null == includeMeasurements
          ? _value.includeMeasurements
          : includeMeasurements // ignore: cast_nullable_to_non_nullable
              as bool,
      includeUserProfile: null == includeUserProfile
          ? _value.includeUserProfile
          : includeUserProfile // ignore: cast_nullable_to_non_nullable
              as bool,
      mergeWithExisting: null == mergeWithExisting
          ? _value.mergeWithExisting
          : mergeWithExisting // ignore: cast_nullable_to_non_nullable
              as bool,
      overwriteExisting: null == overwriteExisting
          ? _value.overwriteExisting
          : overwriteExisting // ignore: cast_nullable_to_non_nullable
              as bool,
      validateBeforeRestore: null == validateBeforeRestore
          ? _value.validateBeforeRestore
          : validateBeforeRestore // ignore: cast_nullable_to_non_nullable
              as bool,
    ) as $Val);
  }
}

/// @nodoc
abstract class _$$CloudBackupRestoreConfigImplCopyWith<$Res>
    implements $CloudBackupRestoreConfigCopyWith<$Res> {
  factory _$$CloudBackupRestoreConfigImplCopyWith(
          _$CloudBackupRestoreConfigImpl value,
          $Res Function(_$CloudBackupRestoreConfigImpl) then) =
      __$$CloudBackupRestoreConfigImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call(
      {String backupId,
      bool includeWorkouts,
      bool includeExercises,
      bool includeMeasurements,
      bool includeUserProfile,
      bool mergeWithExisting,
      bool overwriteExisting,
      bool validateBeforeRestore});
}

/// @nodoc
class __$$CloudBackupRestoreConfigImplCopyWithImpl<$Res>
    extends _$CloudBackupRestoreConfigCopyWithImpl<$Res,
        _$CloudBackupRestoreConfigImpl>
    implements _$$CloudBackupRestoreConfigImplCopyWith<$Res> {
  __$$CloudBackupRestoreConfigImplCopyWithImpl(
      _$CloudBackupRestoreConfigImpl _value,
      $Res Function(_$CloudBackupRestoreConfigImpl) _then)
      : super(_value, _then);

  /// Create a copy of CloudBackupRestoreConfig
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? backupId = null,
    Object? includeWorkouts = null,
    Object? includeExercises = null,
    Object? includeMeasurements = null,
    Object? includeUserProfile = null,
    Object? mergeWithExisting = null,
    Object? overwriteExisting = null,
    Object? validateBeforeRestore = null,
  }) {
    return _then(_$CloudBackupRestoreConfigImpl(
      backupId: null == backupId
          ? _value.backupId
          : backupId // ignore: cast_nullable_to_non_nullable
              as String,
      includeWorkouts: null == includeWorkouts
          ? _value.includeWorkouts
          : includeWorkouts // ignore: cast_nullable_to_non_nullable
              as bool,
      includeExercises: null == includeExercises
          ? _value.includeExercises
          : includeExercises // ignore: cast_nullable_to_non_nullable
              as bool,
      includeMeasurements: null == includeMeasurements
          ? _value.includeMeasurements
          : includeMeasurements // ignore: cast_nullable_to_non_nullable
              as bool,
      includeUserProfile: null == includeUserProfile
          ? _value.includeUserProfile
          : includeUserProfile // ignore: cast_nullable_to_non_nullable
              as bool,
      mergeWithExisting: null == mergeWithExisting
          ? _value.mergeWithExisting
          : mergeWithExisting // ignore: cast_nullable_to_non_nullable
              as bool,
      overwriteExisting: null == overwriteExisting
          ? _value.overwriteExisting
          : overwriteExisting // ignore: cast_nullable_to_non_nullable
              as bool,
      validateBeforeRestore: null == validateBeforeRestore
          ? _value.validateBeforeRestore
          : validateBeforeRestore // ignore: cast_nullable_to_non_nullable
              as bool,
    ));
  }
}

/// @nodoc
@JsonSerializable()
class _$CloudBackupRestoreConfigImpl extends _CloudBackupRestoreConfig {
  const _$CloudBackupRestoreConfigImpl(
      {required this.backupId,
      this.includeWorkouts = true,
      this.includeExercises = true,
      this.includeMeasurements = true,
      this.includeUserProfile = true,
      this.mergeWithExisting = true,
      this.overwriteExisting = false,
      this.validateBeforeRestore = true})
      : super._();

  factory _$CloudBackupRestoreConfigImpl.fromJson(Map<String, dynamic> json) =>
      _$$CloudBackupRestoreConfigImplFromJson(json);

  @override
  final String backupId;
  @override
  @JsonKey()
  final bool includeWorkouts;
  @override
  @JsonKey()
  final bool includeExercises;
  @override
  @JsonKey()
  final bool includeMeasurements;
  @override
  @JsonKey()
  final bool includeUserProfile;
  @override
  @JsonKey()
  final bool mergeWithExisting;
  @override
  @JsonKey()
  final bool overwriteExisting;
  @override
  @JsonKey()
  final bool validateBeforeRestore;

  @override
  String toString() {
    return 'CloudBackupRestoreConfig(backupId: $backupId, includeWorkouts: $includeWorkouts, includeExercises: $includeExercises, includeMeasurements: $includeMeasurements, includeUserProfile: $includeUserProfile, mergeWithExisting: $mergeWithExisting, overwriteExisting: $overwriteExisting, validateBeforeRestore: $validateBeforeRestore)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$CloudBackupRestoreConfigImpl &&
            (identical(other.backupId, backupId) ||
                other.backupId == backupId) &&
            (identical(other.includeWorkouts, includeWorkouts) ||
                other.includeWorkouts == includeWorkouts) &&
            (identical(other.includeExercises, includeExercises) ||
                other.includeExercises == includeExercises) &&
            (identical(other.includeMeasurements, includeMeasurements) ||
                other.includeMeasurements == includeMeasurements) &&
            (identical(other.includeUserProfile, includeUserProfile) ||
                other.includeUserProfile == includeUserProfile) &&
            (identical(other.mergeWithExisting, mergeWithExisting) ||
                other.mergeWithExisting == mergeWithExisting) &&
            (identical(other.overwriteExisting, overwriteExisting) ||
                other.overwriteExisting == overwriteExisting) &&
            (identical(other.validateBeforeRestore, validateBeforeRestore) ||
                other.validateBeforeRestore == validateBeforeRestore));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode => Object.hash(
      runtimeType,
      backupId,
      includeWorkouts,
      includeExercises,
      includeMeasurements,
      includeUserProfile,
      mergeWithExisting,
      overwriteExisting,
      validateBeforeRestore);

  /// Create a copy of CloudBackupRestoreConfig
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$CloudBackupRestoreConfigImplCopyWith<_$CloudBackupRestoreConfigImpl>
      get copyWith => __$$CloudBackupRestoreConfigImplCopyWithImpl<
          _$CloudBackupRestoreConfigImpl>(this, _$identity);

  @override
  Map<String, dynamic> toJson() {
    return _$$CloudBackupRestoreConfigImplToJson(
      this,
    );
  }
}

abstract class _CloudBackupRestoreConfig extends CloudBackupRestoreConfig {
  const factory _CloudBackupRestoreConfig(
      {required final String backupId,
      final bool includeWorkouts,
      final bool includeExercises,
      final bool includeMeasurements,
      final bool includeUserProfile,
      final bool mergeWithExisting,
      final bool overwriteExisting,
      final bool validateBeforeRestore}) = _$CloudBackupRestoreConfigImpl;
  const _CloudBackupRestoreConfig._() : super._();

  factory _CloudBackupRestoreConfig.fromJson(Map<String, dynamic> json) =
      _$CloudBackupRestoreConfigImpl.fromJson;

  @override
  String get backupId;
  @override
  bool get includeWorkouts;
  @override
  bool get includeExercises;
  @override
  bool get includeMeasurements;
  @override
  bool get includeUserProfile;
  @override
  bool get mergeWithExisting;
  @override
  bool get overwriteExisting;
  @override
  bool get validateBeforeRestore;

  /// Create a copy of CloudBackupRestoreConfig
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$CloudBackupRestoreConfigImplCopyWith<_$CloudBackupRestoreConfigImpl>
      get copyWith => throw _privateConstructorUsedError;
}

CloudBackupProvider _$CloudBackupProviderFromJson(Map<String, dynamic> json) {
  return _CloudBackupProvider.fromJson(json);
}

/// @nodoc
mixin _$CloudBackupProvider {
  String get id => throw _privateConstructorUsedError;
  String get name => throw _privateConstructorUsedError;
  String get description => throw _privateConstructorUsedError;
  bool get isAvailable => throw _privateConstructorUsedError;
  bool get isPremium => throw _privateConstructorUsedError;
  int get maxStorageGB => throw _privateConstructorUsedError;
  int get currentStorageGB => throw _privateConstructorUsedError;
  List<String> get supportedFormats => throw _privateConstructorUsedError;
  bool get supportsEncryption => throw _privateConstructorUsedError;
  bool get supportsCompression => throw _privateConstructorUsedError;
  bool get supportsAutomaticBackup => throw _privateConstructorUsedError;

  /// Serializes this CloudBackupProvider to a JSON map.
  Map<String, dynamic> toJson() => throw _privateConstructorUsedError;

  /// Create a copy of CloudBackupProvider
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  $CloudBackupProviderCopyWith<CloudBackupProvider> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $CloudBackupProviderCopyWith<$Res> {
  factory $CloudBackupProviderCopyWith(
          CloudBackupProvider value, $Res Function(CloudBackupProvider) then) =
      _$CloudBackupProviderCopyWithImpl<$Res, CloudBackupProvider>;
  @useResult
  $Res call(
      {String id,
      String name,
      String description,
      bool isAvailable,
      bool isPremium,
      int maxStorageGB,
      int currentStorageGB,
      List<String> supportedFormats,
      bool supportsEncryption,
      bool supportsCompression,
      bool supportsAutomaticBackup});
}

/// @nodoc
class _$CloudBackupProviderCopyWithImpl<$Res, $Val extends CloudBackupProvider>
    implements $CloudBackupProviderCopyWith<$Res> {
  _$CloudBackupProviderCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  /// Create a copy of CloudBackupProvider
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? id = null,
    Object? name = null,
    Object? description = null,
    Object? isAvailable = null,
    Object? isPremium = null,
    Object? maxStorageGB = null,
    Object? currentStorageGB = null,
    Object? supportedFormats = null,
    Object? supportsEncryption = null,
    Object? supportsCompression = null,
    Object? supportsAutomaticBackup = null,
  }) {
    return _then(_value.copyWith(
      id: null == id
          ? _value.id
          : id // ignore: cast_nullable_to_non_nullable
              as String,
      name: null == name
          ? _value.name
          : name // ignore: cast_nullable_to_non_nullable
              as String,
      description: null == description
          ? _value.description
          : description // ignore: cast_nullable_to_non_nullable
              as String,
      isAvailable: null == isAvailable
          ? _value.isAvailable
          : isAvailable // ignore: cast_nullable_to_non_nullable
              as bool,
      isPremium: null == isPremium
          ? _value.isPremium
          : isPremium // ignore: cast_nullable_to_non_nullable
              as bool,
      maxStorageGB: null == maxStorageGB
          ? _value.maxStorageGB
          : maxStorageGB // ignore: cast_nullable_to_non_nullable
              as int,
      currentStorageGB: null == currentStorageGB
          ? _value.currentStorageGB
          : currentStorageGB // ignore: cast_nullable_to_non_nullable
              as int,
      supportedFormats: null == supportedFormats
          ? _value.supportedFormats
          : supportedFormats // ignore: cast_nullable_to_non_nullable
              as List<String>,
      supportsEncryption: null == supportsEncryption
          ? _value.supportsEncryption
          : supportsEncryption // ignore: cast_nullable_to_non_nullable
              as bool,
      supportsCompression: null == supportsCompression
          ? _value.supportsCompression
          : supportsCompression // ignore: cast_nullable_to_non_nullable
              as bool,
      supportsAutomaticBackup: null == supportsAutomaticBackup
          ? _value.supportsAutomaticBackup
          : supportsAutomaticBackup // ignore: cast_nullable_to_non_nullable
              as bool,
    ) as $Val);
  }
}

/// @nodoc
abstract class _$$CloudBackupProviderImplCopyWith<$Res>
    implements $CloudBackupProviderCopyWith<$Res> {
  factory _$$CloudBackupProviderImplCopyWith(_$CloudBackupProviderImpl value,
          $Res Function(_$CloudBackupProviderImpl) then) =
      __$$CloudBackupProviderImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call(
      {String id,
      String name,
      String description,
      bool isAvailable,
      bool isPremium,
      int maxStorageGB,
      int currentStorageGB,
      List<String> supportedFormats,
      bool supportsEncryption,
      bool supportsCompression,
      bool supportsAutomaticBackup});
}

/// @nodoc
class __$$CloudBackupProviderImplCopyWithImpl<$Res>
    extends _$CloudBackupProviderCopyWithImpl<$Res, _$CloudBackupProviderImpl>
    implements _$$CloudBackupProviderImplCopyWith<$Res> {
  __$$CloudBackupProviderImplCopyWithImpl(_$CloudBackupProviderImpl _value,
      $Res Function(_$CloudBackupProviderImpl) _then)
      : super(_value, _then);

  /// Create a copy of CloudBackupProvider
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? id = null,
    Object? name = null,
    Object? description = null,
    Object? isAvailable = null,
    Object? isPremium = null,
    Object? maxStorageGB = null,
    Object? currentStorageGB = null,
    Object? supportedFormats = null,
    Object? supportsEncryption = null,
    Object? supportsCompression = null,
    Object? supportsAutomaticBackup = null,
  }) {
    return _then(_$CloudBackupProviderImpl(
      id: null == id
          ? _value.id
          : id // ignore: cast_nullable_to_non_nullable
              as String,
      name: null == name
          ? _value.name
          : name // ignore: cast_nullable_to_non_nullable
              as String,
      description: null == description
          ? _value.description
          : description // ignore: cast_nullable_to_non_nullable
              as String,
      isAvailable: null == isAvailable
          ? _value.isAvailable
          : isAvailable // ignore: cast_nullable_to_non_nullable
              as bool,
      isPremium: null == isPremium
          ? _value.isPremium
          : isPremium // ignore: cast_nullable_to_non_nullable
              as bool,
      maxStorageGB: null == maxStorageGB
          ? _value.maxStorageGB
          : maxStorageGB // ignore: cast_nullable_to_non_nullable
              as int,
      currentStorageGB: null == currentStorageGB
          ? _value.currentStorageGB
          : currentStorageGB // ignore: cast_nullable_to_non_nullable
              as int,
      supportedFormats: null == supportedFormats
          ? _value._supportedFormats
          : supportedFormats // ignore: cast_nullable_to_non_nullable
              as List<String>,
      supportsEncryption: null == supportsEncryption
          ? _value.supportsEncryption
          : supportsEncryption // ignore: cast_nullable_to_non_nullable
              as bool,
      supportsCompression: null == supportsCompression
          ? _value.supportsCompression
          : supportsCompression // ignore: cast_nullable_to_non_nullable
              as bool,
      supportsAutomaticBackup: null == supportsAutomaticBackup
          ? _value.supportsAutomaticBackup
          : supportsAutomaticBackup // ignore: cast_nullable_to_non_nullable
              as bool,
    ));
  }
}

/// @nodoc
@JsonSerializable()
class _$CloudBackupProviderImpl extends _CloudBackupProvider {
  const _$CloudBackupProviderImpl(
      {required this.id,
      required this.name,
      required this.description,
      required this.isAvailable,
      this.isPremium = false,
      this.maxStorageGB = 0,
      this.currentStorageGB = 0,
      final List<String> supportedFormats = const [],
      this.supportsEncryption = false,
      this.supportsCompression = false,
      this.supportsAutomaticBackup = false})
      : _supportedFormats = supportedFormats,
        super._();

  factory _$CloudBackupProviderImpl.fromJson(Map<String, dynamic> json) =>
      _$$CloudBackupProviderImplFromJson(json);

  @override
  final String id;
  @override
  final String name;
  @override
  final String description;
  @override
  final bool isAvailable;
  @override
  @JsonKey()
  final bool isPremium;
  @override
  @JsonKey()
  final int maxStorageGB;
  @override
  @JsonKey()
  final int currentStorageGB;
  final List<String> _supportedFormats;
  @override
  @JsonKey()
  List<String> get supportedFormats {
    if (_supportedFormats is EqualUnmodifiableListView)
      return _supportedFormats;
    // ignore: implicit_dynamic_type
    return EqualUnmodifiableListView(_supportedFormats);
  }

  @override
  @JsonKey()
  final bool supportsEncryption;
  @override
  @JsonKey()
  final bool supportsCompression;
  @override
  @JsonKey()
  final bool supportsAutomaticBackup;

  @override
  String toString() {
    return 'CloudBackupProvider(id: $id, name: $name, description: $description, isAvailable: $isAvailable, isPremium: $isPremium, maxStorageGB: $maxStorageGB, currentStorageGB: $currentStorageGB, supportedFormats: $supportedFormats, supportsEncryption: $supportsEncryption, supportsCompression: $supportsCompression, supportsAutomaticBackup: $supportsAutomaticBackup)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$CloudBackupProviderImpl &&
            (identical(other.id, id) || other.id == id) &&
            (identical(other.name, name) || other.name == name) &&
            (identical(other.description, description) ||
                other.description == description) &&
            (identical(other.isAvailable, isAvailable) ||
                other.isAvailable == isAvailable) &&
            (identical(other.isPremium, isPremium) ||
                other.isPremium == isPremium) &&
            (identical(other.maxStorageGB, maxStorageGB) ||
                other.maxStorageGB == maxStorageGB) &&
            (identical(other.currentStorageGB, currentStorageGB) ||
                other.currentStorageGB == currentStorageGB) &&
            const DeepCollectionEquality()
                .equals(other._supportedFormats, _supportedFormats) &&
            (identical(other.supportsEncryption, supportsEncryption) ||
                other.supportsEncryption == supportsEncryption) &&
            (identical(other.supportsCompression, supportsCompression) ||
                other.supportsCompression == supportsCompression) &&
            (identical(
                    other.supportsAutomaticBackup, supportsAutomaticBackup) ||
                other.supportsAutomaticBackup == supportsAutomaticBackup));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode => Object.hash(
      runtimeType,
      id,
      name,
      description,
      isAvailable,
      isPremium,
      maxStorageGB,
      currentStorageGB,
      const DeepCollectionEquality().hash(_supportedFormats),
      supportsEncryption,
      supportsCompression,
      supportsAutomaticBackup);

  /// Create a copy of CloudBackupProvider
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$CloudBackupProviderImplCopyWith<_$CloudBackupProviderImpl> get copyWith =>
      __$$CloudBackupProviderImplCopyWithImpl<_$CloudBackupProviderImpl>(
          this, _$identity);

  @override
  Map<String, dynamic> toJson() {
    return _$$CloudBackupProviderImplToJson(
      this,
    );
  }
}

abstract class _CloudBackupProvider extends CloudBackupProvider {
  const factory _CloudBackupProvider(
      {required final String id,
      required final String name,
      required final String description,
      required final bool isAvailable,
      final bool isPremium,
      final int maxStorageGB,
      final int currentStorageGB,
      final List<String> supportedFormats,
      final bool supportsEncryption,
      final bool supportsCompression,
      final bool supportsAutomaticBackup}) = _$CloudBackupProviderImpl;
  const _CloudBackupProvider._() : super._();

  factory _CloudBackupProvider.fromJson(Map<String, dynamic> json) =
      _$CloudBackupProviderImpl.fromJson;

  @override
  String get id;
  @override
  String get name;
  @override
  String get description;
  @override
  bool get isAvailable;
  @override
  bool get isPremium;
  @override
  int get maxStorageGB;
  @override
  int get currentStorageGB;
  @override
  List<String> get supportedFormats;
  @override
  bool get supportsEncryption;
  @override
  bool get supportsCompression;
  @override
  bool get supportsAutomaticBackup;

  /// Create a copy of CloudBackupProvider
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$CloudBackupProviderImplCopyWith<_$CloudBackupProviderImpl> get copyWith =>
      throw _privateConstructorUsedError;
}
