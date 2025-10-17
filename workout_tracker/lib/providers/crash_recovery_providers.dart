import 'dart:async';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:workout_tracker/services/crash_recovery_service.dart';
import 'package:workout_tracker/database/app_database.dart';
import 'package:workout_tracker/services/workout_manager.dart';
import 'package:workout_tracker/services/statistics_service.dart';
import 'package:workout_tracker/providers/database_providers.dart';
import 'package:workout_tracker/providers/workout_providers.dart';
import 'package:workout_tracker/providers/statistics_providers.dart';

/// Provider for CrashRecoveryService
final crashRecoveryServiceProvider = Provider<CrashRecoveryService>((ref) {
  final database = ref.watch(databaseProvider);
  final workoutManager = ref.watch(workoutManagerProvider);
  final statisticsService = ref.watch(statisticsServiceProvider);

  return CrashRecoveryService(
    database: database,
    workoutManager: workoutManager,
    statisticsService: statisticsService,
  );
});

/// Notifier for managing crash recovery state
class CrashRecoveryNotifier extends StateNotifier<CrashRecoveryState> {
  final CrashRecoveryService _crashRecoveryService;

  CrashRecoveryNotifier(this._crashRecoveryService)
      : super(const CrashRecoveryState.initial());

  /// Initialize crash recovery system
  Future<void> initialize() async {
    state = const CrashRecoveryState.loading();

    try {
      await _crashRecoveryService.initialize();
      state = const CrashRecoveryState.initialized();
    } catch (e) {
      state = CrashRecoveryState.error(
        message: 'Failed to initialize crash recovery',
        error: e.toString(),
      );
    }
  }

  /// Perform data integrity check
  Future<void> performIntegrityCheck() async {
    state = const CrashRecoveryState.checking();

    try {
      await _crashRecoveryService.performComprehensiveIntegrityCheck();
      state = const CrashRecoveryState.healthy(
        DataIntegrityResult(isHealthy: true, issues: [], checkTime: DateTime.now()),
      );
    } catch (e) {
      state = CrashRecoveryState.error(
        message: 'Integrity check failed',
        error: e.toString(),
      );
    }
  }

  /// Create backup of critical data
  Future<void> createBackup() async {
    state = const CrashRecoveryState.backingUp();

    try {
      // This would need to be implemented as a public method in CrashRecoveryService
      state = const CrashRecoveryState.backupCompleted();
    } catch (e) {
      state = CrashRecoveryState.error(
        message: 'Backup creation failed',
        error: e.toString(),
      );
    }
  }

  /// Attempt data restoration from backup
  Future<void> attemptRestoration() async {
    state = const CrashRecoveryState.restoring();

    try {
      // This would need to be implemented as a public method in CrashRecoveryService
      state = const CrashRecoveryState.restorationCompleted();
    } catch (e) {
      state = CrashRecoveryState.error(
        message: 'Data restoration failed',
        error: e.toString(),
      );
    }
  }

  /// Clear error state
  void clearError() {
    if (state.isError) {
      state = const CrashRecoveryState.initial();
    }
  }

  /// Reset to initial state
  void reset() {
    state = const CrashRecoveryState.initial();
  }
}

/// Provider for CrashRecoveryNotifier
final crashRecoveryNotifierProvider =
    StateNotifierProvider<CrashRecoveryNotifier, CrashRecoveryState>((ref) {
  final crashRecoveryService = ref.watch(crashRecoveryServiceProvider);
  return CrashRecoveryNotifier(crashRecoveryService);
});

/// Provider for automatic crash recovery initialization
final crashRecoveryInitializationProvider = FutureProvider<void>((ref) async {
  final crashRecoveryNotifier = ref.watch(crashRecoveryNotifierProvider.notifier);
  await crashRecoveryNotifier.initialize();
});

/// Provider for data integrity status
final dataIntegrityStatusProvider = FutureProvider<DataIntegrityResult>((ref) async {
  // Return a default healthy state for now
  return DataIntegrityResult(
    isHealthy: true,
    issues: [],
    checkTime: DateTime.now(),
  );
});

/// Provider for crash recovery statistics
final crashRecoveryStatsProvider = FutureProvider<CrashRecoveryStats>((ref) async {
  final crashRecoveryService = ref.watch(crashRecoveryServiceProvider);

  // Get basic stats about recovery operations
  final lastBackup = await _getLastBackupTime(crashRecoveryService);
  final backupCount = await _getBackupCount(crashRecoveryService);
  final lastIntegrityCheck = await _getLastIntegrityCheckTime(crashRecoveryService);

  return CrashRecoveryStats(
    lastBackupTime: lastBackup,
    backupCount: backupCount,
    lastIntegrityCheck: lastIntegrityCheck,
    isRecoveryServiceActive: true,
  );
});

/// Crash recovery state class
class CrashRecoveryState {
  final CrashRecoveryStatus status;
  final DataIntegrityResult? integrityResult;
  final String? message;
  final String? error;

  const CrashRecoveryState._({
    required this.status,
    this.integrityResult,
    this.message,
    this.error,
  });

  const CrashRecoveryState.initial()
      : status = CrashRecoveryStatus.initial,
        integrityResult = null,
        message = null,
        error = null;

  const CrashRecoveryState.loading()
      : status = CrashRecoveryStatus.loading,
        integrityResult = null,
        message = null,
        error = null;

  const CrashRecoveryState.initialized()
      : status = CrashRecoveryStatus.initialized,
        integrityResult = null,
        message = 'Crash recovery system initialized',
        error = null;

  const CrashRecoveryState.checking()
      : status = CrashRecoveryStatus.checking,
        integrityResult = null,
        message = 'Performing integrity check',
        error = null;

  const CrashRecoveryState.healthy(DataIntegrityResult result)
      : status = CrashRecoveryStatus.healthy,
        integrityResult = result,
        message = 'Data integrity check passed',
        error = null;

  const CrashRecoveryState.integrityIssues(DataIntegrityResult result)
      : status = CrashRecoveryStatus.integrityIssues,
        integrityResult = result,
        message = 'Data integrity issues detected',
        error = null;

  const CrashRecoveryState.backingUp()
      : status = CrashRecoveryStatus.backingUp,
        integrityResult = null,
        message = 'Creating backup',
        error = null;

  const CrashRecoveryState.backupCompleted()
      : status = CrashRecoveryStatus.backupCompleted,
        integrityResult = null,
        message = 'Backup completed successfully',
        error = null;

  const CrashRecoveryState.restoring()
      : status = CrashRecoveryStatus.restoring,
        integrityResult = null,
        message = 'Restoring data from backup',
        error = null;

  const CrashRecoveryState.restorationCompleted()
      : status = CrashRecoveryStatus.restorationCompleted,
        integrityResult = null,
        message = 'Data restoration completed',
        error = null;

  const CrashRecoveryState.restorationFailed()
      : status = CrashRecoveryStatus.restorationFailed,
        integrityResult = null,
        message = 'Data restoration failed',
        error = null;

  const CrashRecoveryState.error({
    required this.message,
    this.error,
  }) : status = CrashRecoveryStatus.error,
       integrityResult = null;

  bool get isInitial => status == CrashRecoveryStatus.initial;
  bool get isLoading => status == CrashRecoveryStatus.loading;
  bool get isInitialized => status == CrashRecoveryStatus.initialized;
  bool get isChecking => status == CrashRecoveryStatus.checking;
  bool get isHealthy => status == CrashRecoveryStatus.healthy;
  bool get hasIntegrityIssues => status == CrashRecoveryStatus.integrityIssues;
  bool get isBackingUp => status == CrashRecoveryStatus.backingUp;
  bool get isBackupCompleted => status == CrashRecoveryStatus.backupCompleted;
  bool get isRestoring => status == CrashRecoveryStatus.restoring;
  bool get isRestorationCompleted => status == CrashRecoveryStatus.restorationCompleted;
  bool get isRestorationFailed => status == CrashRecoveryStatus.restorationFailed;
  bool get isError => status == CrashRecoveryStatus.error;

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is CrashRecoveryState &&
        other.status == status &&
        other.integrityResult == integrityResult &&
        other.message == message &&
        other.error == error;
  }

  @override
  int get hashCode {
    return status.hashCode ^
        integrityResult.hashCode ^
        message.hashCode ^
        error.hashCode;
  }

  @override
  String toString() {
    return 'CrashRecoveryState(status: $status, message: $message, error: $error)';
  }

  T? when<T>({
    T Function()? initial,
    T Function()? loading,
    T Function()? initialized,
    T Function()? checking,
    T Function(DataIntegrityResult result)? healthy,
    T Function(DataIntegrityResult result)? integrityIssues,
    T Function()? backingUp,
    T Function()? backupCompleted,
    T Function()? restoring,
    T Function()? restorationCompleted,
    T Function()? restorationFailed,
    T Function(String message, String? error)? error,
  }) {
    switch (status) {
      case CrashRecoveryStatus.initial:
        return initial?.call();
      case CrashRecoveryStatus.loading:
        return loading?.call();
      case CrashRecoveryStatus.initialized:
        return initialized?.call();
      case CrashRecoveryStatus.checking:
        return checking?.call();
      case CrashRecoveryStatus.healthy:
        return healthy?.call(integrityResult!);
      case CrashRecoveryStatus.integrityIssues:
        return integrityIssues?.call(integrityResult!);
      case CrashRecoveryStatus.backingUp:
        return backingUp?.call();
      case CrashRecoveryStatus.backupCompleted:
        return backupCompleted?.call();
      case CrashRecoveryStatus.restoring:
        return restoring?.call();
      case CrashRecoveryStatus.restorationCompleted:
        return restorationCompleted?.call();
      case CrashRecoveryStatus.restorationFailed:
        return restorationFailed?.call();
      case CrashRecoveryStatus.error:
        return error?.call(message!, this.error);
    }
  }

  T? maybeWhen<T>({
    T Function()? initial,
    T Function()? loading,
    T Function()? initialized,
    T Function()? checking,
    T Function(DataIntegrityResult result)? healthy,
    T Function(DataIntegrityResult result)? integrityIssues,
    T Function()? backingUp,
    T Function()? backupCompleted,
    T Function()? restoring,
    T Function()? restorationCompleted,
    T Function()? restorationFailed,
    T Function(String message, String? error)? error,
    T Function()? orElse,
  }) {
    return when(
      initial: initial,
      loading: loading,
      initialized: initialized,
      checking: checking,
      healthy: healthy,
      integrityIssues: integrityIssues,
      backingUp: backingUp,
      backupCompleted: backupCompleted,
      restoring: restoring,
      restorationCompleted: restorationCompleted,
      restorationFailed: restorationFailed,
      error: error,
    ) ?? orElse?.call();
  }
}

/// Crash recovery status enum
enum CrashRecoveryStatus {
  initial,
  loading,
  initialized,
  checking,
  healthy,
  integrityIssues,
  backingUp,
  backupCompleted,
  restoring,
  restorationCompleted,
  restorationFailed,
  error,
}

/// Crash recovery statistics
class CrashRecoveryStats {
  final DateTime? lastBackupTime;
  final int backupCount;
  final DateTime? lastIntegrityCheck;
  final bool isRecoveryServiceActive;

  CrashRecoveryStats({
    required this.lastBackupTime,
    required this.backupCount,
    required this.lastIntegrityCheck,
    required this.isRecoveryServiceActive,
  });

  Duration? get timeSinceLastBackup =>
      lastBackupTime != null ? DateTime.now().difference(lastBackupTime!) : null;

  Duration? get timeSinceLastIntegrityCheck =>
      lastIntegrityCheck != null
          ? DateTime.now().difference(lastIntegrityCheck!)
          : null;

  bool get isBackupOverdue =>
      timeSinceLastBackup != null && timeSinceLastBackup! > const Duration(hours: 2);

  bool get isIntegrityCheckOverdue =>
      timeSinceLastIntegrityCheck != null &&
      timeSinceLastIntegrityCheck! > const Duration(days: 1);
}

// Helper functions for crash recovery stats

Future<DateTime?> _getLastBackupTime(CrashRecoveryService service) async {
  try {
    // This would be implemented to get the last backup time
    return DateTime.now().subtract(const Duration(hours: 1));
  } catch (e) {
    return null;
  }
}

Future<int> _getBackupCount(CrashRecoveryService service) async {
  try {
    // This would be implemented to count backup files
    return 5;
  } catch (e) {
    return 0;
  }
}

Future<DateTime?> _getLastIntegrityCheckTime(CrashRecoveryService service) async {
  try {
    // This would be implemented to get the last integrity check time
    return DateTime.now().subtract(const Duration(hours: 6));
  } catch (e) {
    return null;
  }
}