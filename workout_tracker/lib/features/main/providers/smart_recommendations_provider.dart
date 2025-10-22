import 'dart:convert';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:workout_tracker/providers/database_providers.dart';
import 'package:workout_tracker/models/workout.dart';
import '../models/smart_recommendation_data.dart';
import './workout_streak_provider.dart';

/// Provider for smart workout recommendations
/// Analyzes workout patterns and provides personalized suggestions
final smartRecommendationsProvider = FutureProvider<SmartRecommendationData>((ref) async {
  final database = ref.watch(databaseProvider);
  final userId = ref.watch(currentUserIdProvider);

  if (userId == null) {
    return const SmartRecommendationData(recommendations: []);
  }

  // Get workout data for analysis
  final allWorkouts = await database.workoutDao.getUserWorkouts(userId);
  final completedWorkouts = allWorkouts
      .where((w) => w.status == WorkoutStatus.completed.name)
      .toList()
    ..sort((a, b) => a.startTime.compareTo(b.startTime));

  if (completedWorkouts.isEmpty) {
    return _getNewUserRecommendations();
  }

  // Get streak data
  final streakData = await ref.watch(workoutStreakProvider.future);

  // Generate recommendations from different analysis functions
  final recommendations = <Recommendation>[];

  // 1. Training Balance Analysis
  final balanceRecs = await _analyzeTrainingBalance(database, completedWorkouts);
  recommendations.addAll(balanceRecs);

  // 2. Consistency Analysis
  final consistencyRecs = _analyzeConsistency(streakData, completedWorkouts);
  recommendations.addAll(consistencyRecs);

  // 3. Recovery Analysis
  final recoveryRecs = _analyzeRecoveryNeeds(completedWorkouts);
  recommendations.addAll(recoveryRecs);

  // 4. Progress Opportunities
  final progressRecs = _analyzeProgressOpportunities(completedWorkouts);
  recommendations.addAll(progressRecs);

  // Sort by priority (1 = highest)
  recommendations.sort((a, b) => a.priority.compareTo(b.priority));

  // Limit to top 4 recommendations
  final topRecommendations = recommendations.take(4).toList();

  return SmartRecommendationData(
    recommendations: topRecommendations.isEmpty
        ? [_getKeepGoingRecommendation()]
        : topRecommendations,
  );
});

/// Recommendations for brand new users
SmartRecommendationData _getNewUserRecommendations() {
  return const SmartRecommendationData(
    recommendations: [
      Recommendation(
        type: RecommendationType.consistency,
        title: 'Start Your Fitness Journey',
        message: 'Complete your first workout to begin tracking your progress!',
        primaryAction: 'Start Workout',
        secondaryAction: null,
        icon: '🚀',
        priority: 1,
      ),
    ],
  );
}

/// Default encouragement recommendation
Recommendation _getKeepGoingRecommendation() {
  return const Recommendation(
    type: RecommendationType.consistency,
    title: 'Keep Up the Great Work!',
    message: 'You\'re doing amazing! Continue your training journey.',
    primaryAction: 'Start Workout',
    secondaryAction: null,
    icon: '💪',
    priority: 1,
  );
}

/// Analyze training balance and suggest undertrained areas
Future<List<Recommendation>> _analyzeTrainingBalance(
  dynamic database,
  List<dynamic> workouts,
) async {
  final recommendations = <Recommendation>[];

  // Get workouts from last 14 days
  final now = DateTime.now();
  final twoWeeksAgo = now.subtract(const Duration(days: 14));
  final recentWorkouts = workouts.where((w) => w.startTime.isAfter(twoWeeksAgo)).toList();

  if (recentWorkouts.isEmpty) return recommendations;

  // Track muscle groups trained
  final muscleGroupLastTrained = <String, DateTime>{};

  for (final workout in recentWorkouts) {
    final entries = await database.exerciseEntryDao.getWorkoutExerciseEntries(workout.id);

    for (final entry in entries) {
      final exercise = await database.exerciseDao.getExerciseById(entry.exerciseId);
      if (exercise != null) {
        try {
          final List<dynamic> muscleGroups = jsonDecode(exercise.muscleGroups);
          for (final mg in muscleGroups) {
            final muscleGroup = mg.toString().toLowerCase();
            if (!muscleGroupLastTrained.containsKey(muscleGroup) ||
                workout.startTime.isAfter(muscleGroupLastTrained[muscleGroup]!)) {
              muscleGroupLastTrained[muscleGroup] = workout.startTime;
            }
          }
        } catch (e) {
          // Skip if muscle groups can't be parsed
        }
      }
    }
  }

  // Identify undertrained muscle groups (not trained in 7+ days)
  final sevenDaysAgo = now.subtract(const Duration(days: 7));
  final majorMuscleGroups = {
    'chest': 'Chest',
    'back': 'Back',
    'legs': 'Legs',
    'shoulders': 'Shoulders',
    'quadriceps': 'Legs',
    'hamstrings': 'Legs',
  };

  for (final entry in majorMuscleGroups.entries) {
    final muscleKey = entry.key;
    final displayName = entry.value;

    final lastTrained = muscleGroupLastTrained[muscleKey];

    if (lastTrained == null || lastTrained.isBefore(sevenDaysAgo)) {
      final daysSince = lastTrained == null
          ? 14
          : now.difference(lastTrained).inDays;

      recommendations.add(Recommendation(
        type: RecommendationType.trainingBalance,
        title: 'Training Balance Alert',
        message: '$displayName haven\'t been trained in $daysSince days. Time to focus!',
        primaryAction: 'Suggest $displayName Workout',
        secondaryAction: 'Remind Later',
        icon: '⚖️',
        priority: daysSince >= 10 ? 1 : 2,
      ));

      // Only suggest one balance recommendation at a time
      break;
    }
  }

  return recommendations;
}

/// Analyze consistency and provide motivational messages
List<Recommendation> _analyzeConsistency(
  dynamic streakData,
  List<dynamic> workouts,
) {
  final recommendations = <Recommendation>[];
  final currentStreak = streakData.currentStreak;

  // Milestone approaching
  if (currentStreak >= 5 && currentStreak < 7) {
    recommendations.add(Recommendation(
      type: RecommendationType.consistency,
      title: 'Week Streak Incoming!',
      message: 'You\'re on a $currentStreak-day streak! Just ${7 - currentStreak} more workout${7 - currentStreak > 1 ? 's' : ''} to hit 7 days!',
      primaryAction: 'Continue Streak',
      secondaryAction: null,
      icon: '🔥',
      priority: 1,
    ));
  } else if (currentStreak >= 13 && currentStreak < 14) {
    recommendations.add(Recommendation(
      type: RecommendationType.consistency,
      title: '2-Week Milestone Ahead!',
      message: 'Amazing $currentStreak-day streak! One more to reach 2 weeks!',
      primaryAction: 'Keep Going',
      secondaryAction: null,
      icon: '🏆',
      priority: 1,
    ));
  } else if (currentStreak >= 27 && currentStreak < 30) {
    recommendations.add(Recommendation(
      type: RecommendationType.consistency,
      title: 'Month Streak Almost There!',
      message: 'Incredible ${currentStreak}-day streak! ${30 - currentStreak} days to hit 30!',
      primaryAction: 'Finish Strong',
      secondaryAction: null,
      icon: '🌟',
      priority: 1,
    ));
  }

  // Check for gaps (no workout in last 3 days)
  if (currentStreak == 0 && workouts.isNotEmpty) {
    final lastWorkout = workouts.last.startTime;
    final daysSince = DateTime.now().difference(lastWorkout).inDays;

    if (daysSince >= 3) {
      recommendations.add(Recommendation(
        type: RecommendationType.consistency,
        title: 'Time to Get Back!',
        message: 'It\'s been $daysSince days since your last workout. Let\'s restart that streak!',
        primaryAction: 'Start Workout',
        secondaryAction: null,
        icon: '💪',
        priority: 2,
      ));
    }
  }

  return recommendations;
}

/// Analyze recovery needs based on training volume
List<Recommendation> _analyzeRecoveryNeeds(List<dynamic> workouts) {
  final recommendations = <Recommendation>[];

  // Get last 7 days
  final now = DateTime.now();
  final weekAgo = now.subtract(const Duration(days: 7));
  final lastWeekWorkouts = workouts.where((w) => w.startTime.isAfter(weekAgo)).toList();

  // Check for overtraining (6-7 consecutive days)
  if (lastWeekWorkouts.length >= 6) {
    // Check if they're consecutive
    final uniqueDays = <DateTime>{};
    for (final workout in lastWeekWorkouts) {
      uniqueDays.add(DateTime(
        workout.startTime.year,
        workout.startTime.month,
        workout.startTime.day,
      ));
    }

    if (uniqueDays.length >= 6) {
      recommendations.add(const Recommendation(
        type: RecommendationType.recovery,
        title: 'Recovery Day Recommended',
        message: 'You\'ve trained hard for 6+ days! Consider a rest day for optimal recovery.',
        primaryAction: 'Schedule Rest Day',
        secondaryAction: 'Light Workout',
        icon: '🔄',
        priority: 2,
      ));
    }
  }

  // Check for high volume weeks (3+ weeks of 4+ workouts)
  if (workouts.length >= 12) {
    final last21Days = now.subtract(const Duration(days: 21));
    final threeWeeksWorkouts = workouts.where((w) => w.startTime.isAfter(last21Days)).toList();

    if (threeWeeksWorkouts.length >= 12) {
      recommendations.add(const Recommendation(
        type: RecommendationType.recovery,
        title: 'Deload Week Suggestion',
        message: '3 weeks of consistent training! Time for a deload week to prevent burnout.',
        primaryAction: 'Plan Deload Week',
        secondaryAction: 'Continue Training',
        icon: '⚡',
        priority: 3,
      ));
    }
  }

  return recommendations;
}

/// Analyze progress and identify opportunities
List<Recommendation> _analyzeProgressOpportunities(List<dynamic> workouts) {
  final recommendations = <Recommendation>[];

  // Get this month's workouts
  final now = DateTime.now();
  final startOfMonth = DateTime(now.year, now.month, 1);
  final thisMonthWorkouts = workouts.where((w) => w.startTime.isAfter(startOfMonth)).toList();

  // Weekly goal progress (target: 3-4 workouts per week)
  final weekAgo = now.subtract(const Duration(days: 7));
  final thisWeekWorkouts = workouts.where((w) => w.startTime.isAfter(weekAgo)).toList();

  if (thisWeekWorkouts.length == 2) {
    recommendations.add(const Recommendation(
      type: RecommendationType.progressGoal,
      title: 'Weekly Goal Progress',
      message: '2 workouts done! One more to hit your weekly target of 3 workouts.',
      primaryAction: 'View Progress',
      secondaryAction: null,
      icon: '🎯',
      priority: 2,
    ));
  }

  // Monthly milestone
  if (thisMonthWorkouts.length == 11) {
    recommendations.add(const Recommendation(
      type: RecommendationType.progressGoal,
      title: 'Monthly Milestone Ahead!',
      message: '11 workouts this month! One more to reach 12 workouts!',
      primaryAction: 'Finish Strong',
      secondaryAction: null,
      icon: '📈',
      priority: 2,
    ));
  }

  return recommendations;
}
