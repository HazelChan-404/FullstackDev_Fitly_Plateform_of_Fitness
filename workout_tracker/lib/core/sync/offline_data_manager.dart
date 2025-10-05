import 'dart:async';
import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:workout_tracker/database/app_database.dart';
import 'package:workout_tracker/core/sync/sync_manager.dart';

/// Offline data manager for handling data when offline
class OfflineDataManager {
  final AppDatabase _database;
  final SyncManager _syncManager;

  // Cache for offline data
  final Map<String, dynamic> _dataCache = {};
  final Map<String, DateTime> _cacheTimestamps = {};

  // Conflict resolution queue
  final List<DataConflict> _conflictQueue = [];

  OfflineDataManager({
    required AppDatabase database,
    required SyncManager syncManager,
  })  : _database = database,
        _syncManager = syncManager;

  /// Save data locally and queue for sync
  Future<void> saveDataOffline<T>(
    String entityId,
    T data,
    SyncOperationType operationType,
  ) async {
    try {
      // Save to local database
      await _saveToLocalStorage(entityId, data, operationType);

      // Queue for sync
      final operation = SyncOperation(
        id: _generateOperationId(),
        type: operationType,
        entityId: entityId,
        data: json.encode(data),
        timestamp: DateTime.now(),
      );

      await _syncManager.queueOperation(operation);

      // Update cache
      _updateCache(entityId, data);

      debugPrint('💾 Data saved offline: $entityId');
    } catch (e) {
      debugPrint('❌ Failed to save data offline: $e');
      rethrow;
    }
  }

  /// Get data from cache or local storage
  Future<T?> getData<T>(
    String entityId, {
    Duration maxAge = const Duration(hours: 24),
  }) async {
    try {
      // Check cache first
      if (_isCacheValid(entityId, maxAge)) {
        return _dataCache[entityId] as T?;
      }

      // Load from local storage
      final data = await _loadFromLocalStorage<T>(entityId);
      if (data != null) {
        _updateCache(entityId, data);
      }

      return data;
    } catch (e) {
      debugPrint('❌ Failed to get data: $e');
      return null;
    }
  }

  /// Handle data conflict resolution
  Future<DataConflictResolution> resolveConflict(
    DataConflict conflict,
  ) async {
    try {
      debugPrint('⚠️ Resolving data conflict for ${conflict.entityId}');

      switch (conflict.type) {
        case ConflictType.localVsRemote:
          return await _resolveLocalVsRemoteConflict(conflict);
        case ConflictType.concurrentModification:
          return await _resolveConcurrentModification(conflict);
        case ConflictType.dataCorruption:
          return await _resolveDataCorruption(conflict);
      }
    } catch (e) {
      debugPrint('❌ Failed to resolve conflict: $e');
      return DataConflictResolution.failed(
        conflict,
        'Failed to resolve conflict: $e',
      );
    }
  }

  /// Merge offline data with remote data
  Future<T> mergeData<T>(
    String entityId,
    T localData,
    T remoteData, {
    MergeStrategy strategy = MergeStrategy.preferLocal,
  }) async {
    try {
      switch (strategy) {
        case MergeStrategy.preferLocal:
          _updateCache(entityId, localData);
          await _saveToLocalStorage(entityId, localData, SyncOperationType.updateWorkout);
          return localData;

        case MergeStrategy.preferRemote:
          _updateCache(entityId, remoteData);
          await _saveToLocalStorage(entityId, remoteData, SyncOperationType.updateWorkout);
          return remoteData;

        case MergeStrategy.merge:
          final merged = await _mergeDataStructures(localData, remoteData);
          _updateCache(entityId, merged);
          await _saveToLocalStorage(entityId, merged, SyncOperationType.updateWorkout);
          return merged as T;
      }
    } catch (e) {
      debugPrint('❌ Failed to merge data: $e');
      rethrow;
    }
  }

  /// Check if data exists locally
  Future<bool> hasData(String entityId) async {
    try {
      final data = await getData(entityId);
      return data != null;
    } catch (e) {
      debugPrint('❌ Failed to check data existence: $e');
      return false;
    }
  }

  /// Delete data locally
  Future<void> deleteData(String entityId) async {
    try {
      // Remove from cache
      _dataCache.remove(entityId);
      _cacheTimestamps.remove(entityId);

      // Delete from local storage
      await _deleteFromLocalStorage(entityId);

      // Queue deletion for sync
      final operation = SyncOperation(
        id: _generateOperationId(),
        type: SyncOperationType.deleteWorkout,
        entityId: entityId,
        data: '',
        timestamp: DateTime.now(),
      );

      await _syncManager.queueOperation(operation);

      debugPrint('🗑️ Data deleted locally: $entityId');
    } catch (e) {
      debugPrint('❌ Failed to delete data: $e');
      rethrow;
    }
  }

  /// Get all pending data changes
  Future<List<OfflineDataChange>> getPendingChanges() async {
    try {
      // This would query the local database for unsynced changes
      // For now, return empty list
      return [];
    } catch (e) {
      debugPrint('❌ Failed to get pending changes: $e');
      return [];
    }
  }

  /// Clear cache
  void clearCache() {
    _dataCache.clear();
    _cacheTimestamps.clear();
    debugPrint('🗑️ Cache cleared');
  }

  /// Get cache statistics
  CacheStats getCacheStats() {
    return CacheStats(
      totalEntries: _dataCache.length,
      oldestEntry: _cacheTimestamps.isEmpty
          ? null
          : _cacheTimestamps.values.reduce((a, b) => a.isBefore(b) ? a : b),
      newestEntry: _cacheTimestamps.isEmpty
          ? null
          : _cacheTimestamps.values.reduce((a, b) => a.isAfter(b) ? a : b),
      memoryUsageBytes: _calculateMemoryUsage(),
    );
  }

  // Private helper methods

  /// Save data to local storage
  Future<void> _saveToLocalStorage<T>(
    String entityId,
    T data,
    SyncOperationType operationType,
  ) async {
    // In a real implementation, you would save to the actual database
    // For now, we'll simulate the save operation
    debugPrint('💾 Saving to local storage: $entityId');
    await Future.delayed(const Duration(milliseconds: 50));
  }

  /// Load data from local storage
  Future<T?> _loadFromLocalStorage<T>(String entityId) async {
    // In a real implementation, you would load from the actual database
    // For now, we'll simulate the load operation
    debugPrint('📖 Loading from local storage: $entityId');
    await Future.delayed(const Duration(milliseconds: 50));
    return null; // Would return actual data
  }

  /// Delete from local storage
  Future<void> _deleteFromLocalStorage(String entityId) async {
    // In a real implementation, you would delete from the actual database
    debugPrint('🗑️ Deleting from local storage: $entityId');
    await Future.delayed(const Duration(milliseconds: 50));
  }

  /// Update cache
  void _updateCache<T>(String entityId, T data) {
    _dataCache[entityId] = data;
    _cacheTimestamps[entityId] = DateTime.now();

    // Clean up old cache entries
    _cleanupCache();
  }

  /// Check if cache is valid
  bool _isCacheValid(String entityId, Duration maxAge) {
    final timestamp = _cacheTimestamps[entityId];
    if (timestamp == null) return false;

    return DateTime.now().difference(timestamp) <= maxAge;
  }

  /// Clean up old cache entries
  void _cleanupCache() {
    if (_dataCache.length <= 100) return; // Keep cache reasonably sized

    final now = DateTime.now();
    final sortedEntries = _cacheTimestamps.entries.toList()
      ..sort((a, b) => a.value.compareTo(b.value));

    // Remove oldest 20% of entries
    final entriesToRemove = (sortedEntries.length * 0.2).ceil();
    for (int i = 0; i < entriesToRemove; i++) {
      final entityId = sortedEntries[i].key;
      _dataCache.remove(entityId);
      _cacheTimestamps.remove(entityId);
    }
  }

  /// Calculate memory usage
  int _calculateMemoryUsage() {
    int totalBytes = 0;
    for (final data in _dataCache.values) {
      totalBytes += json.encode(data).length;
    }
    return totalBytes;
  }

  /// Generate unique operation ID
  String _generateOperationId() {
    return '${DateTime.now().millisecondsSinceEpoch}_${_dataCache.length}';
  }

  /// Resolve local vs remote conflict
  Future<DataConflictResolution> _resolveLocalVsRemoteConflict(
    DataConflict conflict,
  ) async {
    // Implement conflict resolution logic
    // For now, prefer local data
    return DataConflictResolution.resolved(conflict, conflict.localData);
  }

  /// Resolve concurrent modification conflict
  Future<DataConflictResolution> _resolveConcurrentModification(
    DataConflict conflict,
  ) async {
    // Implement concurrent modification resolution
    // For now, merge data
    return DataConflictResolution.resolved(conflict, conflict.localData);
  }

  /// Resolve data corruption conflict
  Future<DataConflictResolution> _resolveDataCorruption(
    DataConflict conflict,
  ) async {
    // Implement data corruption resolution
    // For now, prefer remote data (assuming it's not corrupted)
    return DataConflictResolution.resolved(conflict, conflict.remoteData);
  }

  /// Merge data structures
  Future<dynamic> _mergeDataStructures(dynamic local, dynamic remote) async {
    // Implement intelligent data merging
    // For now, return local data
    return local;
  }
}

/// Data conflict representation
class DataConflict {
  final String entityId;
  final ConflictType type;
  final dynamic localData;
  final dynamic remoteData;
  final DateTime timestamp;

  DataConflict({
    required this.entityId,
    required this.type,
    required this.localData,
    required this.remoteData,
    required this.timestamp,
  });
}

/// Conflict types
enum ConflictType {
  localVsRemote,
  concurrentModification,
  dataCorruption,
}

/// Data conflict resolution result
class DataConflictResolution {
  final DataConflict conflict;
  final ConflictResolutionType type;
  final dynamic resolvedData;
  final String? errorMessage;

  DataConflictResolution._({
    required this.conflict,
    required this.type,
    this.resolvedData,
    this.errorMessage,
  });

  factory DataConflictResolution.resolved(
    DataConflict conflict,
    dynamic resolvedData,
  ) {
    return DataConflictResolution._(
      conflict: conflict,
      type: ConflictResolutionType.resolved,
      resolvedData: resolvedData,
    );
  }

  factory DataConflictResolution.failed(
    DataConflict conflict,
    String errorMessage,
  ) {
    return DataConflictResolution._(
      conflict: conflict,
      type: ConflictResolutionType.failed,
      errorMessage: errorMessage,
    );
  }

  factory DataConflictResolution.skipped(DataConflict conflict) {
    return DataConflictResolution._(
      conflict: conflict,
      type: ConflictResolutionType.skipped,
    );
  }
}

/// Conflict resolution types
enum ConflictResolutionType {
  resolved,
  failed,
  skipped,
}

/// Merge strategies
enum MergeStrategy {
  preferLocal,
  preferRemote,
  merge,
}

/// Offline data change representation
class OfflineDataChange {
  final String entityId;
  final SyncOperationType operationType;
  final dynamic data;
  final DateTime timestamp;
  final bool synced;

  OfflineDataChange({
    required this.entityId,
    required this.operationType,
    required this.data,
    required this.timestamp,
    required this.synced,
  });
}

/// Cache statistics
class CacheStats {
  final int totalEntries;
  final DateTime? oldestEntry;
  final DateTime? newestEntry;
  final int memoryUsageBytes;

  CacheStats({
    required this.totalEntries,
    this.oldestEntry,
    this.newestEntry,
    required this.memoryUsageBytes,
  });

  String get memoryUsageFormatted {
    if (memoryUsageBytes < 1024) {
      return '${memoryUsageBytes}B';
    } else if (memoryUsageBytes < 1024 * 1024) {
      return '${(memoryUsageBytes / 1024).toStringAsFixed(1)}KB';
    } else {
      return '${(memoryUsageBytes / (1024 * 1024)).toStringAsFixed(1)}MB';
    }
  }
}