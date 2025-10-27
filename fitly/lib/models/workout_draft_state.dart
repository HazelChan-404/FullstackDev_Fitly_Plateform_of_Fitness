import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:fitly/database/app_database.dart';
import 'package:fitly/services/workout_manager.dart';
import 'package:drift/drift.dart' as drift;
import 'package:crypto/crypto.dart';

/// SetStatus enum for tracking set completion state
enum SetStatus {
  notStarted,
  inProgress,
  completed;

  static SetStatus fromBool(bool completed) {
    return completed ? SetStatus.completed : SetStatus.notStarted;
  }

  bool toBool() {
    return this == SetStatus.completed;
  }

  static SetStatus fromString(String value) {
    return SetStatus.values.firstWhere(
      (e) => e.name == value,
      orElse: () => SetStatus.notStarted,
    );
  }

  SetStatus next() {
    switch (this) {
      case SetStatus.notStarted:
        return SetStatus.inProgress;
      case SetStatus.inProgress:
        return SetStatus.completed;
      case SetStatus.completed:
        return SetStatus.notStarted;
    }
  }

  Color get backgroundColor {
    switch (this) {
      case SetStatus.notStarted:
        return const Color(0xFFF3F4F6); // neutral grey
      case SetStatus.inProgress:
        return const Color(0xFFFFF7E6); // warm light amber
      case SetStatus.completed:
        return const Color(0xFFECFDF5); // green 50
    }
  }

  Color get iconColor {
    switch (this) {
      case SetStatus.notStarted:
        return const Color(0xFF9CA3AF); // neutral 400
      case SetStatus.inProgress:
        return const Color(0xFFF59E0B); // amber 500
      case SetStatus.completed:
        return const Color(0xFF10B981); // green 500
    }
  }

  IconData get icon {
    switch (this) {
      case SetStatus.notStarted:
        return Icons.radio_button_unchecked;
      case SetStatus.inProgress:
        return Icons.timelapse;
      case SetStatus.completed:
        return Icons.check_circle;
    }
  }

  Color get borderColor {
    switch (this) {
      case SetStatus.notStarted:
        return const Color(0xFFE5E7EB);
      case SetStatus.inProgress:
        return const Color(0xFFFBBF24);
      case SetStatus.completed:
        return const Color(0xFF34D399);
    }
  }
}

/// Immutable snapshot of workout draft state
/// Used for both in-memory editing and draft persistence
class WorkoutDraftState {
  final Workout workout;
  final List<ExerciseEntryWithSets> exercises;
  final Map<String, SetStatus> setStatuses;

  WorkoutDraftState({
    required this.workout,
    required this.exercises,
    required this.setStatuses,
  });

  /// Create from WorkoutWithDetails (initial load from DB)
  factory WorkoutDraftState.fromWorkoutDetails(
    WorkoutWithDetails details,
  ) {
    final setStatuses = <String, SetStatus>{};

    for (final exercise in details.exerciseEntries) {
      for (final set in exercise.sets) {
        setStatuses[set.id] = SetStatus.fromBool(set.completed);
      }
    }

    return WorkoutDraftState(
      workout: details.workout,
      exercises: details.exerciseEntries,
      setStatuses: setStatuses,
    );
  }

  /// Serialize to JSON for draft persistence
  String toJsonString() {
    final json = {
      'workout': workout.toJson(),
      'exercises': exercises.map((e) => {
        'entry': e.entry.toJson(),
        'sets': e.sets.map((s) => s.toJson()).toList(),
      }).toList(),
      'setStatuses': setStatuses.map(
        (key, value) => MapEntry(key, value.name),
      ),
    };

    return jsonEncode(json);
  }

  /// Deserialize from JSON (crash recovery)
  factory WorkoutDraftState.fromJsonString(String jsonString) {
    final json = jsonDecode(jsonString) as Map<String, dynamic>;

    // Use Drift's deserialization with DriftRuntimeOptions serializer
    const serializer = drift.ValueSerializer.defaults();

    final workout = WorkoutsTableData.fromJson(
      json['workout'] as Map<String, dynamic>,
      serializer: serializer,
    );

    final exercises = (json['exercises'] as List).map((exerciseJson) {
      final entry = ExerciseEntriesTableData.fromJson(
        exerciseJson['entry'] as Map<String, dynamic>,
        serializer: serializer,
      );

      final sets = (exerciseJson['sets'] as List)
          .map((setJson) => WorkoutSetsTableData.fromJson(
                setJson as Map<String, dynamic>,
                serializer: serializer,
              ))
          .toList();

      return ExerciseEntryWithSets(entry: entry, sets: sets);
    }).toList();

    final setStatuses = (json['setStatuses'] as Map<String, dynamic>).map(
      (key, value) => MapEntry(
        key,
        SetStatus.fromString(value as String),
      ),
    );

    return WorkoutDraftState(
      workout: workout,
      exercises: exercises,
      setStatuses: setStatuses,
    );
  }

  /// Create a deep copy with modifications
  WorkoutDraftState copyWith({
    Workout? workout,
    List<ExerciseEntryWithSets>? exercises,
    Map<String, SetStatus>? setStatuses,
  }) {
    return WorkoutDraftState(
      workout: workout ?? this.workout,
      exercises: exercises ?? List.from(this.exercises),
      setStatuses: setStatuses ?? Map.from(this.setStatuses),
    );
  }

  /// Create canonical JSON with sorted keys for stable hashing
  /// This ensures identical content produces identical hash across runs
  String toCanonicalJson() {
    final json = {
      'workout': _sortedMap(workout.toJson()),
      'exercises': exercises.map((e) => {
        'entry': _sortedMap(e.entry.toJson()),
        'sets': e.sets.map((s) => _sortedMap(s.toJson())).toList(),
      }).toList(),
      'setStatuses': Map.fromEntries(
        setStatuses.entries.toList()..sort((a, b) => a.key.compareTo(b.key))
      ).map((k, v) => MapEntry(k, v.name)),
    };
    return jsonEncode(json);
  }

  /// Sort map entries by key for canonical representation
  Map<String, dynamic> _sortedMap(Map<String, dynamic> map) {
    return Map.fromEntries(
      map.entries.toList()..sort((a, b) => a.key.compareTo(b.key))
    );
  }

  /// Stable hash using MD5 of canonical JSON
  /// Unlike Dart's hashCode, this is stable across runs and has no collisions
  int get stableHash {
    final bytes = utf8.encode(toCanonicalJson());
    final digest = md5.convert(bytes);
    // Use first 8 bytes as int (64-bit hash)
    return digest.bytes.sublist(0, 8).fold<int>(
      0,
      (hash, byte) => (hash << 8) | byte,
    );
  }

  /// Check if this draft is dirty compared to another
  bool isDirtyComparedTo(WorkoutDraftState original) {
    return stableHash != original.stableHash;
  }

  /// Legacy hashCode for Dart collections (kept for compatibility)
  /// WARNING: Not stable across runs - use stableHash for dirty detection
  @override
  int get hashCode {
    int hash = workout.hashCode;

    for (final exercise in exercises) {
      hash ^= exercise.entry.hashCode;
      for (final set in exercise.sets) {
        hash ^= set.hashCode;
      }
    }

    for (final entry in setStatuses.entries) {
      hash ^= entry.key.hashCode ^ entry.value.hashCode;
    }

    return hash;
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    if (other is! WorkoutDraftState) return false;

    // Quick check via hash
    if (hashCode != other.hashCode) return false;

    // Deep equality check
    if (workout != other.workout) return false;
    if (exercises.length != other.exercises.length) return false;
    if (setStatuses.length != other.setStatuses.length) return false;

    for (int i = 0; i < exercises.length; i++) {
      if (exercises[i].entry != other.exercises[i].entry) return false;
      if (exercises[i].sets.length != other.exercises[i].sets.length) {
        return false;
      }
      for (int j = 0; j < exercises[i].sets.length; j++) {
        if (exercises[i].sets[j] != other.exercises[i].sets[j]) return false;
      }
    }

    for (final key in setStatuses.keys) {
      if (setStatuses[key] != other.setStatuses[key]) return false;
    }

    return true;
  }

  /// Helper to create a mutable copy of exercises list
  List<ExerciseEntryWithSets> cloneExercises() {
    return exercises.map((e) {
      return ExerciseEntryWithSets(
        entry: e.entry,
        sets: List.from(e.sets),
      );
    }).toList();
  }

  /// Debug representation
  @override
  String toString() {
    return 'WorkoutDraftState('
        'workout: ${workout.name}, '
        'exercises: ${exercises.length}, '
        'setStatuses: ${setStatuses.length}'
        ')';
  }
}
