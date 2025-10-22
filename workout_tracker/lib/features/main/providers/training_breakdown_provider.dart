import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/training_breakdown_data.dart';

/// Provider for training breakdown analysis
/// Shows distribution of exercise types and muscle groups
///
/// TODO: Replace with actual data from database
/// This should calculate:
/// 1. Exercise type percentages from workout sessions
/// 2. Muscle group volume distribution
/// 3. Focus areas based on training frequency
/// 4. Balance score based on distribution evenness
final trainingBreakdownProvider = Provider<TrainingBreakdownData>((ref) {
  return const TrainingBreakdownData(
    exerciseTypes: [
      ExerciseTypeBreakdown(
        typeName: 'Strength',
        percentage: 60.0,
        exerciseCount: 24,
        colorHex: '#2196F3', // Blue
      ),
      ExerciseTypeBreakdown(
        typeName: 'Cardio',
        percentage: 25.0,
        exerciseCount: 10,
        colorHex: '#4CAF50', // Green
      ),
      ExerciseTypeBreakdown(
        typeName: 'HIIT',
        percentage: 10.0,
        exerciseCount: 4,
        colorHex: '#FF9800', // Orange
      ),
      ExerciseTypeBreakdown(
        typeName: 'Flexibility',
        percentage: 5.0,
        exerciseCount: 2,
        colorHex: '#9C27B0', // Purple
      ),
    ],
    muscleGroups: [
      MuscleGroupBreakdown(
        groupName: 'Legs',
        percentage: 30.0,
        setCount: 48,
        colorHex: '#2196F3', // Blue
      ),
      MuscleGroupBreakdown(
        groupName: 'Chest',
        percentage: 25.0,
        setCount: 40,
        colorHex: '#4CAF50', // Green
      ),
      MuscleGroupBreakdown(
        groupName: 'Back',
        percentage: 20.0,
        setCount: 32,
        colorHex: '#FF9800', // Orange
      ),
      MuscleGroupBreakdown(
        groupName: 'Arms',
        percentage: 15.0,
        setCount: 24,
        colorHex: '#9C27B0', // Purple
      ),
      MuscleGroupBreakdown(
        groupName: 'Core',
        percentage: 10.0,
        setCount: 16,
        colorHex: '#F44336', // Red
      ),
    ],
    focusAreas: [
      FocusArea(
        areaName: 'Chest & Triceps',
        status: FocusAreaStatus.wellTrained,
        exerciseCount: 8,
        sessionCount: 3,
        recommendation: 'Great progress this week!',
      ),
      FocusArea(
        areaName: 'Back & Biceps',
        status: FocusAreaStatus.undertrained,
        exerciseCount: 2,
        sessionCount: 1,
        recommendation: 'Try adding 1-2 more sessions',
      ),
      FocusArea(
        areaName: 'Legs',
        status: FocusAreaStatus.wellTrained,
        exerciseCount: 6,
        sessionCount: 2,
        recommendation: 'Maintaining good volume',
      ),
    ],
    balanceScore: 82.0,
    balanceStatus: 'Well-Balanced Training',
  );
});

/// TODO: Implement calculation functions
///
/// Functions needed:
/// 1. _calculateExerciseTypeBreakdown(workouts):
///    - Group exercises by type
///    - Calculate percentage of each type
///    - Count exercises per type
///
/// 2. _calculateMuscleGroupBreakdown(workouts):
///    - Group sets by muscle group
///    - Calculate volume percentage
///    - Count sets per muscle group
///
/// 3. _identifyFocusAreas(breakdown):
///    - Compare current week vs previous weeks
///    - Identify undertrained areas (< 15% volume)
///    - Identify overtrained areas (> 40% volume)
///    - Generate recommendations
///
/// 4. _calculateBalanceScore(breakdown):
///    - Use standard deviation of percentages
///    - Lower deviation = higher balance score
///    - Formula: 100 - (stdDev * factor)
