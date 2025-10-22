import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../services/workout_manager.dart';
import '../services/user_type_detection_service.dart';
import '../../../providers/database_providers.dart';

/// Provider for user type detection results
final userTypeProvider = FutureProvider<UserTypeDetection>((ref) async {
  // Get user's workout history
  final userId = 'default_user'; // TODO: Get from auth provider
  final workoutManager = WorkoutManager(database: ref.read(databaseProvider));
  
  // Get workout history for analysis (last 30 workouts)
  final workouts = await workoutManager.getWorkoutHistory(
    userId,
    limit: 30,
  );

  // Convert to WorkoutWithDetails
  final workoutsWithDetails = <WorkoutWithDetails>[];
  for (final workout in workouts) {
    final details = await workoutManager.getWorkoutWithDetails(workout.id);
    if (details != null) {
      workoutsWithDetails.add(details);
    }
  }

  // Detect user type
  return UserTypeDetectionService.detectUserType(workoutsWithDetails);
});

/// Provider for user type detection with caching
final cachedUserTypeProvider = AsyncNotifierProvider<CachedUserTypeNotifier, UserTypeDetection>(
  CachedUserTypeNotifier.new,
);

/// Notifier for cached user type detection
class CachedUserTypeNotifier extends AsyncNotifier<UserTypeDetection> {
  static const Duration _cacheTimeout = Duration(hours: 1);
  DateTime? _lastUpdate;
  
  @override
  Future<UserTypeDetection> build() async {
    // Return cached result if still valid
    if (_lastUpdate != null && 
        DateTime.now().difference(_lastUpdate!) < _cacheTimeout &&
        state.hasValue) {
      return state.value!;
    }

    // Otherwise, compute fresh result
    final userId = 'default_user'; // TODO: Get from auth provider
    final workoutManager = WorkoutManager(database: ref.read(databaseProvider));
    
    // Get workout history for analysis
    final workouts = await workoutManager.getWorkoutHistory(
      userId,
      limit: 30,
    );

    // Convert to WorkoutWithDetails
    final workoutsWithDetails = <WorkoutWithDetails>[];
    for (final workout in workouts) {
      final details = await workoutManager.getWorkoutWithDetails(workout.id);
      if (details != null) {
        workoutsWithDetails.add(details);
      }
    }

    // Detect user type
    final result = UserTypeDetectionService.detectUserType(workoutsWithDetails);
    
    _lastUpdate = DateTime.now();
    return result;
  }

  /// Force refresh the user type detection
  Future<void> refresh() async {
    _lastUpdate = null;
    state = const AsyncValue.loading();
    state = await AsyncValue.guard(() async {
      final userId = 'default_user'; // TODO: Get from auth provider
      final workoutManager = WorkoutManager(database: ref.read(databaseProvider));
      
      // Get workout history for analysis
      final workouts = await workoutManager.getWorkoutHistory(
        userId,
        limit: 30,
      );

      // Convert to WorkoutWithDetails
      final workoutsWithDetails = <WorkoutWithDetails>[];
      for (final workout in workouts) {
        final details = await workoutManager.getWorkoutWithDetails(workout.id);
        if (details != null) {
          workoutsWithDetails.add(details);
        }
      }

      // Detect user type
      final result = UserTypeDetectionService.detectUserType(workoutsWithDetails);
      
      _lastUpdate = DateTime.now();
      return result;
    });
  }

  /// Invalidate cache when new workout is completed
  void invalidateOnNewWorkout() {
    _lastUpdate = null;
  }
}

/// Provider for user type specific metrics
final userTypeMetricsProvider = Provider<UserTypeMetrics>((ref) {
  final userType = ref.watch(cachedUserTypeProvider);
  return userType.when(
    data: (detection) => UserTypeMetrics.fromDetection(detection),
    loading: () => UserTypeMetrics.loading(),
    error: (_, __) => UserTypeMetrics.error(),
  );
});

/// User type specific metrics for UI display
class UserTypeMetrics {
  final UserType primaryType;
  final UserType? secondaryType;
  final double confidence;
  final String reasoning;
  final Map<String, double> typeScores;
  final bool isLoading;
  final String? error;
  final int totalWorkouts;
  final int daysAnalyzed;

  const UserTypeMetrics({
    required this.primaryType,
    this.secondaryType,
    required this.confidence,
    required this.reasoning,
    required this.typeScores,
    required this.isLoading,
    this.error,
    required this.totalWorkouts,
    required this.daysAnalyzed,
  });

  factory UserTypeMetrics.fromDetection(UserTypeDetection detection) {
    return UserTypeMetrics(
      primaryType: detection.primaryType,
      secondaryType: detection.secondaryType,
      confidence: detection.confidence,
      reasoning: detection.reasoning,
      typeScores: detection.typeScores,
      isLoading: false,
      error: null,
      totalWorkouts: detection.totalWorkouts,
      daysAnalyzed: detection.daysAnalyzed,
    );
  }

  factory UserTypeMetrics.loading() {
    return const UserTypeMetrics(
      primaryType: UserType.unknown,
      secondaryType: null,
      confidence: 0.0,
      reasoning: '',
      typeScores: {},
      isLoading: true,
      totalWorkouts: 0,
      daysAnalyzed: 0,
    );
  }

  factory UserTypeMetrics.error() {
    return const UserTypeMetrics(
      primaryType: UserType.unknown,
      secondaryType: null,
      confidence: 0.0,
      reasoning: 'Unable to determine user type',
      typeScores: {},
      isLoading: false,
      error: 'Failed to analyze workout patterns',
      totalWorkouts: 0,
      daysAnalyzed: 0,
    );
  }

  /// Get display name for primary type
  String get primaryTypeName {
    switch (primaryType) {
      case UserType.strength:
        return 'Strength Athlete';
      case UserType.cardio:
        return 'Cardio Enthusiast';
      case UserType.mixed:
        return 'Balanced Trainer';
      case UserType.beginner:
        return 'Fitness Beginner';
      case UserType.unknown:
        return 'Unknown Type';
    }
  }

  /// Get display name for secondary type
  String? get secondaryTypeName {
    if (secondaryType == null) return null;
    switch (secondaryType!) {
      case UserType.strength:
        return 'Strength';
      case UserType.cardio:
        return 'Cardio';
      case UserType.mixed:
        return 'Mixed';
      case UserType.beginner:
        return 'Beginner';
      case UserType.unknown:
        return 'Unknown';
    }
  }

  /// Get confidence percentage as string
  String get confidencePercentage {
    return '${(confidence * 100).toInt()}%';
  }

  /// Check if user is beginner
  bool get isBeginner => primaryType == UserType.beginner;

  /// Check if user is strength-focused
  bool get isStrengthFocused => primaryType == UserType.strength;

  /// Check if user is cardio-focused
  bool get isCardioFocused => primaryType == UserType.cardio;

  /// Check if user has balanced training
  bool get isBalanced => primaryType == UserType.mixed;

  /// Get color for primary type
  String get primaryTypeColor {
    switch (primaryType) {
      case UserType.strength:
        return '#2196F3'; // Blue
      case UserType.cardio:
        return '#F44336'; // Red
      case UserType.mixed:
        return '#9C27B0'; // Purple
      case UserType.beginner:
        return '#4CAF50'; // Green
      case UserType.unknown:
        return '#9E9E9E'; // Grey
    }
  }

  /// Get icon for primary type
  String get primaryTypeIcon {
    switch (primaryType) {
      case UserType.strength:
        return '💪';
      case UserType.cardio:
        return '🏃';
      case UserType.mixed:
        return '⚖️';
      case UserType.beginner:
        return '🌱';
      case UserType.unknown:
        return '❓';
    }
  }

  /// Get description for primary type
  String get primaryTypeDescription {
    switch (primaryType) {
      case UserType.strength:
        return 'Focuses on building muscle and strength through resistance training';
      case UserType.cardio:
        return 'Prioritizes cardiovascular fitness and endurance activities';
      case UserType.mixed:
        return 'Maintains a balanced approach with both strength and cardio training';
      case UserType.beginner:
        return 'Building foundational fitness habits and learning proper form';
      case UserType.unknown:
        return 'Workout patterns need more data for accurate classification';
    }
  }

  /// Get recommendations based on user type
  List<String> get recommendations {
    switch (primaryType) {
      case UserType.strength:
        return [
          'Track progressive overload with weight increases',
          'Ensure adequate rest between muscle groups',
          'Consider adding cardio for heart health',
          'Focus on compound movements for efficiency',
        ];
      case UserType.cardio:
        return [
          'Add strength training 2x per week for bone density',
          'Track pace and distance improvements',
          'Include interval training for performance',
          'Don\'t neglect mobility and flexibility',
        ];
      case UserType.mixed:
        return [
          'Maintain your balanced training approach',
          'Periodize focus between strength and cardio goals',
          'Track both performance metrics consistently',
          'Consider sport-specific training if competing',
        ];
      case UserType.beginner:
        return [
          'Focus on consistency above all else',
          'Learn proper form before increasing intensity',
          'Start with 2-3 workouts per week',
          'Track how you feel after each workout',
        ];
      case UserType.unknown:
        return [
          'Continue regular workouts for better analysis',
          'Try different types of exercises',
          'Focus on building a consistent routine',
          'More data will help personalize recommendations',
        ];
    }
  }
}
