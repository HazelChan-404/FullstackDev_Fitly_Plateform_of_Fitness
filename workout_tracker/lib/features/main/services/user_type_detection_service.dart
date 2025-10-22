import 'dart:math' as math;
import '../../../../models/exercise.dart' as exercise_model;
import '../../../../database/app_database.dart';
import '../../../../services/workout_manager.dart';

/// User type categories for personalized fitness experience
enum UserType {
  strength,
  cardio,
  mixed,
  beginner,
  unknown,
}

/// User type detection result with confidence scores
class UserTypeDetection {
  final UserType primaryType;
  final UserType? secondaryType;
  final double confidence;
  final Map<String, double> typeScores;
  final String reasoning;
  final int totalWorkouts;
  final int daysAnalyzed;

  const UserTypeDetection({
    required this.primaryType,
    this.secondaryType,
    required this.confidence,
    required this.typeScores,
    required this.reasoning,
    required this.totalWorkouts,
    required this.daysAnalyzed,
  });

  @override
  String toString() {
    return 'UserTypeDetection(primaryType: $primaryType, confidence: ${(confidence * 100).toStringAsFixed(1)}%, workouts: $totalWorkouts)';
  }
}

/// Service for analyzing workout patterns and detecting user types
class UserTypeDetectionService {
  static const int _minWorkoutsForAnalysis = 8;
  static const int _analysisDays = 28; // 4 weeks

  /// Analyze user's workout history to determine their fitness type
  static UserTypeDetection detectUserType(List<WorkoutWithDetails> workouts) {
    if (workouts.length < _minWorkoutsForAnalysis) {
      return _createBeginnerDetection(workouts);
    }

    // Filter workouts from the last 28 days for current pattern analysis
    final cutoffDate = DateTime.now().subtract(const Duration(days: _analysisDays));
    final recentWorkouts = workouts
        .where((w) => w.workout.endTime != null && w.workout.endTime!.isAfter(cutoffDate))
        .toList();

    if (recentWorkouts.length < 4) {
      // If not enough recent data, use all available workouts
      recentWorkouts.addAll(workouts);
    }

    final typeScores = <String, double>{};
    final analysis = _WorkoutAnalysis(recentWorkouts);

    // Calculate scores for each user type
    typeScores['strength'] = _calculateStrengthScore(analysis);
    typeScores['cardio'] = _calculateCardioScore(analysis);
    typeScores['mixed'] = _calculateMixedScore(analysis);

    // Determine primary and secondary types
    final sortedScores = typeScores.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));

    final primaryType = _stringToUserType(sortedScores.first.key);
    final secondaryType = sortedScores.length > 1 
        ? _stringToUserType(sortedScores[1].key) 
        : null;

    final confidence = sortedScores.first.value;
    final reasoning = _generateReasoning(analysis, typeScores, primaryType);

    return UserTypeDetection(
      primaryType: primaryType,
      secondaryType: secondaryType,
      confidence: confidence,
      typeScores: typeScores,
      reasoning: reasoning,
      totalWorkouts: workouts.length,
      daysAnalyzed: _analysisDays,
    );
  }

  /// Calculate strength-focused score based on workout patterns
  static double _calculateStrengthScore(_WorkoutAnalysis analysis) {
    double score = 0.0;

    // High percentage of strength exercises
    if (analysis.strengthPercentage > 0.6) {
      score += 0.3;
    } else if (analysis.strengthPercentage > 0.4) {
      score += 0.2;
    }

    // Progressive overload indicators
    if (analysis.hasWeightProgression) {
      score += 0.2;
    }

    // Strength workout frequency (3+ times per week)
    if (analysis.strengthWorkoutsPerWeek >= 3) {
      score += 0.2;
    } else if (analysis.strengthWorkoutsPerWeek >= 2) {
      score += 0.1;
    }

    // Volume indicators
    if (analysis.avgVolumePerWorkout > 5000) { // 5000+ lbs per workout
      score += 0.15;
    } else if (analysis.avgVolumePerWorkout > 3000) {
      score += 0.1;
    }

    // Muscle group variety
    if (analysis.muscleGroupVariety >= 6) {
      score += 0.15;
    } else if (analysis.muscleGroupVariety >= 4) {
      score += 0.1;
    }

    return math.min(score, 1.0);
  }

  /// Calculate cardio-focused score based on workout patterns
  static double _calculateCardioScore(_WorkoutAnalysis analysis) {
    double score = 0.0;

    // High percentage of cardio exercises
    if (analysis.cardioPercentage > 0.6) {
      score += 0.3;
    } else if (analysis.cardioPercentage > 0.4) {
      score += 0.2;
    }

    // Cardio workout frequency (3+ times per week)
    if (analysis.cardioWorkoutsPerWeek >= 3) {
      score += 0.2;
    } else if (analysis.cardioWorkoutsPerWeek >= 2) {
      score += 0.1;
    }

    // Duration indicators
    if (analysis.avgCardioDuration > 45) { // 45+ minutes per cardio session
      score += 0.2;
    } else if (analysis.avgCardioDuration > 30) {
      score += 0.15;
    }

    // Distance tracking
    if (analysis.hasDistanceTracking) {
      score += 0.15;
    }

    // Pace/speed focus
    if (analysis.hasPaceTracking) {
      score += 0.15;
    }

    return math.min(score, 1.0);
  }

  /// Calculate mixed-training score based on workout patterns
  static double _calculateMixedScore(_WorkoutAnalysis analysis) {
    double score = 0.0;

    // Balanced exercise distribution (40-60% each)
    final strengthRange = analysis.strengthPercentage >= 0.4 && analysis.strengthPercentage <= 0.6;
    final cardioRange = analysis.cardioPercentage >= 0.4 && analysis.cardioPercentage <= 0.6;

    if (strengthRange && cardioRange) {
      score += 0.4; // Perfect balance
    } else if (analysis.strengthPercentage >= 0.3 && analysis.cardioPercentage >= 0.3) {
      score += 0.25; // Good balance
    } else if (analysis.strengthPercentage >= 0.2 && analysis.cardioPercentage >= 0.2) {
      score += 0.15; // Some balance
    }

    // Workout variety (mix of strength and cardio sessions)
    if (analysis.hasBothWorkoutTypes) {
      score += 0.2;
    }

    // Consistent mixed training (at least 1 of each type per week)
    if (analysis.strengthWorkoutsPerWeek >= 1 && analysis.cardioWorkoutsPerWeek >= 1) {
      score += 0.2;
    }

    // Efficiency metrics (volume per duration)
    if (analysis.efficiencyScore > 50) { // Good efficiency
      score += 0.2;
    }

    return math.min(score, 1.0);
  }

  /// Create beginner detection for users with insufficient data
  static UserTypeDetection _createBeginnerDetection(List<WorkoutWithDetails> workouts) {
    return UserTypeDetection(
      primaryType: UserType.beginner,
      secondaryType: null,
      confidence: 0.8,
      typeScores: {'beginner': 0.8, 'strength': 0.1, 'cardio': 0.1, 'mixed': 0.0},
      reasoning: 'User is in early stages with fewer than ${_minWorkoutsForAnalysis} workouts. Focus on building consistency and learning proper form.',
      totalWorkouts: workouts.length,
      daysAnalyzed: workouts.length,
    );
  }

  /// Convert string to UserType enum
  static UserType _stringToUserType(String type) {
    switch (type.toLowerCase()) {
      case 'strength':
        return UserType.strength;
      case 'cardio':
        return UserType.cardio;
      case 'mixed':
        return UserType.mixed;
      case 'beginner':
        return UserType.beginner;
      default:
        return UserType.unknown;
    }
  }

  /// Generate human-readable reasoning for the detected type
  static String _generateReasoning(_WorkoutAnalysis analysis, Map<String, double> scores, UserType primaryType) {
    final buffer = StringBuffer();
    
    switch (primaryType) {
      case UserType.strength:
        buffer.write('Strength-focused user with ');
        buffer.write('${(analysis.strengthPercentage * 100).toInt()}% strength exercises. ');
        if (analysis.hasWeightProgression) {
          buffer.write('Shows progressive overload patterns. ');
        }
        buffer.write('Average volume: ${analysis.avgVolumePerWorkout.toInt()} lbs per workout.');
        break;
        
      case UserType.cardio:
        buffer.write('Cardio-focused user with ');
        buffer.write('${(analysis.cardioPercentage * 100).toInt()}% cardio exercises. ');
        if (analysis.avgCardioDuration > 30) {
          buffer.write('Long cardio sessions (${analysis.avgCardioDuration.toInt()} min avg). ');
        }
        if (analysis.hasDistanceTracking) {
          buffer.write('Tracks distance and pace metrics. ');
        }
        break;
        
      case UserType.mixed:
        buffer.write('Balanced trainer with good mix of strength (${(analysis.strengthPercentage * 100).toInt()}%) ');
        buffer.write('and cardio (${(analysis.cardioPercentage * 100).toInt()}%). ');
        if (analysis.hasBothWorkoutTypes) {
          buffer.write('Regularly incorporates both workout types. ');
        }
        buffer.write('Well-rounded fitness approach.');
        break;
        
      case UserType.beginner:
        buffer.write('Fitness beginner building foundational habits. ');
        buffer.write('Focus on consistency and proper form before specialization.');
        break;
        
      case UserType.unknown:
        buffer.write('User pattern unclear. More workouts needed for accurate classification.');
        break;
    }
    
    return buffer.toString();
  }
}

/// Internal class for workout pattern analysis
class _WorkoutAnalysis {
  final List<WorkoutWithDetails> workouts;
  
  // Exercise distribution
  final int totalExercises;
  final int strengthExercises;
  final int cardioExercises;
  final double strengthPercentage;
  final double cardioPercentage;
  
  // Workout frequency
  final double strengthWorkoutsPerWeek;
  final double cardioWorkoutsPerWeek;
  final bool hasBothWorkoutTypes;
  
  // Strength metrics
  final double avgVolumePerWorkout;
  final bool hasWeightProgression;
  final int muscleGroupVariety;
  
  // Cardio metrics
  final double avgCardioDuration;
  final bool hasDistanceTracking;
  final bool hasPaceTracking;
  
  // Efficiency
  final double efficiencyScore;

  _WorkoutAnalysis(this.workouts)
      : totalExercises = workouts.fold(0, (sum, w) => sum + w.exerciseEntries.length),
        strengthExercises = workouts.fold(0, (sum, w) => sum + _countStrengthExercises(w)),
        cardioExercises = workouts.fold(0, (sum, w) => sum + _countCardioExercises(w)),
        strengthPercentage = _calculatePercentage(workouts, _countStrengthExercises),
        cardioPercentage = _calculatePercentage(workouts, _countCardioExercises),
        strengthWorkoutsPerWeek = _calculateWorkoutsPerWeek(workouts, _isStrengthWorkout),
        cardioWorkoutsPerWeek = _calculateWorkoutsPerWeek(workouts, _isCardioWorkout),
        hasBothWorkoutTypes = _hasBothWorkoutTypes(workouts),
        avgVolumePerWorkout = _calculateAvgVolume(workouts),
        hasWeightProgression = _hasWeightProgression(workouts),
        muscleGroupVariety = _calculateMuscleGroupVariety(workouts),
        avgCardioDuration = _calculateAvgCardioDuration(workouts),
        hasDistanceTracking = _hasDistanceTracking(workouts),
        hasPaceTracking = _hasPaceTracking(workouts),
        efficiencyScore = _calculateEfficiencyScore(workouts);

  static int _countStrengthExercises(WorkoutWithDetails workout) {
    return workout.exerciseEntries.where((entryWithSets) {
      final exercise = _getExerciseForEntry(entryWithSets.entry);
      return exercise?.category == 'strength';
    }).length;
  }

  static int _countCardioExercises(WorkoutWithDetails workout) {
    return workout.exerciseEntries.where((entryWithSets) {
      final exercise = _getExerciseForEntry(entryWithSets.entry);
      return exercise?.category == 'cardio';
    }).length;
  }

  static double _calculatePercentage(List<WorkoutWithDetails> workouts, int Function(WorkoutWithDetails) counter) {
    final total = workouts.fold(0, (sum, w) => sum + counter(w));
    final allExercises = workouts.fold(0, (sum, w) => sum + w.exerciseEntries.length);
    return allExercises > 0 ? total / allExercises : 0.0;
  }

  static double _calculateWorkoutsPerWeek(List<WorkoutWithDetails> workouts, bool Function(WorkoutWithDetails) predicate) {
    final matchingWorkouts = workouts.where(predicate).length;
    final weeks = workouts.isEmpty ? 1 : math.max(1, workouts.length / 3.0); // Assume 3 workouts per week average
    return matchingWorkouts / weeks;
  }

  static bool _isStrengthWorkout(WorkoutWithDetails workout) {
    final strengthCount = _countStrengthExercises(workout);
    final totalCount = workout.exerciseEntries.length;
    return totalCount > 0 && strengthCount / totalCount > 0.5;
  }

  static bool _isCardioWorkout(WorkoutWithDetails workout) {
    final cardioCount = _countCardioExercises(workout);
    final totalCount = workout.exerciseEntries.length;
    return totalCount > 0 && cardioCount / totalCount > 0.5;
  }

  static bool _hasBothWorkoutTypes(List<WorkoutWithDetails> workouts) {
    final hasStrength = workouts.any(_isStrengthWorkout);
    final hasCardio = workouts.any(_isCardioWorkout);
    return hasStrength && hasCardio;
  }

  static double _calculateAvgVolume(List<WorkoutWithDetails> workouts) {
    if (workouts.isEmpty) return 0.0;
    
    double totalVolume = 0;
    int workoutCount = 0;
    
    for (final workout in workouts) {
      double workoutVolume = 0;
      
      for (final entryWithSets in workout.exerciseEntries) {
        final exercise = _getExerciseForEntry(entryWithSets.entry);
        if (exercise?.category == 'strength') {
          // Calculate volume from sets
          for (final set in entryWithSets.sets.where((s) => s.weight != null && s.reps != null)) {
            workoutVolume += (set.weight! * set.reps!);
          }
        }
      }
      
      if (workoutVolume > 0) {
        totalVolume += workoutVolume;
        workoutCount++;
      }
    }
    
    return workoutCount > 0 ? totalVolume / workoutCount : 0.0;
  }

  static bool _hasWeightProgression(List<WorkoutWithDetails> workouts) {
    // Simple check: look for increasing weights in same exercises
    final exerciseWeights = <String, List<double>>{};
    
    for (final workout in workouts) {
      for (final entryWithSets in workout.exerciseEntries) {
        final exercise = _getExerciseForEntry(entryWithSets.entry);
        if (exercise?.category == 'strength') {
          final name = exercise?.name ?? '';
          // Get max weight for this exercise in this workout
          final maxWeight = entryWithSets.sets
              .where((s) => s.weight != null)
              .fold<double>(0.0, (max, set) => math.max(max, set.weight!));
          
          if (maxWeight > 0) {
            exerciseWeights.putIfAbsent(name, () => []).add(maxWeight);
          }
        }
      }
    }
    
    // Check if any exercise shows progression
    for (final weights in exerciseWeights.values) {
      if (weights.length >= 2) {
        weights.sort();
        if (weights.last > weights.first * 1.05) { // 5% increase threshold
          return true;
        }
      }
    }
    
    return false;
  }

  static int _calculateMuscleGroupVariety(List<WorkoutWithDetails> workouts) {
    final muscleGroups = <String>{};
    
    for (final workout in workouts) {
      for (final entryWithSets in workout.exerciseEntries) {
        final exercise = _getExerciseForEntry(entryWithSets.entry);
        if (exercise?.muscleGroups != null && exercise!.muscleGroups!.isNotEmpty) {
          // muscleGroups is a string, split it by commas to get individual muscle groups
          final groups = exercise.muscleGroups!.split(',').map((g) => g.trim()).where((g) => g.isNotEmpty);
          muscleGroups.addAll(groups);
        }
      }
    }
    
    return muscleGroups.length;
  }

  static double _calculateAvgCardioDuration(List<WorkoutWithDetails> workouts) {
    if (workouts.isEmpty) return 0.0;
    
    double totalDuration = 0;
    int cardioCount = 0;
    
    for (final workout in workouts) {
      if (_isCardioWorkout(workout)) {
        totalDuration += workout.workout.duration?.toDouble() ?? 0;
        cardioCount++;
      }
    }
    
    return cardioCount > 0 ? totalDuration / cardioCount : 0.0;
  }

  static bool _hasDistanceTracking(List<WorkoutWithDetails> workouts) {
    for (final workout in workouts) {
      for (final entryWithSets in workout.exerciseEntries) {
        for (final set in entryWithSets.sets) {
          if (set.distance != null && set.distance! > 0) {
            return true;
          }
        }
      }
    }
    return false;
  }

  static bool _hasPaceTracking(List<WorkoutWithDetails> workouts) {
    for (final workout in workouts) {
      if (_isCardioWorkout(workout)) {
        for (final entryWithSets in workout.exerciseEntries) {
          for (final set in entryWithSets.sets) {
            if (set.distance != null && set.distance! > 0 && 
                (set.duration != null && set.duration! > 0)) {
              return true;
            }
          }
        }
      }
    }
    return false;
  }

  static double _calculateEfficiencyScore(List<WorkoutWithDetails> workouts) {
    if (workouts.isEmpty) return 0.0;
    
    double totalEfficiency = 0;
    int workoutCount = 0;
    
    for (final workout in workouts) {
      final duration = workout.workout.duration?.toDouble() ?? 0;
      final volume = _calculateWorkoutVolume(workout);
      
      if (duration > 0 && volume > 0) {
        // Efficiency: volume per minute
        totalEfficiency += volume / duration;
        workoutCount++;
      }
    }
    
    return workoutCount > 0 ? totalEfficiency / workoutCount : 0.0;
  }

  static double _calculateWorkoutVolume(WorkoutWithDetails workout) {
    double volume = 0;
    for (final entryWithSets in workout.exerciseEntries) {
      final exercise = _getExerciseForEntry(entryWithSets.entry);
      if (exercise?.category == 'strength') {
        // Calculate volume from sets
        for (final set in entryWithSets.sets.where((s) => s.weight != null && s.reps != null)) {
          volume += (set.weight! * set.reps!);
        }
      } else if (exercise?.category == 'cardio') {
        // For cardio, use duration as volume proxy
        volume += workout.workout.duration?.toDouble() ?? 0;
      }
    }
    return volume;
  }

  // Helper method to get exercise for an entry
  // In a real implementation, this would query the database
  // For now, we'll return a mock exercise based on the exercise ID
  static exercise_model.Exercise? _getExerciseForEntry(ExerciseEntry entry) {
    // This is a simplified version - in reality, you'd query the exercises table
    // For now, we'll determine category based on exercise ID patterns
    final id = entry.exerciseId.toLowerCase();
    
    if (id.contains('bench') || id.contains('squat') || id.contains('deadlift') ||
        id.contains('press') || id.contains('curl') || id.contains('row')) {
      return exercise_model.Exercise(
        id: entry.exerciseId,
        name: entry.exerciseId,
        category: 'strength',
        exerciseType: 'strength',
        description: '',
        instructions: '',
        equipment: null,
        muscleGroups: '',
        images: '',
        isUserCreated: false,
        isActive: true,
        createdAt: DateTime.now().millisecondsSinceEpoch ~/ 1000,
        updatedAt: DateTime.now().millisecondsSinceEpoch ~/ 1000,
      );
    } else if (id.contains('run') || id.contains('cycle') || id.contains('swim') ||
               id.contains('row') || id.contains('cardio')) {
      return exercise_model.Exercise(
        id: entry.exerciseId,
        name: entry.exerciseId,
        category: 'cardio',
        exerciseType: 'cardio',
        description: '',
        instructions: '',
        equipment: null,
        muscleGroups: '',
        images: '',
        isUserCreated: false,
        isActive: true,
        createdAt: DateTime.now().millisecondsSinceEpoch ~/ 1000,
        updatedAt: DateTime.now().millisecondsSinceEpoch ~/ 1000,
      );
    } else {
      // Default to bodyweight for unknown exercises
      return exercise_model.Exercise(
        id: entry.exerciseId,
        name: entry.exerciseId,
        category: 'bodyweight',
        exerciseType: 'bodyweight',
        description: '',
        instructions: '',
        equipment: null,
        muscleGroups: '',
        images: '',
        isUserCreated: false,
        isActive: true,
        createdAt: DateTime.now().millisecondsSinceEpoch ~/ 1000,
        updatedAt: DateTime.now().millisecondsSinceEpoch ~/ 1000,
      );
    }
  }
}
