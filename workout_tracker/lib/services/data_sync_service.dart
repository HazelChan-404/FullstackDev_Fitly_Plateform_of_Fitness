import 'dart:async';
import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:workout_tracker/services/api_integration_service.dart';
import 'package:workout_tracker/services/network_connectivity_service.dart';
import 'package:workout_tracker/services/offline_request_queue.dart';
import 'package:workout_tracker/services/auth_service.dart';
import 'package:workout_tracker/database/app_database.dart';

/// Data Synchronization Service
///
/// Handles conflict resolution and synchronization between local and remote data
/// Manages data consistency across offline and online states
class DataSyncService {
  final AppDatabase _database;
  final ApiIntegrationService _apiIntegration;
  final NetworkConnectivityService _connectivityService;
  final OfflineRequestQueue _offlineQueue;
  final AuthService _authService;

  final StreamController<SyncEvent> _eventController =
      StreamController<SyncEvent>.broadcast();

  Timer? _syncTimer;
  bool _isSyncing = false;
  DateTime? _lastSyncTime;

  DataSyncService({
    required AppDatabase database,
    required ApiIntegrationService apiIntegration,
    required NetworkConnectivityService connectivityService,
    required OfflineRequestQueue offlineQueue,
    required AuthService authService,
  }) : _database = database,
       _apiIntegration = apiIntegration,
       _connectivityService = connectivityService,
       _offlineQueue = offlineQueue,
       _authService = authService {
    _initializeSyncService();
  }

  /// Initialize synchronization service
  void _initializeSyncService() {
    // Listen to connectivity changes
    _connectivityService.statusStream.listen((status) {
      if (status == ConnectivityStatus.connected) {
        _scheduleSync();
      }
    });

    // Listen to auth state changes
    _authService.authStateChanges.listen((user) {
      if (user != null) {
        _scheduleSync();
      }
    });

    // Start periodic sync when online
    _startPeriodicSync();

    if (kDebugMode) {
      print('Data Sync Service initialized');
    }
  }

  /// Start periodic synchronization
  void _startPeriodicSync() {
    _syncTimer = Timer.periodic(const Duration(minutes: 5), (_) {
      if (_connectivityService.isConnected && !_isSyncing) {
        performSync();
      }
    });
  }

  /// Schedule synchronization with delay
  void _scheduleSync() {
    Future.delayed(const Duration(seconds: 2), () {
      if (!_isSyncing) {
        performSync();
      }
    });
  }

  /// Perform full synchronization
  Future<SyncResult> performSync() async {
    if (_isSyncing) {
      return SyncResult(
        success: false,
        message: 'Sync already in progress',
        syncedItems: 0,
        conflicts: 0,
      );
    }

    if (!_connectivityService.isConnected) {
      return SyncResult(
        success: false,
        message: 'No internet connection',
        syncedItems: 0,
        conflicts: 0,
      );
    }

    _isSyncing = true;
    _eventController.add(SyncEvent(
      type: SyncEventType.syncStarted,
      timestamp: DateTime.now(),
    ));

    try {
      int syncedItems = 0;
      int conflicts = 0;

      // Sync workouts
      final workoutResult = await _syncWorkouts();
      syncedItems += workoutResult.syncedItems;
      conflicts += workoutResult.conflicts;

      // Sync user preferences
      final prefsResult = await _syncUserPreferences();
      syncedItems += prefsResult.syncedItems;
      conflicts += prefsResult.conflicts;

      // Sync feedback submissions
      final feedbackResult = await _syncFeedbackSubmissions();
      syncedItems += feedbackResult.syncedItems;
      conflicts += feedbackResult.conflicts;

      _lastSyncTime = DateTime.now();

      final result = SyncResult(
        success: true,
        message: 'Sync completed successfully',
        syncedItems: syncedItems,
        conflicts: conflicts,
      );

      _eventController.add(SyncEvent(
        type: SyncEventType.syncCompleted,
        timestamp: DateTime.now(),
        data: {
          'syncedItems': syncedItems,
          'conflicts': conflicts,
        },
      ));

      if (kDebugMode) {
        print('Sync completed: $syncedItems items, $conflicts conflicts');
      }

      return result;
    } catch (e) {
      final result = SyncResult(
        success: false,
        message: 'Sync failed: ${e.toString()}',
        syncedItems: 0,
        conflicts: 0,
      );

      _eventController.add(SyncEvent(
        type: SyncEventType.syncFailed,
        timestamp: DateTime.now(),
        error: e.toString(),
      ));

      if (kDebugMode) {
        print('Sync failed: $e');
      }

      return result;
    } finally {
      _isSyncing = false;
    }
  }

  /// Sync workouts with conflict resolution
  Future<SyncResult> _syncWorkouts() async {
    int syncedItems = 0;
    int conflicts = 0;

    try {
      // Get local workouts that need syncing
      final localWorkouts = await (_database.select(_database.workouts)
            ..where((w) => w.needsSync.equals(true))
            ..limit(50))
          .get();

      for (final workout in localWorkouts) {
        try {
          final conflict = await _resolveWorkoutConflict(workout);
          if (conflict != null) {
            conflicts++;
            await _handleWorkoutConflict(workout, conflict);
          } else {
            await _syncWorkout(workout);
            syncedItems++;
          }
        } catch (e) {
          if (kDebugMode) {
            print('Failed to sync workout ${workout.id}: $e');
          }
        }
      }

      // Pull remote workouts that are newer
      await _pullRemoteWorkouts();
    } catch (e) {
      if (kDebugMode) {
        print('Error syncing workouts: $e');
      }
    }

    return SyncResult(
      success: true,
      message: 'Workouts sync completed',
      syncedItems: syncedItems,
      conflicts: conflicts,
    );
  }

  /// Check for workout conflicts
  Future<WorkoutConflict?> _resolveWorkoutConflict(Workout workout) async {
    try {
      // Try to get the remote version
      final response = await _apiIntegration.makeRequest<Map<String, dynamic>>(
        method: 'GET',
        endpoint: '/workouts/${workout.id}',
        requireAuth: true,
        fallbackToOffline: false,
      );

      if (response.success && response.data != null) {
        final remoteWorkout = response.data!;
        final remoteUpdatedAt = DateTime.parse(remoteWorkout['updatedAt'] as String);

        // Conflict exists if remote is newer
        if (remoteUpdatedAt.isAfter(workout.updatedAt)) {
          return WorkoutConflict(
            localWorkout: workout,
            remoteWorkout: remoteWorkout,
            conflictType: ConflictType.concurrentModification,
          );
        }
      }
    } catch (e) {
      // Remote doesn't exist or network error - no conflict
    }

    return null;
  }

  /// Handle workout conflict resolution
  Future<void> _handleWorkoutConflict(
    Workout workout,
    WorkoutConflict conflict,
  ) async {
    // Default strategy: use the most recent version based on updatedAt
    final remoteUpdatedAt = DateTime.parse(conflict.remoteWorkout['updatedAt'] as String);

    if (remoteUpdatedAt.isAfter(workout.updatedAt)) {
      // Remote is newer, merge local changes
      await _mergeWorkoutChanges(workout, conflict.remoteWorkout);
    } else {
      // Local is newer, push to remote
      await _forceSyncWorkout(workout);
    }

    _eventController.add(SyncEvent(
      type: SyncEventType.conflictResolved,
      timestamp: DateTime.now(),
      data: {
        'workoutId': workout.id,
        'strategy': 'merge',
      },
    ));
  }

  /// Merge workout changes
  Future<void> _mergeWorkoutChanges(
    Workout localWorkout,
    Map<String, dynamic> remoteWorkout,
  ) async {
    // Simple merge strategy: keep remote data but preserve local notes
    final mergedData = Map<String, dynamic>.from(remoteWorkout);
    mergedData['notes'] = localWorkout.notes;
    mergedData['updatedAt'] = DateTime.now().toIso8601String();

    // Update local database
    await (_database.update(_database.workouts)..where((w) => w.id.equals(localWorkout.id)))
        .write(WorkoutsCompanion(
      notes: Value(localWorkout.notes),
      updatedAt: Value(DateTime.now()),
      needsSync: Value(false),
    ));

    // Push merged data to remote
    await _apiIntegration.makeRequest<Map<String, dynamic>>(
      method: 'PUT',
      endpoint: '/workouts/${localWorkout.id}',
      data: mergedData,
      requireAuth: true,
    );
  }

  /// Sync single workout
  Future<void> _syncWorkout(Workout workout) async {
    final workoutData = {
      'id': workout.id,
      'name': workout.name,
      'date': workout.date.toIso8601String(),
      'duration': workout.duration?.inSeconds,
      'notes': workout.notes,
      'updatedAt': workout.updatedAt.toIso8601String(),
    };

    await _apiIntegration.makeRequest<Map<String, dynamic>>(
      method: 'PUT',
      endpoint: '/workouts/${workout.id}',
      data: workoutData,
      requireAuth: true,
    );

    // Mark as synced
    await (_database.update(_database.workouts)..where((w) => w.id.equals(workout.id)))
        .write(WorkoutsCompanion(
      needsSync: Value(false),
    ));
  }

  /// Force sync workout (overwrite remote)
  Future<void> _forceSyncWorkout(Workout workout) async {
    final workoutData = {
      'id': workout.id,
      'name': workout.name,
      'date': workout.date.toIso8601String(),
      'duration': workout.duration?.inSeconds,
      'notes': workout.notes,
      'updatedAt': workout.updatedAt.toIso8601String(),
    };

    await _apiIntegration.makeRequest<Map<String, dynamic>>(
      method: 'PUT',
      endpoint: '/workouts/${workout.id}',
      data: workoutData,
      requireAuth: true,
    );

    await (_database.update(_database.workouts)..where((w) => w.id.equals(workout.id)))
        .write(WorkoutsCompanion(
      needsSync: Value(false),
    ));
  }

  /// Pull remote workouts
  Future<void> _pullRemoteWorkouts() async {
    try {
      final response = await _apiIntegration.makeRequest<Map<String, dynamic>>(
        method: 'GET',
        endpoint: '/workouts',
        requireAuth: true,
        fallbackToOffline: false,
      );

      if (response.success && response.data != null) {
        final remoteWorkouts = response.data!['workouts'] as List<dynamic>? ?? [];

        for (final workoutData in remoteWorkouts) {
          await _processRemoteWorkout(workoutData as Map<String, dynamic>);
        }
      }
    } catch (e) {
      if (kDebugMode) {
        print('Failed to pull remote workouts: $e');
      }
    }
  }

  /// Process remote workout data
  Future<void> _processRemoteWorkout(Map<String, dynamic> workoutData) async {
    final workoutId = workoutData['id'] as String;
    final updatedAt = DateTime.parse(workoutData['updatedAt'] as String);

    // Check if local version exists and is newer
    final existingWorkout = await (_database.select(_database.workouts)
          ..where((w) => w.id.equals(workoutId)))
        .getSingleOrNull();

    if (existingWorkout == null || existingWorkout.updatedAt.isBefore(updatedAt)) {
      // Insert or update with remote data
      await _database.into(_database.workouts).insertOnConflictUpdate(
        WorkoutsCompanion.insert(
          id: workoutId,
          name: workoutData['name'] as String,
          date: DateTime.parse(workoutData['date'] as String),
          duration: workoutData['duration'] != null
              ? Value(Duration(seconds: workoutData['duration'] as int))
              : const Value.absent(),
          notes: Value(workoutData['notes'] as String?),
          updatedAt: updatedAt,
          needsSync: const Value(false),
        ),
      );
    }
  }

  /// Sync user preferences
  Future<SyncResult> _syncUserPreferences() async {
    int syncedItems = 0;
    int conflicts = 0;

    try {
      final user = _authService.currentUser;
      if (user == null) return SyncResult(success: true, syncedItems: 0, conflicts: 0);

      final prefs = await (_database.select(_database.userPreferences)
            ..where((p) => p.userId.equals(user.uid)))
          .getSingleOrNull();

      if (prefs != null && prefs.needsSync) {
        final prefsData = {
          'theme': prefs.theme,
          'units': prefs.units,
          'notifications': prefs.notifications,
          'autoBackup': prefs.autoBackup,
        };

        await _apiIntegration.makeRequest<Map<String, dynamic>>(
          method: 'PUT',
          endpoint: '/users/${user.uid}/preferences',
          data: prefsData,
          requireAuth: true,
        );

        await (_database.update(_database.userPreferences)
              ..where((p) => p.userId.equals(user.uid)))
            .write(UserPreferencesCompanion(needsSync: Value(false)));

        syncedItems++;
      }
    } catch (e) {
      if (kDebugMode) {
        print('Error syncing user preferences: $e');
      }
    }

    return SyncResult(
      success: true,
      message: 'User preferences sync completed',
      syncedItems: syncedItems,
      conflicts: conflicts,
    );
  }

  /// Sync feedback submissions
  Future<SyncResult> _syncFeedbackSubmissions() async {
    int syncedItems = 0;
    int conflicts = 0;

    try {
      final pendingFeedback = await (_database.select(_database.feedbacks)
            ..where((f) => f.needsSync.equals(true))
            ..limit(20))
          .get();

      for (final feedback in pendingFeedback) {
        try {
          final feedbackData = {
            'id': feedback.id,
            'type': feedback.type,
            'title': feedback.title,
            'description': feedback.description,
            'rating': feedback.rating,
            'createdAt': feedback.createdAt.toIso8601String(),
          };

          await _apiIntegration.makeRequest<Map<String, dynamic>>(
            method: 'POST',
            endpoint: '/feedback',
            data: feedbackData,
            requireAuth: true,
          );

          await (_database.update(_database.feedbacks)
                ..where((f) => f.id.equals(feedback.id)))
              .write(FeedbacksCompanion(needsSync: Value(false)));

          syncedItems++;
        } catch (e) {
          if (kDebugMode) {
            print('Failed to sync feedback ${feedback.id}: $e');
          }
        }
      }
    } catch (e) {
      if (kDebugMode) {
        print('Error syncing feedback: $e');
      }
    }

    return SyncResult(
      success: true,
      message: 'Feedback sync completed',
      syncedItems: syncedItems,
      conflicts: conflicts,
    );
  }

  /// Get sync status
  SyncStatus getSyncStatus() {
    return SyncStatus(
      isSyncing: _isSyncing,
      lastSyncTime: _lastSyncTime,
      isConnected: _connectivityService.isConnected,
      pendingQueueSize: _offlineQueue.getQueueStats().pendingCount,
    );
  }

  /// Force immediate sync
  Future<SyncResult> forceSync() async {
    return await performSync();
  }

  /// Stream of sync events
  Stream<SyncEvent> get eventStream => _eventController.stream;

  /// Dispose resources
  void dispose() {
    _syncTimer?.cancel();
    _eventController.close();
  }
}

/// Sync result
class SyncResult {
  final bool success;
  final String message;
  final int syncedItems;
  final int conflicts;

  SyncResult({
    required this.success,
    required this.message,
    required this.syncedItems,
    required this.conflicts,
  });
}

/// Sync status
class SyncStatus {
  final bool isSyncing;
  final DateTime? lastSyncTime;
  final bool isConnected;
  final int pendingQueueSize;

  SyncStatus({
    required this.isSyncing,
    this.lastSyncTime,
    required this.isConnected,
    required this.pendingQueueSize,
  });
}

/// Sync event
class SyncEvent {
  final SyncEventType type;
  final DateTime timestamp;
  final String? error;
  final Map<String, dynamic>? data;

  SyncEvent({
    required this.type,
    required this.timestamp,
    this.error,
    this.data,
  });
}

/// Sync event type
enum SyncEventType {
  syncStarted,
  syncCompleted,
  syncFailed,
  conflictResolved,
}

/// Workout conflict
class WorkoutConflict {
  final Workout localWorkout;
  final Map<String, dynamic> remoteWorkout;
  final ConflictType conflictType;

  WorkoutConflict({
    required this.localWorkout,
    required this.remoteWorkout,
    required this.conflictType,
  });
}

/// Conflict type
enum ConflictType {
  concurrentModification,
  dataCorruption,
  versionMismatch,
}

/// Provider for Data Sync Service
final dataSyncServiceProvider = Provider<DataSyncService>((ref) {
  final database = ref.watch(appDatabaseProvider);
  final apiIntegration = ref.watch(apiIntegrationServiceProvider);
  final connectivityService = ref.watch(networkConnectivityServiceProvider);
  final offlineQueue = ref.watch(offlineRequestQueueProvider);
  final authService = ref.watch(authServiceProvider);

  final service = DataSyncService(
    database: database,
    apiIntegration: apiIntegration,
    connectivityService: connectivityService,
    offlineQueue: offlineQueue,
    authService: authService,
  );

  ref.onDispose(() {
    service.dispose();
  });

  return service;
});

/// Provider for sync status
final syncStatusProvider = Provider<SyncStatus>((ref) {
  final service = ref.watch(dataSyncServiceProvider);
  return service.getSyncStatus();
});

/// Provider for sync events
final syncEventsProvider = StreamProvider<SyncEvent>((ref) {
  final service = ref.watch(dataSyncServiceProvider);
  return service.eventStream;
});