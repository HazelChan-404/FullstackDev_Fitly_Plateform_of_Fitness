// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'data_export_model.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

T _$identity<T>(T value) => value;

final _privateConstructorUsedError = UnsupportedError(
    'It seems like you constructed your class using `MyClass._()`. This constructor is only meant to be used by freezed and you are not supposed to need it nor use it.\nPlease check the documentation here for more information: https://github.com/rrousselGit/freezed#adding-getters-and-methods-to-our-models');

/// @nodoc
mixin _$ExportFormat {
  @optionalTypeArgs
  TResult when<TResult extends Object?>({
    required TResult Function() json,
    required TResult Function() csv,
  }) =>
      throw _privateConstructorUsedError;
  @optionalTypeArgs
  TResult? whenOrNull<TResult extends Object?>({
    TResult? Function()? json,
    TResult? Function()? csv,
  }) =>
      throw _privateConstructorUsedError;
  @optionalTypeArgs
  TResult maybeWhen<TResult extends Object?>({
    TResult Function()? json,
    TResult Function()? csv,
    required TResult orElse(),
  }) =>
      throw _privateConstructorUsedError;
  @optionalTypeArgs
  TResult map<TResult extends Object?>({
    required TResult Function(_JsonFormat value) json,
    required TResult Function(_CsvFormat value) csv,
  }) =>
      throw _privateConstructorUsedError;
  @optionalTypeArgs
  TResult? mapOrNull<TResult extends Object?>({
    TResult? Function(_JsonFormat value)? json,
    TResult? Function(_CsvFormat value)? csv,
  }) =>
      throw _privateConstructorUsedError;
  @optionalTypeArgs
  TResult maybeMap<TResult extends Object?>({
    TResult Function(_JsonFormat value)? json,
    TResult Function(_CsvFormat value)? csv,
    required TResult orElse(),
  }) =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $ExportFormatCopyWith<$Res> {
  factory $ExportFormatCopyWith(
          ExportFormat value, $Res Function(ExportFormat) then) =
      _$ExportFormatCopyWithImpl<$Res, ExportFormat>;
}

/// @nodoc
class _$ExportFormatCopyWithImpl<$Res, $Val extends ExportFormat>
    implements $ExportFormatCopyWith<$Res> {
  _$ExportFormatCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  /// Create a copy of ExportFormat
  /// with the given fields replaced by the non-null parameter values.
}

/// @nodoc
abstract class _$$JsonFormatImplCopyWith<$Res> {
  factory _$$JsonFormatImplCopyWith(
          _$JsonFormatImpl value, $Res Function(_$JsonFormatImpl) then) =
      __$$JsonFormatImplCopyWithImpl<$Res>;
}

/// @nodoc
class __$$JsonFormatImplCopyWithImpl<$Res>
    extends _$ExportFormatCopyWithImpl<$Res, _$JsonFormatImpl>
    implements _$$JsonFormatImplCopyWith<$Res> {
  __$$JsonFormatImplCopyWithImpl(
      _$JsonFormatImpl _value, $Res Function(_$JsonFormatImpl) _then)
      : super(_value, _then);

  /// Create a copy of ExportFormat
  /// with the given fields replaced by the non-null parameter values.
}

/// @nodoc

class _$JsonFormatImpl extends _JsonFormat {
  const _$JsonFormatImpl() : super._();

  @override
  String toString() {
    return 'ExportFormat.json()';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType && other is _$JsonFormatImpl);
  }

  @override
  int get hashCode => runtimeType.hashCode;

  @override
  @optionalTypeArgs
  TResult when<TResult extends Object?>({
    required TResult Function() json,
    required TResult Function() csv,
  }) {
    return json();
  }

  @override
  @optionalTypeArgs
  TResult? whenOrNull<TResult extends Object?>({
    TResult? Function()? json,
    TResult? Function()? csv,
  }) {
    return json?.call();
  }

  @override
  @optionalTypeArgs
  TResult maybeWhen<TResult extends Object?>({
    TResult Function()? json,
    TResult Function()? csv,
    required TResult orElse(),
  }) {
    if (json != null) {
      return json();
    }
    return orElse();
  }

  @override
  @optionalTypeArgs
  TResult map<TResult extends Object?>({
    required TResult Function(_JsonFormat value) json,
    required TResult Function(_CsvFormat value) csv,
  }) {
    return json(this);
  }

  @override
  @optionalTypeArgs
  TResult? mapOrNull<TResult extends Object?>({
    TResult? Function(_JsonFormat value)? json,
    TResult? Function(_CsvFormat value)? csv,
  }) {
    return json?.call(this);
  }

  @override
  @optionalTypeArgs
  TResult maybeMap<TResult extends Object?>({
    TResult Function(_JsonFormat value)? json,
    TResult Function(_CsvFormat value)? csv,
    required TResult orElse(),
  }) {
    if (json != null) {
      return json(this);
    }
    return orElse();
  }
}

abstract class _JsonFormat extends ExportFormat {
  const factory _JsonFormat() = _$JsonFormatImpl;
  const _JsonFormat._() : super._();
}

/// @nodoc
abstract class _$$CsvFormatImplCopyWith<$Res> {
  factory _$$CsvFormatImplCopyWith(
          _$CsvFormatImpl value, $Res Function(_$CsvFormatImpl) then) =
      __$$CsvFormatImplCopyWithImpl<$Res>;
}

/// @nodoc
class __$$CsvFormatImplCopyWithImpl<$Res>
    extends _$ExportFormatCopyWithImpl<$Res, _$CsvFormatImpl>
    implements _$$CsvFormatImplCopyWith<$Res> {
  __$$CsvFormatImplCopyWithImpl(
      _$CsvFormatImpl _value, $Res Function(_$CsvFormatImpl) _then)
      : super(_value, _then);

  /// Create a copy of ExportFormat
  /// with the given fields replaced by the non-null parameter values.
}

/// @nodoc

class _$CsvFormatImpl extends _CsvFormat {
  const _$CsvFormatImpl() : super._();

  @override
  String toString() {
    return 'ExportFormat.csv()';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType && other is _$CsvFormatImpl);
  }

  @override
  int get hashCode => runtimeType.hashCode;

  @override
  @optionalTypeArgs
  TResult when<TResult extends Object?>({
    required TResult Function() json,
    required TResult Function() csv,
  }) {
    return csv();
  }

  @override
  @optionalTypeArgs
  TResult? whenOrNull<TResult extends Object?>({
    TResult? Function()? json,
    TResult? Function()? csv,
  }) {
    return csv?.call();
  }

  @override
  @optionalTypeArgs
  TResult maybeWhen<TResult extends Object?>({
    TResult Function()? json,
    TResult Function()? csv,
    required TResult orElse(),
  }) {
    if (csv != null) {
      return csv();
    }
    return orElse();
  }

  @override
  @optionalTypeArgs
  TResult map<TResult extends Object?>({
    required TResult Function(_JsonFormat value) json,
    required TResult Function(_CsvFormat value) csv,
  }) {
    return csv(this);
  }

  @override
  @optionalTypeArgs
  TResult? mapOrNull<TResult extends Object?>({
    TResult? Function(_JsonFormat value)? json,
    TResult? Function(_CsvFormat value)? csv,
  }) {
    return csv?.call(this);
  }

  @override
  @optionalTypeArgs
  TResult maybeMap<TResult extends Object?>({
    TResult Function(_JsonFormat value)? json,
    TResult Function(_CsvFormat value)? csv,
    required TResult orElse(),
  }) {
    if (csv != null) {
      return csv(this);
    }
    return orElse();
  }
}

abstract class _CsvFormat extends ExportFormat {
  const factory _CsvFormat() = _$CsvFormatImpl;
  const _CsvFormat._() : super._();
}

/// @nodoc
mixin _$DataExportConfig {
  ExportFormat get format => throw _privateConstructorUsedError;
  bool get includeWorkouts => throw _privateConstructorUsedError;
  bool get includeExercises => throw _privateConstructorUsedError;
  bool get includeUserProfile => throw _privateConstructorUsedError;
  bool get includeMeasurements => throw _privateConstructorUsedError;
  bool get includeSensitiveData => throw _privateConstructorUsedError;
  bool get compressFile => throw _privateConstructorUsedError;
  DateTime? get startDate => throw _privateConstructorUsedError;
  DateTime? get endDate => throw _privateConstructorUsedError;

  /// Create a copy of DataExportConfig
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  $DataExportConfigCopyWith<DataExportConfig> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $DataExportConfigCopyWith<$Res> {
  factory $DataExportConfigCopyWith(
          DataExportConfig value, $Res Function(DataExportConfig) then) =
      _$DataExportConfigCopyWithImpl<$Res, DataExportConfig>;
  @useResult
  $Res call(
      {ExportFormat format,
      bool includeWorkouts,
      bool includeExercises,
      bool includeUserProfile,
      bool includeMeasurements,
      bool includeSensitiveData,
      bool compressFile,
      DateTime? startDate,
      DateTime? endDate});

  $ExportFormatCopyWith<$Res> get format;
}

/// @nodoc
class _$DataExportConfigCopyWithImpl<$Res, $Val extends DataExportConfig>
    implements $DataExportConfigCopyWith<$Res> {
  _$DataExportConfigCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  /// Create a copy of DataExportConfig
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? format = null,
    Object? includeWorkouts = null,
    Object? includeExercises = null,
    Object? includeUserProfile = null,
    Object? includeMeasurements = null,
    Object? includeSensitiveData = null,
    Object? compressFile = null,
    Object? startDate = freezed,
    Object? endDate = freezed,
  }) {
    return _then(_value.copyWith(
      format: null == format
          ? _value.format
          : format // ignore: cast_nullable_to_non_nullable
              as ExportFormat,
      includeWorkouts: null == includeWorkouts
          ? _value.includeWorkouts
          : includeWorkouts // ignore: cast_nullable_to_non_nullable
              as bool,
      includeExercises: null == includeExercises
          ? _value.includeExercises
          : includeExercises // ignore: cast_nullable_to_non_nullable
              as bool,
      includeUserProfile: null == includeUserProfile
          ? _value.includeUserProfile
          : includeUserProfile // ignore: cast_nullable_to_non_nullable
              as bool,
      includeMeasurements: null == includeMeasurements
          ? _value.includeMeasurements
          : includeMeasurements // ignore: cast_nullable_to_non_nullable
              as bool,
      includeSensitiveData: null == includeSensitiveData
          ? _value.includeSensitiveData
          : includeSensitiveData // ignore: cast_nullable_to_non_nullable
              as bool,
      compressFile: null == compressFile
          ? _value.compressFile
          : compressFile // ignore: cast_nullable_to_non_nullable
              as bool,
      startDate: freezed == startDate
          ? _value.startDate
          : startDate // ignore: cast_nullable_to_non_nullable
              as DateTime?,
      endDate: freezed == endDate
          ? _value.endDate
          : endDate // ignore: cast_nullable_to_non_nullable
              as DateTime?,
    ) as $Val);
  }

  /// Create a copy of DataExportConfig
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
  $ExportFormatCopyWith<$Res> get format {
    return $ExportFormatCopyWith<$Res>(_value.format, (value) {
      return _then(_value.copyWith(format: value) as $Val);
    });
  }
}

/// @nodoc
abstract class _$$DataExportConfigImplCopyWith<$Res>
    implements $DataExportConfigCopyWith<$Res> {
  factory _$$DataExportConfigImplCopyWith(_$DataExportConfigImpl value,
          $Res Function(_$DataExportConfigImpl) then) =
      __$$DataExportConfigImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call(
      {ExportFormat format,
      bool includeWorkouts,
      bool includeExercises,
      bool includeUserProfile,
      bool includeMeasurements,
      bool includeSensitiveData,
      bool compressFile,
      DateTime? startDate,
      DateTime? endDate});

  @override
  $ExportFormatCopyWith<$Res> get format;
}

/// @nodoc
class __$$DataExportConfigImplCopyWithImpl<$Res>
    extends _$DataExportConfigCopyWithImpl<$Res, _$DataExportConfigImpl>
    implements _$$DataExportConfigImplCopyWith<$Res> {
  __$$DataExportConfigImplCopyWithImpl(_$DataExportConfigImpl _value,
      $Res Function(_$DataExportConfigImpl) _then)
      : super(_value, _then);

  /// Create a copy of DataExportConfig
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? format = null,
    Object? includeWorkouts = null,
    Object? includeExercises = null,
    Object? includeUserProfile = null,
    Object? includeMeasurements = null,
    Object? includeSensitiveData = null,
    Object? compressFile = null,
    Object? startDate = freezed,
    Object? endDate = freezed,
  }) {
    return _then(_$DataExportConfigImpl(
      format: null == format
          ? _value.format
          : format // ignore: cast_nullable_to_non_nullable
              as ExportFormat,
      includeWorkouts: null == includeWorkouts
          ? _value.includeWorkouts
          : includeWorkouts // ignore: cast_nullable_to_non_nullable
              as bool,
      includeExercises: null == includeExercises
          ? _value.includeExercises
          : includeExercises // ignore: cast_nullable_to_non_nullable
              as bool,
      includeUserProfile: null == includeUserProfile
          ? _value.includeUserProfile
          : includeUserProfile // ignore: cast_nullable_to_non_nullable
              as bool,
      includeMeasurements: null == includeMeasurements
          ? _value.includeMeasurements
          : includeMeasurements // ignore: cast_nullable_to_non_nullable
              as bool,
      includeSensitiveData: null == includeSensitiveData
          ? _value.includeSensitiveData
          : includeSensitiveData // ignore: cast_nullable_to_non_nullable
              as bool,
      compressFile: null == compressFile
          ? _value.compressFile
          : compressFile // ignore: cast_nullable_to_non_nullable
              as bool,
      startDate: freezed == startDate
          ? _value.startDate
          : startDate // ignore: cast_nullable_to_non_nullable
              as DateTime?,
      endDate: freezed == endDate
          ? _value.endDate
          : endDate // ignore: cast_nullable_to_non_nullable
              as DateTime?,
    ));
  }
}

/// @nodoc

class _$DataExportConfigImpl implements _DataExportConfig {
  const _$DataExportConfigImpl(
      {required this.format,
      this.includeWorkouts = true,
      this.includeExercises = true,
      this.includeUserProfile = true,
      this.includeMeasurements = true,
      this.includeSensitiveData = false,
      this.compressFile = false,
      this.startDate,
      this.endDate});

  @override
  final ExportFormat format;
  @override
  @JsonKey()
  final bool includeWorkouts;
  @override
  @JsonKey()
  final bool includeExercises;
  @override
  @JsonKey()
  final bool includeUserProfile;
  @override
  @JsonKey()
  final bool includeMeasurements;
  @override
  @JsonKey()
  final bool includeSensitiveData;
  @override
  @JsonKey()
  final bool compressFile;
  @override
  final DateTime? startDate;
  @override
  final DateTime? endDate;

  @override
  String toString() {
    return 'DataExportConfig(format: $format, includeWorkouts: $includeWorkouts, includeExercises: $includeExercises, includeUserProfile: $includeUserProfile, includeMeasurements: $includeMeasurements, includeSensitiveData: $includeSensitiveData, compressFile: $compressFile, startDate: $startDate, endDate: $endDate)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$DataExportConfigImpl &&
            (identical(other.format, format) || other.format == format) &&
            (identical(other.includeWorkouts, includeWorkouts) ||
                other.includeWorkouts == includeWorkouts) &&
            (identical(other.includeExercises, includeExercises) ||
                other.includeExercises == includeExercises) &&
            (identical(other.includeUserProfile, includeUserProfile) ||
                other.includeUserProfile == includeUserProfile) &&
            (identical(other.includeMeasurements, includeMeasurements) ||
                other.includeMeasurements == includeMeasurements) &&
            (identical(other.includeSensitiveData, includeSensitiveData) ||
                other.includeSensitiveData == includeSensitiveData) &&
            (identical(other.compressFile, compressFile) ||
                other.compressFile == compressFile) &&
            (identical(other.startDate, startDate) ||
                other.startDate == startDate) &&
            (identical(other.endDate, endDate) || other.endDate == endDate));
  }

  @override
  int get hashCode => Object.hash(
      runtimeType,
      format,
      includeWorkouts,
      includeExercises,
      includeUserProfile,
      includeMeasurements,
      includeSensitiveData,
      compressFile,
      startDate,
      endDate);

  /// Create a copy of DataExportConfig
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$DataExportConfigImplCopyWith<_$DataExportConfigImpl> get copyWith =>
      __$$DataExportConfigImplCopyWithImpl<_$DataExportConfigImpl>(
          this, _$identity);
}

abstract class _DataExportConfig implements DataExportConfig {
  const factory _DataExportConfig(
      {required final ExportFormat format,
      final bool includeWorkouts,
      final bool includeExercises,
      final bool includeUserProfile,
      final bool includeMeasurements,
      final bool includeSensitiveData,
      final bool compressFile,
      final DateTime? startDate,
      final DateTime? endDate}) = _$DataExportConfigImpl;

  @override
  ExportFormat get format;
  @override
  bool get includeWorkouts;
  @override
  bool get includeExercises;
  @override
  bool get includeUserProfile;
  @override
  bool get includeMeasurements;
  @override
  bool get includeSensitiveData;
  @override
  bool get compressFile;
  @override
  DateTime? get startDate;
  @override
  DateTime? get endDate;

  /// Create a copy of DataExportConfig
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$DataExportConfigImplCopyWith<_$DataExportConfigImpl> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
mixin _$DataExportResult {
  @optionalTypeArgs
  TResult when<TResult extends Object?>({
    required TResult Function(String filePath, int fileSizeBytes,
            DateTime exportTime, int recordCount)
        success,
    required TResult Function(String errorMessage, DateTime exportTime) failure,
    required TResult Function(double progress, String currentOperation)
        inProgress,
  }) =>
      throw _privateConstructorUsedError;
  @optionalTypeArgs
  TResult? whenOrNull<TResult extends Object?>({
    TResult? Function(String filePath, int fileSizeBytes, DateTime exportTime,
            int recordCount)?
        success,
    TResult? Function(String errorMessage, DateTime exportTime)? failure,
    TResult? Function(double progress, String currentOperation)? inProgress,
  }) =>
      throw _privateConstructorUsedError;
  @optionalTypeArgs
  TResult maybeWhen<TResult extends Object?>({
    TResult Function(String filePath, int fileSizeBytes, DateTime exportTime,
            int recordCount)?
        success,
    TResult Function(String errorMessage, DateTime exportTime)? failure,
    TResult Function(double progress, String currentOperation)? inProgress,
    required TResult orElse(),
  }) =>
      throw _privateConstructorUsedError;
  @optionalTypeArgs
  TResult map<TResult extends Object?>({
    required TResult Function(_DataExportResultSuccess value) success,
    required TResult Function(_DataExportResultFailure value) failure,
    required TResult Function(_DataExportResultInProgress value) inProgress,
  }) =>
      throw _privateConstructorUsedError;
  @optionalTypeArgs
  TResult? mapOrNull<TResult extends Object?>({
    TResult? Function(_DataExportResultSuccess value)? success,
    TResult? Function(_DataExportResultFailure value)? failure,
    TResult? Function(_DataExportResultInProgress value)? inProgress,
  }) =>
      throw _privateConstructorUsedError;
  @optionalTypeArgs
  TResult maybeMap<TResult extends Object?>({
    TResult Function(_DataExportResultSuccess value)? success,
    TResult Function(_DataExportResultFailure value)? failure,
    TResult Function(_DataExportResultInProgress value)? inProgress,
    required TResult orElse(),
  }) =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $DataExportResultCopyWith<$Res> {
  factory $DataExportResultCopyWith(
          DataExportResult value, $Res Function(DataExportResult) then) =
      _$DataExportResultCopyWithImpl<$Res, DataExportResult>;
}

/// @nodoc
class _$DataExportResultCopyWithImpl<$Res, $Val extends DataExportResult>
    implements $DataExportResultCopyWith<$Res> {
  _$DataExportResultCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  /// Create a copy of DataExportResult
  /// with the given fields replaced by the non-null parameter values.
}

/// @nodoc
abstract class _$$DataExportResultSuccessImplCopyWith<$Res> {
  factory _$$DataExportResultSuccessImplCopyWith(
          _$DataExportResultSuccessImpl value,
          $Res Function(_$DataExportResultSuccessImpl) then) =
      __$$DataExportResultSuccessImplCopyWithImpl<$Res>;
  @useResult
  $Res call(
      {String filePath,
      int fileSizeBytes,
      DateTime exportTime,
      int recordCount});
}

/// @nodoc
class __$$DataExportResultSuccessImplCopyWithImpl<$Res>
    extends _$DataExportResultCopyWithImpl<$Res, _$DataExportResultSuccessImpl>
    implements _$$DataExportResultSuccessImplCopyWith<$Res> {
  __$$DataExportResultSuccessImplCopyWithImpl(
      _$DataExportResultSuccessImpl _value,
      $Res Function(_$DataExportResultSuccessImpl) _then)
      : super(_value, _then);

  /// Create a copy of DataExportResult
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? filePath = null,
    Object? fileSizeBytes = null,
    Object? exportTime = null,
    Object? recordCount = null,
  }) {
    return _then(_$DataExportResultSuccessImpl(
      filePath: null == filePath
          ? _value.filePath
          : filePath // ignore: cast_nullable_to_non_nullable
              as String,
      fileSizeBytes: null == fileSizeBytes
          ? _value.fileSizeBytes
          : fileSizeBytes // ignore: cast_nullable_to_non_nullable
              as int,
      exportTime: null == exportTime
          ? _value.exportTime
          : exportTime // ignore: cast_nullable_to_non_nullable
              as DateTime,
      recordCount: null == recordCount
          ? _value.recordCount
          : recordCount // ignore: cast_nullable_to_non_nullable
              as int,
    ));
  }
}

/// @nodoc

class _$DataExportResultSuccessImpl implements _DataExportResultSuccess {
  const _$DataExportResultSuccessImpl(
      {required this.filePath,
      required this.fileSizeBytes,
      required this.exportTime,
      required this.recordCount});

  @override
  final String filePath;
  @override
  final int fileSizeBytes;
  @override
  final DateTime exportTime;
  @override
  final int recordCount;

  @override
  String toString() {
    return 'DataExportResult.success(filePath: $filePath, fileSizeBytes: $fileSizeBytes, exportTime: $exportTime, recordCount: $recordCount)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$DataExportResultSuccessImpl &&
            (identical(other.filePath, filePath) ||
                other.filePath == filePath) &&
            (identical(other.fileSizeBytes, fileSizeBytes) ||
                other.fileSizeBytes == fileSizeBytes) &&
            (identical(other.exportTime, exportTime) ||
                other.exportTime == exportTime) &&
            (identical(other.recordCount, recordCount) ||
                other.recordCount == recordCount));
  }

  @override
  int get hashCode => Object.hash(
      runtimeType, filePath, fileSizeBytes, exportTime, recordCount);

  /// Create a copy of DataExportResult
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$DataExportResultSuccessImplCopyWith<_$DataExportResultSuccessImpl>
      get copyWith => __$$DataExportResultSuccessImplCopyWithImpl<
          _$DataExportResultSuccessImpl>(this, _$identity);

  @override
  @optionalTypeArgs
  TResult when<TResult extends Object?>({
    required TResult Function(String filePath, int fileSizeBytes,
            DateTime exportTime, int recordCount)
        success,
    required TResult Function(String errorMessage, DateTime exportTime) failure,
    required TResult Function(double progress, String currentOperation)
        inProgress,
  }) {
    return success(filePath, fileSizeBytes, exportTime, recordCount);
  }

  @override
  @optionalTypeArgs
  TResult? whenOrNull<TResult extends Object?>({
    TResult? Function(String filePath, int fileSizeBytes, DateTime exportTime,
            int recordCount)?
        success,
    TResult? Function(String errorMessage, DateTime exportTime)? failure,
    TResult? Function(double progress, String currentOperation)? inProgress,
  }) {
    return success?.call(filePath, fileSizeBytes, exportTime, recordCount);
  }

  @override
  @optionalTypeArgs
  TResult maybeWhen<TResult extends Object?>({
    TResult Function(String filePath, int fileSizeBytes, DateTime exportTime,
            int recordCount)?
        success,
    TResult Function(String errorMessage, DateTime exportTime)? failure,
    TResult Function(double progress, String currentOperation)? inProgress,
    required TResult orElse(),
  }) {
    if (success != null) {
      return success(filePath, fileSizeBytes, exportTime, recordCount);
    }
    return orElse();
  }

  @override
  @optionalTypeArgs
  TResult map<TResult extends Object?>({
    required TResult Function(_DataExportResultSuccess value) success,
    required TResult Function(_DataExportResultFailure value) failure,
    required TResult Function(_DataExportResultInProgress value) inProgress,
  }) {
    return success(this);
  }

  @override
  @optionalTypeArgs
  TResult? mapOrNull<TResult extends Object?>({
    TResult? Function(_DataExportResultSuccess value)? success,
    TResult? Function(_DataExportResultFailure value)? failure,
    TResult? Function(_DataExportResultInProgress value)? inProgress,
  }) {
    return success?.call(this);
  }

  @override
  @optionalTypeArgs
  TResult maybeMap<TResult extends Object?>({
    TResult Function(_DataExportResultSuccess value)? success,
    TResult Function(_DataExportResultFailure value)? failure,
    TResult Function(_DataExportResultInProgress value)? inProgress,
    required TResult orElse(),
  }) {
    if (success != null) {
      return success(this);
    }
    return orElse();
  }
}

abstract class _DataExportResultSuccess implements DataExportResult {
  const factory _DataExportResultSuccess(
      {required final String filePath,
      required final int fileSizeBytes,
      required final DateTime exportTime,
      required final int recordCount}) = _$DataExportResultSuccessImpl;

  String get filePath;
  int get fileSizeBytes;
  DateTime get exportTime;
  int get recordCount;

  /// Create a copy of DataExportResult
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$DataExportResultSuccessImplCopyWith<_$DataExportResultSuccessImpl>
      get copyWith => throw _privateConstructorUsedError;
}

/// @nodoc
abstract class _$$DataExportResultFailureImplCopyWith<$Res> {
  factory _$$DataExportResultFailureImplCopyWith(
          _$DataExportResultFailureImpl value,
          $Res Function(_$DataExportResultFailureImpl) then) =
      __$$DataExportResultFailureImplCopyWithImpl<$Res>;
  @useResult
  $Res call({String errorMessage, DateTime exportTime});
}

/// @nodoc
class __$$DataExportResultFailureImplCopyWithImpl<$Res>
    extends _$DataExportResultCopyWithImpl<$Res, _$DataExportResultFailureImpl>
    implements _$$DataExportResultFailureImplCopyWith<$Res> {
  __$$DataExportResultFailureImplCopyWithImpl(
      _$DataExportResultFailureImpl _value,
      $Res Function(_$DataExportResultFailureImpl) _then)
      : super(_value, _then);

  /// Create a copy of DataExportResult
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? errorMessage = null,
    Object? exportTime = null,
  }) {
    return _then(_$DataExportResultFailureImpl(
      errorMessage: null == errorMessage
          ? _value.errorMessage
          : errorMessage // ignore: cast_nullable_to_non_nullable
              as String,
      exportTime: null == exportTime
          ? _value.exportTime
          : exportTime // ignore: cast_nullable_to_non_nullable
              as DateTime,
    ));
  }
}

/// @nodoc

class _$DataExportResultFailureImpl implements _DataExportResultFailure {
  const _$DataExportResultFailureImpl(
      {required this.errorMessage, required this.exportTime});

  @override
  final String errorMessage;
  @override
  final DateTime exportTime;

  @override
  String toString() {
    return 'DataExportResult.failure(errorMessage: $errorMessage, exportTime: $exportTime)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$DataExportResultFailureImpl &&
            (identical(other.errorMessage, errorMessage) ||
                other.errorMessage == errorMessage) &&
            (identical(other.exportTime, exportTime) ||
                other.exportTime == exportTime));
  }

  @override
  int get hashCode => Object.hash(runtimeType, errorMessage, exportTime);

  /// Create a copy of DataExportResult
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$DataExportResultFailureImplCopyWith<_$DataExportResultFailureImpl>
      get copyWith => __$$DataExportResultFailureImplCopyWithImpl<
          _$DataExportResultFailureImpl>(this, _$identity);

  @override
  @optionalTypeArgs
  TResult when<TResult extends Object?>({
    required TResult Function(String filePath, int fileSizeBytes,
            DateTime exportTime, int recordCount)
        success,
    required TResult Function(String errorMessage, DateTime exportTime) failure,
    required TResult Function(double progress, String currentOperation)
        inProgress,
  }) {
    return failure(errorMessage, exportTime);
  }

  @override
  @optionalTypeArgs
  TResult? whenOrNull<TResult extends Object?>({
    TResult? Function(String filePath, int fileSizeBytes, DateTime exportTime,
            int recordCount)?
        success,
    TResult? Function(String errorMessage, DateTime exportTime)? failure,
    TResult? Function(double progress, String currentOperation)? inProgress,
  }) {
    return failure?.call(errorMessage, exportTime);
  }

  @override
  @optionalTypeArgs
  TResult maybeWhen<TResult extends Object?>({
    TResult Function(String filePath, int fileSizeBytes, DateTime exportTime,
            int recordCount)?
        success,
    TResult Function(String errorMessage, DateTime exportTime)? failure,
    TResult Function(double progress, String currentOperation)? inProgress,
    required TResult orElse(),
  }) {
    if (failure != null) {
      return failure(errorMessage, exportTime);
    }
    return orElse();
  }

  @override
  @optionalTypeArgs
  TResult map<TResult extends Object?>({
    required TResult Function(_DataExportResultSuccess value) success,
    required TResult Function(_DataExportResultFailure value) failure,
    required TResult Function(_DataExportResultInProgress value) inProgress,
  }) {
    return failure(this);
  }

  @override
  @optionalTypeArgs
  TResult? mapOrNull<TResult extends Object?>({
    TResult? Function(_DataExportResultSuccess value)? success,
    TResult? Function(_DataExportResultFailure value)? failure,
    TResult? Function(_DataExportResultInProgress value)? inProgress,
  }) {
    return failure?.call(this);
  }

  @override
  @optionalTypeArgs
  TResult maybeMap<TResult extends Object?>({
    TResult Function(_DataExportResultSuccess value)? success,
    TResult Function(_DataExportResultFailure value)? failure,
    TResult Function(_DataExportResultInProgress value)? inProgress,
    required TResult orElse(),
  }) {
    if (failure != null) {
      return failure(this);
    }
    return orElse();
  }
}

abstract class _DataExportResultFailure implements DataExportResult {
  const factory _DataExportResultFailure(
      {required final String errorMessage,
      required final DateTime exportTime}) = _$DataExportResultFailureImpl;

  String get errorMessage;
  DateTime get exportTime;

  /// Create a copy of DataExportResult
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$DataExportResultFailureImplCopyWith<_$DataExportResultFailureImpl>
      get copyWith => throw _privateConstructorUsedError;
}

/// @nodoc
abstract class _$$DataExportResultInProgressImplCopyWith<$Res> {
  factory _$$DataExportResultInProgressImplCopyWith(
          _$DataExportResultInProgressImpl value,
          $Res Function(_$DataExportResultInProgressImpl) then) =
      __$$DataExportResultInProgressImplCopyWithImpl<$Res>;
  @useResult
  $Res call({double progress, String currentOperation});
}

/// @nodoc
class __$$DataExportResultInProgressImplCopyWithImpl<$Res>
    extends _$DataExportResultCopyWithImpl<$Res,
        _$DataExportResultInProgressImpl>
    implements _$$DataExportResultInProgressImplCopyWith<$Res> {
  __$$DataExportResultInProgressImplCopyWithImpl(
      _$DataExportResultInProgressImpl _value,
      $Res Function(_$DataExportResultInProgressImpl) _then)
      : super(_value, _then);

  /// Create a copy of DataExportResult
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? progress = null,
    Object? currentOperation = null,
  }) {
    return _then(_$DataExportResultInProgressImpl(
      progress: null == progress
          ? _value.progress
          : progress // ignore: cast_nullable_to_non_nullable
              as double,
      currentOperation: null == currentOperation
          ? _value.currentOperation
          : currentOperation // ignore: cast_nullable_to_non_nullable
              as String,
    ));
  }
}

/// @nodoc

class _$DataExportResultInProgressImpl implements _DataExportResultInProgress {
  const _$DataExportResultInProgressImpl(
      {required this.progress, required this.currentOperation});

  @override
  final double progress;
  @override
  final String currentOperation;

  @override
  String toString() {
    return 'DataExportResult.inProgress(progress: $progress, currentOperation: $currentOperation)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$DataExportResultInProgressImpl &&
            (identical(other.progress, progress) ||
                other.progress == progress) &&
            (identical(other.currentOperation, currentOperation) ||
                other.currentOperation == currentOperation));
  }

  @override
  int get hashCode => Object.hash(runtimeType, progress, currentOperation);

  /// Create a copy of DataExportResult
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$DataExportResultInProgressImplCopyWith<_$DataExportResultInProgressImpl>
      get copyWith => __$$DataExportResultInProgressImplCopyWithImpl<
          _$DataExportResultInProgressImpl>(this, _$identity);

  @override
  @optionalTypeArgs
  TResult when<TResult extends Object?>({
    required TResult Function(String filePath, int fileSizeBytes,
            DateTime exportTime, int recordCount)
        success,
    required TResult Function(String errorMessage, DateTime exportTime) failure,
    required TResult Function(double progress, String currentOperation)
        inProgress,
  }) {
    return inProgress(progress, currentOperation);
  }

  @override
  @optionalTypeArgs
  TResult? whenOrNull<TResult extends Object?>({
    TResult? Function(String filePath, int fileSizeBytes, DateTime exportTime,
            int recordCount)?
        success,
    TResult? Function(String errorMessage, DateTime exportTime)? failure,
    TResult? Function(double progress, String currentOperation)? inProgress,
  }) {
    return inProgress?.call(progress, currentOperation);
  }

  @override
  @optionalTypeArgs
  TResult maybeWhen<TResult extends Object?>({
    TResult Function(String filePath, int fileSizeBytes, DateTime exportTime,
            int recordCount)?
        success,
    TResult Function(String errorMessage, DateTime exportTime)? failure,
    TResult Function(double progress, String currentOperation)? inProgress,
    required TResult orElse(),
  }) {
    if (inProgress != null) {
      return inProgress(progress, currentOperation);
    }
    return orElse();
  }

  @override
  @optionalTypeArgs
  TResult map<TResult extends Object?>({
    required TResult Function(_DataExportResultSuccess value) success,
    required TResult Function(_DataExportResultFailure value) failure,
    required TResult Function(_DataExportResultInProgress value) inProgress,
  }) {
    return inProgress(this);
  }

  @override
  @optionalTypeArgs
  TResult? mapOrNull<TResult extends Object?>({
    TResult? Function(_DataExportResultSuccess value)? success,
    TResult? Function(_DataExportResultFailure value)? failure,
    TResult? Function(_DataExportResultInProgress value)? inProgress,
  }) {
    return inProgress?.call(this);
  }

  @override
  @optionalTypeArgs
  TResult maybeMap<TResult extends Object?>({
    TResult Function(_DataExportResultSuccess value)? success,
    TResult Function(_DataExportResultFailure value)? failure,
    TResult Function(_DataExportResultInProgress value)? inProgress,
    required TResult orElse(),
  }) {
    if (inProgress != null) {
      return inProgress(this);
    }
    return orElse();
  }
}

abstract class _DataExportResultInProgress implements DataExportResult {
  const factory _DataExportResultInProgress(
          {required final double progress,
          required final String currentOperation}) =
      _$DataExportResultInProgressImpl;

  double get progress;
  String get currentOperation;

  /// Create a copy of DataExportResult
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$DataExportResultInProgressImplCopyWith<_$DataExportResultInProgressImpl>
      get copyWith => throw _privateConstructorUsedError;
}

/// @nodoc
mixin _$DataImportConfig {
  String get filePath => throw _privateConstructorUsedError;
  bool get skipDuplicates => throw _privateConstructorUsedError;
  bool get mergeWithExisting => throw _privateConstructorUsedError;
  bool get validateBeforeImport => throw _privateConstructorUsedError;

  /// Create a copy of DataImportConfig
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  $DataImportConfigCopyWith<DataImportConfig> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $DataImportConfigCopyWith<$Res> {
  factory $DataImportConfigCopyWith(
          DataImportConfig value, $Res Function(DataImportConfig) then) =
      _$DataImportConfigCopyWithImpl<$Res, DataImportConfig>;
  @useResult
  $Res call(
      {String filePath,
      bool skipDuplicates,
      bool mergeWithExisting,
      bool validateBeforeImport});
}

/// @nodoc
class _$DataImportConfigCopyWithImpl<$Res, $Val extends DataImportConfig>
    implements $DataImportConfigCopyWith<$Res> {
  _$DataImportConfigCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  /// Create a copy of DataImportConfig
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? filePath = null,
    Object? skipDuplicates = null,
    Object? mergeWithExisting = null,
    Object? validateBeforeImport = null,
  }) {
    return _then(_value.copyWith(
      filePath: null == filePath
          ? _value.filePath
          : filePath // ignore: cast_nullable_to_non_nullable
              as String,
      skipDuplicates: null == skipDuplicates
          ? _value.skipDuplicates
          : skipDuplicates // ignore: cast_nullable_to_non_nullable
              as bool,
      mergeWithExisting: null == mergeWithExisting
          ? _value.mergeWithExisting
          : mergeWithExisting // ignore: cast_nullable_to_non_nullable
              as bool,
      validateBeforeImport: null == validateBeforeImport
          ? _value.validateBeforeImport
          : validateBeforeImport // ignore: cast_nullable_to_non_nullable
              as bool,
    ) as $Val);
  }
}

/// @nodoc
abstract class _$$DataImportConfigImplCopyWith<$Res>
    implements $DataImportConfigCopyWith<$Res> {
  factory _$$DataImportConfigImplCopyWith(_$DataImportConfigImpl value,
          $Res Function(_$DataImportConfigImpl) then) =
      __$$DataImportConfigImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call(
      {String filePath,
      bool skipDuplicates,
      bool mergeWithExisting,
      bool validateBeforeImport});
}

/// @nodoc
class __$$DataImportConfigImplCopyWithImpl<$Res>
    extends _$DataImportConfigCopyWithImpl<$Res, _$DataImportConfigImpl>
    implements _$$DataImportConfigImplCopyWith<$Res> {
  __$$DataImportConfigImplCopyWithImpl(_$DataImportConfigImpl _value,
      $Res Function(_$DataImportConfigImpl) _then)
      : super(_value, _then);

  /// Create a copy of DataImportConfig
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? filePath = null,
    Object? skipDuplicates = null,
    Object? mergeWithExisting = null,
    Object? validateBeforeImport = null,
  }) {
    return _then(_$DataImportConfigImpl(
      filePath: null == filePath
          ? _value.filePath
          : filePath // ignore: cast_nullable_to_non_nullable
              as String,
      skipDuplicates: null == skipDuplicates
          ? _value.skipDuplicates
          : skipDuplicates // ignore: cast_nullable_to_non_nullable
              as bool,
      mergeWithExisting: null == mergeWithExisting
          ? _value.mergeWithExisting
          : mergeWithExisting // ignore: cast_nullable_to_non_nullable
              as bool,
      validateBeforeImport: null == validateBeforeImport
          ? _value.validateBeforeImport
          : validateBeforeImport // ignore: cast_nullable_to_non_nullable
              as bool,
    ));
  }
}

/// @nodoc

class _$DataImportConfigImpl implements _DataImportConfig {
  const _$DataImportConfigImpl(
      {required this.filePath,
      this.skipDuplicates = false,
      this.mergeWithExisting = false,
      this.validateBeforeImport = true});

  @override
  final String filePath;
  @override
  @JsonKey()
  final bool skipDuplicates;
  @override
  @JsonKey()
  final bool mergeWithExisting;
  @override
  @JsonKey()
  final bool validateBeforeImport;

  @override
  String toString() {
    return 'DataImportConfig(filePath: $filePath, skipDuplicates: $skipDuplicates, mergeWithExisting: $mergeWithExisting, validateBeforeImport: $validateBeforeImport)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$DataImportConfigImpl &&
            (identical(other.filePath, filePath) ||
                other.filePath == filePath) &&
            (identical(other.skipDuplicates, skipDuplicates) ||
                other.skipDuplicates == skipDuplicates) &&
            (identical(other.mergeWithExisting, mergeWithExisting) ||
                other.mergeWithExisting == mergeWithExisting) &&
            (identical(other.validateBeforeImport, validateBeforeImport) ||
                other.validateBeforeImport == validateBeforeImport));
  }

  @override
  int get hashCode => Object.hash(runtimeType, filePath, skipDuplicates,
      mergeWithExisting, validateBeforeImport);

  /// Create a copy of DataImportConfig
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$DataImportConfigImplCopyWith<_$DataImportConfigImpl> get copyWith =>
      __$$DataImportConfigImplCopyWithImpl<_$DataImportConfigImpl>(
          this, _$identity);
}

abstract class _DataImportConfig implements DataImportConfig {
  const factory _DataImportConfig(
      {required final String filePath,
      final bool skipDuplicates,
      final bool mergeWithExisting,
      final bool validateBeforeImport}) = _$DataImportConfigImpl;

  @override
  String get filePath;
  @override
  bool get skipDuplicates;
  @override
  bool get mergeWithExisting;
  @override
  bool get validateBeforeImport;

  /// Create a copy of DataImportConfig
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$DataImportConfigImplCopyWith<_$DataImportConfigImpl> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
mixin _$DataImportResult {
  @optionalTypeArgs
  TResult when<TResult extends Object?>({
    required TResult Function(int importedRecords, int skippedRecords,
            int errorRecords, List<String> warnings, DateTime importTime)
        success,
    required TResult Function(String errorMessage, DateTime importTime,
            List<String> validationErrors)
        failure,
    required TResult Function(double progress, String currentOperation)
        inProgress,
  }) =>
      throw _privateConstructorUsedError;
  @optionalTypeArgs
  TResult? whenOrNull<TResult extends Object?>({
    TResult? Function(int importedRecords, int skippedRecords, int errorRecords,
            List<String> warnings, DateTime importTime)?
        success,
    TResult? Function(String errorMessage, DateTime importTime,
            List<String> validationErrors)?
        failure,
    TResult? Function(double progress, String currentOperation)? inProgress,
  }) =>
      throw _privateConstructorUsedError;
  @optionalTypeArgs
  TResult maybeWhen<TResult extends Object?>({
    TResult Function(int importedRecords, int skippedRecords, int errorRecords,
            List<String> warnings, DateTime importTime)?
        success,
    TResult Function(String errorMessage, DateTime importTime,
            List<String> validationErrors)?
        failure,
    TResult Function(double progress, String currentOperation)? inProgress,
    required TResult orElse(),
  }) =>
      throw _privateConstructorUsedError;
  @optionalTypeArgs
  TResult map<TResult extends Object?>({
    required TResult Function(_DataImportResultSuccess value) success,
    required TResult Function(_DataImportResultFailure value) failure,
    required TResult Function(_DataImportResultInProgress value) inProgress,
  }) =>
      throw _privateConstructorUsedError;
  @optionalTypeArgs
  TResult? mapOrNull<TResult extends Object?>({
    TResult? Function(_DataImportResultSuccess value)? success,
    TResult? Function(_DataImportResultFailure value)? failure,
    TResult? Function(_DataImportResultInProgress value)? inProgress,
  }) =>
      throw _privateConstructorUsedError;
  @optionalTypeArgs
  TResult maybeMap<TResult extends Object?>({
    TResult Function(_DataImportResultSuccess value)? success,
    TResult Function(_DataImportResultFailure value)? failure,
    TResult Function(_DataImportResultInProgress value)? inProgress,
    required TResult orElse(),
  }) =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $DataImportResultCopyWith<$Res> {
  factory $DataImportResultCopyWith(
          DataImportResult value, $Res Function(DataImportResult) then) =
      _$DataImportResultCopyWithImpl<$Res, DataImportResult>;
}

/// @nodoc
class _$DataImportResultCopyWithImpl<$Res, $Val extends DataImportResult>
    implements $DataImportResultCopyWith<$Res> {
  _$DataImportResultCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  /// Create a copy of DataImportResult
  /// with the given fields replaced by the non-null parameter values.
}

/// @nodoc
abstract class _$$DataImportResultSuccessImplCopyWith<$Res> {
  factory _$$DataImportResultSuccessImplCopyWith(
          _$DataImportResultSuccessImpl value,
          $Res Function(_$DataImportResultSuccessImpl) then) =
      __$$DataImportResultSuccessImplCopyWithImpl<$Res>;
  @useResult
  $Res call(
      {int importedRecords,
      int skippedRecords,
      int errorRecords,
      List<String> warnings,
      DateTime importTime});
}

/// @nodoc
class __$$DataImportResultSuccessImplCopyWithImpl<$Res>
    extends _$DataImportResultCopyWithImpl<$Res, _$DataImportResultSuccessImpl>
    implements _$$DataImportResultSuccessImplCopyWith<$Res> {
  __$$DataImportResultSuccessImplCopyWithImpl(
      _$DataImportResultSuccessImpl _value,
      $Res Function(_$DataImportResultSuccessImpl) _then)
      : super(_value, _then);

  /// Create a copy of DataImportResult
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? importedRecords = null,
    Object? skippedRecords = null,
    Object? errorRecords = null,
    Object? warnings = null,
    Object? importTime = null,
  }) {
    return _then(_$DataImportResultSuccessImpl(
      importedRecords: null == importedRecords
          ? _value.importedRecords
          : importedRecords // ignore: cast_nullable_to_non_nullable
              as int,
      skippedRecords: null == skippedRecords
          ? _value.skippedRecords
          : skippedRecords // ignore: cast_nullable_to_non_nullable
              as int,
      errorRecords: null == errorRecords
          ? _value.errorRecords
          : errorRecords // ignore: cast_nullable_to_non_nullable
              as int,
      warnings: null == warnings
          ? _value._warnings
          : warnings // ignore: cast_nullable_to_non_nullable
              as List<String>,
      importTime: null == importTime
          ? _value.importTime
          : importTime // ignore: cast_nullable_to_non_nullable
              as DateTime,
    ));
  }
}

/// @nodoc

class _$DataImportResultSuccessImpl implements _DataImportResultSuccess {
  const _$DataImportResultSuccessImpl(
      {required this.importedRecords,
      required this.skippedRecords,
      required this.errorRecords,
      required final List<String> warnings,
      required this.importTime})
      : _warnings = warnings;

  @override
  final int importedRecords;
  @override
  final int skippedRecords;
  @override
  final int errorRecords;
  final List<String> _warnings;
  @override
  List<String> get warnings {
    if (_warnings is EqualUnmodifiableListView) return _warnings;
    // ignore: implicit_dynamic_type
    return EqualUnmodifiableListView(_warnings);
  }

  @override
  final DateTime importTime;

  @override
  String toString() {
    return 'DataImportResult.success(importedRecords: $importedRecords, skippedRecords: $skippedRecords, errorRecords: $errorRecords, warnings: $warnings, importTime: $importTime)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$DataImportResultSuccessImpl &&
            (identical(other.importedRecords, importedRecords) ||
                other.importedRecords == importedRecords) &&
            (identical(other.skippedRecords, skippedRecords) ||
                other.skippedRecords == skippedRecords) &&
            (identical(other.errorRecords, errorRecords) ||
                other.errorRecords == errorRecords) &&
            const DeepCollectionEquality().equals(other._warnings, _warnings) &&
            (identical(other.importTime, importTime) ||
                other.importTime == importTime));
  }

  @override
  int get hashCode => Object.hash(runtimeType, importedRecords, skippedRecords,
      errorRecords, const DeepCollectionEquality().hash(_warnings), importTime);

  /// Create a copy of DataImportResult
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$DataImportResultSuccessImplCopyWith<_$DataImportResultSuccessImpl>
      get copyWith => __$$DataImportResultSuccessImplCopyWithImpl<
          _$DataImportResultSuccessImpl>(this, _$identity);

  @override
  @optionalTypeArgs
  TResult when<TResult extends Object?>({
    required TResult Function(int importedRecords, int skippedRecords,
            int errorRecords, List<String> warnings, DateTime importTime)
        success,
    required TResult Function(String errorMessage, DateTime importTime,
            List<String> validationErrors)
        failure,
    required TResult Function(double progress, String currentOperation)
        inProgress,
  }) {
    return success(
        importedRecords, skippedRecords, errorRecords, warnings, importTime);
  }

  @override
  @optionalTypeArgs
  TResult? whenOrNull<TResult extends Object?>({
    TResult? Function(int importedRecords, int skippedRecords, int errorRecords,
            List<String> warnings, DateTime importTime)?
        success,
    TResult? Function(String errorMessage, DateTime importTime,
            List<String> validationErrors)?
        failure,
    TResult? Function(double progress, String currentOperation)? inProgress,
  }) {
    return success?.call(
        importedRecords, skippedRecords, errorRecords, warnings, importTime);
  }

  @override
  @optionalTypeArgs
  TResult maybeWhen<TResult extends Object?>({
    TResult Function(int importedRecords, int skippedRecords, int errorRecords,
            List<String> warnings, DateTime importTime)?
        success,
    TResult Function(String errorMessage, DateTime importTime,
            List<String> validationErrors)?
        failure,
    TResult Function(double progress, String currentOperation)? inProgress,
    required TResult orElse(),
  }) {
    if (success != null) {
      return success(
          importedRecords, skippedRecords, errorRecords, warnings, importTime);
    }
    return orElse();
  }

  @override
  @optionalTypeArgs
  TResult map<TResult extends Object?>({
    required TResult Function(_DataImportResultSuccess value) success,
    required TResult Function(_DataImportResultFailure value) failure,
    required TResult Function(_DataImportResultInProgress value) inProgress,
  }) {
    return success(this);
  }

  @override
  @optionalTypeArgs
  TResult? mapOrNull<TResult extends Object?>({
    TResult? Function(_DataImportResultSuccess value)? success,
    TResult? Function(_DataImportResultFailure value)? failure,
    TResult? Function(_DataImportResultInProgress value)? inProgress,
  }) {
    return success?.call(this);
  }

  @override
  @optionalTypeArgs
  TResult maybeMap<TResult extends Object?>({
    TResult Function(_DataImportResultSuccess value)? success,
    TResult Function(_DataImportResultFailure value)? failure,
    TResult Function(_DataImportResultInProgress value)? inProgress,
    required TResult orElse(),
  }) {
    if (success != null) {
      return success(this);
    }
    return orElse();
  }
}

abstract class _DataImportResultSuccess implements DataImportResult {
  const factory _DataImportResultSuccess(
      {required final int importedRecords,
      required final int skippedRecords,
      required final int errorRecords,
      required final List<String> warnings,
      required final DateTime importTime}) = _$DataImportResultSuccessImpl;

  int get importedRecords;
  int get skippedRecords;
  int get errorRecords;
  List<String> get warnings;
  DateTime get importTime;

  /// Create a copy of DataImportResult
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$DataImportResultSuccessImplCopyWith<_$DataImportResultSuccessImpl>
      get copyWith => throw _privateConstructorUsedError;
}

/// @nodoc
abstract class _$$DataImportResultFailureImplCopyWith<$Res> {
  factory _$$DataImportResultFailureImplCopyWith(
          _$DataImportResultFailureImpl value,
          $Res Function(_$DataImportResultFailureImpl) then) =
      __$$DataImportResultFailureImplCopyWithImpl<$Res>;
  @useResult
  $Res call(
      {String errorMessage,
      DateTime importTime,
      List<String> validationErrors});
}

/// @nodoc
class __$$DataImportResultFailureImplCopyWithImpl<$Res>
    extends _$DataImportResultCopyWithImpl<$Res, _$DataImportResultFailureImpl>
    implements _$$DataImportResultFailureImplCopyWith<$Res> {
  __$$DataImportResultFailureImplCopyWithImpl(
      _$DataImportResultFailureImpl _value,
      $Res Function(_$DataImportResultFailureImpl) _then)
      : super(_value, _then);

  /// Create a copy of DataImportResult
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? errorMessage = null,
    Object? importTime = null,
    Object? validationErrors = null,
  }) {
    return _then(_$DataImportResultFailureImpl(
      errorMessage: null == errorMessage
          ? _value.errorMessage
          : errorMessage // ignore: cast_nullable_to_non_nullable
              as String,
      importTime: null == importTime
          ? _value.importTime
          : importTime // ignore: cast_nullable_to_non_nullable
              as DateTime,
      validationErrors: null == validationErrors
          ? _value._validationErrors
          : validationErrors // ignore: cast_nullable_to_non_nullable
              as List<String>,
    ));
  }
}

/// @nodoc

class _$DataImportResultFailureImpl implements _DataImportResultFailure {
  const _$DataImportResultFailureImpl(
      {required this.errorMessage,
      required this.importTime,
      final List<String> validationErrors = const []})
      : _validationErrors = validationErrors;

  @override
  final String errorMessage;
  @override
  final DateTime importTime;
  final List<String> _validationErrors;
  @override
  @JsonKey()
  List<String> get validationErrors {
    if (_validationErrors is EqualUnmodifiableListView)
      return _validationErrors;
    // ignore: implicit_dynamic_type
    return EqualUnmodifiableListView(_validationErrors);
  }

  @override
  String toString() {
    return 'DataImportResult.failure(errorMessage: $errorMessage, importTime: $importTime, validationErrors: $validationErrors)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$DataImportResultFailureImpl &&
            (identical(other.errorMessage, errorMessage) ||
                other.errorMessage == errorMessage) &&
            (identical(other.importTime, importTime) ||
                other.importTime == importTime) &&
            const DeepCollectionEquality()
                .equals(other._validationErrors, _validationErrors));
  }

  @override
  int get hashCode => Object.hash(runtimeType, errorMessage, importTime,
      const DeepCollectionEquality().hash(_validationErrors));

  /// Create a copy of DataImportResult
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$DataImportResultFailureImplCopyWith<_$DataImportResultFailureImpl>
      get copyWith => __$$DataImportResultFailureImplCopyWithImpl<
          _$DataImportResultFailureImpl>(this, _$identity);

  @override
  @optionalTypeArgs
  TResult when<TResult extends Object?>({
    required TResult Function(int importedRecords, int skippedRecords,
            int errorRecords, List<String> warnings, DateTime importTime)
        success,
    required TResult Function(String errorMessage, DateTime importTime,
            List<String> validationErrors)
        failure,
    required TResult Function(double progress, String currentOperation)
        inProgress,
  }) {
    return failure(errorMessage, importTime, validationErrors);
  }

  @override
  @optionalTypeArgs
  TResult? whenOrNull<TResult extends Object?>({
    TResult? Function(int importedRecords, int skippedRecords, int errorRecords,
            List<String> warnings, DateTime importTime)?
        success,
    TResult? Function(String errorMessage, DateTime importTime,
            List<String> validationErrors)?
        failure,
    TResult? Function(double progress, String currentOperation)? inProgress,
  }) {
    return failure?.call(errorMessage, importTime, validationErrors);
  }

  @override
  @optionalTypeArgs
  TResult maybeWhen<TResult extends Object?>({
    TResult Function(int importedRecords, int skippedRecords, int errorRecords,
            List<String> warnings, DateTime importTime)?
        success,
    TResult Function(String errorMessage, DateTime importTime,
            List<String> validationErrors)?
        failure,
    TResult Function(double progress, String currentOperation)? inProgress,
    required TResult orElse(),
  }) {
    if (failure != null) {
      return failure(errorMessage, importTime, validationErrors);
    }
    return orElse();
  }

  @override
  @optionalTypeArgs
  TResult map<TResult extends Object?>({
    required TResult Function(_DataImportResultSuccess value) success,
    required TResult Function(_DataImportResultFailure value) failure,
    required TResult Function(_DataImportResultInProgress value) inProgress,
  }) {
    return failure(this);
  }

  @override
  @optionalTypeArgs
  TResult? mapOrNull<TResult extends Object?>({
    TResult? Function(_DataImportResultSuccess value)? success,
    TResult? Function(_DataImportResultFailure value)? failure,
    TResult? Function(_DataImportResultInProgress value)? inProgress,
  }) {
    return failure?.call(this);
  }

  @override
  @optionalTypeArgs
  TResult maybeMap<TResult extends Object?>({
    TResult Function(_DataImportResultSuccess value)? success,
    TResult Function(_DataImportResultFailure value)? failure,
    TResult Function(_DataImportResultInProgress value)? inProgress,
    required TResult orElse(),
  }) {
    if (failure != null) {
      return failure(this);
    }
    return orElse();
  }
}

abstract class _DataImportResultFailure implements DataImportResult {
  const factory _DataImportResultFailure(
      {required final String errorMessage,
      required final DateTime importTime,
      final List<String> validationErrors}) = _$DataImportResultFailureImpl;

  String get errorMessage;
  DateTime get importTime;
  List<String> get validationErrors;

  /// Create a copy of DataImportResult
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$DataImportResultFailureImplCopyWith<_$DataImportResultFailureImpl>
      get copyWith => throw _privateConstructorUsedError;
}

/// @nodoc
abstract class _$$DataImportResultInProgressImplCopyWith<$Res> {
  factory _$$DataImportResultInProgressImplCopyWith(
          _$DataImportResultInProgressImpl value,
          $Res Function(_$DataImportResultInProgressImpl) then) =
      __$$DataImportResultInProgressImplCopyWithImpl<$Res>;
  @useResult
  $Res call({double progress, String currentOperation});
}

/// @nodoc
class __$$DataImportResultInProgressImplCopyWithImpl<$Res>
    extends _$DataImportResultCopyWithImpl<$Res,
        _$DataImportResultInProgressImpl>
    implements _$$DataImportResultInProgressImplCopyWith<$Res> {
  __$$DataImportResultInProgressImplCopyWithImpl(
      _$DataImportResultInProgressImpl _value,
      $Res Function(_$DataImportResultInProgressImpl) _then)
      : super(_value, _then);

  /// Create a copy of DataImportResult
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? progress = null,
    Object? currentOperation = null,
  }) {
    return _then(_$DataImportResultInProgressImpl(
      progress: null == progress
          ? _value.progress
          : progress // ignore: cast_nullable_to_non_nullable
              as double,
      currentOperation: null == currentOperation
          ? _value.currentOperation
          : currentOperation // ignore: cast_nullable_to_non_nullable
              as String,
    ));
  }
}

/// @nodoc

class _$DataImportResultInProgressImpl implements _DataImportResultInProgress {
  const _$DataImportResultInProgressImpl(
      {required this.progress, required this.currentOperation});

  @override
  final double progress;
  @override
  final String currentOperation;

  @override
  String toString() {
    return 'DataImportResult.inProgress(progress: $progress, currentOperation: $currentOperation)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$DataImportResultInProgressImpl &&
            (identical(other.progress, progress) ||
                other.progress == progress) &&
            (identical(other.currentOperation, currentOperation) ||
                other.currentOperation == currentOperation));
  }

  @override
  int get hashCode => Object.hash(runtimeType, progress, currentOperation);

  /// Create a copy of DataImportResult
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$DataImportResultInProgressImplCopyWith<_$DataImportResultInProgressImpl>
      get copyWith => __$$DataImportResultInProgressImplCopyWithImpl<
          _$DataImportResultInProgressImpl>(this, _$identity);

  @override
  @optionalTypeArgs
  TResult when<TResult extends Object?>({
    required TResult Function(int importedRecords, int skippedRecords,
            int errorRecords, List<String> warnings, DateTime importTime)
        success,
    required TResult Function(String errorMessage, DateTime importTime,
            List<String> validationErrors)
        failure,
    required TResult Function(double progress, String currentOperation)
        inProgress,
  }) {
    return inProgress(progress, currentOperation);
  }

  @override
  @optionalTypeArgs
  TResult? whenOrNull<TResult extends Object?>({
    TResult? Function(int importedRecords, int skippedRecords, int errorRecords,
            List<String> warnings, DateTime importTime)?
        success,
    TResult? Function(String errorMessage, DateTime importTime,
            List<String> validationErrors)?
        failure,
    TResult? Function(double progress, String currentOperation)? inProgress,
  }) {
    return inProgress?.call(progress, currentOperation);
  }

  @override
  @optionalTypeArgs
  TResult maybeWhen<TResult extends Object?>({
    TResult Function(int importedRecords, int skippedRecords, int errorRecords,
            List<String> warnings, DateTime importTime)?
        success,
    TResult Function(String errorMessage, DateTime importTime,
            List<String> validationErrors)?
        failure,
    TResult Function(double progress, String currentOperation)? inProgress,
    required TResult orElse(),
  }) {
    if (inProgress != null) {
      return inProgress(progress, currentOperation);
    }
    return orElse();
  }

  @override
  @optionalTypeArgs
  TResult map<TResult extends Object?>({
    required TResult Function(_DataImportResultSuccess value) success,
    required TResult Function(_DataImportResultFailure value) failure,
    required TResult Function(_DataImportResultInProgress value) inProgress,
  }) {
    return inProgress(this);
  }

  @override
  @optionalTypeArgs
  TResult? mapOrNull<TResult extends Object?>({
    TResult? Function(_DataImportResultSuccess value)? success,
    TResult? Function(_DataImportResultFailure value)? failure,
    TResult? Function(_DataImportResultInProgress value)? inProgress,
  }) {
    return inProgress?.call(this);
  }

  @override
  @optionalTypeArgs
  TResult maybeMap<TResult extends Object?>({
    TResult Function(_DataImportResultSuccess value)? success,
    TResult Function(_DataImportResultFailure value)? failure,
    TResult Function(_DataImportResultInProgress value)? inProgress,
    required TResult orElse(),
  }) {
    if (inProgress != null) {
      return inProgress(this);
    }
    return orElse();
  }
}

abstract class _DataImportResultInProgress implements DataImportResult {
  const factory _DataImportResultInProgress(
          {required final double progress,
          required final String currentOperation}) =
      _$DataImportResultInProgressImpl;

  double get progress;
  String get currentOperation;

  /// Create a copy of DataImportResult
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$DataImportResultInProgressImplCopyWith<_$DataImportResultInProgressImpl>
      get copyWith => throw _privateConstructorUsedError;
}

/// @nodoc
mixin _$DataUsageAnalytics {
  int get totalWorkouts => throw _privateConstructorUsedError;
  int get totalExercises => throw _privateConstructorUsedError;
  int get totalMeasurements => throw _privateConstructorUsedError;
  int get totalDataSizeBytes => throw _privateConstructorUsedError;
  DateTime get lastExport => throw _privateConstructorUsedError;
  DateTime get lastImport => throw _privateConstructorUsedError;
  List<DataCategoryUsage> get categoryBreakdown =>
      throw _privateConstructorUsedError;

  /// Create a copy of DataUsageAnalytics
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  $DataUsageAnalyticsCopyWith<DataUsageAnalytics> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $DataUsageAnalyticsCopyWith<$Res> {
  factory $DataUsageAnalyticsCopyWith(
          DataUsageAnalytics value, $Res Function(DataUsageAnalytics) then) =
      _$DataUsageAnalyticsCopyWithImpl<$Res, DataUsageAnalytics>;
  @useResult
  $Res call(
      {int totalWorkouts,
      int totalExercises,
      int totalMeasurements,
      int totalDataSizeBytes,
      DateTime lastExport,
      DateTime lastImport,
      List<DataCategoryUsage> categoryBreakdown});
}

/// @nodoc
class _$DataUsageAnalyticsCopyWithImpl<$Res, $Val extends DataUsageAnalytics>
    implements $DataUsageAnalyticsCopyWith<$Res> {
  _$DataUsageAnalyticsCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  /// Create a copy of DataUsageAnalytics
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? totalWorkouts = null,
    Object? totalExercises = null,
    Object? totalMeasurements = null,
    Object? totalDataSizeBytes = null,
    Object? lastExport = null,
    Object? lastImport = null,
    Object? categoryBreakdown = null,
  }) {
    return _then(_value.copyWith(
      totalWorkouts: null == totalWorkouts
          ? _value.totalWorkouts
          : totalWorkouts // ignore: cast_nullable_to_non_nullable
              as int,
      totalExercises: null == totalExercises
          ? _value.totalExercises
          : totalExercises // ignore: cast_nullable_to_non_nullable
              as int,
      totalMeasurements: null == totalMeasurements
          ? _value.totalMeasurements
          : totalMeasurements // ignore: cast_nullable_to_non_nullable
              as int,
      totalDataSizeBytes: null == totalDataSizeBytes
          ? _value.totalDataSizeBytes
          : totalDataSizeBytes // ignore: cast_nullable_to_non_nullable
              as int,
      lastExport: null == lastExport
          ? _value.lastExport
          : lastExport // ignore: cast_nullable_to_non_nullable
              as DateTime,
      lastImport: null == lastImport
          ? _value.lastImport
          : lastImport // ignore: cast_nullable_to_non_nullable
              as DateTime,
      categoryBreakdown: null == categoryBreakdown
          ? _value.categoryBreakdown
          : categoryBreakdown // ignore: cast_nullable_to_non_nullable
              as List<DataCategoryUsage>,
    ) as $Val);
  }
}

/// @nodoc
abstract class _$$DataUsageAnalyticsImplCopyWith<$Res>
    implements $DataUsageAnalyticsCopyWith<$Res> {
  factory _$$DataUsageAnalyticsImplCopyWith(_$DataUsageAnalyticsImpl value,
          $Res Function(_$DataUsageAnalyticsImpl) then) =
      __$$DataUsageAnalyticsImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call(
      {int totalWorkouts,
      int totalExercises,
      int totalMeasurements,
      int totalDataSizeBytes,
      DateTime lastExport,
      DateTime lastImport,
      List<DataCategoryUsage> categoryBreakdown});
}

/// @nodoc
class __$$DataUsageAnalyticsImplCopyWithImpl<$Res>
    extends _$DataUsageAnalyticsCopyWithImpl<$Res, _$DataUsageAnalyticsImpl>
    implements _$$DataUsageAnalyticsImplCopyWith<$Res> {
  __$$DataUsageAnalyticsImplCopyWithImpl(_$DataUsageAnalyticsImpl _value,
      $Res Function(_$DataUsageAnalyticsImpl) _then)
      : super(_value, _then);

  /// Create a copy of DataUsageAnalytics
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? totalWorkouts = null,
    Object? totalExercises = null,
    Object? totalMeasurements = null,
    Object? totalDataSizeBytes = null,
    Object? lastExport = null,
    Object? lastImport = null,
    Object? categoryBreakdown = null,
  }) {
    return _then(_$DataUsageAnalyticsImpl(
      totalWorkouts: null == totalWorkouts
          ? _value.totalWorkouts
          : totalWorkouts // ignore: cast_nullable_to_non_nullable
              as int,
      totalExercises: null == totalExercises
          ? _value.totalExercises
          : totalExercises // ignore: cast_nullable_to_non_nullable
              as int,
      totalMeasurements: null == totalMeasurements
          ? _value.totalMeasurements
          : totalMeasurements // ignore: cast_nullable_to_non_nullable
              as int,
      totalDataSizeBytes: null == totalDataSizeBytes
          ? _value.totalDataSizeBytes
          : totalDataSizeBytes // ignore: cast_nullable_to_non_nullable
              as int,
      lastExport: null == lastExport
          ? _value.lastExport
          : lastExport // ignore: cast_nullable_to_non_nullable
              as DateTime,
      lastImport: null == lastImport
          ? _value.lastImport
          : lastImport // ignore: cast_nullable_to_non_nullable
              as DateTime,
      categoryBreakdown: null == categoryBreakdown
          ? _value._categoryBreakdown
          : categoryBreakdown // ignore: cast_nullable_to_non_nullable
              as List<DataCategoryUsage>,
    ));
  }
}

/// @nodoc

class _$DataUsageAnalyticsImpl extends _DataUsageAnalytics {
  const _$DataUsageAnalyticsImpl(
      {required this.totalWorkouts,
      required this.totalExercises,
      required this.totalMeasurements,
      required this.totalDataSizeBytes,
      required this.lastExport,
      required this.lastImport,
      required final List<DataCategoryUsage> categoryBreakdown})
      : _categoryBreakdown = categoryBreakdown,
        super._();

  @override
  final int totalWorkouts;
  @override
  final int totalExercises;
  @override
  final int totalMeasurements;
  @override
  final int totalDataSizeBytes;
  @override
  final DateTime lastExport;
  @override
  final DateTime lastImport;
  final List<DataCategoryUsage> _categoryBreakdown;
  @override
  List<DataCategoryUsage> get categoryBreakdown {
    if (_categoryBreakdown is EqualUnmodifiableListView)
      return _categoryBreakdown;
    // ignore: implicit_dynamic_type
    return EqualUnmodifiableListView(_categoryBreakdown);
  }

  @override
  String toString() {
    return 'DataUsageAnalytics(totalWorkouts: $totalWorkouts, totalExercises: $totalExercises, totalMeasurements: $totalMeasurements, totalDataSizeBytes: $totalDataSizeBytes, lastExport: $lastExport, lastImport: $lastImport, categoryBreakdown: $categoryBreakdown)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$DataUsageAnalyticsImpl &&
            (identical(other.totalWorkouts, totalWorkouts) ||
                other.totalWorkouts == totalWorkouts) &&
            (identical(other.totalExercises, totalExercises) ||
                other.totalExercises == totalExercises) &&
            (identical(other.totalMeasurements, totalMeasurements) ||
                other.totalMeasurements == totalMeasurements) &&
            (identical(other.totalDataSizeBytes, totalDataSizeBytes) ||
                other.totalDataSizeBytes == totalDataSizeBytes) &&
            (identical(other.lastExport, lastExport) ||
                other.lastExport == lastExport) &&
            (identical(other.lastImport, lastImport) ||
                other.lastImport == lastImport) &&
            const DeepCollectionEquality()
                .equals(other._categoryBreakdown, _categoryBreakdown));
  }

  @override
  int get hashCode => Object.hash(
      runtimeType,
      totalWorkouts,
      totalExercises,
      totalMeasurements,
      totalDataSizeBytes,
      lastExport,
      lastImport,
      const DeepCollectionEquality().hash(_categoryBreakdown));

  /// Create a copy of DataUsageAnalytics
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$DataUsageAnalyticsImplCopyWith<_$DataUsageAnalyticsImpl> get copyWith =>
      __$$DataUsageAnalyticsImplCopyWithImpl<_$DataUsageAnalyticsImpl>(
          this, _$identity);
}

abstract class _DataUsageAnalytics extends DataUsageAnalytics {
  const factory _DataUsageAnalytics(
          {required final int totalWorkouts,
          required final int totalExercises,
          required final int totalMeasurements,
          required final int totalDataSizeBytes,
          required final DateTime lastExport,
          required final DateTime lastImport,
          required final List<DataCategoryUsage> categoryBreakdown}) =
      _$DataUsageAnalyticsImpl;
  const _DataUsageAnalytics._() : super._();

  @override
  int get totalWorkouts;
  @override
  int get totalExercises;
  @override
  int get totalMeasurements;
  @override
  int get totalDataSizeBytes;
  @override
  DateTime get lastExport;
  @override
  DateTime get lastImport;
  @override
  List<DataCategoryUsage> get categoryBreakdown;

  /// Create a copy of DataUsageAnalytics
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$DataUsageAnalyticsImplCopyWith<_$DataUsageAnalyticsImpl> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
mixin _$DataCategoryUsage {
  String get category => throw _privateConstructorUsedError;
  int get recordCount => throw _privateConstructorUsedError;
  int get sizeBytes => throw _privateConstructorUsedError;
  double get percentageOfTotal => throw _privateConstructorUsedError;

  /// Create a copy of DataCategoryUsage
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  $DataCategoryUsageCopyWith<DataCategoryUsage> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $DataCategoryUsageCopyWith<$Res> {
  factory $DataCategoryUsageCopyWith(
          DataCategoryUsage value, $Res Function(DataCategoryUsage) then) =
      _$DataCategoryUsageCopyWithImpl<$Res, DataCategoryUsage>;
  @useResult
  $Res call(
      {String category,
      int recordCount,
      int sizeBytes,
      double percentageOfTotal});
}

/// @nodoc
class _$DataCategoryUsageCopyWithImpl<$Res, $Val extends DataCategoryUsage>
    implements $DataCategoryUsageCopyWith<$Res> {
  _$DataCategoryUsageCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  /// Create a copy of DataCategoryUsage
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? category = null,
    Object? recordCount = null,
    Object? sizeBytes = null,
    Object? percentageOfTotal = null,
  }) {
    return _then(_value.copyWith(
      category: null == category
          ? _value.category
          : category // ignore: cast_nullable_to_non_nullable
              as String,
      recordCount: null == recordCount
          ? _value.recordCount
          : recordCount // ignore: cast_nullable_to_non_nullable
              as int,
      sizeBytes: null == sizeBytes
          ? _value.sizeBytes
          : sizeBytes // ignore: cast_nullable_to_non_nullable
              as int,
      percentageOfTotal: null == percentageOfTotal
          ? _value.percentageOfTotal
          : percentageOfTotal // ignore: cast_nullable_to_non_nullable
              as double,
    ) as $Val);
  }
}

/// @nodoc
abstract class _$$DataCategoryUsageImplCopyWith<$Res>
    implements $DataCategoryUsageCopyWith<$Res> {
  factory _$$DataCategoryUsageImplCopyWith(_$DataCategoryUsageImpl value,
          $Res Function(_$DataCategoryUsageImpl) then) =
      __$$DataCategoryUsageImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call(
      {String category,
      int recordCount,
      int sizeBytes,
      double percentageOfTotal});
}

/// @nodoc
class __$$DataCategoryUsageImplCopyWithImpl<$Res>
    extends _$DataCategoryUsageCopyWithImpl<$Res, _$DataCategoryUsageImpl>
    implements _$$DataCategoryUsageImplCopyWith<$Res> {
  __$$DataCategoryUsageImplCopyWithImpl(_$DataCategoryUsageImpl _value,
      $Res Function(_$DataCategoryUsageImpl) _then)
      : super(_value, _then);

  /// Create a copy of DataCategoryUsage
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? category = null,
    Object? recordCount = null,
    Object? sizeBytes = null,
    Object? percentageOfTotal = null,
  }) {
    return _then(_$DataCategoryUsageImpl(
      category: null == category
          ? _value.category
          : category // ignore: cast_nullable_to_non_nullable
              as String,
      recordCount: null == recordCount
          ? _value.recordCount
          : recordCount // ignore: cast_nullable_to_non_nullable
              as int,
      sizeBytes: null == sizeBytes
          ? _value.sizeBytes
          : sizeBytes // ignore: cast_nullable_to_non_nullable
              as int,
      percentageOfTotal: null == percentageOfTotal
          ? _value.percentageOfTotal
          : percentageOfTotal // ignore: cast_nullable_to_non_nullable
              as double,
    ));
  }
}

/// @nodoc

class _$DataCategoryUsageImpl implements _DataCategoryUsage {
  const _$DataCategoryUsageImpl(
      {required this.category,
      required this.recordCount,
      required this.sizeBytes,
      required this.percentageOfTotal});

  @override
  final String category;
  @override
  final int recordCount;
  @override
  final int sizeBytes;
  @override
  final double percentageOfTotal;

  @override
  String toString() {
    return 'DataCategoryUsage(category: $category, recordCount: $recordCount, sizeBytes: $sizeBytes, percentageOfTotal: $percentageOfTotal)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$DataCategoryUsageImpl &&
            (identical(other.category, category) ||
                other.category == category) &&
            (identical(other.recordCount, recordCount) ||
                other.recordCount == recordCount) &&
            (identical(other.sizeBytes, sizeBytes) ||
                other.sizeBytes == sizeBytes) &&
            (identical(other.percentageOfTotal, percentageOfTotal) ||
                other.percentageOfTotal == percentageOfTotal));
  }

  @override
  int get hashCode => Object.hash(
      runtimeType, category, recordCount, sizeBytes, percentageOfTotal);

  /// Create a copy of DataCategoryUsage
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$DataCategoryUsageImplCopyWith<_$DataCategoryUsageImpl> get copyWith =>
      __$$DataCategoryUsageImplCopyWithImpl<_$DataCategoryUsageImpl>(
          this, _$identity);
}

abstract class _DataCategoryUsage implements DataCategoryUsage {
  const factory _DataCategoryUsage(
      {required final String category,
      required final int recordCount,
      required final int sizeBytes,
      required final double percentageOfTotal}) = _$DataCategoryUsageImpl;

  @override
  String get category;
  @override
  int get recordCount;
  @override
  int get sizeBytes;
  @override
  double get percentageOfTotal;

  /// Create a copy of DataCategoryUsage
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$DataCategoryUsageImplCopyWith<_$DataCategoryUsageImpl> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
mixin _$DataRetentionSettings {
  int get workoutRetentionDays => throw _privateConstructorUsedError;
  int get measurementRetentionDays => throw _privateConstructorUsedError;
  int get exportRetentionDays => throw _privateConstructorUsedError;
  bool get autoDeleteOldRecords => throw _privateConstructorUsedError;
  bool get preserveImportantRecords => throw _privateConstructorUsedError;
  List<String> get protectedRecordTypes => throw _privateConstructorUsedError;

  /// Create a copy of DataRetentionSettings
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  $DataRetentionSettingsCopyWith<DataRetentionSettings> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $DataRetentionSettingsCopyWith<$Res> {
  factory $DataRetentionSettingsCopyWith(DataRetentionSettings value,
          $Res Function(DataRetentionSettings) then) =
      _$DataRetentionSettingsCopyWithImpl<$Res, DataRetentionSettings>;
  @useResult
  $Res call(
      {int workoutRetentionDays,
      int measurementRetentionDays,
      int exportRetentionDays,
      bool autoDeleteOldRecords,
      bool preserveImportantRecords,
      List<String> protectedRecordTypes});
}

/// @nodoc
class _$DataRetentionSettingsCopyWithImpl<$Res,
        $Val extends DataRetentionSettings>
    implements $DataRetentionSettingsCopyWith<$Res> {
  _$DataRetentionSettingsCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  /// Create a copy of DataRetentionSettings
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? workoutRetentionDays = null,
    Object? measurementRetentionDays = null,
    Object? exportRetentionDays = null,
    Object? autoDeleteOldRecords = null,
    Object? preserveImportantRecords = null,
    Object? protectedRecordTypes = null,
  }) {
    return _then(_value.copyWith(
      workoutRetentionDays: null == workoutRetentionDays
          ? _value.workoutRetentionDays
          : workoutRetentionDays // ignore: cast_nullable_to_non_nullable
              as int,
      measurementRetentionDays: null == measurementRetentionDays
          ? _value.measurementRetentionDays
          : measurementRetentionDays // ignore: cast_nullable_to_non_nullable
              as int,
      exportRetentionDays: null == exportRetentionDays
          ? _value.exportRetentionDays
          : exportRetentionDays // ignore: cast_nullable_to_non_nullable
              as int,
      autoDeleteOldRecords: null == autoDeleteOldRecords
          ? _value.autoDeleteOldRecords
          : autoDeleteOldRecords // ignore: cast_nullable_to_non_nullable
              as bool,
      preserveImportantRecords: null == preserveImportantRecords
          ? _value.preserveImportantRecords
          : preserveImportantRecords // ignore: cast_nullable_to_non_nullable
              as bool,
      protectedRecordTypes: null == protectedRecordTypes
          ? _value.protectedRecordTypes
          : protectedRecordTypes // ignore: cast_nullable_to_non_nullable
              as List<String>,
    ) as $Val);
  }
}

/// @nodoc
abstract class _$$DataRetentionSettingsImplCopyWith<$Res>
    implements $DataRetentionSettingsCopyWith<$Res> {
  factory _$$DataRetentionSettingsImplCopyWith(
          _$DataRetentionSettingsImpl value,
          $Res Function(_$DataRetentionSettingsImpl) then) =
      __$$DataRetentionSettingsImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call(
      {int workoutRetentionDays,
      int measurementRetentionDays,
      int exportRetentionDays,
      bool autoDeleteOldRecords,
      bool preserveImportantRecords,
      List<String> protectedRecordTypes});
}

/// @nodoc
class __$$DataRetentionSettingsImplCopyWithImpl<$Res>
    extends _$DataRetentionSettingsCopyWithImpl<$Res,
        _$DataRetentionSettingsImpl>
    implements _$$DataRetentionSettingsImplCopyWith<$Res> {
  __$$DataRetentionSettingsImplCopyWithImpl(_$DataRetentionSettingsImpl _value,
      $Res Function(_$DataRetentionSettingsImpl) _then)
      : super(_value, _then);

  /// Create a copy of DataRetentionSettings
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? workoutRetentionDays = null,
    Object? measurementRetentionDays = null,
    Object? exportRetentionDays = null,
    Object? autoDeleteOldRecords = null,
    Object? preserveImportantRecords = null,
    Object? protectedRecordTypes = null,
  }) {
    return _then(_$DataRetentionSettingsImpl(
      workoutRetentionDays: null == workoutRetentionDays
          ? _value.workoutRetentionDays
          : workoutRetentionDays // ignore: cast_nullable_to_non_nullable
              as int,
      measurementRetentionDays: null == measurementRetentionDays
          ? _value.measurementRetentionDays
          : measurementRetentionDays // ignore: cast_nullable_to_non_nullable
              as int,
      exportRetentionDays: null == exportRetentionDays
          ? _value.exportRetentionDays
          : exportRetentionDays // ignore: cast_nullable_to_non_nullable
              as int,
      autoDeleteOldRecords: null == autoDeleteOldRecords
          ? _value.autoDeleteOldRecords
          : autoDeleteOldRecords // ignore: cast_nullable_to_non_nullable
              as bool,
      preserveImportantRecords: null == preserveImportantRecords
          ? _value.preserveImportantRecords
          : preserveImportantRecords // ignore: cast_nullable_to_non_nullable
              as bool,
      protectedRecordTypes: null == protectedRecordTypes
          ? _value._protectedRecordTypes
          : protectedRecordTypes // ignore: cast_nullable_to_non_nullable
              as List<String>,
    ));
  }
}

/// @nodoc

class _$DataRetentionSettingsImpl extends _DataRetentionSettings {
  const _$DataRetentionSettingsImpl(
      {this.workoutRetentionDays = 365,
      this.measurementRetentionDays = 180,
      this.exportRetentionDays = 90,
      this.autoDeleteOldRecords = false,
      this.preserveImportantRecords = false,
      final List<String> protectedRecordTypes = const []})
      : _protectedRecordTypes = protectedRecordTypes,
        super._();

  @override
  @JsonKey()
  final int workoutRetentionDays;
  @override
  @JsonKey()
  final int measurementRetentionDays;
  @override
  @JsonKey()
  final int exportRetentionDays;
  @override
  @JsonKey()
  final bool autoDeleteOldRecords;
  @override
  @JsonKey()
  final bool preserveImportantRecords;
  final List<String> _protectedRecordTypes;
  @override
  @JsonKey()
  List<String> get protectedRecordTypes {
    if (_protectedRecordTypes is EqualUnmodifiableListView)
      return _protectedRecordTypes;
    // ignore: implicit_dynamic_type
    return EqualUnmodifiableListView(_protectedRecordTypes);
  }

  @override
  String toString() {
    return 'DataRetentionSettings(workoutRetentionDays: $workoutRetentionDays, measurementRetentionDays: $measurementRetentionDays, exportRetentionDays: $exportRetentionDays, autoDeleteOldRecords: $autoDeleteOldRecords, preserveImportantRecords: $preserveImportantRecords, protectedRecordTypes: $protectedRecordTypes)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$DataRetentionSettingsImpl &&
            (identical(other.workoutRetentionDays, workoutRetentionDays) ||
                other.workoutRetentionDays == workoutRetentionDays) &&
            (identical(
                    other.measurementRetentionDays, measurementRetentionDays) ||
                other.measurementRetentionDays == measurementRetentionDays) &&
            (identical(other.exportRetentionDays, exportRetentionDays) ||
                other.exportRetentionDays == exportRetentionDays) &&
            (identical(other.autoDeleteOldRecords, autoDeleteOldRecords) ||
                other.autoDeleteOldRecords == autoDeleteOldRecords) &&
            (identical(
                    other.preserveImportantRecords, preserveImportantRecords) ||
                other.preserveImportantRecords == preserveImportantRecords) &&
            const DeepCollectionEquality()
                .equals(other._protectedRecordTypes, _protectedRecordTypes));
  }

  @override
  int get hashCode => Object.hash(
      runtimeType,
      workoutRetentionDays,
      measurementRetentionDays,
      exportRetentionDays,
      autoDeleteOldRecords,
      preserveImportantRecords,
      const DeepCollectionEquality().hash(_protectedRecordTypes));

  /// Create a copy of DataRetentionSettings
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$DataRetentionSettingsImplCopyWith<_$DataRetentionSettingsImpl>
      get copyWith => __$$DataRetentionSettingsImplCopyWithImpl<
          _$DataRetentionSettingsImpl>(this, _$identity);
}

abstract class _DataRetentionSettings extends DataRetentionSettings {
  const factory _DataRetentionSettings(
      {final int workoutRetentionDays,
      final int measurementRetentionDays,
      final int exportRetentionDays,
      final bool autoDeleteOldRecords,
      final bool preserveImportantRecords,
      final List<String> protectedRecordTypes}) = _$DataRetentionSettingsImpl;
  const _DataRetentionSettings._() : super._();

  @override
  int get workoutRetentionDays;
  @override
  int get measurementRetentionDays;
  @override
  int get exportRetentionDays;
  @override
  bool get autoDeleteOldRecords;
  @override
  bool get preserveImportantRecords;
  @override
  List<String> get protectedRecordTypes;

  /// Create a copy of DataRetentionSettings
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$DataRetentionSettingsImplCopyWith<_$DataRetentionSettingsImpl>
      get copyWith => throw _privateConstructorUsedError;
}
