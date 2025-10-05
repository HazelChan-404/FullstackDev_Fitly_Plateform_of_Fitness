import 'package:drift/drift.dart';

/// Workout status enum
enum WorkoutStatus {
  active,
  completed,
  paused,
  discarded;

  static WorkoutStatus fromString(String value) {
    return WorkoutStatus.values.firstWhere(
      (e) => e.name == value,
      orElse: () => WorkoutStatus.active,
    );
  }

  String get displayName {
    switch (this) {
      case WorkoutStatus.active:
        return 'Active';
      case WorkoutStatus.completed:
        return 'Completed';
      case WorkoutStatus.paused:
        return 'Paused';
      case WorkoutStatus.discarded:
        return 'Discarded';
    }
  }
}

/// Workout sessions table definition
///
/// Stores workout session data with user relationship
/// Each workout contains multiple exercise entries
class WorkoutsTable extends Table {
  /// Unique workout identifier
  TextColumn get id => text()();

  /// Foreign key to UsersTable.id
  TextColumn get userId => text()();

  /// Auto-generated workout name
  TextColumn get name => text()();

  /// Workout start timestamp
  DateTimeColumn get startTime => dateTime()();

  /// Workout end timestamp (null if still active)
  DateTimeColumn get endTime => dateTime().nullable()();

  /// Current workout status
  TextColumn get status => text()(); // WorkoutStatus enum as string

  /// Session notes entered by user
  TextColumn get notes => text().nullable()();

  /// Total volume lifted (calculated, kg or lbs)
  RealColumn get totalVolume => real().withDefault(const Constant(0))();

  /// Total exercises completed
  IntColumn get totalExercises => integer().withDefault(const Constant(0))();

  /// Total sets completed
  IntColumn get totalSets => integer().withDefault(const Constant(0))();

  /// Total workout duration in seconds
  IntColumn get duration => integer().nullable()();

  /// When this workout record was created
  DateTimeColumn get createdAt => dateTime()();

  /// When this workout record was last updated
  DateTimeColumn get updatedAt => dateTime()();

  @override
  Set<Column> get primaryKey => {id};

  @override
  List<Column> get indexes => [
    // Index for user workout history queries
    Index([userId]),
    // Index for date-based queries
    Index([startTime]),
    // Index for status filtering
    Index([status]),
    // Composite index for user's recent workouts
    Index([userId, startTime], order: Ordering.desc),
  ];

  @override
  List<ForeignKey> get foreignKeys => [
    ForeignKey(
      childColumn: userId,
      parentTable: UsersTable,
      parentColumn: id,
      onUpdate: KeyAction.cascade,
      onDelete: KeyAction.cascade,
    ),
  ];
}