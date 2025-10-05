import 'dart:async';
import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:workout_tracker/database/app_database.dart';
import 'package:workout_tracker/core/sync/sync_manager.dart';

/// Auto-save manager for active workouts
class AutoSaveManager {
  final AppDatabase _database;
  final SyncManager _syncManager;

  // Auto-save configuration
  final Duration autoSaveInterval;
  final Duration debounceDelay;
  final int maxAutoSaves;

  // State management
  Timer? _autoSaveTimer;
  Timer? _debounceTimer;
  DateTime? _lastAutoSave;
  int _autoSaveCount = 0;
  bool _isAutoSaving = false;

  // Active workout state
  String? _activeWorkoutId;
  Map<String, dynamic> _workoutSnapshot = {};

  // Stream controllers
  final StreamController<AutoSaveEvent> _eventController =
      StreamController<AutoSaveEvent>.broadcast();

  AutoSaveManager({
    required AppDatabase database,
    required SyncManager syncManager,
    this.autoSaveInterval = const Duration(seconds: 30),
    this.debounceDelay = const Duration(seconds: 2),
    this.maxAutoSaves = 10,
  })  : _database = database,
        _syncManager = syncManager;

  /// Stream of auto-save events
  Stream<AutoSaveEvent> get events => _eventController.stream;

  /// Current auto-save status
  AutoSaveStatus get status {
    if (_isAutoSaving) {
      return AutoSaveStatus.saving;
    } else if (_activeWorkoutId != null) {
      return AutoSaveStatus.active;
    } else {
      return AutoSaveStatus.inactive;
    }
  }

  /// Check if auto-save is enabled for current workout
  bool get isEnabled => _activeWorkoutId != null;

  /// Get last auto-save time
  DateTime? get lastAutoSave => _lastAutoSave;

  /// Get auto-save count
  int get autoSaveCount => _autoSaveCount;

  /// Start auto-save for a workout
  Future<void> startAutoSave(String workoutId) async {
    try {
      debugPrint('💾 Starting auto-save for workout: $workoutId');

      _activeWorkoutId = workoutId;
      _autoSaveCount = 0;
      _lastAutoSave = null;

      // Capture initial workout state
      await _captureWorkoutSnapshot();

      // Start periodic auto-save
      _startPeriodicAutoSave();

      _eventController.add(AutoSaveEvent(
        type: AutoSaveEventType.started,
        workoutId: workoutId,
        timestamp: DateTime.now(),
      ));

      debugPrint('✅ Auto-save started for workout: $workoutId');
    } catch (e) {
      debugPrint('❌ Failed to start auto-save: $e');
      _eventController.add(AutoSaveEvent(
        type: AutoSaveEventType.error,
        workoutId: workoutId,
        timestamp: DateTime.now(),
        error: e.toString(),
      ));
    }
  }

  /// Stop auto-save for current workout
  Future<void> stopAutoSave({bool finalSave = true}) async {
    try {
      if (_activeWorkoutId == null) {
        debugPrint('⚠️ No active workout to stop auto-save for');
        return;
      }

      debugPrint('💾 Stopping auto-save for workout: $_activeWorkoutId');

      // Cancel timers
      _autoSaveTimer?.cancel();
      _debounceTimer?.cancel();

      // Perform final save if requested
      if (finalSave) {
        await _performAutoSave(reason: 'Workout completed');
      }

      _eventController.add(AutoSaveEvent(
        type: AutoSaveEventType.stopped,
        workoutId: _activeWorkoutId!,
        timestamp: DateTime.now(),
        data: {
          'finalSave': finalSave,
          'totalAutoSaves': _autoSaveCount,
        },
      ));

      _activeWorkoutId = null;
      _workoutSnapshot.clear();
      _isAutoSaving = false;

      debugPrint('✅ Auto-save stopped for workout');
    } catch (e) {
      debugPrint('❌ Failed to stop auto-save: $e');
      _eventController.add(AutoSaveEvent(
        type: AutoSaveEventType.error,
        workoutId: _activeWorkoutId ?? 'unknown',
        timestamp: DateTime.now(),
        error: e.toString(),
      ));
    }
  }

  /// Trigger manual auto-save (debounced)
  Future<void> triggerAutoSave({String? reason}) async {
    if (_activeWorkoutId == null) {
      debugPrint('⚠️ No active workout for auto-save');
      return;
    }

    // Cancel existing debounce timer
    _debounceTimer?.cancel();

    // Start new debounce timer
    _debounceTimer = Timer(debounceDelay, () async {
      await _performAutoSave(reason: reason ?? 'Manual trigger');
    });

    debugPrint('💾 Auto-save triggered (debounced)');
  }

  /// Update workout data and trigger auto-save
  Future<void> updateWorkoutData(
    Map<String, dynamic> updates, {
    String? reason,
  }) async {
    if (_activeWorkoutId == null) {
      debugPrint('⚠️ No active workout to update');
      return;
    }

    try {
      // Merge updates with current snapshot
      _workoutSnapshot.addAll(updates);

      // Add metadata
      _workoutSnapshot['lastModified'] = DateTime.now().toIso8601String();
      _workoutSnapshot['autoSaveEnabled'] = true;

      // Trigger auto-save
      await triggerAutoSave(reason: reason ?? 'Data updated');

      debugPrint('✅ Workout data updated and auto-save triggered');
    } catch (e) {
      debugPrint('❌ Failed to update workout data: $e');
    }
  }

  /// Get current workout snapshot
  Map<String, dynamic> getWorkoutSnapshot() {
    return Map.unmodifiable(_workoutSnapshot);
  }

  /// Check if workout has unsaved changes
  bool hasUnsavedChanges() {
    if (_activeWorkoutId == null) return false;

    // Compare current state with last saved state
    // This would be implemented based on your specific needs
    return _workoutSnapshot.isNotEmpty;
  }

  /// Force immediate auto-save (no debounce)
  Future<void> forceAutoSave({String? reason}) async {
    if (_activeWorkoutId == null) {
      debugPrint('⚠️ No active workout for force auto-save');
      return;
    }

    _debounceTimer?.cancel();
    await _performAutoSave(reason: reason ?? 'Force save');
  }

  // Private helper methods

  /// Start periodic auto-save timer
  void _startPeriodicAutoSave() {
    _autoSaveTimer?.cancel();
    _autoSaveTimer = Timer.periodic(autoSaveInterval, (timer) async {
      if (_activeWorkoutId != null && !_isAutoSaving) {
        await _performAutoSave(reason: 'Periodic auto-save');
      }
    });

    debugPrint('⏰ Periodic auto-save timer started: ${autoSaveInterval.inSeconds}s');
  }

  /// Capture current workout state
  Future<void> _captureWorkoutSnapshot() async {
    try {
      // Load current workout data from database
      if (_activeWorkoutId != null) {
        // In a real implementation, you would load the actual workout data
        _workoutSnapshot = {
          'workoutId': _activeWorkoutId,
          'capturedAt': DateTime.now().toIso8601String(),
          'autoSaveEnabled': true,
        };

        debugPrint('📸 Workout snapshot captured');
      }
    } catch (e) {
      debugPrint('❌ Failed to capture workout snapshot: $e');
    }
  }

  /// Perform the actual auto-save operation
  Future<void> _performAutoSave({required String reason}) async {
    if (_activeWorkoutId == null || _isAutoSaving) {
      return;
    }

    if (_autoSaveCount >= maxAutoSaves) {
      debugPrint('⚠️ Max auto-saves reached ($maxAutoSaves)');
      return;
    }

    _isAutoSaving = true;

    try {
      debugPrint('💾 Performing auto-save: $reason');

      // Add auto-save metadata
      final autoSaveData = Map<String, dynamic>.from(_workoutSnapshot);
      autoSaveData.addAll({
        'autoSaveReason': reason,
        'autoSaveNumber': _autoSaveCount + 1,
        'autoSaveTimestamp': DateTime.now().toIso8601String(),
      });

      // Save to local database
      await _saveWorkoutToDatabase(autoSaveData);

      // Queue for sync if online
      await _queueForSync(autoSaveData);

      // Update state
      _lastAutoSave = DateTime.now();
      _autoSaveCount++;

      _eventController.add(AutoSaveEvent(
        type: AutoSaveEventType.saved,
        workoutId: _activeWorkoutId!,
        timestamp: DateTime.now(),
        data: {
          'reason': reason,
          'autoSaveNumber': _autoSaveCount,
          'dataSize': autoSaveData.length,
        },
      ));

      debugPrint('✅ Auto-save completed #$_autoSaveCount: $reason');
    } catch (e) {
      debugPrint('❌ Auto-save failed: $e');

      _eventController.add(AutoSaveEvent(
        type: AutoSaveEventType.error,
        workoutId: _activeWorkoutId!,
        timestamp: DateTime.now(),
        error: e.toString(),
        data: {'reason': reason},
      ));
    } finally {
      _isAutoSaving = false;
    }
  }

  /// Save workout data to local database
  Future<void> _saveWorkoutToDatabase(Map<String, dynamic> data) async {
    try {
      // In a real implementation, you would save to the actual database
      // For now, we'll simulate the save operation
      await Future.delayed(const Duration(milliseconds: 200));

      debugPrint('💾 Workout saved to local database');
    } catch (e) {
      debugPrint('❌ Failed to save workout to database: $e');
      rethrow;
    }
  }

  /// Queue workout data for sync
  Future<void> _queueForSync(Map<String, dynamic> data) async {
    try {
      // Create sync operation
      final operation = SyncOperation(
        id: 'autosave_${DateTime.now().millisecondsSinceEpoch}',
        type: SyncOperationType.updateWorkout,
        entityId: _activeWorkoutId!,
        data: json.encode(data),
        timestamp: DateTime.now(),
      );

      await _syncManager.queueOperation(operation);

      debugPrint('🔄 Auto-save queued for sync');
    } catch (e) {
      debugPrint('⚠️ Failed to queue auto-save for sync: $e');
    }
  }

  /// Get auto-save statistics
  AutoSaveStats getStats() {
    return AutoSaveStats(
      isActive: _activeWorkoutId != null,
      currentWorkoutId: _activeWorkoutId,
      autoSaveCount: _autoSaveCount,
      lastAutoSave: _lastAutoSave,
      nextAutoSave: _autoSaveTimer?.isActive == true
          ? DateTime.now().add(autoSaveInterval)
          : null,
      maxAutoSaves: maxAutoSaves,
      autoSaveInterval: autoSaveInterval,
    );
  }

  /// Dispose resources
  void dispose() {
    debugPrint('💾 Disposing auto-save manager...');

    _autoSaveTimer?.cancel();
    _debounceTimer?.cancel();
    _eventController.close();

    _activeWorkoutId = null;
    _workoutSnapshot.clear();
    _isAutoSaving = false;

    debugPrint('✅ Auto-save manager disposed');
  }
}

/// Auto-save event data class
class AutoSaveEvent {
  final AutoSaveEventType type;
  final String workoutId;
  final DateTime timestamp;
  final String? error;
  final Map<String, dynamic>? data;

  AutoSaveEvent({
    required this.type,
    required this.workoutId,
    required this.timestamp,
    this.error,
    this.data,
  });

  @override
  String toString() {
    return 'AutoSaveEvent(type: $type, workoutId: $workoutId, timestamp: $timestamp)';
  }
}

/// Auto-save event types
enum AutoSaveEventType {
  started,
  stopped,
  saved,
  error,
}

/// Auto-save status
enum AutoSaveStatus {
  inactive,
  active,
  saving,
  error,
}

/// Auto-save statistics
class AutoSaveStats {
  final bool isActive;
  final String? currentWorkoutId;
  final int autoSaveCount;
  final DateTime? lastAutoSave;
  final DateTime? nextAutoSave;
  final int maxAutoSaves;
  final Duration autoSaveInterval;

  AutoSaveStats({
    required this.isActive,
    this.currentWorkoutId,
    required this.autoSaveCount,
    this.lastAutoSave,
    this.nextAutoSave,
    required this.maxAutoSaves,
    required this.autoSaveInterval,
  });

  /// Check if auto-saves are remaining
  bool get hasRemainingAutoSaves => autoSaveCount < maxAutoSaves;

  /// Get remaining auto-saves count
  int get remainingAutoSaves => maxAutoSaves - autoSaveCount;

  /// Get time until next auto-save
  Duration? get timeUntilNextAutoSave {
    if (nextAutoSave == null) return null;
    return nextAutoSave!.difference(DateTime.now());
  }

  /// Get auto-save progress
  double get progress {
    if (maxAutoSaves == 0) return 1.0;
    return autoSaveCount / maxAutoSaves;
  }

  @override
  String toString() {
    return 'AutoSaveStats(isActive: $isActive, count: $autoSaveCount, remaining: $remainingAutoSaves)';
  }
}