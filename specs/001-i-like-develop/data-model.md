# Data Model - Cross-Platform Workout Session Tracker

## Overview
This document defines the data entities and relationships for the Workout Tracker App using Drift (SQLite) for local storage.

## Core Entities

### User Entity
```dart
class UsersTable extends Table {
  TextColumn get id => text()(); // Firebase Auth UID
  TextColumn get email => text()();
  TextColumn get name => text()();
  TextColumn get avatar => text().nullable()(); // Local file path
  DateTimeColumn get createdAt => dateTime()();
  DateTimeColumn get lastLogin => dateTime()();

  @override
  Set<Column> get primaryKey => {id};
}
```

### User Preferences Entity
```dart
class UserPreferencesTable extends Table {
  TextColumn get userId => text()(); // Foreign key to UsersTable
  TextColumn get units => text()(); // 'metric' | 'imperial'
  IntColumn get defaultRestTime => integer()(); // Default rest time in seconds

  @override
  Set<Column> get primaryKey => {userId};

  @override
  List<ForeignKey> get foreignKeys => [
    ForeignKey(childColumn: userId, parentTable: UsersTable, parentColumn: id)
  ];
}
```

### Exercise Entity
```dart
class ExercisesTable extends Table {
  TextColumn get id => text()();
  TextColumn get name => text()();
  TextColumn get category => text()(); // ExerciseCategory enum
  TextColumn get description => text()();
  TextColumn get instructions => text()(); // JSON array of instructions
  TextColumn get equipment => text().nullable()(); // JSON array of equipment
  TextColumn get muscleGroups => text()(); // JSON array of muscle groups
  TextColumn get images => text()(); // JSON array of local image paths
  TextColumn get userNotes => text().nullable()(); // User's personal notes
  DateTimeColumn get createdAt => dateTime()();

  @override
  Set<Column> get primaryKey => {id};
}
```

### Workout Session Entity
```dart
class WorkoutsTable extends Table {
  TextColumn get id => text()();
  TextColumn get userId => text()(); // Foreign key to UsersTable
  TextColumn get name => text()(); // Auto-generated workout name
  DateTimeColumn get startTime => dateTime()();
  DateTimeColumn get endTime => dateTime().nullable()();
  TextColumn get status => text()(); // WorkoutStatus enum
  TextColumn get notes => text().nullable()(); // Session notes
  DateTimeColumn get createdAt => dateTime()();
  DateTimeColumn get updatedAt => dateTime()();

  @override
  Set<Column> get primaryKey => {id};

  @override
  List<ForeignKey> get foreignKeys => [
    ForeignKey(childColumn: userId, parentTable: UsersTable, parentColumn: id)
  ];
}
```

### Exercise Entry Entity
```dart
class ExerciseEntriesTable extends Table {
  TextColumn get id => text()();
  TextColumn get workoutId => text()(); // Foreign key to WorkoutsTable
  TextColumn get exerciseId => text()(); // Foreign key to ExercisesTable
  TextColumn get notes => text().nullable()(); // Entry-specific notes
  BoolColumn get completed => boolean()();

  @override
  Set<Column> get primaryKey => {id};

  @override
  List<ForeignKey> => [
    ForeignKey(childColumn: workoutId, parentTable: WorkoutsTable, parentColumn: id),
    ForeignKey(childColumn: exerciseId, parentTable: ExercisesTable, parentColumn: id)
  ];
}
```

### Workout Set Entity
```dart
class WorkoutSetsTable extends Table {
  TextColumn get id => text()();
  TextColumn get exerciseEntryId => text()(); // Foreign key to ExerciseEntriesTable
  TextColumn get type => text()(); // SetType enum
  RealColumn get weight => real().nullable()(); // For strength exercises
  IntColumn get reps => integer().nullable()(); // For strength/bodyweight
  IntColumn get duration => integer().nullable()(); // For cardio/time-based
  RealColumn get distance => real().nullable()(); // For cardio
  IntColumn get workTime => integer().nullable()(); // For time-based
  IntColumn get restTime => integer().nullable()(); // For time-based
  RealColumn get perceivedExertion => real().nullable()(); // RPE 1-10
  BoolColumn get completed => boolean()();
  DateTimeColumn get timestamp => dateTime()();

  @override
  Set<Column> get primaryKey => {id};

  @override
  List<ForeignKey> => [
    ForeignKey(childColumn: exerciseEntryId, parentTable: ExerciseEntriesTable, parentColumn: id)
  ];
}
```

### Feedback Entity
```dart
class FeedbackTable extends Table {
  TextColumn get id => text()();
  TextColumn get userId => text()(); // Foreign key to UsersTable
  TextColumn get content => text()(); // Max 1000 chars
  TextColumn get type => text()(); // FeedbackType enum
  TextColumn get screenshot => text().nullable()(); // Base64 encoded
  TextColumn get status => text()(); // FeedbackStatus enum
  TextColumn get deviceInfo => text()(); // JSON DeviceInfo
  TextColumn get appVersion => text()();
  DateTimeColumn get submittedAt => dateTime()();
  DateTimeColumn get submittedAtCloud => dateTime().nullable()();

  @override
  Set<Column> get primaryKey => {id};

  @override
  List<ForeignKey> => [
    ForeignKey(childColumn: userId, parentTable: UsersTable, parentColumn: id)
  ];
}
```

## Enums

### ExerciseCategory
```dart
enum ExerciseCategory {
  strength,
  cardio,
  bodyweight,
  flexibility,
  timeBased;
}
```

### WorkoutStatus
```dart
enum WorkoutStatus {
  active,
  completed,
  paused,
  discarded;
}
```

### SetType
```dart
enum SetType {
  strength,
  cardio,
  bodyweight,
  flexibility,
  timeBased;
}
```

### FeedbackType
```dart
enum FeedbackType {
  bugReport,
  featureRequest,
  general,
  uiUx;
}
```

### FeedbackStatus
```dart
enum FeedbackStatus {
  pending,
  submitted,
  reviewed;
}
```

## Data Relationships

### User-Centric Relationships
- One User has one UserPreferences
- One User has many Workouts
- One User has many Feedback entries

### Workout Relationships
- One Workout has many ExerciseEntries
- One ExerciseEntry has many WorkoutSets
- One ExerciseEntry references one Exercise

### Exercise Relationships
- One Exercise can be used in many ExerciseEntries
- Exercises are shared among all users (library approach)

## Data Validation Rules

### User Validation
- Email must be valid format
- Name must not be empty
- Avatar path must be valid local file path if provided

### Exercise Validation
- Name must not be empty
- Category must be valid ExerciseCategory
- Instructions must be valid JSON array
- Muscle groups must not be empty

### Workout Validation
- Name must be auto-generated and unique per day
- Start time must be before end time
- Status must be valid WorkoutStatus

### Feedback Validation
- Content must not exceed 1000 characters
- Type must be valid FeedbackType
- Device info must be valid JSON

## Indexing Strategy

### Primary Keys
All tables have appropriate primary keys for efficient lookups.

### Foreign Key Indexes
- WorkoutsTable.userId (for user workout history)
- ExerciseEntriesTable.workoutId (for workout exercise list)
- ExerciseEntriesTable.exerciseId (for exercise usage tracking)
- FeedbackTable.userId (for user feedback history)

### Query Optimization Indexes
- WorkoutsTable.startTime (for date-based queries)
- WorkoutsTable.status (for active workout lookup)
- ExercisesTable.category (for exercise browsing)
- FeedbackTable.submittedAt (for feedback syncing)

## Migration Strategy

### Version Control
- All schema changes require migration scripts
- Migrations are numbered sequentially
- Each migration includes up() and down() methods

### Data Migration Examples
- Adding new exercise categories
- Adding new set metrics (RPE field)
- Adding user preference fields
- Modifying feedback limits

## Performance Considerations

### Query Optimization
- Use prepared statements for frequent queries
- Implement pagination for large exercise lists
- Cache frequently accessed exercises in memory

### Data Loading Strategies
- Lazy load exercise instructions
- Progressive loading of workout history
- Batch operations for bulk data operations

## Security Considerations

### Data Isolation
- All user data is separated by userId
- Queries must include userId filtering
- No cross-user data access

### Data Integrity
- Foreign key constraints ensure data consistency
- Validation rules prevent invalid data entry
- Auto-save prevents data loss during crashes

## Storage Optimization

### Local File Storage
- Exercise images stored in app documents directory
- User avatars stored with user-specific paths
- Backup/export functionality for user data

### Database Optimization
- Regular vacuum operations for SQLite
- Efficient data types for minimal storage
- Index optimization for query performance