import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../database/app_database.dart';
import '../../../providers/database_providers.dart';
import '../../../services/workout_manager.dart';
import '../models/recent_achievements_data.dart';
import '../services/user_type_detection_service.dart';

/// Provider for recent achievements data
final recentAchievementsProvider = FutureProvider<RecentAchievementsData>((ref) async {
  final database = ref.read(databaseProvider);
  final workoutManager = WorkoutManager(database: database);
  final userId = 'user123'; // TODO: Get from auth provider

  // Get workout history for the last 30 days
  final thirtyDaysAgo = DateTime.now().subtract(const Duration(days: 30));
  final workouts = await workoutManager.getWorkoutHistory(
    userId,
    startDate: thirtyDaysAgo,
    endDate: DateTime.now(),
  );

  // Convert to WorkoutWithDetails for analysis
  final workoutsWithDetails = <WorkoutWithDetails>[];
  for (final workout in workouts) {
    final details = await workoutManager.getWorkoutWithDetails(workout.id);
    if (details != null) {
      workoutsWithDetails.add(details);
    }
  }

  // Detect user type for personalized achievements
  final userTypeDetection = UserTypeDetectionService.detectUserType(workoutsWithDetails);

  // Generate achievements based on workout data
  final achievements = await _generateAchievements(workoutsWithDetails, userTypeDetection);
  
  // Categorize achievements
  final categories = _categorizeAchievements(achievements, userTypeDetection);

  // Get weekly and monthly highlights
  final weeklyHighlights = _getWeeklyHighlights(achievements);
  final monthlyHighlights = _getMonthlyHighlights(achievements);

  return RecentAchievementsData(
    recentAchievements: achievements,
    categories: categories,
    totalAchievements: achievements.length,
    lastUpdated: DateTime.now(),
    weeklyHighlights: weeklyHighlights,
    monthlyHighlights: monthlyHighlights,
  );
});

/// Generate achievements based on workout data
Future<List<Achievement>> _generateAchievements(
  List<WorkoutWithDetails> workouts,
  UserTypeDetection userTypeDetection,
) async {
  final achievements = <Achievement>[];
  final now = DateTime.now();
  
  // Sort workouts by date (newest first)
  workouts.sort((a, b) => b.workout.endTime!.compareTo(a.workout.endTime!));

  // Generate strength achievements
  achievements.addAll(_generateStrengthAchievements(workouts, now));

  // Generate cardio achievements
  achievements.addAll(_generateCardioAchievements(workouts, now));

  // Generate consistency achievements
  achievements.addAll(_generateConsistencyAchievements(workouts, now));

  // Generate personal records
  achievements.addAll(_generatePersonalRecordAchievements(workouts, now));

  // Generate milestone achievements
  achievements.addAll(_generateMilestoneAchievements(workouts, userTypeDetection, now));

  // Sort by achievement date (newest first) and limit to 20 most recent
  achievements.sort((a, b) => b.achievedAt.compareTo(a.achievedAt));
  return achievements.take(20).toList();
}

/// Generate strength-related achievements
List<Achievement> _generateStrengthAchievements(List<WorkoutWithDetails> workouts, DateTime now) {
  final achievements = <Achievement>[];
  
  // Calculate total volume for strength workouts
  double totalVolume = 0;
  int strengthWorkouts = 0;
  final Map<String, double> exerciseMaxWeights = {};
  
  for (final workout in workouts) {
    bool isStrengthWorkout = false;
    
    for (final entryWithSets in workout.exerciseEntries) {
      for (final set in entryWithSets.sets) {
        if (set.weight != null && set.reps != null) {
          final volume = set.weight! * set.reps!;
          totalVolume += volume;
          isStrengthWorkout = true;
          
          // Track max weight per exercise
          final exerciseName = entryWithSets.entry.exerciseId;
          exerciseMaxWeights[exerciseName] = 
              (exerciseMaxWeights[exerciseName] ?? 0.0).clamp(0.0, set.weight!);
        }
      }
    }
    
    if (isStrengthWorkout) strengthWorkouts++;
  }

  // Volume achievements
  if (totalVolume >= 100000) { // 100,000 lbs total
    achievements.add(Achievement(
      id: 'strength_volume_100k',
      title: 'Strength Master',
      description: 'Lifted 100,000+ total pounds in the last 30 days',
      type: AchievementType.strength,
      achievedAt: now,
      value: totalVolume,
      unit: 'lbs',
      milestoneValue: 100000,
      milestoneType: 'total_volume',
    ));
  } else if (totalVolume >= 50000) {
    achievements.add(Achievement(
      id: 'strength_volume_50k',
      title: 'Strength Builder',
      description: 'Lifted 50,000+ total pounds in the last 30 days',
      type: AchievementType.strength,
      achievedAt: now,
      value: totalVolume,
      unit: 'lbs',
      milestoneValue: 50000,
      milestoneType: 'total_volume',
      progressTowardsNext: totalVolume / 100000,
      nextMilestoneDescription: '100,000 lbs to reach Strength Master',
    ));
  }

  // Frequency achievements
  if (strengthWorkouts >= 12) { // 3x per week for 4 weeks
    achievements.add(Achievement(
      id: 'strength_frequency_12',
      title: 'Dedicated Lifter',
      description: 'Completed 12+ strength workouts this month',
      type: AchievementType.strength,
      achievedAt: now,
      value: strengthWorkouts.toDouble(),
      unit: 'workouts',
      milestoneValue: 12,
      milestoneType: 'monthly_frequency',
    ));
  }

  return achievements;
}

/// Generate cardio-related achievements
List<Achievement> _generateCardioAchievements(List<WorkoutWithDetails> workouts, DateTime now) {
  final achievements = <Achievement>[];
  
  double totalDistance = 0;
  int cardioWorkouts = 0;
  Duration totalCardioDuration = Duration.zero;
  
  for (final workout in workouts) {
    bool isCardioWorkout = false;
    
    for (final entryWithSets in workout.exerciseEntries) {
      for (final set in entryWithSets.sets) {
        if (set.distance != null && set.distance! > 0) {
          totalDistance += set.distance!;
          isCardioWorkout = true;
        }
      }
    }
    
    if (isCardioWorkout) {
      cardioWorkouts++;
      totalCardioDuration += Duration(seconds: workout.workout.duration?.inSeconds ?? 0);
    }
  }

  // Distance achievements
  if (totalDistance >= 100) { // 100 miles/km
    achievements.add(Achievement(
      id: 'cardio_distance_100',
      title: 'Distance Champion',
      description: 'Covered 100+ miles/km in the last 30 days',
      type: AchievementType.cardio,
      achievedAt: now,
      value: totalDistance,
      unit: 'mi/km',
      milestoneValue: 100,
      milestoneType: 'total_distance',
    ));
  } else if (totalDistance >= 50) {
    achievements.add(Achievement(
      id: 'cardio_distance_50',
      title: 'Cardio Warrior',
      description: 'Covered 50+ miles/km in the last 30 days',
      type: AchievementType.cardio,
      achievedAt: now,
      value: totalDistance,
      unit: 'mi/km',
      milestoneValue: 50,
      milestoneType: 'total_distance',
      progressTowardsNext: totalDistance / 100,
      nextMilestoneDescription: '100 miles/km to reach Distance Champion',
    ));
  }

  // Duration achievements
  final totalHours = totalCardioDuration.inHours;
  if (totalHours >= 20) { // 20 hours of cardio
    achievements.add(Achievement(
      id: 'cardio_duration_20h',
      title: 'Endurance Master',
      description: 'Logged 20+ hours of cardio this month',
      type: AchievementType.cardio,
      achievedAt: now,
      value: totalHours.toDouble(),
      unit: 'hours',
      milestoneValue: 20,
      milestoneType: 'total_duration',
    ));
  }

  return achievements;
}

/// Generate consistency achievements
List<Achievement> _generateConsistencyAchievements(List<WorkoutWithDetails> workouts, DateTime now) {
  final achievements = <Achievement>[];
  
  // Calculate current streak
  final workoutDates = workouts.map((w) => w.workout.endTime!).map((date) => DateTime(date.year, date.month, date.day)).toSet().toList();
  workoutDates.sort();
  
  int currentStreak = 0;
  final today = DateTime(now.year, now.month, now.day);
  final yesterday = today.subtract(const Duration(days: 1));
  
  // Check if workout today or yesterday to maintain streak
  if (workoutDates.contains(today) || workoutDates.contains(yesterday)) {
    currentStreak = 1;
    DateTime checkDate = workoutDates.contains(today) ? today : yesterday;
    
    while (true) {
      checkDate = checkDate.subtract(const Duration(days: 1));
      if (workoutDates.contains(checkDate)) {
        currentStreak++;
      } else {
        break;
      }
    }
  }

  // Streak achievements
  if (currentStreak >= 30) {
    achievements.add(Achievement(
      id: 'streak_30',
      title: 'Monthly Champion',
      description: 'Maintained a 30-day workout streak',
      type: AchievementType.consistency,
      achievedAt: now,
      value: currentStreak.toDouble(),
      unit: 'days',
      milestoneValue: 30,
      milestoneType: 'streak',
    ));
  } else if (currentStreak >= 14) {
    achievements.add(Achievement(
      id: 'streak_14',
      title: 'Two Week Warrior',
      description: 'Maintained a 14-day workout streak',
      type: AchievementType.consistency,
      achievedAt: now,
      value: currentStreak.toDouble(),
      unit: 'days',
      milestoneValue: 14,
      milestoneType: 'streak',
      progressTowardsNext: currentStreak / 30,
      nextMilestoneDescription: '30 days to reach Monthly Champion',
    ));
  } else if (currentStreak >= 7) {
    achievements.add(Achievement(
      id: 'streak_7',
      title: 'Week Warrior',
      description: 'Maintained a 7-day workout streak',
      type: AchievementType.consistency,
      achievedAt: now,
      value: currentStreak.toDouble(),
      unit: 'days',
      milestoneValue: 7,
      milestoneType: 'streak',
      progressTowardsNext: currentStreak / 14,
      nextMilestoneDescription: '14 days to reach Two Week Warrior',
    ));
  }

  // Frequency achievements
  final totalWorkouts = workouts.length;
  if (totalWorkouts >= 20) { // 5x per week for 4 weeks
    achievements.add(Achievement(
      id: 'frequency_20',
      title: 'Fitness Devotee',
      description: 'Completed 20+ workouts this month',
      type: AchievementType.consistency,
      achievedAt: now,
      value: totalWorkouts.toDouble(),
      unit: 'workouts',
      milestoneValue: 20,
      milestoneType: 'monthly_frequency',
    ));
  } else if (totalWorkouts >= 12) { // 3x per week for 4 weeks
    achievements.add(Achievement(
      id: 'frequency_12',
      title: 'Consistent Performer',
      description: 'Completed 12+ workouts this month',
      type: AchievementType.consistency,
      achievedAt: now,
      value: totalWorkouts.toDouble(),
      unit: 'workouts',
      milestoneValue: 12,
      milestoneType: 'monthly_frequency',
      progressTowardsNext: totalWorkouts / 20,
      nextMilestoneDescription: '20 workouts to reach Fitness Devotee',
    ));
  }

  return achievements;
}

/// Generate personal record achievements
List<Achievement> _generatePersonalRecordAchievements(List<WorkoutWithDetails> workouts, DateTime now) {
  final achievements = <Achievement>[];
  
  // Track personal records by exercise
  final Map<String, double> exercisePRs = {};
  
  for (final workout in workouts) {
    for (final entryWithSets in workout.exerciseEntries) {
      final exerciseId = entryWithSets.entry.exerciseId;
      
      for (final set in entryWithSets.sets) {
        if (set.weight != null && set.reps != null) {
          // Track weight PRs
          final currentPR = exercisePRs['${exerciseId}_weight'] ?? 0.0;
          if (set.weight! > currentPR) {
            exercisePRs['${exerciseId}_weight'] = set.weight!;
            
            achievements.add(Achievement(
              id: 'pr_weight_${exerciseId}_${set.weight!.toInt()}',
              title: 'Weight PR: ${exerciseId}',
              description: 'New personal record: ${set.weight!.toInt()} lbs',
              type: AchievementType.personalRecord,
              achievedAt: workout.workout.endTime ?? now,
              value: set.weight!,
              unit: 'lbs',
              exerciseId: exerciseId,
              exerciseName: exerciseId,
              isPersonalRecord: true,
            ));
          }
          
          // Track volume PRs (weight × reps)
          final volume = set.weight! * set.reps!;
          final currentVolumePR = exercisePRs['${exerciseId}_volume'] ?? 0.0;
          if (volume > currentVolumePR) {
            exercisePRs['${exerciseId}_volume'] = volume;
            
            achievements.add(Achievement(
              id: 'pr_volume_${exerciseId}_${volume.toInt()}',
              title: 'Volume PR: ${exerciseId}',
              description: 'New volume record: ${volume.toInt()} lbs',
              type: AchievementType.personalRecord,
              achievedAt: workout.workout.endTime ?? now,
              value: volume,
              unit: 'lbs',
              exerciseId: exerciseId,
              exerciseName: exerciseId,
              isPersonalRecord: true,
            ));
          }
        }
        
        // Track distance PRs for cardio
        if (set.distance != null && set.distance! > 0) {
          final currentPR = exercisePRs['${exerciseId}_distance'] ?? 0.0;
          if (set.distance! > currentPR) {
            exercisePRs['${exerciseId}_distance'] = set.distance!;
            
            achievements.add(Achievement(
              id: 'pr_distance_${exerciseId}_${set.distance!.toInt()}',
              title: 'Distance PR: ${exerciseId}',
              description: 'New distance record: ${set.distance!.toInt()} mi/km',
              type: AchievementType.personalRecord,
              achievedAt: workout.workout.endTime ?? now,
              value: set.distance!,
              unit: 'mi/km',
              exerciseId: exerciseId,
              exerciseName: exerciseId,
              isPersonalRecord: true,
            ));
          }
        }
      }
    }
  }

  return achievements;
}

/// Generate milestone achievements
List<Achievement> _generateMilestoneAchievements(
  List<WorkoutWithDetails> workouts,
  UserTypeDetection userTypeDetection,
  DateTime now,
) {
  final achievements = <Achievement>[];
  final totalWorkouts = workouts.length;
  
  // Total workout milestones
  if (totalWorkouts >= 100) {
    achievements.add(Achievement(
      id: 'milestone_100_workouts',
      title: 'Century Club',
      description: 'Completed 100 total workouts',
      type: AchievementType.milestone,
      achievedAt: now,
      value: totalWorkouts.toDouble(),
      unit: 'workouts',
      milestoneValue: 100,
      milestoneType: 'total_workouts',
    ));
  } else if (totalWorkouts >= 50) {
    achievements.add(Achievement(
      id: 'milestone_50_workouts',
      title: 'Half Century',
      description: 'Completed 50 total workouts',
      type: AchievementType.milestone,
      achievedAt: now,
      value: totalWorkouts.toDouble(),
      unit: 'workouts',
      milestoneValue: 50,
      milestoneType: 'total_workouts',
      progressTowardsNext: totalWorkouts / 100,
      nextMilestoneDescription: '100 workouts to reach Century Club',
    ));
  } else if (totalWorkouts >= 25) {
    achievements.add(Achievement(
      id: 'milestone_25_workouts',
      title: 'Quarter Century',
      description: 'Completed 25 total workouts',
      type: AchievementType.milestone,
      achievedAt: now,
      value: totalWorkouts.toDouble(),
      unit: 'workouts',
      milestoneValue: 25,
      milestoneType: 'total_workouts',
      progressTowardsNext: totalWorkouts / 50,
      nextMilestoneDescription: '50 workouts to reach Half Century',
    ));
  } else if (totalWorkouts >= 10) {
    achievements.add(Achievement(
      id: 'milestone_10_workouts',
      title: 'Double Digits',
      description: 'Completed 10 total workouts',
      type: AchievementType.milestone,
      achievedAt: now,
      value: totalWorkouts.toDouble(),
      unit: 'workouts',
      milestoneValue: 10,
      milestoneType: 'total_workouts',
      progressTowardsNext: totalWorkouts / 25,
      nextMilestoneDescription: '25 workouts to reach Quarter Century',
    ));
  }

  // User type specific milestones
  switch (userTypeDetection.primaryType) {
    case UserType.strength:
      final strengthWorkouts = workouts.where((w) => _isStrengthWorkout(w)).length;
      if (strengthWorkouts >= 50) {
        achievements.add(Achievement(
          id: 'milestone_50_strength',
          title: 'Strength Specialist',
          description: 'Completed 50 strength workouts',
          type: AchievementType.milestone,
          achievedAt: now,
          value: strengthWorkouts.toDouble(),
          unit: 'workouts',
          milestoneValue: 50,
          milestoneType: 'strength_workouts',
        ));
      }
      break;
      
    case UserType.cardio:
      final cardioWorkouts = workouts.where((w) => _isCardioWorkout(w)).length;
      if (cardioWorkouts >= 50) {
        achievements.add(Achievement(
          id: 'milestone_50_cardio',
          title: 'Cardio Specialist',
          description: 'Completed 50 cardio workouts',
          type: AchievementType.milestone,
          achievedAt: now,
          value: cardioWorkouts.toDouble(),
          unit: 'workouts',
          milestoneValue: 50,
          milestoneType: 'cardio_workouts',
        ));
      }
      break;
      
    case UserType.mixed:
      // Check for balanced training milestone
      final strengthWorkouts = workouts.where((w) => _isStrengthWorkout(w)).length;
      final cardioWorkouts = workouts.where((w) => _isCardioWorkout(w)).length;
      if (strengthWorkouts >= 20 && cardioWorkouts >= 20) {
        achievements.add(Achievement(
          id: 'milestone_balanced_20_20',
          title: 'Balanced Athlete',
          description: 'Completed 20+ strength and 20+ cardio workouts',
          type: AchievementType.milestone,
          achievedAt: now,
          value: (strengthWorkouts + cardioWorkouts).toDouble(),
          unit: 'workouts',
          milestoneValue: 40,
          milestoneType: 'balanced_training',
        ));
      }
      break;
      
    default:
      break;
  }

  return achievements;
}

/// Check if a workout is primarily strength-focused
bool _isStrengthWorkout(WorkoutWithDetails workout) {
  int strengthExercises = 0;
  int totalExercises = workout.exerciseEntries.length;
  
  for (final entryWithSets in workout.exerciseEntries) {
    final exerciseId = entryWithSets.entry.exerciseId.toLowerCase();
    if (exerciseId.contains('bench') || exerciseId.contains('squat') || 
        exerciseId.contains('deadlift') || exerciseId.contains('press') ||
        exerciseId.contains('curl') || exerciseId.contains('row')) {
      strengthExercises++;
    }
  }
  
  return totalExercises > 0 && (strengthExercises / totalExercises) > 0.5;
}

/// Check if a workout is primarily cardio-focused
bool _isCardioWorkout(WorkoutWithDetails workout) {
  int cardioExercises = 0;
  int totalExercises = workout.exerciseEntries.length;
  
  for (final entryWithSets in workout.exerciseEntries) {
    final exerciseId = entryWithSets.entry.exerciseId.toLowerCase();
    if (exerciseId.contains('run') || exerciseId.contains('cycle') || 
        exerciseId.contains('swim') || exerciseId.contains('cardio')) {
      cardioExercises++;
    }
  }
  
  return totalExercises > 0 && (cardioExercises / totalExercises) > 0.5;
}

/// Categorize achievements by type
List<AchievementCategory> _categorizeAchievements(
  List<Achievement> achievements,
  UserTypeDetection userTypeDetection,
) {
  final categories = <AchievementCategory>[];
  
  for (final type in AchievementType.values) {
    final typeAchievements = achievements.where((a) => a.type == type).toList();
    
    if (typeAchievements.isNotEmpty) {
      categories.add(AchievementCategory(
        type: type,
        displayName: type.displayName,
        icon: type.icon,
        color: type.color,
        achievements: typeAchievements,
        totalCount: typeAchievements.length,
        progressTowardsNext: _calculateProgressTowardsNext(typeAchievements, type),
        nextMilestoneDescription: _getNextMilestoneDescription(type, typeAchievements.length),
      ));
    }
  }
  
  // Sort by count (most achievements first)
  categories.sort((a, b) => b.totalCount.compareTo(a.totalCount));
  return categories;
}

/// Calculate progress towards next milestone for a category
double _calculateProgressTowardsNext(List<Achievement> achievements, AchievementType type) {
  if (achievements.isEmpty) return 0.0;
  
  // Use the most recent achievement's progress if available
  final mostRecent = achievements.first;
  return mostRecent.progressTowardsNext ?? 0.0;
}

/// Get next milestone description for a category
String? _getNextMilestoneDescription(AchievementType type, int currentCount) {
  switch (type) {
    case AchievementType.strength:
      if (currentCount < 3) return '3 achievements to unlock Strength Master badge';
      if (currentCount < 5) return '5 achievements to unlock Strength Elite badge';
      return null;
      
    case AchievementType.cardio:
      if (currentCount < 3) return '3 achievements to unlock Cardio Master badge';
      if (currentCount < 5) return '5 achievements to unlock Cardio Elite badge';
      return null;
      
    case AchievementType.consistency:
      if (currentCount < 3) return '3 achievements to unlock Consistency Master badge';
      if (currentCount < 5) return '5 achievements to unlock Consistency Elite badge';
      return null;
      
    case AchievementType.personalRecord:
      if (currentCount < 5) return '5 PRs to unlock Record Breaker badge';
      if (currentCount < 10) return '10 PRs to unlock Record Master badge';
      return null;
      
    case AchievementType.milestone:
      if (currentCount < 3) return '3 milestones to unlock Milestone Hunter badge';
      if (currentCount < 5) return '5 milestones to unlock Milestone Master badge';
      return null;
      
    default:
      return null;
  }
}

/// Get weekly highlights from achievements
List<Achievement> _getWeeklyHighlights(List<Achievement> achievements) {
  final oneWeekAgo = DateTime.now().subtract(const Duration(days: 7));
  return achievements
      .where((a) => a.achievedAt.isAfter(oneWeekAgo))
      .take(5)
      .toList();
}

/// Get monthly highlights from achievements
List<Achievement> _getMonthlyHighlights(List<Achievement> achievements) {
  final oneMonthAgo = DateTime.now().subtract(const Duration(days: 30));
  return achievements
      .where((a) => a.achievedAt.isAfter(oneMonthAgo))
      .take(10)
      .toList();
}
