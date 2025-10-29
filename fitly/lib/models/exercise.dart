import 'package:drift/drift.dart';
import 'package:flutter/material.dart' hide Table, Column;
import 'package:fitly/database/app_database.dart';

/// Exercise categories enum
enum ExerciseCategory {
  strength,
  cardio,
  bodyweight,
  flexibility,
  hiit,
  circuit,
  crossfit;

  static ExerciseCategory fromString(String value) {
    return ExerciseCategory.values.firstWhere(
      (e) => e.name == value,
      orElse: () => ExerciseCategory.strength,
    );
  }

  String get displayName {
    switch (this) {
      case ExerciseCategory.strength:
        return 'Strength';
      case ExerciseCategory.cardio:
        return 'Cardio';
      case ExerciseCategory.bodyweight:
        return 'Bodyweight';
      case ExerciseCategory.flexibility:
        return 'Flexibility';
      case ExerciseCategory.hiit:
        return 'HIIT';
      case ExerciseCategory.circuit:
        return 'Circuit Training';
      case ExerciseCategory.crossfit:
        return 'CrossFit';
    }
  }

  // Icon for UI
  IconData get icon {
    switch (this) {
      case ExerciseCategory.strength:
        return Icons.fitness_center;
      case ExerciseCategory.cardio:
        return Icons.directions_run;
      case ExerciseCategory.bodyweight:
        return Icons.accessibility_new;
      case ExerciseCategory.flexibility:
        return Icons.self_improvement;
      case ExerciseCategory.hiit:
        return Icons.electric_bolt;
      case ExerciseCategory.circuit:
        return Icons.loop;
      case ExerciseCategory.crossfit:
        return Icons.sports_gymnastics;
    }
  }

  // Color for UI
  Color get color {
    switch (this) {
      case ExerciseCategory.strength:
        return Colors.blue;
      case ExerciseCategory.cardio:
        return Colors.pink;
      case ExerciseCategory.bodyweight:
        return Colors.purple;
      case ExerciseCategory.flexibility:
        return Colors.teal;
      case ExerciseCategory.hiit:
        return Colors.orange;
      case ExerciseCategory.circuit:
        return Colors.green;
      case ExerciseCategory.crossfit:
        return Colors.red;
    }
  }
}

/// Exercise type enum (moved from UI to database layer)
enum ExerciseType {
  strength,      // Uses reps + weight
  bodyweight,    // Uses reps only
  cardio,        // Uses duration + distance + heart rate + power + cadence
  hiit,          // Uses rounds + work/rest intervals
  stretch,       // Uses duration + hold type
  timeOnly;      // Uses duration only
  
  String get displayName {
    switch (this) {
      case ExerciseType.strength:
        return 'Strength / Resistance';
      case ExerciseType.bodyweight:
        return 'Bodyweight';
      case ExerciseType.cardio:
        return 'Cardio';
      case ExerciseType.hiit:
        return 'HIIT';
      case ExerciseType.stretch:
        return 'Stretch / Mobility';
      case ExerciseType.timeOnly:
        return 'Time-based';
    }
  }
  
  String get description {
    switch (this) {
      case ExerciseType.strength:
        return 'Track sets, reps, and weight for resistance exercises';
      case ExerciseType.bodyweight:
        return 'Track reps and sets for bodyweight movements';
      case ExerciseType.cardio:
        return 'Track duration, distance, heart rate, power, and cadence';
      case ExerciseType.hiit:
        return 'Track intervals, work/rest periods, and rounds';
      case ExerciseType.stretch:
        return 'Track duration and hold type (static/dynamic)';
      case ExerciseType.timeOnly:
        return 'Track duration only';
    }
  }
  
  String get toJson {
    switch (this) {
      case ExerciseType.strength:
        return 'strength';
      case ExerciseType.bodyweight:
        return 'bodyweight';
      case ExerciseType.cardio:
        return 'cardio';
      case ExerciseType.hiit:
        return 'hiit';
      case ExerciseType.stretch:
        return 'stretch';
      case ExerciseType.timeOnly:
        return 'timeOnly';
    }
  }
  
  static ExerciseType fromJson(String json) {
    switch (json) {
      case 'strength':
        return ExerciseType.strength;
      case 'bodyweight':
        return ExerciseType.bodyweight;
      case 'cardio':
        return ExerciseType.cardio;
      case 'hiit':
        return ExerciseType.hiit;
      case 'stretch':
        return ExerciseType.stretch;
      case 'timeOnly':
        return ExerciseType.timeOnly;
      default:
        return ExerciseType.strength;
    }
  }
  
  // Determine which UI components to show
  bool get usesWeight => this == ExerciseType.strength;
  bool get usesReps => this == ExerciseType.strength || this == ExerciseType.bodyweight;
  bool get usesDuration => this == ExerciseType.cardio || this == ExerciseType.hiit || this == ExerciseType.stretch || this == ExerciseType.timeOnly;
  bool get usesCalories => this == ExerciseType.cardio;
  bool get usesRounds => this == ExerciseType.hiit;
  bool get usesWorkRest => this == ExerciseType.hiit;

  // New getters for 012-measurement-metric-registry feature
  bool get usesDistance => this == ExerciseType.cardio;
  bool get usesHeartRate => this == ExerciseType.cardio;
  bool get usesPower => this == ExerciseType.cardio;
  bool get usesCadence => this == ExerciseType.cardio;
  bool get usesHoldType => this == ExerciseType.stretch;
  
  // Icon for UI
  IconData get icon {
    switch (this) {
      case ExerciseType.strength:
        return Icons.fitness_center;
      case ExerciseType.bodyweight:
        return Icons.accessibility_new;
      case ExerciseType.cardio:
        return Icons.directions_run;
      case ExerciseType.hiit:
        return Icons.electric_bolt;
      case ExerciseType.stretch:
        return Icons.self_improvement;
      case ExerciseType.timeOnly:
        return Icons.timer;
    }
  }
  
  // Color for UI
  Color get color {
    switch (this) {
      case ExerciseType.strength:
        return Colors.blue;
      case ExerciseType.bodyweight:
        return Colors.purple;
      case ExerciseType.cardio:
        return Colors.pink;
      case ExerciseType.hiit:
        return Colors.orange;
      case ExerciseType.stretch:
        return Colors.teal;
      case ExerciseType.timeOnly:
        return Colors.grey;
    }
  }
}

/// Exercise model class
/// 
/// Wraps ExercisesTableData for easier use throughout the app
class Exercise {
  final String id;
  final String name;
  final String category;
  final String exerciseType;
  final String description;
  final String instructions;
  final String? equipment;
  final String muscleGroups;
  final String images;
  final String? userNotes;
  final bool isUserCreated;
  final String? userId;
  final int createdAt;
  final int updatedAt;
  final bool isActive;

  const Exercise({
    required this.id,
    required this.name,
    required this.category,
    required this.exerciseType,
    required this.description,
    required this.instructions,
    this.equipment,
    required this.muscleGroups,
    required this.images,
    this.userNotes,
    required this.isUserCreated,
    this.userId,
    required this.createdAt,
    required this.updatedAt,
    required this.isActive,
  });

  /// Create Exercise from ExercisesTableData
  factory Exercise.fromTableData(ExercisesTableData data) {
    return Exercise(
      id: data.id,
      name: data.name,
      category: data.category,
      exerciseType: data.exerciseType,
      description: data.description,
      instructions: data.instructions,
      equipment: data.equipment,
      muscleGroups: data.muscleGroups,
      images: data.images,
      userNotes: data.userNotes,
      isUserCreated: data.isUserCreated,
      userId: data.userId,
      createdAt: data.createdAt,
      updatedAt: data.updatedAt,
      isActive: data.isActive,
    );
  }

  /// Convert to ExercisesTableData
  ExercisesTableData toTableData() {
    return ExercisesTableData(
      id: id,
      name: name,
      category: category,
      exerciseType: exerciseType,
      description: description,
      instructions: instructions,
      equipment: equipment,
      muscleGroups: muscleGroups,
      images: images,
      userNotes: userNotes,
      isUserCreated: isUserCreated,
      userId: userId,
      createdAt: createdAt,
      updatedAt: updatedAt,
      isActive: isActive,
    );
  }

  /// Get exercise category as enum
  ExerciseCategory get categoryEnum {
    return ExerciseCategory.fromString(category);
  }

  /// Get exercise type as enum
  ExerciseType get typeEnum {
    return ExerciseType.fromJson(exerciseType);
  }

  @override
  String toString() {
    return 'Exercise(id: $id, name: $name, category: $category, type: $exerciseType)';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is Exercise && other.id == id;
  }

  @override
  int get hashCode => id.hashCode;
}

/// Exercise library table definition
///
/// Stores both default exercises and user-created exercises
/// Enhanced with exercise type, user ownership, and soft deletion support
class ExercisesTable extends Table {
  /// Unique exercise identifier
  TextColumn get id => text()();

  /// Exercise name
  TextColumn get name => text()();

  /// Exercise category
  TextColumn get category => text()(); // ExerciseCategory enum as string

  /// Exercise type (NEW in v2)
  TextColumn get exerciseType => text().withDefault(const Constant('strength'))(); // ExerciseType enum as string

  /// Exercise description
  TextColumn get description => text()();

  /// Step-by-step instructions (JSON array)
  TextColumn get instructions => text()();

  /// Required equipment (JSON array)
  TextColumn get equipment => text().nullable()();

  /// Target muscle groups (JSON array) - renamed from muscleGroups for consistency
  TextColumn get muscleGroups => text()();

  /// Exercise images (JSON array of local paths)
  TextColumn get images => text()();

  /// User's personal notes about this exercise (renamed from userNotes for consistency)
  TextColumn get userNotes => text().nullable()();

  /// Whether this exercise was created by a user (NEW in v2)
  BoolColumn get isUserCreated => boolean().withDefault(const Constant(false))();

  /// User ID for user-created exercises (NEW in v2)
  TextColumn get userId => text().nullable()();

  /// When this exercise was added to the library (changed to Unix timestamp in v2)
  IntColumn get createdAt => integer()();

  /// When this exercise was last updated (NEW in v2)
  IntColumn get updatedAt => integer().withDefault(const Constant(0))();

  /// Whether this exercise is active (for soft deletion, NEW in v2)
  BoolColumn get isActive => boolean().withDefault(const Constant(true))();

  @override
  Set<Column> get primaryKey => {id};
}
