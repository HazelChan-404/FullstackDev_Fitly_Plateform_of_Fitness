import 'package:drift/drift.dart';

/// User entity table definition
///
/// Stores user account information linked to Firebase Authentication
/// Each user has a one-to-one relationship with UserPreferences
class UsersTable extends Table {
  /// Firebase Auth UID - primary key
  TextColumn get id => text()();

  /// User's email address from Firebase Auth
  TextColumn get email => text()();

  /// User's display name
  TextColumn get name => text()();

  /// Local file path for user avatar (optional)
  TextColumn get avatar => text().nullable()();

  /// Account creation timestamp
  DateTimeColumn get createdAt => dateTime()();

  /// Last login timestamp
  DateTimeColumn get lastLogin => dateTime()();

  @override
  Set<Column> get primaryKey => {id};

  @override
  List<Column> get indexes => [
    // Index for email lookups (unique constraint enforced by Firebase)
    Index([email], unique: true),
    // Index for login history queries
    Index([lastLogin]),
  ];
}