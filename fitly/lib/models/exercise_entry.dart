import 'package:drift/drift.dart';

/// Exercise entries table definition
///
/// Links exercises to workout sessions
/// Each entry represents one exercise performed in a workout
class ExerciseEntriesTable extends Table {
  /// Unique entry identifier
  TextColumn get id => text()();

  /// Foreign key to WorkoutsTable.id
  TextColumn get workoutId => text()();

  /// Foreign key to ExercisesTable.id
  TextColumn get exerciseId => text()();

  /// Entry-specific notes
  TextColumn get notes => text().nullable()();

  /// Whether this exercise entry was completed
  BoolColumn get completed => boolean().withDefault(const Constant(false))();

  /// Order of this exercise in the workout
  IntColumn get order => integer()();

  /// Total volume for this exercise (calculated)
  RealColumn get totalVolume => real().withDefault(const Constant(0))();

  /// Total sets completed for this exercise
  IntColumn get totalSets => integer().withDefault(const Constant(0))();

  /// When this entry was created
  DateTimeColumn get createdAt => dateTime()();

  /// When this entry was last updated
  DateTimeColumn get updatedAt => dateTime()();

  @override
  Set<Column> get primaryKey => {id};
}