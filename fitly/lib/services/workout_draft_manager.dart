import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:fitly/database/app_database.dart';
import 'package:fitly/models/workout_draft_state.dart';

/// Manages workout draft persistence with debounced autosave
///
/// Provides crash recovery by persisting draft state to database
/// with intelligent debouncing to minimize write operations.
class WorkoutDraftManager {
  final AppDatabase _db;

  /// Debounce timer - delays writes to batch rapid edits
  Timer? _debounceTimer;

  /// Max wait timer - ensures writes happen even during constant editing
  Timer? _maxWaitTimer;

  /// Debounce delay (500ms) - balances responsiveness vs DB load
  static const Duration _debounceDelay = Duration(milliseconds: 500);

  /// Max wait time (3s) - flushes draft even during constant typing
  static const Duration _maxWaitDelay = Duration(seconds: 3);

  WorkoutDraftManager(this._db);

  /// Schedule a draft save with debouncing
  ///
  /// - Normal edits: Wait 500ms of inactivity before saving
  /// - Constant editing: Force save after 3s max wait
  ///
  /// This prevents excessive DB writes while ensuring data safety.
  void scheduleDraftSave(String workoutId, WorkoutDraftState draft) {
    // Cancel existing debounce timer
    _debounceTimer?.cancel();

    // Start max wait timer on first edit (if not already running)
    _maxWaitTimer ??= Timer(_maxWaitDelay, () {
      debugPrint('📝 Max wait reached - flushing draft for workout $workoutId');
      _saveDraftToDb(workoutId, draft);
      _maxWaitTimer = null;
    });

    // Normal debounce timer
    _debounceTimer = Timer(_debounceDelay, () {
      debugPrint('📝 Debounce complete - saving draft for workout $workoutId');
      _saveDraftToDb(workoutId, draft);
      _maxWaitTimer?.cancel();
      _maxWaitTimer = null;
    });
  }

  /// Cancel all pending draft saves
  ///
  /// CRITICAL: Call this before Save/Cancel to prevent race conditions
  /// where a stale draft overwrites the canonical data after commit.
  void cancelDebounce() {
    _debounceTimer?.cancel();
    _debounceTimer = null;
    _maxWaitTimer?.cancel();
    _maxWaitTimer = null;
    debugPrint('🚫 Draft autosave cancelled');
  }

  /// Immediately flush draft to database
  ///
  /// Use when app goes to background or user navigates away.
  /// Ensures no data loss even if debounce timer hasn't fired.
  Future<void> flushNow(String workoutId, WorkoutDraftState draft) async {
    cancelDebounce(); // Cancel pending timers
    debugPrint('⚡ Flushing draft immediately for workout $workoutId');
    await _saveDraftToDb(workoutId, draft);
  }

  /// Internal method to save draft to database
  Future<void> _saveDraftToDb(String workoutId, WorkoutDraftState draft) async {
    try {
      final jsonString = draft.toJsonString();
      await _db.workoutDraftDao.saveDraft(workoutId, jsonString);
      debugPrint('✅ Draft saved (${jsonString.length} bytes)');
    } catch (e, stack) {
      debugPrint('❌ Error saving draft: $e');
      debugPrint('Stack: $stack');
      // Don't rethrow - draft save failures shouldn't crash the app
    }
  }

  /// Load draft for a workout (crash recovery)
  ///
  /// Returns null if no draft exists or deserialization fails.
  Future<WorkoutDraftState?> loadDraft(String workoutId) async {
    try {
      final draft = await _db.workoutDraftDao.getDraft(workoutId);
      if (draft == null) {
        debugPrint('ℹ️ No draft found for workout $workoutId');
        return null;
      }

      debugPrint('📥 Loading draft for workout $workoutId (${draft.draftJson.length} bytes)');
      debugPrint('   Created: ${draft.createdAt}');
      debugPrint('   Updated: ${draft.updatedAt}');

      final state = WorkoutDraftState.fromJsonString(draft.draftJson);
      return state;
    } catch (e, stack) {
      debugPrint('❌ Error loading draft: $e');
      debugPrint('Stack: $stack');

      // If draft is corrupted, delete it to avoid repeated errors
      try {
        await _db.workoutDraftDao.deleteDraft(workoutId);
        debugPrint('🗑️ Corrupted draft deleted');
      } catch (_) {}

      return null;
    }
  }

  /// Delete draft (after successful save or cancel)
  Future<void> deleteDraft(String workoutId) async {
    try {
      await _db.workoutDraftDao.deleteDraft(workoutId);
      debugPrint('🗑️ Draft deleted for workout $workoutId');
    } catch (e) {
      debugPrint('❌ Error deleting draft: $e');
      // Non-critical error - don't throw
    }
  }

  /// List all drafts (for recovery UI)
  ///
  /// Returns metadata about all unsaved drafts in the system.
  /// Useful for showing user a list of workouts with unsaved changes.
  Future<List<DraftMetadata>> listAllDrafts() async {
    try {
      final drafts = await _db.workoutDraftDao.getAllDrafts();

      return drafts.map((draft) {
        try {
          // Try to extract workout name from JSON
          final state = WorkoutDraftState.fromJsonString(draft.draftJson);
          return DraftMetadata(
            workoutId: draft.workoutId,
            workoutName: state.workout.name,
            createdAt: draft.createdAt,
            updatedAt: draft.updatedAt,
            sizeBytes: draft.draftJson.length,
          );
        } catch (e) {
          // If deserialization fails, return basic metadata
          return DraftMetadata(
            workoutId: draft.workoutId,
            workoutName: 'Unknown (corrupted)',
            createdAt: draft.createdAt,
            updatedAt: draft.updatedAt,
            sizeBytes: draft.draftJson.length,
          );
        }
      }).toList();
    } catch (e) {
      debugPrint('❌ Error listing drafts: $e');
      return [];
    }
  }

  /// Clean up old drafts (>7 days)
  ///
  /// Call periodically (e.g., on app start) to prevent draft table bloat.
  Future<void> cleanupOldDrafts() async {
    try {
      await _db.workoutDraftDao.cleanupOldDrafts();
      debugPrint('🧹 Old drafts cleaned up');
    } catch (e) {
      debugPrint('❌ Error cleaning up drafts: $e');
    }
  }

  /// Dispose and cancel all timers
  void dispose() {
    cancelDebounce();
    debugPrint('🔌 DraftManager disposed');
  }
}

/// Metadata about a draft for UI display
class DraftMetadata {
  final String workoutId;
  final String workoutName;
  final DateTime createdAt;
  final DateTime updatedAt;
  final int sizeBytes;

  DraftMetadata({
    required this.workoutId,
    required this.workoutName,
    required this.createdAt,
    required this.updatedAt,
    required this.sizeBytes,
  });

  /// How long ago was this draft created?
  Duration get age => DateTime.now().difference(createdAt);

  /// How long ago was this draft last updated?
  Duration get timeSinceUpdate => DateTime.now().difference(updatedAt);

  /// Human-readable age string
  String get ageString {
    final minutes = age.inMinutes;
    if (minutes < 60) return '$minutes min ago';
    final hours = age.inHours;
    if (hours < 24) return '$hours hr ago';
    final days = age.inDays;
    return '$days day${days == 1 ? '' : 's'} ago';
  }

  @override
  String toString() {
    return 'DraftMetadata('
        'workout: $workoutName, '
        'age: $ageString, '
        'size: ${(sizeBytes / 1024).toStringAsFixed(1)} KB'
        ')';
  }
}
