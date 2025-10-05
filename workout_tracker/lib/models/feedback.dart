import 'package:drift/drift.dart';

/// Feedback types enum
enum FeedbackType {
  bugReport,
  featureRequest,
  general,
  uiUx;

  static FeedbackType fromString(String value) {
    return FeedbackType.values.firstWhere(
      (e) => e.name == value,
      orElse: () => FeedbackType.general,
    );
  }

  String get displayName {
    switch (this) {
      case FeedbackType.bugReport:
        return 'Bug Report';
      case FeedbackType.featureRequest:
        return 'Feature Request';
      case FeedbackType.general:
        return 'General';
      case FeedbackType.uiUx:
        return 'UI/UX';
    }
  }
}

/// Feedback status enum
enum FeedbackStatus {
  pending,
  submitted,
  reviewed;

  static FeedbackStatus fromString(String value) {
    return FeedbackStatus.values.firstWhere(
      (e) => e.name == value,
      orElse: () => FeedbackStatus.pending,
    );
  }

  String get displayName {
    switch (this) {
      case FeedbackStatus.pending:
        return 'Pending';
      case FeedbackStatus.submitted:
        return 'Submitted';
      case FeedbackStatus.reviewed:
        return 'Reviewed';
    }
  }
}

/// Feedback table definition
///
/// Stores user feedback submissions before cloud sync
/// Supports offline-first functionality with queuing
class FeedbackTable extends Table {
  /// Unique feedback identifier
  TextColumn get id => text()();

  /// Foreign key to UsersTable.id
  TextColumn get userId => text()();

  /// Feedback content (max 1000 characters)
  TextColumn get content => text()();

  /// Feedback type
  TextColumn get type => text()(); // FeedbackType enum as string

  /// Screenshot data (Base64 encoded)
  TextColumn get screenshot => text().nullable()();

  /// Current feedback status
  TextColumn get status => text()(); // FeedbackStatus enum as string

  /// Device information (JSON encoded)
  TextColumn get deviceInfo => text()();

  /// App version when feedback was submitted
  TextColumn get appVersion => text()();

  /// When feedback was created locally
  DateTimeColumn get submittedAt => dateTime()();

  /// When feedback was submitted to cloud (null if not synced)
  DateTimeColumn get submittedAtCloud => dateTime().nullable()();

  /// Admin response to feedback
  TextColumn get adminResponse => text().nullable()();

  /// When admin responded
  DateTimeColumn get reviewedAt => dateTime().nullable()();

  /// Remote feedback ID from server
  TextColumn get remoteId => text().nullable()();

  /// Number of retry attempts for cloud submission
  IntColumn get retryCount => integer().withDefault(const Constant(0))();

  /// Whether to retry cloud submission
  BoolColumn get shouldRetry => boolean().withDefault(const Constant(true))();

  /// When this feedback record was created
  DateTimeColumn get createdAt => dateTime()();

  /// When this feedback record was last updated
  DateTimeColumn get updatedAt => dateTime()();

  @override
  Set<Column> get primaryKey => {id};

  @override
  List<Column> get indexes => [
    // Index for user feedback history
    Index([userId]),
    // Index for status filtering (sync queue management)
    Index([status]),
    // Index for cloud sync status
    Index([submittedAtCloud]),
    // Index for retry management
    Index([shouldRetry, retryCount]),
    // Composite index for unsynced feedback
    Index([submittedAtCloud], order: Ordering.asc),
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