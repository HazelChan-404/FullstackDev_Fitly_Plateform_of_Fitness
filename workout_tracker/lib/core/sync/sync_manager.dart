import 'dart:async';
import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:workout_tracker/database/app_database.dart';
import 'package:workout_tracker/services/auth_service.dart';

/// Data synchronization manager for offline-first functionality
class SyncManager {
  final AppDatabase _database;
  final AuthService _authService;

  // Sync state management
  bool _isSyncing = false;
  bool _hasNetworkConnection = true;
  DateTime? _lastSuccessfulSync;

  // Stream controllers
  final StreamController<SyncState> _syncStateController =
      StreamController<SyncState>.broadcast();
  final StreamController<SyncProgress> _syncProgressController =
      StreamController<SyncState>.broadcast();

  // Pending operations queue
  final List<SyncOperation> _pendingOperations = [];

  SyncManager({
    required AppDatabase database,
    required AuthService authService,
  })  : _database = database,
        _authService = authService;

  /// Stream of sync state changes
  Stream<SyncState> get syncStateStream => _syncStateController.stream;

  /// Stream of sync progress updates
  Stream<SyncProgress> get syncProgressStream => _syncProgressController.stream;

  /// Current sync state
  SyncState get currentSyncState {
    if (_isSyncing) {
      return SyncState.syncing;
    } else if (!_hasNetworkConnection) {
      return SyncState.offline;
    } else if (_hasPendingOperations) {
      return SyncState.pending;
    } else {
      return SyncState.synced;
    }
  }

  /// Check if there are pending operations
  bool get _hasPendingOperations => _pendingOperations.isNotEmpty;

  /// Get pending operations count
  int get pendingOperationsCount => _pendingOperations.length;

  /// Last successful sync time
  DateTime? get lastSuccessfulSync => _lastSuccessfulSync;

  /// Initialize sync manager
  Future<void> initialize() async {
    debugPrint('🔄 Initializing sync manager...');

    // Load pending operations from local storage
    await _loadPendingOperations();

    // Start periodic sync
    _startPeriodicSync();

    debugPrint('✅ Sync manager initialized');
  }

  /// Set network connection status
  void setNetworkConnection(bool connected) {
    if (_hasNetworkConnection != connected) {
      _hasNetworkConnection = connected;
      _syncStateController.add(currentSyncState);

      debugPrint('🌐 Network connection ${connected ? "restored" : "lost"}');

      // Try to sync when connection is restored
      if (connected && _hasPendingOperations) {
        _scheduleSync();
      }
    }
  }

  /// Add operation to sync queue
  Future<void> queueOperation(SyncOperation operation) async {
    _pendingOperations.add(operation);
    await _savePendingOperations();

    _syncStateController.add(currentSyncState);
    debugPrint('📝 Operation queued: ${operation.type} for ${operation.entityId}');

    // Try to sync immediately if online
    if (_hasNetworkConnection && !_isSyncing) {
      _scheduleSync();
    }
  }

  /// Force sync all pending operations
  Future<SyncResult> syncNow() async {
    if (_isSyncing) {
      return SyncResult(
        success: false,
        message: 'Sync already in progress',
        operationsProcessed: 0,
      );
    }

    if (!_hasNetworkConnection) {
      return SyncResult(
        success: false,
        message: 'No network connection',
        operationsProcessed: 0,
      );
    }

    _isSyncing = true;
    _syncStateController.add(SyncState.syncing);

    debugPrint('🔄 Starting sync of ${_pendingOperations.length} operations...');

    try {
      int processedCount = 0;
      int failedCount = 0;
      final List<SyncOperation> failedOperations = [];

      // Process operations in batches
      for (int i = 0; i < _pendingOperations.length; i += 10) {
        final batch = _pendingOperations.skip(i).take(10).toList();

        for (final operation in batch) {
          try {
            final success = await _processOperation(operation);
            if (success) {
              processedCount++;
            } else {
              failedCount++;
              failedOperations.add(operation);
            }

            // Update progress
            _syncProgressController.add(
              SyncProgress(
                totalOperations: _pendingOperations.length,
                processedOperations: processedCount + failedCount,
                currentOperation: operation,
              ),
            );
          } catch (e) {
            failedCount++;
            failedOperations.add(operation);
            debugPrint('❌ Failed to process operation: $e');
          }
        }
      }

      // Update pending operations list
      _pendingOperations = failedOperations;
      await _savePendingOperations();

      // Update sync state
      _lastSuccessfulSync = DateTime.now();
      _isSyncing = false;
      _syncStateController.add(currentSyncState);

      final success = failedCount == 0;
      debugPrint('🔄 Sync completed: $processedCount successful, $failedCount failed');

      return SyncResult(
        success: success,
        message: success
            ? 'All operations synced successfully'
            : '$processedCount operations synced, $failedCount failed',
        operationsProcessed: processedCount,
      );
    } catch (e) {
      _isSyncing = false;
      _syncStateController.add(currentSyncState);
      debugPrint('❌ Sync failed: $e');

      return SyncResult(
        success: false,
        message: 'Sync failed: $e',
        operationsProcessed: 0,
      );
    }
  }

  /// Process individual sync operation
  Future<bool> _processOperation(SyncOperation operation) async {
    switch (operation.type) {
      case SyncOperationType.createWorkout:
        return await _syncCreateWorkout(operation);
      case SyncOperationType.updateWorkout:
        return await _syncUpdateWorkout(operation);
      case SyncOperationType.deleteWorkout:
        return await _syncDeleteWorkout(operation);
      case SyncOperationType.createExerciseEntry:
        return await _syncCreateExerciseEntry(operation);
      case SyncOperationType.updateExerciseEntry:
        return await _syncUpdateExerciseEntry(operation);
      case SyncOperationType.deleteExerciseEntry:
        return await _syncDeleteExerciseEntry(operation);
      case SyncOperationType.submitFeedback:
        return await _syncSubmitFeedback(operation);
      default:
        debugPrint('⚠️ Unknown sync operation type: ${operation.type}');
        return false;
    }
  }

  /// Sync workout creation
  Future<bool> _syncCreateWorkout(SyncOperation operation) async {
    try {
      final data = json.decode(operation.data);
      // Here you would call the actual API to create the workout
      // For now, we'll simulate success
      await Future.delayed(const Duration(milliseconds: 500));
      return true;
    } catch (e) {
      debugPrint('❌ Failed to sync create workout: $e');
      return false;
    }
  }

  /// Sync workout update
  Future<bool> _syncUpdateWorkout(SyncOperation operation) async {
    try {
      final data = json.decode(operation.data);
      // Here you would call the actual API to update the workout
      await Future.delayed(const Duration(milliseconds: 500));
      return true;
    } catch (e) {
      debugPrint('❌ Failed to sync update workout: $e');
      return false;
    }
  }

  /// Sync workout deletion
  Future<bool> _syncDeleteWorkout(SyncOperation operation) async {
    try {
      // Here you would call the actual API to delete the workout
      await Future.delayed(const Duration(milliseconds: 300));
      return true;
    } catch (e) {
      debugPrint('❌ Failed to sync delete workout: $e');
      return false;
    }
  }

  /// Sync exercise entry creation
  Future<bool> _syncCreateExerciseEntry(SyncOperation operation) async {
    try {
      final data = json.decode(operation.data);
      // Here you would call the actual API to create the exercise entry
      await Future.delayed(const Duration(milliseconds: 400));
      return true;
    } catch (e) {
      debugPrint('❌ Failed to sync create exercise entry: $e');
      return false;
    }
  }

  /// Sync exercise entry update
  Future<bool> _syncUpdateExerciseEntry(SyncOperation operation) async {
    try {
      final data = json.decode(operation.data);
      // Here you would call the actual API to update the exercise entry
      await Future.delayed(const Duration(milliseconds: 400));
      return true;
    } catch (e) {
      debugPrint('❌ Failed to sync update exercise entry: $e');
      return false;
    }
  }

  /// Sync exercise entry deletion
  Future<bool> _syncDeleteExerciseEntry(SyncOperation operation) async {
    try {
      // Here you would call the actual API to delete the exercise entry
      await Future.delayed(const Duration(milliseconds: 300));
      return true;
    } catch (e) {
      debugPrint('❌ Failed to sync delete exercise entry: $e');
      return false;
    }
  }

  /// Sync feedback submission
  Future<bool> _syncSubmitFeedback(SyncOperation operation) async {
    try {
      final data = json.decode(operation.data);
      // Here you would call the actual API to submit feedback
      await Future.delayed(const Duration(milliseconds: 600));
      return true;
    } catch (e) {
      debugPrint('❌ Failed to sync submit feedback: $e');
      return false;
    }
  }

  /// Load pending operations from local storage
  Future<void> _loadPendingOperations() async {
    try {
      // In a real implementation, you would load from secure storage
      // For now, we'll start with an empty list
      _pendingOperations.clear();
      debugPrint('📝 Loaded ${_pendingOperations.length} pending operations');
    } catch (e) {
      debugPrint('⚠️ Failed to load pending operations: $e');
      _pendingOperations.clear();
    }
  }

  /// Save pending operations to local storage
  Future<void> _savePendingOperations() async {
    try {
      // In a real implementation, you would save to secure storage
      // For now, we'll just debug log
      debugPrint('💾 Saved ${_pendingOperations.length} pending operations');
    } catch (e) {
      debugPrint('⚠️ Failed to save pending operations: $e');
    }
  }

  /// Start periodic sync
  void _startPeriodicSync() {
    // Sync every 5 minutes when online
    Timer.periodic(const Duration(minutes: 5), (timer) {
      if (_hasNetworkConnection && _hasPendingOperations && !_isSyncing) {
        _scheduleSync();
      }
    });
  }

  /// Schedule sync with delay
  void _scheduleSync() {
    Future.delayed(const Duration(seconds: 2), () {
      if (_hasNetworkConnection && !_isSyncing) {
        syncNow();
      }
    });
  }

  /// Clear all pending operations
  Future<void> clearPendingOperations() async {
    _pendingOperations.clear();
    await _savePendingOperations();
    _syncStateController.add(currentSyncState);
    debugPrint('🗑️ Cleared all pending operations');
  }

  /// Dispose resources
  void dispose() {
    _syncStateController.close();
    _syncProgressController.close();
    debugPrint('🔄 Sync manager disposed');
  }
}

/// Sync operation data class
class SyncOperation {
  final String id;
  final SyncOperationType type;
  final String entityId;
  final String data;
  final DateTime timestamp;
  final int retryCount;

  SyncOperation({
    required this.id,
    required this.type,
    required this.entityId,
    required this.data,
    required this.timestamp,
    this.retryCount = 0,
  });

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'type': type.index,
      'entityId': entityId,
      'data': data,
      'timestamp': timestamp.toIso8601String(),
      'retryCount': retryCount,
    };
  }

  factory SyncOperation.fromJson(Map<String, dynamic> json) {
    return SyncOperation(
      id: json['id'],
      type: SyncOperationType.values[json['type']],
      entityId: json['entityId'],
      data: json['data'],
      timestamp: DateTime.parse(json['timestamp']),
      retryCount: json['retryCount'] ?? 0,
    );
  }
}

/// Sync operation types
enum SyncOperationType {
  createWorkout,
  updateWorkout,
  deleteWorkout,
  createExerciseEntry,
  updateExerciseEntry,
  deleteExerciseEntry,
  submitFeedback,
}

/// Sync states
enum SyncState {
  synced,
  syncing,
  pending,
  offline,
  error,
}

/// Sync progress data class
class SyncProgress {
  final int totalOperations;
  final int processedOperations;
  final SyncOperation? currentOperation;

  SyncProgress({
    required this.totalOperations,
    required this.processedOperations,
    this.currentOperation,
  });

  double get progress {
    if (totalOperations == 0) return 1.0;
    return processedOperations / totalOperations;
  }
}

/// Sync result data class
class SyncResult {
  final bool success;
  final String message;
  final int operationsProcessed;

  SyncResult({
    required this.success,
    required this.message,
    required this.operationsProcessed,
  });
}