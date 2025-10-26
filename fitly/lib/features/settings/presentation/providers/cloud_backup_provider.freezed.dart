// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'cloud_backup_provider.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

T _$identity<T>(T value) => value;

final _privateConstructorUsedError = UnsupportedError(
    'It seems like you constructed your class using `MyClass._()`. This constructor is only meant to be used by freezed and you are not supposed to need it nor use it.\nPlease check the documentation here for more information: https://github.com/rrousselGit/freezed#adding-getters-and-methods-to-our-models');

/// @nodoc
mixin _$CloudBackupState {
  @optionalTypeArgs
  TResult when<TResult extends Object?>({
    required TResult Function() initial,
    required TResult Function() loading,
    required TResult Function(
            CloudBackupConfig? config,
            CloudBackupStatus? status,
            List<CloudBackupEntry>? history,
            List<CloudBackupProvider>? providers,
            CloudBackupProvider? selectedProvider,
            CloudBackupStatistics? statistics,
            bool isTestingConnection,
            bool isSaving,
            bool isBackingUp,
            bool isRestoring,
            double backupProgress,
            double restoreProgress,
            String? currentOperation,
            CloudConnectionTestResult? connectionTestResult,
            bool isCloudAvailable,
            String? errorMessage,
            String? lastCleanupResult)
        loaded,
    required TResult Function(String errorMessage) error,
  }) =>
      throw _privateConstructorUsedError;
  @optionalTypeArgs
  TResult? whenOrNull<TResult extends Object?>({
    TResult? Function()? initial,
    TResult? Function()? loading,
    TResult? Function(
            CloudBackupConfig? config,
            CloudBackupStatus? status,
            List<CloudBackupEntry>? history,
            List<CloudBackupProvider>? providers,
            CloudBackupProvider? selectedProvider,
            CloudBackupStatistics? statistics,
            bool isTestingConnection,
            bool isSaving,
            bool isBackingUp,
            bool isRestoring,
            double backupProgress,
            double restoreProgress,
            String? currentOperation,
            CloudConnectionTestResult? connectionTestResult,
            bool isCloudAvailable,
            String? errorMessage,
            String? lastCleanupResult)?
        loaded,
    TResult? Function(String errorMessage)? error,
  }) =>
      throw _privateConstructorUsedError;
  @optionalTypeArgs
  TResult maybeWhen<TResult extends Object?>({
    TResult Function()? initial,
    TResult Function()? loading,
    TResult Function(
            CloudBackupConfig? config,
            CloudBackupStatus? status,
            List<CloudBackupEntry>? history,
            List<CloudBackupProvider>? providers,
            CloudBackupProvider? selectedProvider,
            CloudBackupStatistics? statistics,
            bool isTestingConnection,
            bool isSaving,
            bool isBackingUp,
            bool isRestoring,
            double backupProgress,
            double restoreProgress,
            String? currentOperation,
            CloudConnectionTestResult? connectionTestResult,
            bool isCloudAvailable,
            String? errorMessage,
            String? lastCleanupResult)?
        loaded,
    TResult Function(String errorMessage)? error,
    required TResult orElse(),
  }) =>
      throw _privateConstructorUsedError;
  @optionalTypeArgs
  TResult map<TResult extends Object?>({
    required TResult Function(_CloudBackupStateInitial value) initial,
    required TResult Function(_CloudBackupStateLoading value) loading,
    required TResult Function(_CloudBackupStateLoaded value) loaded,
    required TResult Function(_CloudBackupStateError value) error,
  }) =>
      throw _privateConstructorUsedError;
  @optionalTypeArgs
  TResult? mapOrNull<TResult extends Object?>({
    TResult? Function(_CloudBackupStateInitial value)? initial,
    TResult? Function(_CloudBackupStateLoading value)? loading,
    TResult? Function(_CloudBackupStateLoaded value)? loaded,
    TResult? Function(_CloudBackupStateError value)? error,
  }) =>
      throw _privateConstructorUsedError;
  @optionalTypeArgs
  TResult maybeMap<TResult extends Object?>({
    TResult Function(_CloudBackupStateInitial value)? initial,
    TResult Function(_CloudBackupStateLoading value)? loading,
    TResult Function(_CloudBackupStateLoaded value)? loaded,
    TResult Function(_CloudBackupStateError value)? error,
    required TResult orElse(),
  }) =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $CloudBackupStateCopyWith<$Res> {
  factory $CloudBackupStateCopyWith(
          CloudBackupState value, $Res Function(CloudBackupState) then) =
      _$CloudBackupStateCopyWithImpl<$Res, CloudBackupState>;
}

/// @nodoc
class _$CloudBackupStateCopyWithImpl<$Res, $Val extends CloudBackupState>
    implements $CloudBackupStateCopyWith<$Res> {
  _$CloudBackupStateCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  /// Create a copy of CloudBackupState
  /// with the given fields replaced by the non-null parameter values.
}

/// @nodoc
abstract class _$$CloudBackupStateInitialImplCopyWith<$Res> {
  factory _$$CloudBackupStateInitialImplCopyWith(
          _$CloudBackupStateInitialImpl value,
          $Res Function(_$CloudBackupStateInitialImpl) then) =
      __$$CloudBackupStateInitialImplCopyWithImpl<$Res>;
}

/// @nodoc
class __$$CloudBackupStateInitialImplCopyWithImpl<$Res>
    extends _$CloudBackupStateCopyWithImpl<$Res, _$CloudBackupStateInitialImpl>
    implements _$$CloudBackupStateInitialImplCopyWith<$Res> {
  __$$CloudBackupStateInitialImplCopyWithImpl(
      _$CloudBackupStateInitialImpl _value,
      $Res Function(_$CloudBackupStateInitialImpl) _then)
      : super(_value, _then);

  /// Create a copy of CloudBackupState
  /// with the given fields replaced by the non-null parameter values.
}

/// @nodoc

class _$CloudBackupStateInitialImpl extends _CloudBackupStateInitial {
  const _$CloudBackupStateInitialImpl() : super._();

  @override
  String toString() {
    return 'CloudBackupState.initial()';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$CloudBackupStateInitialImpl);
  }

  @override
  int get hashCode => runtimeType.hashCode;

  @override
  @optionalTypeArgs
  TResult when<TResult extends Object?>({
    required TResult Function() initial,
    required TResult Function() loading,
    required TResult Function(
            CloudBackupConfig? config,
            CloudBackupStatus? status,
            List<CloudBackupEntry>? history,
            List<CloudBackupProvider>? providers,
            CloudBackupProvider? selectedProvider,
            CloudBackupStatistics? statistics,
            bool isTestingConnection,
            bool isSaving,
            bool isBackingUp,
            bool isRestoring,
            double backupProgress,
            double restoreProgress,
            String? currentOperation,
            CloudConnectionTestResult? connectionTestResult,
            bool isCloudAvailable,
            String? errorMessage,
            String? lastCleanupResult)
        loaded,
    required TResult Function(String errorMessage) error,
  }) {
    return initial();
  }

  @override
  @optionalTypeArgs
  TResult? whenOrNull<TResult extends Object?>({
    TResult? Function()? initial,
    TResult? Function()? loading,
    TResult? Function(
            CloudBackupConfig? config,
            CloudBackupStatus? status,
            List<CloudBackupEntry>? history,
            List<CloudBackupProvider>? providers,
            CloudBackupProvider? selectedProvider,
            CloudBackupStatistics? statistics,
            bool isTestingConnection,
            bool isSaving,
            bool isBackingUp,
            bool isRestoring,
            double backupProgress,
            double restoreProgress,
            String? currentOperation,
            CloudConnectionTestResult? connectionTestResult,
            bool isCloudAvailable,
            String? errorMessage,
            String? lastCleanupResult)?
        loaded,
    TResult? Function(String errorMessage)? error,
  }) {
    return initial?.call();
  }

  @override
  @optionalTypeArgs
  TResult maybeWhen<TResult extends Object?>({
    TResult Function()? initial,
    TResult Function()? loading,
    TResult Function(
            CloudBackupConfig? config,
            CloudBackupStatus? status,
            List<CloudBackupEntry>? history,
            List<CloudBackupProvider>? providers,
            CloudBackupProvider? selectedProvider,
            CloudBackupStatistics? statistics,
            bool isTestingConnection,
            bool isSaving,
            bool isBackingUp,
            bool isRestoring,
            double backupProgress,
            double restoreProgress,
            String? currentOperation,
            CloudConnectionTestResult? connectionTestResult,
            bool isCloudAvailable,
            String? errorMessage,
            String? lastCleanupResult)?
        loaded,
    TResult Function(String errorMessage)? error,
    required TResult orElse(),
  }) {
    if (initial != null) {
      return initial();
    }
    return orElse();
  }

  @override
  @optionalTypeArgs
  TResult map<TResult extends Object?>({
    required TResult Function(_CloudBackupStateInitial value) initial,
    required TResult Function(_CloudBackupStateLoading value) loading,
    required TResult Function(_CloudBackupStateLoaded value) loaded,
    required TResult Function(_CloudBackupStateError value) error,
  }) {
    return initial(this);
  }

  @override
  @optionalTypeArgs
  TResult? mapOrNull<TResult extends Object?>({
    TResult? Function(_CloudBackupStateInitial value)? initial,
    TResult? Function(_CloudBackupStateLoading value)? loading,
    TResult? Function(_CloudBackupStateLoaded value)? loaded,
    TResult? Function(_CloudBackupStateError value)? error,
  }) {
    return initial?.call(this);
  }

  @override
  @optionalTypeArgs
  TResult maybeMap<TResult extends Object?>({
    TResult Function(_CloudBackupStateInitial value)? initial,
    TResult Function(_CloudBackupStateLoading value)? loading,
    TResult Function(_CloudBackupStateLoaded value)? loaded,
    TResult Function(_CloudBackupStateError value)? error,
    required TResult orElse(),
  }) {
    if (initial != null) {
      return initial(this);
    }
    return orElse();
  }
}

abstract class _CloudBackupStateInitial extends CloudBackupState {
  const factory _CloudBackupStateInitial() = _$CloudBackupStateInitialImpl;
  const _CloudBackupStateInitial._() : super._();
}

/// @nodoc
abstract class _$$CloudBackupStateLoadingImplCopyWith<$Res> {
  factory _$$CloudBackupStateLoadingImplCopyWith(
          _$CloudBackupStateLoadingImpl value,
          $Res Function(_$CloudBackupStateLoadingImpl) then) =
      __$$CloudBackupStateLoadingImplCopyWithImpl<$Res>;
}

/// @nodoc
class __$$CloudBackupStateLoadingImplCopyWithImpl<$Res>
    extends _$CloudBackupStateCopyWithImpl<$Res, _$CloudBackupStateLoadingImpl>
    implements _$$CloudBackupStateLoadingImplCopyWith<$Res> {
  __$$CloudBackupStateLoadingImplCopyWithImpl(
      _$CloudBackupStateLoadingImpl _value,
      $Res Function(_$CloudBackupStateLoadingImpl) _then)
      : super(_value, _then);

  /// Create a copy of CloudBackupState
  /// with the given fields replaced by the non-null parameter values.
}

/// @nodoc

class _$CloudBackupStateLoadingImpl extends _CloudBackupStateLoading {
  const _$CloudBackupStateLoadingImpl() : super._();

  @override
  String toString() {
    return 'CloudBackupState.loading()';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$CloudBackupStateLoadingImpl);
  }

  @override
  int get hashCode => runtimeType.hashCode;

  @override
  @optionalTypeArgs
  TResult when<TResult extends Object?>({
    required TResult Function() initial,
    required TResult Function() loading,
    required TResult Function(
            CloudBackupConfig? config,
            CloudBackupStatus? status,
            List<CloudBackupEntry>? history,
            List<CloudBackupProvider>? providers,
            CloudBackupProvider? selectedProvider,
            CloudBackupStatistics? statistics,
            bool isTestingConnection,
            bool isSaving,
            bool isBackingUp,
            bool isRestoring,
            double backupProgress,
            double restoreProgress,
            String? currentOperation,
            CloudConnectionTestResult? connectionTestResult,
            bool isCloudAvailable,
            String? errorMessage,
            String? lastCleanupResult)
        loaded,
    required TResult Function(String errorMessage) error,
  }) {
    return loading();
  }

  @override
  @optionalTypeArgs
  TResult? whenOrNull<TResult extends Object?>({
    TResult? Function()? initial,
    TResult? Function()? loading,
    TResult? Function(
            CloudBackupConfig? config,
            CloudBackupStatus? status,
            List<CloudBackupEntry>? history,
            List<CloudBackupProvider>? providers,
            CloudBackupProvider? selectedProvider,
            CloudBackupStatistics? statistics,
            bool isTestingConnection,
            bool isSaving,
            bool isBackingUp,
            bool isRestoring,
            double backupProgress,
            double restoreProgress,
            String? currentOperation,
            CloudConnectionTestResult? connectionTestResult,
            bool isCloudAvailable,
            String? errorMessage,
            String? lastCleanupResult)?
        loaded,
    TResult? Function(String errorMessage)? error,
  }) {
    return loading?.call();
  }

  @override
  @optionalTypeArgs
  TResult maybeWhen<TResult extends Object?>({
    TResult Function()? initial,
    TResult Function()? loading,
    TResult Function(
            CloudBackupConfig? config,
            CloudBackupStatus? status,
            List<CloudBackupEntry>? history,
            List<CloudBackupProvider>? providers,
            CloudBackupProvider? selectedProvider,
            CloudBackupStatistics? statistics,
            bool isTestingConnection,
            bool isSaving,
            bool isBackingUp,
            bool isRestoring,
            double backupProgress,
            double restoreProgress,
            String? currentOperation,
            CloudConnectionTestResult? connectionTestResult,
            bool isCloudAvailable,
            String? errorMessage,
            String? lastCleanupResult)?
        loaded,
    TResult Function(String errorMessage)? error,
    required TResult orElse(),
  }) {
    if (loading != null) {
      return loading();
    }
    return orElse();
  }

  @override
  @optionalTypeArgs
  TResult map<TResult extends Object?>({
    required TResult Function(_CloudBackupStateInitial value) initial,
    required TResult Function(_CloudBackupStateLoading value) loading,
    required TResult Function(_CloudBackupStateLoaded value) loaded,
    required TResult Function(_CloudBackupStateError value) error,
  }) {
    return loading(this);
  }

  @override
  @optionalTypeArgs
  TResult? mapOrNull<TResult extends Object?>({
    TResult? Function(_CloudBackupStateInitial value)? initial,
    TResult? Function(_CloudBackupStateLoading value)? loading,
    TResult? Function(_CloudBackupStateLoaded value)? loaded,
    TResult? Function(_CloudBackupStateError value)? error,
  }) {
    return loading?.call(this);
  }

  @override
  @optionalTypeArgs
  TResult maybeMap<TResult extends Object?>({
    TResult Function(_CloudBackupStateInitial value)? initial,
    TResult Function(_CloudBackupStateLoading value)? loading,
    TResult Function(_CloudBackupStateLoaded value)? loaded,
    TResult Function(_CloudBackupStateError value)? error,
    required TResult orElse(),
  }) {
    if (loading != null) {
      return loading(this);
    }
    return orElse();
  }
}

abstract class _CloudBackupStateLoading extends CloudBackupState {
  const factory _CloudBackupStateLoading() = _$CloudBackupStateLoadingImpl;
  const _CloudBackupStateLoading._() : super._();
}

/// @nodoc
abstract class _$$CloudBackupStateLoadedImplCopyWith<$Res> {
  factory _$$CloudBackupStateLoadedImplCopyWith(
          _$CloudBackupStateLoadedImpl value,
          $Res Function(_$CloudBackupStateLoadedImpl) then) =
      __$$CloudBackupStateLoadedImplCopyWithImpl<$Res>;
  @useResult
  $Res call(
      {CloudBackupConfig? config,
      CloudBackupStatus? status,
      List<CloudBackupEntry>? history,
      List<CloudBackupProvider>? providers,
      CloudBackupProvider? selectedProvider,
      CloudBackupStatistics? statistics,
      bool isTestingConnection,
      bool isSaving,
      bool isBackingUp,
      bool isRestoring,
      double backupProgress,
      double restoreProgress,
      String? currentOperation,
      CloudConnectionTestResult? connectionTestResult,
      bool isCloudAvailable,
      String? errorMessage,
      String? lastCleanupResult});

  $CloudBackupConfigCopyWith<$Res>? get config;
  $CloudBackupStatusCopyWith<$Res>? get status;
}

/// @nodoc
class __$$CloudBackupStateLoadedImplCopyWithImpl<$Res>
    extends _$CloudBackupStateCopyWithImpl<$Res, _$CloudBackupStateLoadedImpl>
    implements _$$CloudBackupStateLoadedImplCopyWith<$Res> {
  __$$CloudBackupStateLoadedImplCopyWithImpl(
      _$CloudBackupStateLoadedImpl _value,
      $Res Function(_$CloudBackupStateLoadedImpl) _then)
      : super(_value, _then);

  /// Create a copy of CloudBackupState
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? config = freezed,
    Object? status = freezed,
    Object? history = freezed,
    Object? providers = freezed,
    Object? selectedProvider = freezed,
    Object? statistics = freezed,
    Object? isTestingConnection = null,
    Object? isSaving = null,
    Object? isBackingUp = null,
    Object? isRestoring = null,
    Object? backupProgress = null,
    Object? restoreProgress = null,
    Object? currentOperation = freezed,
    Object? connectionTestResult = freezed,
    Object? isCloudAvailable = null,
    Object? errorMessage = freezed,
    Object? lastCleanupResult = freezed,
  }) {
    return _then(_$CloudBackupStateLoadedImpl(
      config: freezed == config
          ? _value.config
          : config // ignore: cast_nullable_to_non_nullable
              as CloudBackupConfig?,
      status: freezed == status
          ? _value.status
          : status // ignore: cast_nullable_to_non_nullable
              as CloudBackupStatus?,
      history: freezed == history
          ? _value._history
          : history // ignore: cast_nullable_to_non_nullable
              as List<CloudBackupEntry>?,
      providers: freezed == providers
          ? _value._providers
          : providers // ignore: cast_nullable_to_non_nullable
              as List<CloudBackupProvider>?,
      selectedProvider: freezed == selectedProvider
          ? _value.selectedProvider
          : selectedProvider // ignore: cast_nullable_to_non_nullable
              as CloudBackupProvider?,
      statistics: freezed == statistics
          ? _value.statistics
          : statistics // ignore: cast_nullable_to_non_nullable
              as CloudBackupStatistics?,
      isTestingConnection: null == isTestingConnection
          ? _value.isTestingConnection
          : isTestingConnection // ignore: cast_nullable_to_non_nullable
              as bool,
      isSaving: null == isSaving
          ? _value.isSaving
          : isSaving // ignore: cast_nullable_to_non_nullable
              as bool,
      isBackingUp: null == isBackingUp
          ? _value.isBackingUp
          : isBackingUp // ignore: cast_nullable_to_non_nullable
              as bool,
      isRestoring: null == isRestoring
          ? _value.isRestoring
          : isRestoring // ignore: cast_nullable_to_non_nullable
              as bool,
      backupProgress: null == backupProgress
          ? _value.backupProgress
          : backupProgress // ignore: cast_nullable_to_non_nullable
              as double,
      restoreProgress: null == restoreProgress
          ? _value.restoreProgress
          : restoreProgress // ignore: cast_nullable_to_non_nullable
              as double,
      currentOperation: freezed == currentOperation
          ? _value.currentOperation
          : currentOperation // ignore: cast_nullable_to_non_nullable
              as String?,
      connectionTestResult: freezed == connectionTestResult
          ? _value.connectionTestResult
          : connectionTestResult // ignore: cast_nullable_to_non_nullable
              as CloudConnectionTestResult?,
      isCloudAvailable: null == isCloudAvailable
          ? _value.isCloudAvailable
          : isCloudAvailable // ignore: cast_nullable_to_non_nullable
              as bool,
      errorMessage: freezed == errorMessage
          ? _value.errorMessage
          : errorMessage // ignore: cast_nullable_to_non_nullable
              as String?,
      lastCleanupResult: freezed == lastCleanupResult
          ? _value.lastCleanupResult
          : lastCleanupResult // ignore: cast_nullable_to_non_nullable
              as String?,
    ));
  }

  /// Create a copy of CloudBackupState
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
  $CloudBackupConfigCopyWith<$Res>? get config {
    if (_value.config == null) {
      return null;
    }

    return $CloudBackupConfigCopyWith<$Res>(_value.config!, (value) {
      return _then(_value.copyWith(config: value));
    });
  }

  /// Create a copy of CloudBackupState
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
  $CloudBackupStatusCopyWith<$Res>? get status {
    if (_value.status == null) {
      return null;
    }

    return $CloudBackupStatusCopyWith<$Res>(_value.status!, (value) {
      return _then(_value.copyWith(status: value));
    });
  }
}

/// @nodoc

class _$CloudBackupStateLoadedImpl extends _CloudBackupStateLoaded {
  const _$CloudBackupStateLoadedImpl(
      {this.config,
      this.status,
      final List<CloudBackupEntry>? history,
      final List<CloudBackupProvider>? providers,
      this.selectedProvider,
      this.statistics,
      this.isTestingConnection = false,
      this.isSaving = false,
      this.isBackingUp = false,
      this.isRestoring = false,
      this.backupProgress = 0.0,
      this.restoreProgress = 0.0,
      this.currentOperation,
      this.connectionTestResult,
      this.isCloudAvailable = false,
      this.errorMessage,
      this.lastCleanupResult})
      : _history = history,
        _providers = providers,
        super._();

  @override
  final CloudBackupConfig? config;
  @override
  final CloudBackupStatus? status;
  final List<CloudBackupEntry>? _history;
  @override
  List<CloudBackupEntry>? get history {
    final value = _history;
    if (value == null) return null;
    if (_history is EqualUnmodifiableListView) return _history;
    // ignore: implicit_dynamic_type
    return EqualUnmodifiableListView(value);
  }

  final List<CloudBackupProvider>? _providers;
  @override
  List<CloudBackupProvider>? get providers {
    final value = _providers;
    if (value == null) return null;
    if (_providers is EqualUnmodifiableListView) return _providers;
    // ignore: implicit_dynamic_type
    return EqualUnmodifiableListView(value);
  }

  @override
  final CloudBackupProvider? selectedProvider;
  @override
  final CloudBackupStatistics? statistics;
  @override
  @JsonKey()
  final bool isTestingConnection;
  @override
  @JsonKey()
  final bool isSaving;
  @override
  @JsonKey()
  final bool isBackingUp;
  @override
  @JsonKey()
  final bool isRestoring;
  @override
  @JsonKey()
  final double backupProgress;
  @override
  @JsonKey()
  final double restoreProgress;
  @override
  final String? currentOperation;
  @override
  final CloudConnectionTestResult? connectionTestResult;
  @override
  @JsonKey()
  final bool isCloudAvailable;
  @override
  final String? errorMessage;
  @override
  final String? lastCleanupResult;

  @override
  String toString() {
    return 'CloudBackupState.loaded(config: $config, status: $status, history: $history, providers: $providers, selectedProvider: $selectedProvider, statistics: $statistics, isTestingConnection: $isTestingConnection, isSaving: $isSaving, isBackingUp: $isBackingUp, isRestoring: $isRestoring, backupProgress: $backupProgress, restoreProgress: $restoreProgress, currentOperation: $currentOperation, connectionTestResult: $connectionTestResult, isCloudAvailable: $isCloudAvailable, errorMessage: $errorMessage, lastCleanupResult: $lastCleanupResult)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$CloudBackupStateLoadedImpl &&
            (identical(other.config, config) || other.config == config) &&
            (identical(other.status, status) || other.status == status) &&
            const DeepCollectionEquality().equals(other._history, _history) &&
            const DeepCollectionEquality()
                .equals(other._providers, _providers) &&
            (identical(other.selectedProvider, selectedProvider) ||
                other.selectedProvider == selectedProvider) &&
            (identical(other.statistics, statistics) ||
                other.statistics == statistics) &&
            (identical(other.isTestingConnection, isTestingConnection) ||
                other.isTestingConnection == isTestingConnection) &&
            (identical(other.isSaving, isSaving) ||
                other.isSaving == isSaving) &&
            (identical(other.isBackingUp, isBackingUp) ||
                other.isBackingUp == isBackingUp) &&
            (identical(other.isRestoring, isRestoring) ||
                other.isRestoring == isRestoring) &&
            (identical(other.backupProgress, backupProgress) ||
                other.backupProgress == backupProgress) &&
            (identical(other.restoreProgress, restoreProgress) ||
                other.restoreProgress == restoreProgress) &&
            (identical(other.currentOperation, currentOperation) ||
                other.currentOperation == currentOperation) &&
            (identical(other.connectionTestResult, connectionTestResult) ||
                other.connectionTestResult == connectionTestResult) &&
            (identical(other.isCloudAvailable, isCloudAvailable) ||
                other.isCloudAvailable == isCloudAvailable) &&
            (identical(other.errorMessage, errorMessage) ||
                other.errorMessage == errorMessage) &&
            (identical(other.lastCleanupResult, lastCleanupResult) ||
                other.lastCleanupResult == lastCleanupResult));
  }

  @override
  int get hashCode => Object.hash(
      runtimeType,
      config,
      status,
      const DeepCollectionEquality().hash(_history),
      const DeepCollectionEquality().hash(_providers),
      selectedProvider,
      statistics,
      isTestingConnection,
      isSaving,
      isBackingUp,
      isRestoring,
      backupProgress,
      restoreProgress,
      currentOperation,
      connectionTestResult,
      isCloudAvailable,
      errorMessage,
      lastCleanupResult);

  /// Create a copy of CloudBackupState
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$CloudBackupStateLoadedImplCopyWith<_$CloudBackupStateLoadedImpl>
      get copyWith => __$$CloudBackupStateLoadedImplCopyWithImpl<
          _$CloudBackupStateLoadedImpl>(this, _$identity);

  @override
  @optionalTypeArgs
  TResult when<TResult extends Object?>({
    required TResult Function() initial,
    required TResult Function() loading,
    required TResult Function(
            CloudBackupConfig? config,
            CloudBackupStatus? status,
            List<CloudBackupEntry>? history,
            List<CloudBackupProvider>? providers,
            CloudBackupProvider? selectedProvider,
            CloudBackupStatistics? statistics,
            bool isTestingConnection,
            bool isSaving,
            bool isBackingUp,
            bool isRestoring,
            double backupProgress,
            double restoreProgress,
            String? currentOperation,
            CloudConnectionTestResult? connectionTestResult,
            bool isCloudAvailable,
            String? errorMessage,
            String? lastCleanupResult)
        loaded,
    required TResult Function(String errorMessage) error,
  }) {
    return loaded(
        config,
        status,
        history,
        providers,
        selectedProvider,
        statistics,
        isTestingConnection,
        isSaving,
        isBackingUp,
        isRestoring,
        backupProgress,
        restoreProgress,
        currentOperation,
        connectionTestResult,
        isCloudAvailable,
        errorMessage,
        lastCleanupResult);
  }

  @override
  @optionalTypeArgs
  TResult? whenOrNull<TResult extends Object?>({
    TResult? Function()? initial,
    TResult? Function()? loading,
    TResult? Function(
            CloudBackupConfig? config,
            CloudBackupStatus? status,
            List<CloudBackupEntry>? history,
            List<CloudBackupProvider>? providers,
            CloudBackupProvider? selectedProvider,
            CloudBackupStatistics? statistics,
            bool isTestingConnection,
            bool isSaving,
            bool isBackingUp,
            bool isRestoring,
            double backupProgress,
            double restoreProgress,
            String? currentOperation,
            CloudConnectionTestResult? connectionTestResult,
            bool isCloudAvailable,
            String? errorMessage,
            String? lastCleanupResult)?
        loaded,
    TResult? Function(String errorMessage)? error,
  }) {
    return loaded?.call(
        config,
        status,
        history,
        providers,
        selectedProvider,
        statistics,
        isTestingConnection,
        isSaving,
        isBackingUp,
        isRestoring,
        backupProgress,
        restoreProgress,
        currentOperation,
        connectionTestResult,
        isCloudAvailable,
        errorMessage,
        lastCleanupResult);
  }

  @override
  @optionalTypeArgs
  TResult maybeWhen<TResult extends Object?>({
    TResult Function()? initial,
    TResult Function()? loading,
    TResult Function(
            CloudBackupConfig? config,
            CloudBackupStatus? status,
            List<CloudBackupEntry>? history,
            List<CloudBackupProvider>? providers,
            CloudBackupProvider? selectedProvider,
            CloudBackupStatistics? statistics,
            bool isTestingConnection,
            bool isSaving,
            bool isBackingUp,
            bool isRestoring,
            double backupProgress,
            double restoreProgress,
            String? currentOperation,
            CloudConnectionTestResult? connectionTestResult,
            bool isCloudAvailable,
            String? errorMessage,
            String? lastCleanupResult)?
        loaded,
    TResult Function(String errorMessage)? error,
    required TResult orElse(),
  }) {
    if (loaded != null) {
      return loaded(
          config,
          status,
          history,
          providers,
          selectedProvider,
          statistics,
          isTestingConnection,
          isSaving,
          isBackingUp,
          isRestoring,
          backupProgress,
          restoreProgress,
          currentOperation,
          connectionTestResult,
          isCloudAvailable,
          errorMessage,
          lastCleanupResult);
    }
    return orElse();
  }

  @override
  @optionalTypeArgs
  TResult map<TResult extends Object?>({
    required TResult Function(_CloudBackupStateInitial value) initial,
    required TResult Function(_CloudBackupStateLoading value) loading,
    required TResult Function(_CloudBackupStateLoaded value) loaded,
    required TResult Function(_CloudBackupStateError value) error,
  }) {
    return loaded(this);
  }

  @override
  @optionalTypeArgs
  TResult? mapOrNull<TResult extends Object?>({
    TResult? Function(_CloudBackupStateInitial value)? initial,
    TResult? Function(_CloudBackupStateLoading value)? loading,
    TResult? Function(_CloudBackupStateLoaded value)? loaded,
    TResult? Function(_CloudBackupStateError value)? error,
  }) {
    return loaded?.call(this);
  }

  @override
  @optionalTypeArgs
  TResult maybeMap<TResult extends Object?>({
    TResult Function(_CloudBackupStateInitial value)? initial,
    TResult Function(_CloudBackupStateLoading value)? loading,
    TResult Function(_CloudBackupStateLoaded value)? loaded,
    TResult Function(_CloudBackupStateError value)? error,
    required TResult orElse(),
  }) {
    if (loaded != null) {
      return loaded(this);
    }
    return orElse();
  }
}

abstract class _CloudBackupStateLoaded extends CloudBackupState {
  const factory _CloudBackupStateLoaded(
      {final CloudBackupConfig? config,
      final CloudBackupStatus? status,
      final List<CloudBackupEntry>? history,
      final List<CloudBackupProvider>? providers,
      final CloudBackupProvider? selectedProvider,
      final CloudBackupStatistics? statistics,
      final bool isTestingConnection,
      final bool isSaving,
      final bool isBackingUp,
      final bool isRestoring,
      final double backupProgress,
      final double restoreProgress,
      final String? currentOperation,
      final CloudConnectionTestResult? connectionTestResult,
      final bool isCloudAvailable,
      final String? errorMessage,
      final String? lastCleanupResult}) = _$CloudBackupStateLoadedImpl;
  const _CloudBackupStateLoaded._() : super._();

  CloudBackupConfig? get config;
  CloudBackupStatus? get status;
  List<CloudBackupEntry>? get history;
  List<CloudBackupProvider>? get providers;
  CloudBackupProvider? get selectedProvider;
  CloudBackupStatistics? get statistics;
  bool get isTestingConnection;
  bool get isSaving;
  bool get isBackingUp;
  bool get isRestoring;
  double get backupProgress;
  double get restoreProgress;
  String? get currentOperation;
  CloudConnectionTestResult? get connectionTestResult;
  bool get isCloudAvailable;
  String? get errorMessage;
  String? get lastCleanupResult;

  /// Create a copy of CloudBackupState
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$CloudBackupStateLoadedImplCopyWith<_$CloudBackupStateLoadedImpl>
      get copyWith => throw _privateConstructorUsedError;
}

/// @nodoc
abstract class _$$CloudBackupStateErrorImplCopyWith<$Res> {
  factory _$$CloudBackupStateErrorImplCopyWith(
          _$CloudBackupStateErrorImpl value,
          $Res Function(_$CloudBackupStateErrorImpl) then) =
      __$$CloudBackupStateErrorImplCopyWithImpl<$Res>;
  @useResult
  $Res call({String errorMessage});
}

/// @nodoc
class __$$CloudBackupStateErrorImplCopyWithImpl<$Res>
    extends _$CloudBackupStateCopyWithImpl<$Res, _$CloudBackupStateErrorImpl>
    implements _$$CloudBackupStateErrorImplCopyWith<$Res> {
  __$$CloudBackupStateErrorImplCopyWithImpl(_$CloudBackupStateErrorImpl _value,
      $Res Function(_$CloudBackupStateErrorImpl) _then)
      : super(_value, _then);

  /// Create a copy of CloudBackupState
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? errorMessage = null,
  }) {
    return _then(_$CloudBackupStateErrorImpl(
      errorMessage: null == errorMessage
          ? _value.errorMessage
          : errorMessage // ignore: cast_nullable_to_non_nullable
              as String,
    ));
  }
}

/// @nodoc

class _$CloudBackupStateErrorImpl extends _CloudBackupStateError {
  const _$CloudBackupStateErrorImpl({required this.errorMessage}) : super._();

  @override
  final String errorMessage;

  @override
  String toString() {
    return 'CloudBackupState.error(errorMessage: $errorMessage)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$CloudBackupStateErrorImpl &&
            (identical(other.errorMessage, errorMessage) ||
                other.errorMessage == errorMessage));
  }

  @override
  int get hashCode => Object.hash(runtimeType, errorMessage);

  /// Create a copy of CloudBackupState
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$CloudBackupStateErrorImplCopyWith<_$CloudBackupStateErrorImpl>
      get copyWith => __$$CloudBackupStateErrorImplCopyWithImpl<
          _$CloudBackupStateErrorImpl>(this, _$identity);

  @override
  @optionalTypeArgs
  TResult when<TResult extends Object?>({
    required TResult Function() initial,
    required TResult Function() loading,
    required TResult Function(
            CloudBackupConfig? config,
            CloudBackupStatus? status,
            List<CloudBackupEntry>? history,
            List<CloudBackupProvider>? providers,
            CloudBackupProvider? selectedProvider,
            CloudBackupStatistics? statistics,
            bool isTestingConnection,
            bool isSaving,
            bool isBackingUp,
            bool isRestoring,
            double backupProgress,
            double restoreProgress,
            String? currentOperation,
            CloudConnectionTestResult? connectionTestResult,
            bool isCloudAvailable,
            String? errorMessage,
            String? lastCleanupResult)
        loaded,
    required TResult Function(String errorMessage) error,
  }) {
    return error(errorMessage);
  }

  @override
  @optionalTypeArgs
  TResult? whenOrNull<TResult extends Object?>({
    TResult? Function()? initial,
    TResult? Function()? loading,
    TResult? Function(
            CloudBackupConfig? config,
            CloudBackupStatus? status,
            List<CloudBackupEntry>? history,
            List<CloudBackupProvider>? providers,
            CloudBackupProvider? selectedProvider,
            CloudBackupStatistics? statistics,
            bool isTestingConnection,
            bool isSaving,
            bool isBackingUp,
            bool isRestoring,
            double backupProgress,
            double restoreProgress,
            String? currentOperation,
            CloudConnectionTestResult? connectionTestResult,
            bool isCloudAvailable,
            String? errorMessage,
            String? lastCleanupResult)?
        loaded,
    TResult? Function(String errorMessage)? error,
  }) {
    return error?.call(errorMessage);
  }

  @override
  @optionalTypeArgs
  TResult maybeWhen<TResult extends Object?>({
    TResult Function()? initial,
    TResult Function()? loading,
    TResult Function(
            CloudBackupConfig? config,
            CloudBackupStatus? status,
            List<CloudBackupEntry>? history,
            List<CloudBackupProvider>? providers,
            CloudBackupProvider? selectedProvider,
            CloudBackupStatistics? statistics,
            bool isTestingConnection,
            bool isSaving,
            bool isBackingUp,
            bool isRestoring,
            double backupProgress,
            double restoreProgress,
            String? currentOperation,
            CloudConnectionTestResult? connectionTestResult,
            bool isCloudAvailable,
            String? errorMessage,
            String? lastCleanupResult)?
        loaded,
    TResult Function(String errorMessage)? error,
    required TResult orElse(),
  }) {
    if (error != null) {
      return error(errorMessage);
    }
    return orElse();
  }

  @override
  @optionalTypeArgs
  TResult map<TResult extends Object?>({
    required TResult Function(_CloudBackupStateInitial value) initial,
    required TResult Function(_CloudBackupStateLoading value) loading,
    required TResult Function(_CloudBackupStateLoaded value) loaded,
    required TResult Function(_CloudBackupStateError value) error,
  }) {
    return error(this);
  }

  @override
  @optionalTypeArgs
  TResult? mapOrNull<TResult extends Object?>({
    TResult? Function(_CloudBackupStateInitial value)? initial,
    TResult? Function(_CloudBackupStateLoading value)? loading,
    TResult? Function(_CloudBackupStateLoaded value)? loaded,
    TResult? Function(_CloudBackupStateError value)? error,
  }) {
    return error?.call(this);
  }

  @override
  @optionalTypeArgs
  TResult maybeMap<TResult extends Object?>({
    TResult Function(_CloudBackupStateInitial value)? initial,
    TResult Function(_CloudBackupStateLoading value)? loading,
    TResult Function(_CloudBackupStateLoaded value)? loaded,
    TResult Function(_CloudBackupStateError value)? error,
    required TResult orElse(),
  }) {
    if (error != null) {
      return error(this);
    }
    return orElse();
  }
}

abstract class _CloudBackupStateError extends CloudBackupState {
  const factory _CloudBackupStateError({required final String errorMessage}) =
      _$CloudBackupStateErrorImpl;
  const _CloudBackupStateError._() : super._();

  String get errorMessage;

  /// Create a copy of CloudBackupState
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$CloudBackupStateErrorImplCopyWith<_$CloudBackupStateErrorImpl>
      get copyWith => throw _privateConstructorUsedError;
}
