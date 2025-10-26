import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../data/services/data_export_service.dart';
import '../../data/models/data_export_model.dart';

/// Provider for data export service
final dataExportServiceProvider = Provider<DataExportService>((ref) {
  return DataExportService();
});

/// Provider for data export configuration
final dataExportConfigProvider = StateProvider<DataExportConfig>((ref) {
  return DataExportConfig(
    format: const ExportFormat.json(),
    includeWorkouts: true,
    includeExercises: true,
    includeUserProfile: true,
    includeMeasurements: true,
    includeSensitiveData: false,
    compressFile: false,
  );
});

/// Provider for data import configuration
final dataImportConfigProvider = StateProvider<DataImportConfig?>((ref) {
  return null;
});

/// Provider for data export result
final dataExportResultProvider = StateProvider<DataExportResult?>((ref) {
  return null;
});

/// Provider for data import result
final dataImportResultProvider = StateProvider<DataImportResult?>((ref) {
  return null;
});

/// Provider for data usage analytics
final dataUsageAnalyticsProvider = FutureProvider<DataUsageAnalytics>((ref) async {
  final service = ref.read(dataExportServiceProvider);
  return service.getDataUsageAnalytics();
});

/// Provider for export files list
final exportFilesProvider = FutureProvider<List<FileInfo>>((ref) async {
  final service = ref.read(dataExportServiceProvider);
  return service.getExportFiles();
});

/// Provider for data retention settings
final dataRetentionSettingsProvider = StateProvider<DataRetentionSettings>((ref) {
  return const DataRetentionSettings(
    workoutRetentionDays: 365,
    measurementRetentionDays: 180,
    exportRetentionDays: 90,
    autoDeleteOldRecords: false,
    preserveImportantRecords: false,
    protectedRecordTypes: [],
  );
});

/// Provider for export/import loading state
final dataOperationLoadingProvider = StateProvider<bool>((ref) {
  return false;
});

/// Provider for export/import progress
final dataOperationProgressProvider = StateProvider<double>((ref) {
  return 0.0;
});

/// Provider for export/import current operation
final dataOperationCurrentProvider = StateProvider<String>((ref) {
  return '';
});

/// Provider for data export/import operations
class DataExportNotifier extends StateNotifier<AsyncValue<void>> {
  final DataExportService _service;
  final Ref _ref;

  DataExportNotifier(this._service, this._ref) : super(const AsyncValue.data(null));

  /// Export data with the given configuration
  Future<void> exportData(DataExportConfig config) async {
    state = const AsyncValue.loading();
    
    try {
      _ref.read(dataOperationLoadingProvider.notifier).state = true;
      _ref.read(dataOperationProgressProvider.notifier).state = 0.0;

      await for (final result in _service.exportData(config)) {
        _ref.read(dataExportResultProvider.notifier).state = result;
        
        result.when(
          inProgress: (progress, currentOperation) {
            _ref.read(dataOperationProgressProvider.notifier).state = progress;
            _ref.read(dataOperationCurrentProvider.notifier).state = currentOperation;
          },
          success: (filePath, fileSize, exportTime, recordCount) {
            _ref.read(dataOperationLoadingProvider.notifier).state = false;
            state = AsyncValue.data(null);
          },
          failure: (errorMessage, exportTime) {
            _ref.read(dataOperationLoadingProvider.notifier).state = false;
            state = AsyncValue.error(errorMessage, StackTrace.current);
          },
        );
      }
    } catch (e, stackTrace) {
      _ref.read(dataOperationLoadingProvider.notifier).state = false;
      state = AsyncValue.error(e, stackTrace);
    }
  }

  /// Import data with the given configuration
  Future<void> importData(DataImportConfig config) async {
    state = const AsyncValue.loading();
    
    try {
      _ref.read(dataOperationLoadingProvider.notifier).state = true;
      _ref.read(dataOperationProgressProvider.notifier).state = 0.0;

      await for (final result in _service.importData(config)) {
        _ref.read(dataImportResultProvider.notifier).state = result;
        
        result.when(
          inProgress: (progress, currentOperation) {
            _ref.read(dataOperationProgressProvider.notifier).state = progress;
            _ref.read(dataOperationCurrentProvider.notifier).state = currentOperation;
          },
          success: (importedRecords, skippedRecords, errorRecords, warnings, importTime) {
            _ref.read(dataOperationLoadingProvider.notifier).state = false;
            state = AsyncValue.data(null);
          },
          failure: (errorMessage, importTime, validationErrors) {
            _ref.read(dataOperationLoadingProvider.notifier).state = false;
            state = AsyncValue.error(errorMessage, StackTrace.current);
          },
        );
      }
    } catch (e, stackTrace) {
      _ref.read(dataOperationLoadingProvider.notifier).state = false;
      state = AsyncValue.error(e, stackTrace);
    }
  }

  /// Delete export file
  Future<void> deleteExportFile(String filePath) async {
    state = const AsyncValue.loading();
    
    try {
      await _service.deleteExportFile(filePath);
      state = const AsyncValue.data(null);
    } catch (e, stackTrace) {
      state = AsyncValue.error(e, stackTrace);
    }
  }

  /// Reset operation state
  void resetOperationState() {
    _ref.read(dataOperationLoadingProvider.notifier).state = false;
    _ref.read(dataOperationProgressProvider.notifier).state = 0.0;
    _ref.read(dataOperationCurrentProvider.notifier).state = '';
    _ref.read(dataExportResultProvider.notifier).state = null;
    _ref.read(dataImportResultProvider.notifier).state = null;
    state = const AsyncValue.data(null);
  }
}

/// Provider for data export notifier
final dataExportNotifierProvider = StateNotifierProvider<DataExportNotifier, AsyncValue<void>>((ref) {
  final service = ref.read(dataExportServiceProvider);
  return DataExportNotifier(service, ref);
});

/// Provider for cloud backup status (placeholder for future implementation)
final cloudBackupStatusProvider = StateProvider<CloudBackupStatus>((ref) {
  return CloudBackupStatus.notConfigured;
});

/// Cloud backup status enum
enum CloudBackupStatus {
  notConfigured,
  configured,
  syncing,
  completed,
  error,
}

/// Provider for backup schedule settings
final backupScheduleProvider = StateProvider<BackupSchedule>((ref) {
  return const BackupSchedule(
    enabled: false,
    frequency: BackupFrequency.weekly,
    lastBackup: null,
    nextBackup: null,
  );
});

/// Backup frequency enum
enum BackupFrequency {
  daily,
  weekly,
  monthly,
}

/// Backup schedule model
class BackupSchedule {
  final bool enabled;
  final BackupFrequency frequency;
  final DateTime? lastBackup;
  final DateTime? nextBackup;

  const BackupSchedule({
    required this.enabled,
    required this.frequency,
    this.lastBackup,
    this.nextBackup,
  });
}
