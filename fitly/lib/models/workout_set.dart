import 'package:drift/drift.dart';

/// Set types enum
enum SetType {
  strength,
  cardio,
  bodyweight,
  flexibility,
  timeBased;

  static SetType fromString(String value) {
    return SetType.values.firstWhere(
      (e) => e.name == value,
      orElse: () => SetType.strength,
    );
  }

  String get displayName {
    switch (this) {
      case SetType.strength:
        return 'Strength';
      case SetType.cardio:
        return 'Cardio';
      case SetType.bodyweight:
        return 'Bodyweight';
      case SetType.flexibility:
        return 'Flexibility';
      case SetType.timeBased:
        return 'Time Based';
    }
  }
}

/// Workout sets table definition
///
/// Stores individual set data for exercise entries
/// Each set represents one completion of an exercise
class WorkoutSetsTable extends Table {
  /// Unique set identifier
  TextColumn get id => text()();

  /// Foreign key to ExerciseEntriesTable.id
  TextColumn get exerciseEntryId => text()();

  /// Set type based on exercise category
  TextColumn get type => text()(); // SetType enum as string

  /// Weight lifted (kg or lbs, for strength exercises)
  RealColumn get weight => real().nullable()();

  /// Number of repetitions (for strength/bodyweight exercises)
  IntColumn get reps => integer().nullable()();

  /// Duration in seconds (for cardio/time-based exercises)
  IntColumn get duration => integer().nullable()();

  /// Distance covered (for cardio exercises, km or miles)
  RealColumn get distance => real().nullable()();

  /// Work time in seconds (for interval training)
  IntColumn get workTime => integer().nullable()();

  /// Rest time in seconds (for interval training)
  IntColumn get restTime => integer().nullable()();

  /// Perceived exertion rating (1-10 scale)
  RealColumn get perceivedExertion => real().nullable()();

  /// Whether this set was completed successfully
  BoolColumn get completed => boolean().withDefault(const Constant(false))();

  /// Set order within the exercise entry
  IntColumn get order => integer()();

  /// When this set was performed
  DateTimeColumn get timestamp => dateTime()();

  /// Additional notes about this specific set
  TextColumn get notes => text().nullable()();

  /// When this set record was created
  DateTimeColumn get createdAt => dateTime()();

  /// When this set record was last updated
  DateTimeColumn get updatedAt => dateTime()();

  // ===== NEW FIELDS (v6 schema) =====
  // Added for 012-measurement-metric-registry feature

  /// Cardio-specific: Distance in base unit (meters internally, displayed as km/mi)
  RealColumn get distanceMeters => real().nullable()();

  /// Cardio-specific: Heart rate in BPM (valid range: 40-220)
  IntColumn get heartRate => integer().nullable()();

  /// Cardio-specific: Power output in watts
  RealColumn get powerWatts => real().nullable()();

  /// Cardio-specific: Cadence in RPM (cycling) or SPM (running/rowing)
  IntColumn get cadence => integer().nullable()();

  /// HIIT-specific: Work interval duration in seconds
  IntColumn get workSec => integer().nullable()();

  /// HIIT-specific: Rest interval duration in seconds
  IntColumn get restSec => integer().nullable()();

  /// HIIT-specific: Number of rounds/repetitions
  IntColumn get rounds => integer().nullable()();

  /// Stretch-specific: Hold type ('static' or 'dynamic')
  TextColumn get holdType => text().nullable()();

  @override
  Set<Column> get primaryKey => {id};
}
