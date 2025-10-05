import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:path_provider/path_provider.dart';
import 'package:workout_tracker/database/app_database.dart';
import 'package:workout_tracker/services/workout_manager.dart';
import 'package:workout_tracker/services/statistics_service.dart';

/// Crash Recovery Service
///
/// Handles automatic crash detection, data restoration, and integrity checks
/// Provides backup and restoration mechanisms for critical app data
class CrashRecoveryService {
  final AppDatabase _database;
  final WorkoutManager _workoutManager;
  final StatisticsService _statisticsService;

  static const String _recoveryLogFileName = 'crash_recovery_log.json';
  static const String _backupDataFileName = 'critical_data_backup.json';
  static const String _integrityCheckFileName = 'data_integrity_status.json';
  static const Duration _backupInterval = Duration(hours: 1);
  static const int _maxBackupFiles = 10;

  Timer? _backupTimer;
  Directory? _recoveryDirectory;

  CrashRecoveryService({
    required AppDatabase database,
    required WorkoutManager workoutManager,
    required StatisticsService statisticsService,
  }) : _database = database,
       _workoutManager = workoutManager,
       _statisticsService = statisticsService;

  /// Initialize crash recovery system
  Future<void> initialize() async {
    try {
      await _setupRecoveryDirectory();
      await _initializeCrashDetection();
      await _startPeriodicBackup();
      await _performStartupIntegrityCheck();

      if (kDebugMode) {
        print('Crash recovery system initialized');
      }
    } catch (e) {
      print('Failed to initialize crash recovery: $e');
    }
  }

  /// Setup recovery directory for storing logs and backups
  Future<void> _setupRecoveryDirectory() async {
    try {
      final appDir = await getApplicationDocumentsDirectory();
      _recoveryDirectory = Directory('${appDir.path}/crash_recovery');

      if (!await _recoveryDirectory!.exists()) {
        await _recoveryDirectory!.create(recursive: true);
      }
    } catch (e) {
      print('Failed to setup recovery directory: $e');
    }
  }

  /// Initialize crash detection mechanisms
  Future<void> _initializeCrashDetection() async {
    try {
      // Log successful app startup
      await _logRecoveryEvent('app_startup', {
        'timestamp': DateTime.now().toIso8601String(),
        'version': await _getAppVersion(),
        'platform': Platform.operatingSystem,
      });

      // Check if previous session crashed
      await _checkForPreviousCrash();

      // Register error handlers
      _registerErrorHandlers();
    } catch (e) {
      print('Failed to initialize crash detection: $e');
    }
  }

  /// Check if previous app session ended in a crash
  Future<void> _checkForPreviousCrash() async {
    try {
      final recoveryLog = await _loadRecoveryLog();
      final lastEvent = recoveryLog.isNotEmpty ? recoveryLog.last : null;

      if (lastEvent != null && lastEvent['type'] == 'app_start') {
        final lastStartTime = DateTime.parse(lastEvent['timestamp']);
        final shutdownEvent = recoveryLog.reversed.firstWhere(
          (event) => event['type'] == 'app_shutdown' || event['type'] == 'app_crash',
          orElse: () => {},
        );

        if (shutdownEvent.isEmpty ||
            DateTime.parse(shutdownEvent['timestamp']).isBefore(lastStartTime)) {
          // Previous session likely crashed
          await _handleDetectedCrash(lastStartTime);
        }
      }
    } catch (e) {
      print('Failed to check for previous crash: $e');
    }
  }

  /// Handle detected crash from previous session
  Future<void> _handleDetectedCrash(DateTime crashTime) async {
    try {
      await _logRecoveryEvent('app_crash', {
        'timestamp': crashTime.toIso8601String(),
        'detected_at': DateTime.now().toIso8601String(),
      });

      // Attempt to restore data from backup
      final restored = await _attemptDataRestoration();

      if (restored) {
        await _logRecoveryEvent('data_restored', {
          'timestamp': DateTime.now().toIso8601String(),
          'restored_from_backup': true,
        });
      }

      // Perform comprehensive data integrity check
      await _performComprehensiveIntegrityCheck();

    } catch (e) {
      print('Failed to handle detected crash: $e');
    }
  }

  /// Register global error handlers for crash detection
  void _registerErrorHandlers() {
    // Catch unhandled errors
    FlutterError.onError = (FlutterErrorDetails details) async {
      await _logRecoveryEvent('unhandled_error', {
        'timestamp': DateTime.now().toIso8601String(),
        'error': details.toString(),
        'stack_trace': details.stack?.toString(),
      });
    };

    // Catch fatal errors in zones
    runZonedGuarded(() async {
      // App runs in this zone
    }, (error, stackTrace) async {
      await _logRecoveryEvent('fatal_error', {
        'timestamp': DateTime.now().toIso8601String(),
        'error': error.toString(),
        'stack_trace': stackTrace.toString(),
      });
    });
  }

  /// Start periodic backup of critical data
  Future<void> _startPeriodicBackup() async {
    _backupTimer = Timer.periodic(_backupInterval, (timer) async {
      await _createCriticalDataBackup();
    });
  }

  /// Create backup of critical app data
  Future<void> _createCriticalDataBackup() async {
    try {
      if (_recoveryDirectory == null) return;

      // Collect critical data
      final backupData = await _collectCriticalData();

      // Create backup file with timestamp
      final timestamp = DateTime.now().millisecondsSinceEpoch;
      final backupFile = File('${_recoveryDirectory!.path}/backup_$timestamp.json');

      await backupFile.writeAsString(
        const JsonEncoder.withIndent('  ').convert(backupData),
      );

      // Clean old backup files
      await _cleanupOldBackups();

      // Update backup log
      await _logRecoveryEvent('backup_created', {
        'timestamp': DateTime.now().toIso8601String(),
        'backup_file': backupFile.path,
        'data_size': backupData.length,
      });

      if (kDebugMode) {
        print('Critical data backup created: ${backupFile.path}');
      }
    } catch (e) {
      print('Failed to create critical data backup: $e');
    }
  }

  /// Collect critical app data for backup
  Future<Map<String, dynamic>> _collectCriticalData() async {
    try {
      final currentUserId = 'temp_user_id'; // TODO: Get actual user ID

      // Get recent workout data
      final recentWorkouts = await _workoutManager.getWorkoutHistory(
        currentUserId,
        startDate: DateTime.now().subtract(const Duration(days: 7)),
        endDate: DateTime.now(),
      );

      // Get workout details for backup
      final workoutDetails = <Map<String, dynamic>>[];
      for (final workout in recentWorkouts) {
        final details = await _workoutManager.getWorkoutWithDetails(workout.id);
        if (details != null) {
          workoutDetails.add({
            'workout': details.workout?.toJson(),
            'exercises': details.exerciseEntries.map((e) => e.entry.toJson()).toList(),
            'sets': details.exerciseEntries
                .expand((e) => e.sets.map((s) => s.toJson()))
                .toList(),
          });
        }
      }

      return {
        'backup_info': {
          'timestamp': DateTime.now().toIso8601String(),
          'app_version': await _getAppVersion(),
          'user_id': currentUserId,
        },
        'workouts': workoutDetails,
        'statistics': await _getBackupStatistics(currentUserId),
        'settings': await _getAppSettings(),
      };
    } catch (e) {
      print('Failed to collect critical data: $e');
      return {'error': e.toString(), 'timestamp': DateTime.now().toIso8601String()};
    }
  }

  /// Attempt to restore data from backup
  Future<bool> _attemptDataRestoration() async {
    try {
      if (_recoveryDirectory == null) return false;

      // Find most recent backup file
      final backupFiles = await _findBackupFiles();
      if (backupFiles.isEmpty) return false;

      final latestBackup = backupFiles.first;
      final backupContent = await latestBackup.readAsString();
      final backupData = jsonDecode(backupContent) as Map<String, dynamic>;

      // Validate backup data
      if (!_validateBackupData(backupData)) {
        print('Invalid backup data format');
        return false;
      }

      // Restore workouts
      await _restoreWorkoutData(backupData['workouts'] as List);

      // Log successful restoration
      await _logRecoveryEvent('backup_restored', {
        'timestamp': DateTime.now().toIso8601String(),
        'backup_file': latestBackup.path,
        'workouts_restored': (backupData['workouts'] as List).length,
      });

      return true;
    } catch (e) {
      print('Failed to restore data from backup: $e');
      return false;
    }
  }

  /// Validate backup data structure
  bool _validateBackupData(Map<String, dynamic> backupData) {
    try {
      return backupData.containsKey('backup_info') &&
             backupData.containsKey('workouts') &&
             backupData['backup_info'] is Map &&
             backupData['workouts'] is List;
    } catch (e) {
      return false;
    }
  }

  /// Restore workout data from backup
  Future<void> _restoreWorkoutData(List workouts) async {
    try {
      for (final workoutData in workouts) {
        if (workoutData is Map<String, dynamic>) {
          // Implementation would depend on database structure
          // This is a placeholder for actual restoration logic
          print('Restoring workout: ${workoutData['workout']['name']}');
        }
      }
    } catch (e) {
      print('Failed to restore workout data: $e');
    }
  }

  /// Perform startup integrity check
  Future<void> _performStartupIntegrityCheck() async {
    try {
      final integrityResult = await _checkDataIntegrity();

      await _updateIntegrityStatus(integrityResult);

      if (!integrityResult.isHealthy) {
        await _handleIntegrityIssues(integrityResult);
      }
    } catch (e) {
      print('Failed to perform startup integrity check: $e');
    }
  }

  /// Perform comprehensive data integrity check
  Future<void> _performComprehensiveIntegrityCheck() async {
    try {
      final integrityResult = await _checkDataIntegrity();

      await _updateIntegrityStatus(integrityResult);

      if (!integrityResult.isHealthy) {
        await _repairDataIntegrity(integrityResult);
      }
    } catch (e) {
      print('Failed to perform comprehensive integrity check: $e');
    }
  }

  /// Check data integrity across all critical data
  Future<DataIntegrityResult> _checkDataIntegrity() async {
    try {
      final issues = <DataIntegrityIssue>[];

      // Check database connectivity
      try {
        await _database.customSelect('SELECT 1').get();
      } catch (e) {
        issues.add(DataIntegrityIssue(
          type: IntegrityIssueType.databaseCorruption,
          severity: IssueSeverity.critical,
          description: 'Database connectivity issue: $e',
          affectedData: 'database',
        ));
      }

      // Check workout data consistency
      final workoutIssues = await _checkWorkoutDataConsistency();
      issues.addAll(workoutIssues);

      // Check statistics consistency
      final statisticsIssues = await _checkStatisticsConsistency();
      issues.addAll(statisticsIssues);

      final isHealthy = issues.every((issue) => issue.severity != IssueSeverity.critical);

      return DataIntegrityResult(
        isHealthy: isHealthy,
        issues: issues,
        checkTime: DateTime.now(),
      );
    } catch (e) {
      return DataIntegrityResult(
        isHealthy: false,
        issues: [
          DataIntegrityIssue(
            type: IntegrityIssueType.unknown,
            severity: IssueSeverity.critical,
            description: 'Integrity check failed: $e',
            affectedData: 'system',
          )
        ],
        checkTime: DateTime.now(),
      );
    }
  }

  /// Check workout data consistency
  Future<List<DataIntegrityIssue>> _checkWorkoutDataConsistency() async {
    final issues = <DataIntegrityIssue>[];

    try {
      // This would implement specific workout data checks
      // For now, it's a placeholder
    } catch (e) {
      issues.add(DataIntegrityIssue(
        type: IntegrityIssueType.dataCorruption,
        severity: IssueSeverity.high,
        description: 'Workout data consistency check failed: $e',
        affectedData: 'workouts',
      ));
    }

    return issues;
  }

  /// Check statistics consistency
  Future<List<DataIntegrityIssue>> _checkStatisticsConsistency() async {
    final issues = <DataIntegrityIssue>[];

    try {
      // This would implement statistics validation
      // For now, it's a placeholder
    } catch (e) {
      issues.add(DataIntegrityIssue(
        type: IntegrityIssueType.dataCorruption,
        severity: IssueSeverity.medium,
        description: 'Statistics consistency check failed: $e',
        affectedData: 'statistics',
      ));
    }

    return issues;
  }

  /// Handle detected integrity issues
  Future<void> _handleIntegrityIssues(DataIntegrityResult result) async {
    try {
      for (final issue in result.issues) {
        await _logRecoveryEvent('integrity_issue', {
          'timestamp': DateTime.now().toIso8601String(),
          'issue_type': issue.type.name,
          'severity': issue.severity.name,
          'description': issue.description,
          'affected_data': issue.affectedData,
        });
      }
    } catch (e) {
      print('Failed to handle integrity issues: $e');
    }
  }

  /// Attempt to repair data integrity issues
  Future<void> _repairDataIntegrity(DataIntegrityResult result) async {
    try {
      var repairedCount = 0;

      for (final issue in result.issues) {
        try {
          final repaired = await _repairIntegrityIssue(issue);
          if (repaired) {
            repairedCount++;
            await _logRecoveryEvent('integrity_repaired', {
              'timestamp': DateTime.now().toIso8601String(),
              'issue_type': issue.type.name,
              'affected_data': issue.affectedData,
            });
          }
        } catch (e) {
          print('Failed to repair integrity issue: $e');
        }
      }

      await _logRecoveryEvent('integrity_repair_completed', {
        'timestamp': DateTime.now().toIso8601String(),
        'total_issues': result.issues.length,
        'repaired_count': repairedCount,
      });
    } catch (e) {
      print('Failed to repair data integrity: $e');
    }
  }

  /// Repair individual integrity issue
  Future<bool> _repairIntegrityIssue(DataIntegrityIssue issue) async {
    try {
      switch (issue.type) {
        case IntegrityIssueType.databaseCorruption:
          return await _repairDatabaseCorruption(issue);
        case IntegrityIssueType.dataCorruption:
          return await _repairDataCorruption(issue);
        case IntegrityIssueType.dataInconsistency:
          return await _repairDataInconsistency(issue);
        case IntegrityIssueType.unknown:
          return false;
      }
    } catch (e) {
      print('Failed to repair integrity issue: $e');
      return false;
    }
  }

  /// Repair database corruption
  Future<bool> _repairDatabaseCorruption(DataIntegrityIssue issue) async {
    try {
      // Attempt database repair or restoration from backup
      final restored = await _attemptDataRestoration();
      return restored;
    } catch (e) {
      print('Failed to repair database corruption: $e');
      return false;
    }
  }

  /// Repair data corruption
  Future<bool> _repairDataCorruption(DataIntegrityIssue issue) async {
    try {
      // Implementation would depend on specific corruption type
      return false;
    } catch (e) {
      print('Failed to repair data corruption: $e');
      return false;
    }
  }

  /// Repair data inconsistency
  Future<bool> _repairDataInconsistency(DataIntegrityIssue issue) async {
    try {
      // Implementation would depend on specific inconsistency type
      return false;
    } catch (e) {
      print('Failed to repair data inconsistency: $e');
      return false;
    }
  }

  /// Clean up old backup files
  Future<void> _cleanupOldBackups() async {
    try {
      if (_recoveryDirectory == null) return;

      final backupFiles = await _findBackupFiles();
      if (backupFiles.length <= _maxBackupFiles) return;

      final filesToDelete = backupFiles.skip(_maxBackupFiles);
      for (final file in filesToDelete) {
        await file.delete();
      }
    } catch (e) {
      print('Failed to cleanup old backups: $e');
    }
  }

  /// Find backup files sorted by modification time (newest first)
  Future<List<File>> _findBackupFiles() async {
    try {
      if (_recoveryDirectory == null) return [];

      final files = await _recoveryDirectory!.list().where(
        (entity) => entity is File && entity.path.contains('backup_'),
      ).cast<File>().toList();

      files.sort((a, b) => b.statSync().modified.compareTo(a.statSync().modified));
      return files;
    } catch (e) {
      print('Failed to find backup files: $e');
      return [];
    }
  }

  /// Log recovery event
  Future<void> _logRecoveryEvent(String eventType, Map<String, dynamic> data) async {
    try {
      final logEntry = {
        'type': eventType,
        'timestamp': DateTime.now().toIso8601String(),
        ...data,
      };

      final logFile = File('${_recoveryDirectory?.path}/$_recoveryLogFileName');

      List<Map<String, dynamic>> logs = [];
      if (await logFile.exists()) {
        final logContent = await logFile.readAsString();
        logs = (jsonDecode(logContent) as List)
            .cast<Map<String, dynamic>>()
            .toList();
      }

      logs.add(logEntry);

      // Keep only last 100 log entries
      if (logs.length > 100) {
        logs = logs.sublist(logs.length - 100);
      }

      await logFile.writeAsString(
        const JsonEncoder.withIndent('  ').convert(logs),
      );
    } catch (e) {
      print('Failed to log recovery event: $e');
    }
  }

  /// Load recovery log
  Future<List<Map<String, dynamic>>> _loadRecoveryLog() async {
    try {
      final logFile = File('${_recoveryDirectory?.path}/$_recoveryLogFileName');
      if (!await logFile.exists()) return [];

      final logContent = await logFile.readAsString();
      return (jsonDecode(logContent) as List)
          .cast<Map<String, dynamic>>()
          .toList();
    } catch (e) {
      print('Failed to load recovery log: $e');
      return [];
    }
  }

  /// Update integrity status file
  Future<void> _updateIntegrityStatus(DataIntegrityResult result) async {
    try {
      if (_recoveryDirectory == null) return;

      final statusFile = File('${_recoveryDirectory!.path}/$_integrityCheckFileName');
      await statusFile.writeAsString(
        const JsonEncoder.withIndent('  ').convert({
          'last_check': result.checkTime.toIso8601String(),
          'is_healthy': result.isHealthy,
          'issues_count': result.issues.length,
          'critical_issues': result.issues
              .where((issue) => issue.severity == IssueSeverity.critical)
              .length,
          'issues': result.issues.map((issue) => {
            'type': issue.type.name,
            'severity': issue.severity.name,
            'description': issue.description,
            'affected_data': issue.affectedData,
          }).toList(),
        }),
      );
    } catch (e) {
      print('Failed to update integrity status: $e');
    }
  }

  /// Get app version
  Future<String> _getAppVersion() async {
    // This would get the actual app version
    return '1.0.0';
  }

  /// Get backup statistics
  Future<Map<String, dynamic>> _getBackupStatistics(String userId) async {
    try {
      // This would get relevant statistics for backup
      return {
        'total_workouts': 0,
        'last_workout_date': null,
        'personal_records': {},
      };
    } catch (e) {
      return {'error': e.toString()};
    }
  }

  /// Get app settings for backup
  Future<Map<String, dynamic>> _getAppSettings() async {
    try {
      // This would get app settings
      return {
        'theme': 'system',
        'notifications_enabled': true,
        'auto_backup': true,
      };
    } catch (e) {
      return {'error': e.toString()};
    }
  }

  /// Graceful shutdown
  Future<void> shutdown() async {
    try {
      // Create final backup
      await _createCriticalDataBackup();

      // Log shutdown
      await _logRecoveryEvent('app_shutdown', {
        'timestamp': DateTime.now().toIso8601String(),
        'reason': 'graceful_shutdown',
      });

      // Cancel backup timer
      _backupTimer?.cancel();

      if (kDebugMode) {
        print('Crash recovery service shutdown complete');
      }
    } catch (e) {
      print('Failed to shutdown crash recovery service: $e');
    }
  }
}

/// Data integrity check result
class DataIntegrityResult {
  final bool isHealthy;
  final List<DataIntegrityIssue> issues;
  final DateTime checkTime;

  DataIntegrityResult({
    required this.isHealthy,
    required this.issues,
    required this.checkTime,
  });
}

/// Data integrity issue
class DataIntegrityIssue {
  final IntegrityIssueType type;
  final IssueSeverity severity;
  final String description;
  final String affectedData;

  DataIntegrityIssue({
    required this.type,
    required this.severity,
    required this.description,
    required this.affectedData,
  });
}

/// Types of integrity issues
enum IntegrityIssueType {
  databaseCorruption,
  dataCorruption,
  dataInconsistency,
  unknown,
}

/// Issue severity levels
enum IssueSeverity {
  low,
  medium,
  high,
  critical,
}