import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import '../../data/services/cloud_backup_service.dart';
import '../../data/models/cloud_backup_model.dart';

part 'cloud_backup_provider.freezed.dart';

/// Provider for cloud backup state management
class CloudBackupProvider extends StateNotifier<CloudBackupState> {
  final CloudBackupService _service;

  CloudBackupProvider(this._service) : super(const CloudBackupState.initial());

  /// Initialize provider
  Future<void> initialize() async {
    state = const CloudBackupState.loading();
    
    try {
      final config = await _service.getBackupConfig();
      final status = await _service.getBackupStatus();
      final history = await _service.getBackupHistory(limit: 10);
      final providers = await _service.getAvailableProviders();
      final selectedProvider = await _service.getSelectedProvider();
      final statistics = await _service.getBackupStatistics();
      
      state = CloudBackupState.loaded(
        config: config,
        status: status,
        history: history,
        providers: providers,
        selectedProvider: selectedProvider,
        statistics: statistics,
        isTestingConnection: false,
      );
    } catch (e) {
      state = CloudBackupState.error(
        errorMessage: 'Failed to initialize cloud backup: ${e.toString()}',
      );
    }
  }

  /// Update backup configuration
  Future<void> updateConfig(CloudBackupConfig config) async {
    state = state.copyWith(isSaving: true);
    
    try {
      final success = await _service.saveBackupConfig(config);
      if (success) {
        final updatedStatus = await _service.getBackupStatus();
        state = state.copyWith(
          config: config,
          status: updatedStatus,
          isSaving: false,
        );
      } else {
        state = state.copyWith(
          isSaving: false,
          errorMessage: 'Failed to save backup configuration',
        );
      }
    } catch (e) {
      state = state.copyWith(
        isSaving: false,
        errorMessage: 'Failed to update configuration: ${e.toString()}',
      );
    }
  }

  /// Toggle automatic backup
  Future<void> toggleAutomaticBackup() async {
    final currentConfig = state.config;
    if (currentConfig.isEnabled) {
      await disableAutomaticBackup();
    } else {
      await enableAutomaticBackup();
    }
  }

  /// Enable automatic backup
  Future<void> enableAutomaticBackup() async {
    state = state.copyWith(isSaving: true);
    
    try {
      final success = await _service.enableAutomaticBackup();
      if (success) {
        final updatedConfig = await _service.getBackupConfig();
        final updatedStatus = await _service.getBackupStatus();
        state = state.copyWith(
          config: updatedConfig,
          status: updatedStatus,
          isSaving: false,
        );
      } else {
        state = state.copyWith(
          isSaving: false,
          errorMessage: 'Failed to enable automatic backup',
        );
      }
    } catch (e) {
      state = state.copyWith(
        isSaving: false,
        errorMessage: 'Failed to enable backup: ${e.toString()}',
      );
    }
  }

  /// Disable automatic backup
  Future<void> disableAutomaticBackup() async {
    state = state.copyWith(isSaving: true);
    
    try {
      final success = await _service.disableAutomaticBackup();
      if (success) {
        final updatedConfig = await _service.getBackupConfig();
        final updatedStatus = await _service.getBackupStatus();
        state = state.copyWith(
          config: updatedConfig,
          status: updatedStatus,
          isSaving: false,
        );
      } else {
        state = state.copyWith(
          isSaving: false,
          errorMessage: 'Failed to disable automatic backup',
        );
      }
    } catch (e) {
      state = state.copyWith(
        isSaving: false,
        errorMessage: 'Failed to disable backup: ${e.toString()}',
      );
    }
  }

  /// Update backup frequency
  Future<void> updateFrequency(CloudBackupFrequency frequency) async {
    state = state.copyWith(isSaving: true);
    
    try {
      final success = await _service.updateBackupFrequency(frequency);
      if (success) {
        final updatedConfig = await _service.getBackupConfig();
        final updatedStatus = await _service.getBackupStatus();
        state = state.copyWith(
          config: updatedConfig,
          status: updatedStatus,
          isSaving: false,
        );
      } else {
        state = state.copyWith(
          isSaving: false,
          errorMessage: 'Failed to update backup frequency',
        );
      }
    } catch (e) {
      state = state.copyWith(
        isSaving: false,
        errorMessage: 'Failed to update frequency: ${e.toString()}',
      );
    }
  }

  /// Start manual backup
  Stream<void> startManualBackup() async* {
    try {
      state = state.copyWith(
        isBackingUp: true,
        backupProgress: 0.0,
        currentOperation: 'Starting backup...',
      );

      final config = state.config;
      await for (final backupStatus in _service.startManualBackup(config)) {
        state = state.copyWith(
          status: backupStatus,
          backupProgress: backupStatus.backupProgress,
          currentOperation: backupStatus.currentOperation,
        );

        if (backupStatus.state == CloudBackupState.completed) {
          // Refresh data after successful backup
          await refreshData();
          break;
        } else if (backupStatus.state == CloudBackupState.failed) {
          state = state.copyWith(
            isBackingUp: false,
            errorMessage: backupStatus.errorMessage,
          );
          break;
        }
      }
    } catch (e) {
      state = state.copyWith(
        isBackingUp: false,
        errorMessage: 'Backup failed: ${e.toString()}',
      );
    }
  }

  /// Cancel current backup
  Future<void> cancelBackup() async {
    try {
      state = state.copyWith(
        isBackingUp: false,
        backupProgress: 0.0,
        currentOperation: 'Backup cancelled',
      );
    } catch (e) {
      state = state.copyWith(
        errorMessage: 'Failed to cancel backup: ${e.toString()}',
      );
    }
  }

  /// Select backup provider
  Future<void> selectProvider(String providerId) async {
    state = state.copyWith(isSaving: true);
    
    try {
      final success = await _service.selectProvider(providerId);
      if (success) {
        final selectedProvider = await _service.getSelectedProvider();
        final isAvailable = await _service.isCloudBackupAvailable();
        
        state = state.copyWith(
          selectedProvider: selectedProvider,
          isCloudAvailable: isAvailable,
          isSaving: false,
        );
      } else {
        state = state.copyWith(
          isSaving: false,
          errorMessage: 'Failed to select provider',
        );
      }
    } catch (e) {
      state = state.copyWith(
        isSaving: false,
        errorMessage: 'Failed to select provider: ${e.toString()}',
      );
    }
  }

  /// Test cloud connection
  Future<void> testConnection() async {
    state = state.copyWith(isTestingConnection: true);
    
    try {
      final result = await _service.testCloudConnection();
      state = state.copyWith(
        connectionTestResult: result,
        isTestingConnection: false,
      );
    } catch (e) {
      state = state.copyWith(
        isTestingConnection: false,
        errorMessage: 'Connection test failed: ${e.toString()}',
      );
    }
  }

  /// Restore from backup
  Stream<void> restoreFromBackup(CloudBackupRestoreConfig restoreConfig) async* {
    try {
      state = state.copyWith(
        isRestoring: true,
        restoreProgress: 0.0,
        currentOperation: 'Starting restore...',
      );

      await for (final restoreResult in _service.restoreFromBackup(restoreConfig)) {
        state = state.copyWith(
          restoreProgress: restoreResult.progress,
          currentOperation: restoreResult.currentOperation,
        );

        if (restoreResult.isSuccess) {
          // Refresh data after successful restore
          await refreshData();
          break;
        } else if (restoreResult.isFailure) {
          state = state.copyWith(
            isRestoring: false,
            errorMessage: restoreResult.errorMessage,
          );
          break;
        }
      }
    } catch (e) {
      state = state.copyWith(
        isRestoring: false,
        errorMessage: 'Restore failed: ${e.toString()}',
      );
    }
  }

  /// Cancel current restore
  Future<void> cancelRestore() async {
    try {
      state = state.copyWith(
        isRestoring: false,
        restoreProgress: 0.0,
        currentOperation: 'Restore cancelled',
      );
    } catch (e) {
      state = state.copyWith(
        errorMessage: 'Failed to cancel restore: ${e.toString()}',
      );
    }
  }

  /// Delete backup
  Future<void> deleteBackup(String backupId) async {
    state = state.copyWith(isSaving: true);
    
    try {
      final success = await _service.deleteBackup(backupId);
      if (success) {
        final history = await _service.getBackupHistory(limit: 10);
        state = state.copyWith(
          history: history,
          isSaving: false,
        );
      } else {
        state = state.copyWith(
          isSaving: false,
          errorMessage: 'Failed to delete backup',
        );
      }
    } catch (e) {
      state = state.copyWith(
        isSaving: false,
        errorMessage: 'Failed to delete backup: ${e.toString()}',
      );
    }
  }

  /// Clear backup history
  Future<void> clearBackupHistory() async {
    state = state.copyWith(isSaving: true);
    
    try {
      final success = await _service.clearBackupHistory();
      if (success) {
        state = state.copyWith(
          history: [],
          isSaving: false,
        );
      } else {
        state = state.copyWith(
          isSaving: false,
          errorMessage: 'Failed to clear backup history',
        );
      }
    } catch (e) {
      state = state.copyWith(
        isSaving: false,
        errorMessage: 'Failed to clear history: ${e.toString()}',
      );
    }
  }

  /// Cleanup old backups
  Future<void> cleanupOldBackups() async {
    state = state.copyWith(isSaving: true);
    
    try {
      final deletedCount = await _service.cleanupOldBackups();
      final history = await _service.getBackupHistory(limit: 10);
      
      state = state.copyWith(
        history: history,
        isSaving: false,
        lastCleanupResult: 'Deleted $deletedCount old backups',
      );
    } catch (e) {
      state = state.copyWith(
        isSaving: false,
        errorMessage: 'Failed to cleanup old backups: ${e.toString()}',
      );
    }
  }

  /// Refresh all data
  Future<void> refreshData() async {
    state = const CloudBackupState.loading();
    
    try {
      final status = await _service.getBackupStatus();
      final history = await _service.getBackupHistory(limit: 10);
      final statistics = await _service.getBackupStatistics();
      
      state = state.copyWith(
        status: status,
        history: history,
        statistics: statistics,
      );
    } catch (e) {
      state = state.copyWith(
        errorMessage: 'Failed to refresh data: ${e.toString()}',
      );
    }
  }

  /// Clear error state
  void clearError() {
    state = state.copyWith(errorMessage: null);
  }
}

/// Cloud backup state
@freezed
class CloudBackupState with _$CloudBackupState {
  const factory CloudBackupState.initial() = _CloudBackupStateInitial;
  const factory CloudBackupState.loading() = _CloudBackupStateLoading;
  const factory CloudBackupState.loaded({
    CloudBackupConfig? config,
    CloudBackupStatus? status,
    List<CloudBackupEntry>? history,
    List<CloudBackupProvider>? providers,
    CloudBackupProvider? selectedProvider,
    CloudBackupStatistics? statistics,
    @Default(false) bool isTestingConnection,
    @Default(false) bool isSaving,
    @Default(false) bool isBackingUp,
    @Default(false) bool isRestoring,
    @Default(0.0) double backupProgress,
    @Default(0.0) double restoreProgress,
    String? currentOperation,
    CloudConnectionTestResult? connectionTestResult,
    @Default(false) bool isCloudAvailable,
    String? errorMessage,
    String? lastCleanupResult,
  }) = _CloudBackupStateLoaded;

  const factory CloudBackupState.error({
    required String errorMessage,
  }) = _CloudBackupStateError;

  const CloudBackupState._();

  /// Get current backup status
  CloudBackupStatus? get currentStatus => status;

  /// Get current configuration
  CloudBackupConfig? get currentConfig => config;

  /// Get backup history
  List<CloudBackupEntry>? get backupHistory => history;

  /// Get available providers
  List<CloudBackupProvider>? get availableProviders => providers;

  /// Get selected provider
  CloudBackupProvider? get currentProvider => selectedProvider;

  /// Get statistics
  CloudBackupStatistics? get currentStatistics => statistics;

  /// Check if backup is enabled
  bool get isBackupEnabled => config?.isEnabled ?? false;

  /// Check if automatic backup is enabled
  bool get isAutomaticBackupEnabled => config?.autoBackup ?? false;

  /// Check if backup is in progress
  bool get isBackupInProgress => isBackingUp && status?.isInProgress == true;

  /// Check if restore is in progress
  bool get isRestoreInProgress => isRestoring;

  /// Get backup progress percentage
  double get backupProgressPercentage => backupProgress;

  /// Get restore progress percentage
  double get restoreProgressPercentage => restoreProgress;

  /// Get current operation
  String? get currentOperationText => currentOperation;

  /// Check if there are errors
  bool get hasError => errorMessage != null;

  /// Check if cloud backup is available
  bool get isCloudBackupReady => isCloudAvailable && !hasError;

  /// Get last backup time
  DateTime? get lastBackupTime => status?.lastBackupTime;

  /// Get next scheduled backup
  DateTime? get nextScheduledBackup => status?.nextScheduledBackup;

  /// Get formatted last backup time
  String get formattedLastBackup {
    if (status == null) return 'Never';
    return status!.formattedLastBackup;
  }

  /// Get formatted next backup time
  String get formattedNextBackup {
    if (status == null) return 'Not scheduled';
    return status!.formattedNextBackup;
  }

  /// Get success rate
  double get successRate {
    if (statistics == null) return 0.0;
    return statistics!.successRate;
  }

  /// Get formatted success rate
  String get formattedSuccessRate {
    if (statistics == null) return '0.0%';
    return statistics!.formattedSuccessRate;
  }

  /// Get total storage used
  String get formattedTotalStorage {
    if (statistics == null) return '0 MB';
    return statistics!.formattedTotalSize;
  }

  /// Check if any operation is in progress
  bool get isAnyOperationInProgress => 
      isSaving || isBackingUp || isRestoring || isTestingConnection;

  /// Get operation status text
  String get operationStatusText {
    if (isSaving) return 'Saving...';
    if (isBackingUp) return currentOperation ?? 'Backing up...';
    if (isRestoring) return currentOperation ?? 'Restoring...';
    if (isTestingConnection) return 'Testing connection...';
    return 'Ready';
  }

  /// Get connection test status
  String get connectionTestStatus {
    if (connectionTestResult == null) return 'Not tested';
    if (connectionTestResult!.isConnected) return 'Connected';
    return 'Failed';
  }

  /// Get connection quality
  String get connectionQuality {
    if (connectionTestResult == null) return 'Unknown';
    
    final latency = connectionTestResult!.latency.inMilliseconds;
    if (latency < 100) return 'Excellent';
    if (latency < 200) return 'Good';
    if (latency < 500) return 'Fair';
    return 'Poor';
  }
}
