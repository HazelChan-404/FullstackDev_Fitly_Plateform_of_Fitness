import 'dart:convert';
import 'dart:math';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:workout_tracker/providers/database_providers.dart';
import 'package:workout_tracker/models/workout.dart';
import '../models/training_breakdown_data.dart';
import '../providers/metrics_time_range_provider.dart';
import '../models/metric_time_range.dart';

/// Provider for training breakdown analysis (last 7 days)
/// Shows distribution of exercise types and muscle groups from real workout data
final trainingBreakdownProvider = FutureProvider<TrainingBreakdownData>((ref) async {
  final database = ref.watch(databaseProvider);
  final userId = ref.watch(currentUserIdProvider);
  final timeRange = ref.watch(metricsTimeRangeProvider);

  if (userId == null) {
    return _emptyBreakdown();
  }

  // Calculate date range based on time selection
  final now = DateTime.now();
  final startDate = timeRange == MetricTimeRange.lastWeek 
      ? now.subtract(const Duration(days: 7))
      : now.subtract(const Duration(days: 30));

  final allWorkouts = await database.workoutDao.getUserWorkouts(userId);
  final recentWorkouts = allWorkouts
      .where((w) =>
        w.status == WorkoutStatus.completed.name &&
        w.startTime.isAfter(startDate))
      .toList();

  if (recentWorkouts.isEmpty) {
    return _emptyBreakdown();
  }

  // Collect all exercise data
  final exerciseData = <_ExerciseData>[];

  for (final workout in recentWorkouts) {
    final entries = await database.exerciseEntryDao.getWorkoutExerciseEntries(workout.id);

    for (final entry in entries) {
      final exercise = await database.exerciseDao.getExerciseById(entry.exerciseId);
      final sets = await database.workoutSetDao.getExerciseEntrySets(entry.id);
      final completedSets = sets.where((s) => s.completed).toList();

      if (exercise != null && completedSets.isNotEmpty) {
        exerciseData.add(_ExerciseData(
          category: exercise.category,
          muscleGroups: _parseMuscleGroups(exercise.muscleGroups),
          setCount: completedSets.length,
        ));
      }
    }
  }

  if (exerciseData.isEmpty) {
    return _emptyBreakdown();
  }

  // Calculate breakdowns
  final exerciseTypes = _calculateExerciseTypeBreakdown(exerciseData);
  final muscleGroups = _calculateMuscleGroupBreakdown(exerciseData);
  final focusAreas = _identifyFocusAreas(muscleGroups, exerciseData);
  final balanceScore = _calculateBalanceScore(muscleGroups);

  return TrainingBreakdownData(
    exerciseTypes: exerciseTypes,
    muscleGroups: muscleGroups,
    focusAreas: focusAreas,
    balanceScore: balanceScore,
    balanceStatus: _getBalanceStatus(balanceScore),
  );
});

/// Empty breakdown for users with no data
TrainingBreakdownData _emptyBreakdown() {
  return const TrainingBreakdownData(
    exerciseTypes: [],
    muscleGroups: [],
    focusAreas: [],
    balanceScore: 0,
    balanceStatus: 'No data yet',
  );
}

/// Helper class to store exercise data during analysis
class _ExerciseData {
  final String category;
  final List<String> muscleGroups;
  final int setCount;

  _ExerciseData({
    required this.category,
    required this.muscleGroups,
    required this.setCount,
  });
}

/// Parse muscle groups from JSON string
List<String> _parseMuscleGroups(String muscleGroupsJson) {
  try {
    final List<dynamic> groups = jsonDecode(muscleGroupsJson);
    return groups.map((g) => g.toString().toLowerCase()).toList();
  } catch (e) {
    return [];
  }
}

/// Calculate exercise type breakdown from workout data
List<ExerciseTypeBreakdown> _calculateExerciseTypeBreakdown(
  List<_ExerciseData> exerciseData,
) {
  // Count exercises by category
  final categoryCounts = <String, int>{};
  var totalExercises = 0;

  for (final exercise in exerciseData) {
    categoryCounts[exercise.category] = (categoryCounts[exercise.category] ?? 0) + 1;
    totalExercises++;
  }

  // Convert to breakdown list
  final breakdowns = <ExerciseTypeBreakdown>[];
  final categoryColors = _getCategoryColors();

  categoryCounts.forEach((category, count) {
    final percentage = (count / totalExercises) * 100;
    breakdowns.add(ExerciseTypeBreakdown(
      typeName: _formatCategoryName(category),
      percentage: percentage,
      exerciseCount: count,
      colorHex: categoryColors[category] ?? '#757575',
    ));
  });

  // Sort by percentage descending
  breakdowns.sort((a, b) => b.percentage.compareTo(a.percentage));

  return breakdowns;
}

/// Calculate muscle group breakdown from workout data
List<MuscleGroupBreakdown> _calculateMuscleGroupBreakdown(
  List<_ExerciseData> exerciseData,
) {
  // Count sets by muscle group
  final muscleGroupSets = <String, int>{};
  var totalSets = 0;

  for (final exercise in exerciseData) {
    for (final muscleGroup in exercise.muscleGroups) {
      muscleGroupSets[muscleGroup] = (muscleGroupSets[muscleGroup] ?? 0) + exercise.setCount;
      totalSets += exercise.setCount;
    }
  }

  if (totalSets == 0) return [];

  // Convert to breakdown list (top 5 muscle groups)
  final breakdowns = <MuscleGroupBreakdown>[];
  final muscleColors = _getMuscleGroupColors();

  muscleGroupSets.forEach((group, sets) {
    final percentage = (sets / totalSets) * 100;
    breakdowns.add(MuscleGroupBreakdown(
      groupName: _formatMuscleName(group),
      percentage: percentage,
      setCount: sets,
      colorHex: muscleColors[group] ?? '#757575',
    ));
  });

  // Sort by percentage descending and take top 5
  breakdowns.sort((a, b) => b.percentage.compareTo(a.percentage));

  return breakdowns.take(5).toList();
}

/// Identify focus areas based on muscle group distribution
List<FocusArea> _identifyFocusAreas(
  List<MuscleGroupBreakdown> muscleGroups,
  List<_ExerciseData> exerciseData,
) {
  final focusAreas = <FocusArea>[];

  // Group major muscle areas
  final majorAreas = {
    'Upper Body Push': ['chest', 'shoulders', 'triceps'],
    'Upper Body Pull': ['back', 'biceps'],
    'Legs': ['quadriceps', 'hamstrings', 'glutes', 'calves', 'legs'],
    'Core': ['abs', 'core', 'obliques'],
  };

  majorAreas.forEach((areaName, muscles) {
    var totalSets = 0;
    var exerciseCount = 0;

    for (final exercise in exerciseData) {
      if (exercise.muscleGroups.any((mg) => muscles.contains(mg))) {
        totalSets += exercise.setCount;
        exerciseCount++;
      }
    }

    if (totalSets > 0) {
      // Determine status based on set count
      FocusAreaStatus status;
      String recommendation;

      if (totalSets >= 30) {
        status = FocusAreaStatus.wellTrained;
        recommendation = 'Great volume this month!';
      } else if (totalSets >= 15) {
        status = FocusAreaStatus.wellTrained;
        recommendation = 'Maintaining good volume';
      } else {
        status = FocusAreaStatus.undertrained;
        recommendation = 'Consider adding more volume';
      }

      focusAreas.add(FocusArea(
        areaName: areaName,
        status: status,
        exerciseCount: exerciseCount,
        sessionCount: (exerciseData.length / 5).round(), // Estimate
        recommendation: recommendation,
      ));
    }
  });

  return focusAreas;
}

/// Calculate training balance score (0-100)
double _calculateBalanceScore(List<MuscleGroupBreakdown> muscleGroups) {
  if (muscleGroups.length < 2) return 50.0;

  // Calculate standard deviation of percentages
  final percentages = muscleGroups.map((mg) => mg.percentage).toList();
  final mean = percentages.reduce((a, b) => a + b) / percentages.length;

  var variance = 0.0;
  for (final p in percentages) {
    variance += pow(p - mean, 2);
  }
  variance /= percentages.length;

  final stdDev = sqrt(variance);

  // Convert to score (lower std dev = higher score)
  // Perfect balance (equal distribution) would have stdDev = 0
  // High imbalance might have stdDev = 20+
  final score = max(0.0, 100.0 - (stdDev * 3));

  return score.clamp(0.0, 100.0);
}

/// Get balance status message
String _getBalanceStatus(double score) {
  if (score >= 80) return 'Well-Balanced Training';
  if (score >= 60) return 'Moderately Balanced';
  if (score >= 40) return 'Some Imbalance';
  return 'High Imbalance';
}

/// Format category name for display
String _formatCategoryName(String category) {
  return category[0].toUpperCase() + category.substring(1);
}

/// Format muscle name for display
String _formatMuscleName(String muscle) {
  if (muscle == 'abs') return 'Abs';
  if (muscle == 'hip_flexors') return 'Hip Flexors';
  return muscle[0].toUpperCase() + muscle.substring(1);
}

/// Get color mappings for categories
Map<String, String> _getCategoryColors() {
  return {
    'strength': '#2196F3',    // Blue
    'cardio': '#E91E63',      // Pink
    'bodyweight': '#9C27B0',  // Purple
    'flexibility': '#009688', // Teal
    'hiit': '#FF9800',        // Orange
    'circuit': '#4CAF50',     // Green
    'crossfit': '#F44336',    // Red
  };
}

/// Get color mappings for muscle groups
Map<String, String> _getMuscleGroupColors() {
  return {
    'chest': '#2196F3',       // Blue
    'back': '#4CAF50',        // Green
    'shoulders': '#FF9800',   // Orange
    'biceps': '#9C27B0',      // Purple
    'triceps': '#E91E63',     // Pink
    'quadriceps': '#00BCD4',  // Cyan
    'hamstrings': '#FFC107',  // Amber
    'glutes': '#3F51B5',      // Indigo
    'calves': '#795548',      // Brown
    'abs': '#F44336',         // Red
    'core': '#F44336',        // Red
    'obliques': '#FF5722',    // Deep Orange
    'legs': '#00BCD4',        // Cyan
  };
}
