import 'package:drift/drift.dart';

/// Workout edit drafts table definition
///
/// Stores unsaved workout edits as JSON blobs
/// Provides crash recovery for in-progress edits
class WorkoutDraftsTable extends Table {
  /// Foreign key to WorkoutsTable.id (also serves as PK)
  TextColumn get workoutId => text()();

  /// Complete draft state as JSON
  /// Includes workout metadata, exercises, and sets
  /// Size cap: warn if > 128KB (something's wrong)
  TextColumn get draftJson => text()();

  /// When this draft was first created
  DateTimeColumn get createdAt => dateTime()();

  /// When this draft was last updated
  DateTimeColumn get updatedAt => dateTime()();

  @override
  Set<Column> get primaryKey => {workoutId};
}
