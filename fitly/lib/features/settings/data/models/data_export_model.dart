import 'package:freezed_annotation/freezed_annotation.dart';

part 'data_export_model.freezed.dart';

/// Data export format options
@freezed
class ExportFormat with _$ExportFormat {
  const factory ExportFormat.json() = _JsonFormat;
  const factory ExportFormat.csv() = _CsvFormat;
  
  const ExportFormat._();
  
  String get extension {
    return when(
      json: () => '.json',
      csv: () => '.csv',
    );
  }
  
  String get displayName {
    return when(
      json: () => 'JSON',
      csv: () => 'CSV',
    );
  }
}

/// Data export configuration
@freezed
class DataExportConfig with _$DataExportConfig {
  const factory DataExportConfig({
    required ExportFormat format,
    @Default(true) bool includeWorkouts,
    @Default(true) bool includeExercises,
    @Default(true) bool includeUserProfile,
    @Default(true) bool includeMeasurements,
    @Default(false) bool includeSensitiveData,
    @Default(false) bool compressFile,
    DateTime? startDate,
    DateTime? endDate,
  }) = _DataExportConfig;
}

/// Data export result
@freezed
class DataExportResult with _$DataExportResult {
  const factory DataExportResult.success({
    required String filePath,
    required int fileSizeBytes,
    required DateTime exportTime,
    required int recordCount,
  }) = _DataExportResultSuccess;
  
  const factory DataExportResult.failure({
    required String errorMessage,
    required DateTime exportTime,
  }) = _DataExportResultFailure;
  
  const factory DataExportResult.inProgress({
    required double progress,
    required String currentOperation,
  }) = _DataExportResultInProgress;
}

/// Data import configuration
@freezed
class DataImportConfig with _$DataImportConfig {
  const factory DataImportConfig({
    required String filePath,
    @Default(false) bool skipDuplicates,
    @Default(false) bool mergeWithExisting,
    @Default(true) bool validateBeforeImport,
  }) = _DataImportConfig;
}

/// Data import result
@freezed
class DataImportResult with _$DataImportResult {
  const factory DataImportResult.success({
    required int importedRecords,
    required int skippedRecords,
    required int errorRecords,
    required List<String> warnings,
    required DateTime importTime,
  }) = _DataImportResultSuccess;
  
  const factory DataImportResult.failure({
    required String errorMessage,
    required DateTime importTime,
    @Default([]) List<String> validationErrors,
  }) = _DataImportResultFailure;
  
  const factory DataImportResult.inProgress({
    required double progress,
    required String currentOperation,
  }) = _DataImportResultInProgress;
}

/// Data usage analytics
@freezed
class DataUsageAnalytics with _$DataUsageAnalytics {
  const DataUsageAnalytics._();

  const factory DataUsageAnalytics({
    required int totalWorkouts,
    required int totalExercises,
    required int totalMeasurements,
    required int totalDataSizeBytes,
    required DateTime lastExport,
    required DateTime lastImport,
    required List<DataCategoryUsage> categoryBreakdown,
  }) = _DataUsageAnalytics;

  String get formattedDataSize {
    final bytes = totalDataSizeBytes;
    if (bytes < 1024) return '$bytes B';
    if (bytes < 1024 * 1024) return '${(bytes / 1024).toStringAsFixed(1)} KB';
    if (bytes < 1024 * 1024 * 1024) return '${(bytes / (1024 * 1024)).toStringAsFixed(1)} MB';
    return '${(bytes / (1024 * 1024 * 1024)).toStringAsFixed(1)} GB';
  }
}

/// Data category usage breakdown
@freezed
class DataCategoryUsage with _$DataCategoryUsage {
  const factory DataCategoryUsage({
    required String category,
    required int recordCount,
    required int sizeBytes,
    required double percentageOfTotal,
  }) = _DataCategoryUsage;
}

/// Data retention settings
@freezed
class DataRetentionSettings with _$DataRetentionSettings {
  const DataRetentionSettings._();

  const factory DataRetentionSettings({
    @Default(365) int workoutRetentionDays,
    @Default(180) int measurementRetentionDays,
    @Default(90) int exportRetentionDays,
    @Default(false) bool autoDeleteOldRecords,
    @Default(false) bool preserveImportantRecords,
    @Default([]) List<String> protectedRecordTypes,
  }) = _DataRetentionSettings;

  DateTime? getWorkoutCutoffDate() {
    if (workoutRetentionDays <= 0) return null;
    return DateTime.now().subtract(Duration(days: workoutRetentionDays));
  }

  DateTime? getMeasurementCutoffDate() {
    if (measurementRetentionDays <= 0) return null;
    return DateTime.now().subtract(Duration(days: measurementRetentionDays));
  }

  DateTime? getExportCutoffDate() {
    if (exportRetentionDays <= 0) return null;
    return DateTime.now().subtract(Duration(days: exportRetentionDays));
  }
}
