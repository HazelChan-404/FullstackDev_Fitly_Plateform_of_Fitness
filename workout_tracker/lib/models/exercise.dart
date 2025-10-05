import 'package:drift/drift.dart';

/// Exercise categories enum
enum ExerciseCategory {
  strength,
  cardio,
  bodyweight,
  flexibility,
  timeBased;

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
      case ExerciseCategory.timeBased:
        return 'Time Based';
    }
  }
}

/// Exercise library table definition
///
/// Stores master exercise data shared across all users
/// Exercises are pre-populated and can be enhanced with user notes
class ExercisesTable extends Table {
  /// Unique exercise identifier
  TextColumn get id => text()();

  /// Exercise name
  TextColumn get name => text()();

  /// Exercise category
  TextColumn get category => text()(); // ExerciseCategory enum as string

  /// Exercise description
  TextColumn get description => text()();

  /// Step-by-step instructions (JSON array)
  TextColumn get instructions => text()();

  /// Required equipment (JSON array)
  TextColumn get equipment => text().nullable()();

  /// Target muscle groups (JSON array)
  TextColumn get muscleGroups => text()();

  /// Exercise images (JSON array of local paths)
  TextColumn get images => text()();

  /// User's personal notes about this exercise
  TextColumn get userNotes => text().nullable()();

  /// When this exercise was added to the library
  DateTimeColumn get createdAt => dateTime()();

  @override
  Set<Column> get primaryKey => {id};

  @override
  List<Column> get indexes => [
    // Index for category filtering
    Index([category]),
    // Index for name search
    Index([name]),
    // Index for muscle group searches (will be used with LIKE queries)
    Index([muscleGroups]),
    // Index for equipment filtering
    Index([equipment]),
  ];
}