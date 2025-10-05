# Technical Architecture Design - Workout Tracker App

## Overview
Cross-platform mobile workout tracking application with offline-first architecture, minimal backend footprint, and low operational costs.

## Architecture Principles
- **Offline-First**: Core functionality works without network connectivity
- **Local-First**: Data stored primarily on device with optional cloud sync
- **Cost-Effective**: Minimal serverless backend components
- **Cross-Platform**: Single codebase for iOS and Android
- **Scalable**: Event-driven architecture for future growth

## High-Level Architecture

```
┌─────────────────────────────────────────────────────────────┐
│                    Mobile App Layer                        │
├─────────────────────────────────────────────────────────────┤
│  Flutter with Riverpod                                     │
│  ┌─────────────┬─────────────┬─────────────┬─────────────┐  │
│  │ Firebase    │   Workout   │   Exercise  │   Feedback  │  │
│  │   Auth      │  Manager    │   Library   │   System    │  │
│  └─────────────┴─────────────┴─────────────┴─────────────┘  │
├─────────────────────────────────────────────────────────────┤
│                  Data Layer                                │
├─────────────────────────────────────────────────────────────┤
│  ┌─────────────┬─────────────┬─────────────┬─────────────┐  │
│  │   Drift     │   User      │  Exercise   │   Feedback  │  │
│  │ (SQLite)    │  Isolation  │   Data      │   Queue     │  │
│  │             │             │             │             │  │
│  └─────────────┴─────────────┴─────────────┴─────────────┘  │
├─────────────────────────────────────────────────────────────┤
│                External Services                           │
├─────────────────────────────────────────────────────────────┤
│  ┌─────────────┬─────────────┬─────────────┬─────────────┐  │
│  │ Firebase    │   AWS       │  Email      │  App Stores │  │
│  │   Auth      │ Lambda/FastAPI │ Service  │             │  │
│  └─────────────┴─────────────┴─────────────┴─────────────┘  │
└─────────────────────────────────────────────────────────────┘
```

## Technology Stack

### Frontend (Mobile App)
**Flutter (Primary Choice)**
- Dart programming language
- Riverpod for state management
- Drift (SQLite) for local database storage
- Image Picker package for screenshots
- Go Router for navigation
- Flutter Material Design for UI
- Firebase Authentication for Google OAuth

### Backend (Serverless)
**AWS Stack with FastAPI**
- AWS Lambda + FastAPI containers for business logic
- Amazon API Gateway for HTTP endpoints
- Amazon S3 for feedback attachments storage
- Amazon SES for email notifications
- AWS CloudWatch for monitoring and logging
- AWS RDS/Aurora Serverless for minimal data needs

**Authentication Services**
- Firebase Authentication for Google OAuth
- Firebase SDK for user session management
- Offline token caching and refresh

### Data Storage
**Mobile Local Storage (Primary)**
- Drift (SQLite) for structured data with relationships
- File system for exercise images/guides and avatars
- All data models designed for local device storage
- Complex queries and migrations handled by Drift

**Backend Storage (Minimal)**
- AWS S3 for feedback attachments
- AWS RDS/Aurora Serverless for minimal backend data only
- Firebase Auth for user authentication data

## Data Models

### User Model
```dart
class User {
  final String id;           // Google OAuth unique identifier
  final String email;        // User email from Google
  final String name;         // User display name
  final String? avatar;      // Profile picture stored locally (file path)
  final DateTime createdAt;  // Account creation date
  final DateTime lastLogin;  // Last login timestamp
  final UserPreferences preferences;

  User({
    required this.id,
    required this.email,
    required this.name,
    this.avatar,
    required this.createdAt,
    required this.lastLogin,
    required this.preferences,
  });
}

class UserPreferences {
  final String units;        // 'metric' | 'imperial'
  final int defaultRestTime; // Default rest time in seconds

  UserPreferences({
    required this.units,
    required this.defaultRestTime,
  });
}
```

### Exercise Model
```dart
class Exercise {
  final String id;              // Unique exercise identifier
  final String name;            // Exercise name
  final ExerciseCategory category;
  final String description;     // Exercise instructions
  final List<String> instructions; // Step-by-step guide
  final List<String>? equipment;    // Required equipment
  final List<String> muscleGroups;  // Target muscle groups
  final List<String> images;    // Exercise guide images (local paths)
  final String? userNotes;      // User's personal notes
  final DateTime createdAt;

  Exercise({
    required this.id,
    required this.name,
    required this.category,
    required this.description,
    required this.instructions,
    this.equipment,
    required this.muscleGroups,
    required this.images,
    this.userNotes,
    required this.createdAt,
  });
}

enum ExerciseCategory {
  strength,
  cardio,
  bodyweight,
  flexibility,
  timeBased;
}
```

### Workout Session Model
```dart
class WorkoutSession {
  final String id;              // Unique session identifier
  final String userId;          // User who owns the session
  final String name;            // Auto-generated non-duplicating workout name
  final DateTime startTime;     // Session start time
  final DateTime? endTime;      // Session end time
  final WorkoutStatus status;
  final List<ExerciseEntry> exercises;
  final String? notes;          // Session notes
  final WorkoutStats stats;     // Calculated workout statistics
  final DateTime createdAt;
  final DateTime updatedAt;

  WorkoutSession({
    required this.id,
    required this.userId,
    required this.name,
    required this.startTime,
    this.endTime,
    required this.status,
    required this.exercises,
    this.notes,
    required this.stats,
    required this.createdAt,
    required this.updatedAt,
  });
}

class ExerciseEntry {
  final String id;              // Entry identifier
  final String exerciseId;      // Reference to exercise
  final Exercise exercise;      // Exercise details
  final List<WorkoutSet> sets;  // Sets performed
  final String? notes;          // Entry-specific notes
  final bool completed;
  final ExerciseEntryStats stats; // Entry-level statistics

  ExerciseEntry({
    required this.id,
    required this.exerciseId,
    required this.exercise,
    required this.sets,
    this.notes,
    required this.completed,
    required this.stats,
  });
}

class WorkoutSet {
  final String id;
  final SetType type;
  // Strength exercises
  final double? weight;         // Weight in lbs/kg
  final int? reps;              // Number of repetitions
  // Cardio exercises
  final int? duration;          // Duration in seconds
  final double? distance;       // Distance in km/miles
  // Time-based exercises
  final int? workTime;          // Work duration
  final int? restTime;          // Rest duration
  // Common metrics
  final bool completed;
  final DateTime timestamp;
  final double? perceivedExertion; // RPE scale 1-10

  WorkoutSet({
    required this.id,
    required this.type,
    this.weight,
    this.reps,
    this.duration,
    this.distance,
    this.workTime,
    this.restTime,
    required this.completed,
    required this.timestamp,
    this.perceivedExertion,
  });
}

enum WorkoutStatus {
  active,
  completed,
  paused,
  discarded;
}

enum SetType {
  strength,
  cardio,
  bodyweight,
  flexibility,
  timeBased;
}

// Workout Statistics - Calculated automatically
class WorkoutStats {
  final int totalExercises;
  final int totalSets;
  final Duration totalDuration;
  final double totalVolume;      // For strength: weight × reps
  final double totalDistance;    // For cardio
  final Map<ExerciseCategory, int> exerciseBreakdown;
  final List<MuscleGroupWork> muscleGroupWork;
  final double averageIntensity; // Based on weight, volume, RPE

  WorkoutStats({
    required this.totalExercises,
    required this.totalSets,
    required this.totalDuration,
    required this.totalVolume,
    required this.totalDistance,
    required this.exerciseBreakdown,
    required this.muscleGroupWork,
    required this.averageIntensity,
  });
}

class ExerciseEntryStats {
  final int totalSets;
  final int completedSets;
  final double totalWeight;     // Total weight lifted
  final double totalVolume;     // Weight × reps
  final Duration totalDuration;
  final double bestSet;         // Best performance metric
  final double averageIntensity;

  ExerciseEntryStats({
    required this.totalSets,
    required this.completedSets,
    required this.totalWeight,
    required this.totalVolume,
    required this.totalDuration,
    required this.bestSet,
    required this.averageIntensity,
  });
}

class MuscleGroupWork {
  final String muscleGroup;
  final int totalSets;
  final double totalVolume;
  final Duration totalDuration;

  MuscleGroupWork({
    required this.muscleGroup,
    required this.totalSets,
    required this.totalVolume,
    required this.totalDuration,
  });
}
```

### Feedback Model
```dart
class Feedback {
  final String id;              // Unique feedback identifier
  final String userId;          // User who submitted
  final String content;         // Feedback content (max 1000 chars)
  final FeedbackType type;      // Bug report, feature request, etc.
  final String? screenshot;     // Base64 encoded screenshot
  final FeedbackStatus status;
  final DeviceInfo deviceInfo;  // Auto-populated
  final String appVersion;      // Auto-populated
  final DateTime submittedAt;
  final DateTime? submittedAtCloud; // When actually sent to backend

  Feedback({
    required this.id,
    required this.userId,
    required this.content,
    required this.type,
    this.screenshot,
    required this.status,
    required this.deviceInfo,
    required this.appVersion,
    required this.submittedAt,
    this.submittedAtCloud,
  });
}

enum FeedbackType {
  bugReport,
  featureRequest,
  general,
  uiUx;
}

enum FeedbackStatus {
  pending,
  submitted,
  reviewed;
}

class DeviceInfo {
  final String deviceModel;
  final String operatingSystem;
  final String osVersion;
  final String appVersion;
  final DateTime timestamp;

  DeviceInfo({
    required this.deviceModel,
    required this.operatingSystem,
    required this.osVersion,
    required this.appVersion,
    required this.timestamp,
  });
}
```

## System Components

### Authentication Service
```dart
class AuthService {
  final FirebaseAuth _firebaseAuth;

  // Firebase Google OAuth flow
  Future<User> signInWithGoogle() async {
    final GoogleSignInAccount? googleUser = await GoogleSignIn().signIn();
    final GoogleSignInAuthentication googleAuth = await googleUser!.authentication;
    final credential = GoogleAuthProvider.credential(
      accessToken: googleAuth.accessToken,
      idToken: googleAuth.idToken,
    );
    final userCredential = await _firebaseAuth.signInWithCredential(credential);
    return _mapFirebaseUser(userCredential.user!);
  }

  // Firebase token management (handled automatically by SDK)
  Stream<User?> get authStateChanges => _firebaseAuth.authStateChanges();

  // User session restoration
  Future<User?> restoreSession() async {
    final currentUser = _firebaseAuth.currentUser;
    return currentUser != null ? _mapFirebaseUser(currentUser) : null;
  }

  // Logout and cleanup
  Future<void> signOut() async {
    await _firebaseAuth.signOut();
    await GoogleSignIn().signOut();
  }

  // Avatar management
  Future<String?> saveLocalAvatar(String imageData);
  Future<String?> getLocalAvatarPath();
}
```

### Workout Manager
```dart
class WorkoutManager {
  final WorkoutDatabase _database;

  // Active session management
  Future<WorkoutSession> createWorkout({String? name}) async {
    final workout = WorkoutSession(
      id: const Uuid().v4(),
      userId: currentUserId,
      name: name ?? WorkoutNameGenerator.generateWorkoutName(DateTime.now(), []),
      startTime: DateTime.now(),
      status: WorkoutStatus.active,
      exercises: [],
      stats: WorkoutStats.empty(),
      createdAt: DateTime.now(),
      updatedAt: DateTime.now(),
    );
    await _database.into(_database.workouts).insert(workout);
    return workout;
  }

  Future<void> pauseWorkout();
  Future<void> resumeWorkout();
  Future<void> completeWorkout();
  Future<void> discardWorkout();

  // Exercise management in workout
  Future<ExerciseEntry> addExercise(String exerciseId) async {
    // Drift database operations
  }

  Future<void> updateExerciseEntry(String entryId, Map<String, dynamic> data);
  Future<void> removeExercise(String entryId);

  // Auto-save functionality
  Future<void> autoSaveWorkout();

  // Crash recovery
  Future<WorkoutSession?> recoverUnfinishedWorkout() async {
    return await (_database.select(_database.workouts)
          ..where((w) => w.status.equalsValue(WorkoutStatus.active)))
        .getSingleOrNull();
  }

  // Statistics calculation
  WorkoutStats calculateWorkoutStats(WorkoutSession session);
  ExerciseEntryStats calculateExerciseEntryStats(ExerciseEntry entry);
}
```

### Exercise Library
```dart
class ExerciseLibrary {
  final WorkoutDatabase _database;

  // Exercise data management with Drift
  Future<List<Exercise>> getExercises({ExerciseCategory? category}) async {
    final query = _database.select(_database.exercises);
    if (category != null) {
      query.where((e) => e.category.equalsValue(category));
    }
    return await query.get();
  }

  Future<Exercise> getExercise(String id) async {
    return await (_database.select(_database.exercises)
          ..where((e) => e.id.equals(id)))
        .getSingle();
  }

  Future<List<Exercise>> searchExercises(String query) async {
    return await (_database.select(_database.exercises)
          ..where((e) => e.name.contains(query) | e.description.contains(query)))
        .get();
  }

  // User notes management
  Future<void> updateExerciseNotes(String exerciseId, String notes) async {
    await (_database.update(_database.exercises)..where((e) => e.id.equals(exerciseId)))
        .write(ExercisesCompanion(userNotes: Value(notes)));
  }

  Future<List<Exercise>> getExercisesWithNotes();

  // Predefined exercises seed data
  Future<void> loadSeedData();

  // Exercise recommendations
  Future<List<Exercise>> getRecommendedExercises();
}
```

### Feedback System
```dart
class FeedbackService {
  final WorkoutDatabase _database;

  // Rate limiting with Drift
  Future<bool> canSubmitFeedback() async {
    final today = DateTime.now();
    final todayFeedbacks = await (_database.select(_database.feedback)
          ..where((f) => f.userId.equals(currentUserId) &
              f.submittedAt.isBetweenValues(
                  DateTime(today.year, today.month, today.day),
                  DateTime(today.year, today.month, today.day, 23, 59, 59))))
        .get();
    return todayFeedbacks.length < 10;
  }

  Future<int> getRemainingFeedbackCount() async {
    // Query feedback count for today
  }

  // Feedback submission with Drift
  Future<String> submitFeedback(Feedback feedback) async {
    await _database.into(_database.feedback).insert(feedback);
    return feedback.id;
  }

  // Offline queue management
  Future<void> queueFeedback(Feedback feedback) async {
    // Mark as pending in Drift database
  }

  Future<void> syncPendingFeedback() async {
    // Query pending feedback and upload to AWS
  }

  // Screenshot handling
  Future<String?> captureScreenshot();
  Future<String> compressScreenshot(String imageData);

  // Device info auto-collection
  Future<DeviceInfo> getDeviceInfo();
}
```

### Workout Name Generator
```dart
class WorkoutNameGenerator {
  static String generateWorkoutName(DateTime startTime, List<ExerciseEntry> exercises) {
    final dateStr = DateFormat('MMM dd, yyyy').format(startTime);
    final timeStr = DateFormat('HH:mm').format(startTime);
    final primaryCategory = _getPrimaryCategory(exercises);
    final workoutNum = _getWorkoutNumberForDay(startTime);

    return '$primaryCategory Workout $workoutNum - $dateStr';
  }

  static ExerciseCategory _getPrimaryCategory(List<ExerciseEntry> exercises) {
    // Logic to determine primary category based on exercise distribution
    final categoryCounts = <ExerciseCategory, int>{};
    for (final entry in exercises) {
      final category = entry.exercise.category;
      categoryCounts[category] = (categoryCounts[category] ?? 0) + 1;
    }

    return categoryCounts.entries.reduce((a, b) => a.value > b.value ? a : b).key;
  }

  static int _getWorkoutNumberForDay(DateTime date) {
    // Logic to get workout number for this day
    return 1; // Placeholder - implement with actual workout counting logic
  }
}
```

## Offline-First Architecture

### Data Synchronization Strategy
1. **Write-Behind Caching**: All writes go to local storage first
2. **Eventual Consistency**: Background sync when network available
3. **Conflict Resolution**: Last-write-wins for user preferences
4. **Queue Management**: Feedback and analytics queued for later submission

### Local Storage Structure
```
/user-{userId}/
  ├── profile.json          # User data and preferences
  ├── avatar.jpg            # Local profile picture
  ├── workouts/
  │   ├── active.json       # Current active workout
  │   ├── {workoutId}.json  # Completed workouts
  │   └── index.json        # Workout metadata index
  ├── exercises/
  │   ├── library.json      # Exercise library with user notes
  │   └── custom/           # User-created exercises
  ├── feedback/
  │   ├── pending/          # Queued feedback
  │   └── submitted/        # Submission history
  ├── stats/
  │   ├── weekly.json       # Weekly statistics
  │   ├── monthly.json      # Monthly statistics
  │   └── personal_records.json
  └── config/
      ├── last-sync.json    # Sync status
      └── app-state.json    # App state and settings
```

### Data Model Storage Strategy
All data models are designed for local device storage:
- **Primary Storage**: Drift (SQLite) database for structured data with relationships
- **File Storage**: Local file system for images, avatars, and large objects
- **Cache Storage**: Simple in-memory caching for frequently accessed data
- **Sync Queue**: Drift database tables for pending uploads and feedback

### Drift Database Schema
```dart
@DriftDatabase(tables: [
  UsersTable,
  ExercisesTable,
  WorkoutsTable,
  ExerciseEntriesTable,
  WorkoutSetsTable,
  FeedbackTable,
  UserPreferencesTable,
])
class WorkoutDatabase extends _$WorkoutDatabase {
  WorkoutDatabase() : super(_openConnection());
}
```

## Security Considerations

### Authentication Security
- Firebase Authentication with Google OAuth 2.0
- Firebase SDK token refresh mechanism
- Local token encryption and secure storage
- Session timeout handling with Firebase Auth
- Firebase Auth state persistence

### Data Security
- User data isolation in local storage
- Sensitive data encryption at rest
- No sensitive data in app logs
- Secure screenshot handling

### API Security
- Input validation and sanitization
- Rate limiting per user
- CORS configuration
- API key management

## Performance Optimization

### Mobile App Performance
- Drift database query optimization with proper indexing
- Lazy loading of exercise data with pagination
- Image optimization and caching
- Efficient Riverpod state management
- Memory management for large datasets
- Drift migrations for seamless schema updates

### Backend Performance
- Lambda function optimization
- Database connection pooling
- CDN for static assets
- Caching strategies

## Cost Optimization

### Infrastructure Costs
- Serverless architecture (pay-per-use)
- Minimal database requirements
- Efficient Lambda function sizing
- S3 lifecycle policies

### Development Costs
- Cross-platform code reuse
- Open-source dependencies
- Automated testing and deployment
- Cloud-free development environment

## Monitoring and Analytics

### Application Monitoring
- Crash reporting
- Performance metrics
- User behavior analytics
- Backend health monitoring

### Business Metrics
- User acquisition and retention
- Feature usage statistics
- Feedback volume and types
- App store performance

## Deployment Architecture

### Mobile App Deployment
- App Store Connect (iOS)
- Google Play Console (Android)
- GitHub Actions CI/CD pipeline
- Automated testing integration
- Flutter build automation

### Backend Deployment
- AWS SAM / Serverless Framework with FastAPI containers
- Infrastructure as Code (IaC) with AWS CDK
- Environment management (dev/staging/prod)
- Docker containerization for FastAPI services
- API Gateway with Lambda function integration
- Automated backup and recovery

## Scalability Considerations

### Horizontal Scaling
- Stateless Lambda functions
- Auto-scaling API Gateway
- Distributed storage (S3)
- Content delivery network

### Data Scaling
- Partitioning by user ID
- Efficient indexing strategies
- Data archival policies
- Query optimization

## Risk Mitigation

### Technical Risks
- Platform fragmentation handling
- Dependency management
- API deprecation monitoring
- Backup and disaster recovery

### Business Risks
- Vendor lock-in avoidance
- Cost overruns monitoring
- Performance degradation prevention
- User data protection compliance

This architecture provides a solid foundation for the workout tracker app while maintaining the principles of offline-first functionality, low operational costs, and high scalability.