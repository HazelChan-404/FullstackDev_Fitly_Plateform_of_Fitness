import 'package:drift/drift.dart';

/// User preferences table definition
///
/// Stores user-specific settings and preferences
/// One-to-one relationship with UsersTable
class UserPreferencesTable extends Table {
  /// Foreign key to UsersTable.id
  TextColumn get userId => text()();

  /// Measurement units system
  TextColumn get units => text()(); // 'metric' | 'imperial'

  /// Default rest time between sets (seconds)
  IntColumn get defaultRestTime => integer()();

  /// Whether to show exercise instructions
  BoolColumn get showInstructions => boolean().withDefault(const Constant(true))();

  /// Whether to play rest timer sounds
  BoolColumn get playTimerSounds => boolean().withDefault(const Constant(true))();

  /// Auto-save workout interval (seconds)
  IntColumn get autoSaveInterval => integer().withDefault(const Constant(30))();

  /// Theme preference
  TextColumn get theme => text().withDefault(const Constant('system'))(); // 'light' | 'dark' | 'system'

  /// Notification preferences (JSON encoded)
  TextColumn get notifications => text().withDefault(const Constant('{}'))();

  @override
  Set<Column> get primaryKey => {userId};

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