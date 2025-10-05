import 'dart:math';
import 'package:flutter/foundation.dart';
import 'package:workout_tracker/models/exercise_entry.dart';
import 'package:workout_tracker/models/workout.dart';
import 'package:workout_tracker/models/exercise.dart';

/// Workout naming strategies
enum WorkoutNamingStrategy {
  /// Generate name based on primary muscle groups
  muscleGroups,

  /// Generate name based on exercise types (strength, cardio, etc.)
  exerciseTypes,

  /// Generate name based on workout duration and intensity
  durationBased,

  /// Generate creative thematic names
  thematic,

  /// Generate simple descriptive names
  descriptive,

  /// Use smart combination of multiple strategies
  smart,
}

/// Workout naming configuration
class WorkoutNamingConfig {
  /// Preferred naming strategy
  final WorkoutNamingStrategy strategy;

  /// Whether to include duration in names
  final bool includeDuration;

  /// Whether to include exercise count in names
  final bool includeExerciseCount;

  /// Whether to use creative names
  final bool useCreativeNames;

  /// Maximum name length
  final int maxNameLength;

  /// Custom naming patterns
  final List<String> customPatterns;

  const WorkoutNamingConfig({
    this.strategy = WorkoutNamingStrategy.smart,
    this.includeDuration = true,
    this.includeExerciseCount = true,
    this.useCreativeNames = true,
    this.maxNameLength = 50,
    this.customPatterns = const [],
  });

  WorkoutNamingConfig copyWith({
    WorkoutNamingStrategy? strategy,
    bool? includeDuration,
    bool? includeExerciseCount,
    bool? useCreativeNames,
    int? maxNameLength,
    List<String>? customPatterns,
  }) {
    return WorkoutNamingConfig(
      strategy: strategy ?? this.strategy,
      includeDuration: includeDuration ?? this.includeDuration,
      includeExerciseCount: includeExerciseCount ?? this.includeExerciseCount,
      useCreativeNames: useCreativeNames ?? this.useCreativeNames,
      maxNameLength: maxNameLength ?? this.maxNameLength,
      customPatterns: customPatterns ?? this.customPatterns,
    );
  }
}

/// Workout name suggestion
class WorkoutNameSuggestion {
  final String name;
  final WorkoutNamingStrategy strategy;
  final double confidence;
  final String? reasoning;

  const WorkoutNameSuggestion({
    required this.name,
    required this.strategy,
    required this.confidence,
    this.reasoning,
  });
}

/// Workout analysis data
class WorkoutAnalysis {
  final Set<String> primaryMuscleGroups;
  final Set<String> secondaryMuscleGroups;
  final Map<String, int> exerciseTypes;
  final int totalExercises;
  final int totalSets;
  final Duration duration;
  final double totalVolume;
  final String difficulty;
  final bool isFullBody;
  final bool isCardioHeavy;
  final bool isStrengthHeavy;

  const WorkoutAnalysis({
    required this.primaryMuscleGroups,
    required this.secondaryMuscleGroups,
    required this.exerciseTypes,
    required this.totalExercises,
    required this.totalSets,
    required this.duration,
    required this.totalVolume,
    required this.difficulty,
    required this.isFullBody,
    required this.isCardioHeavy,
    required this.isStrengthHeavy,
  });
}

/// Workout naming service
class WorkoutNamingService {
  WorkoutNamingService._();

  static final WorkoutNamingService _instance = WorkoutNamingService._();
  static WorkoutNamingService get instance => _instance;

  WorkoutNamingConfig _config = const WorkoutNamingConfig();

  /// Current configuration
  WorkoutNamingConfig get config => _config;

  /// Update configuration
  void updateConfig(WorkoutNamingConfig config) {
    _config = config;
    debugPrint('🏷️ Workout naming config updated: ${config.strategy}');
  }

  /// Generate workout name based on analysis
  String generateWorkoutName(Workout workout, List<ExerciseEntry> exerciseEntries, [List<Exercise>? exercises]) {
    try {
      final analysis = _analyzeWorkout(workout, exerciseEntries, exercises);
      final suggestions = _generateSuggestions(analysis);

      // Select best suggestion based on strategy and confidence
      final bestSuggestion = _selectBestSuggestion(suggestions);

      return _truncateName(bestSuggestion.name);
    } catch (e) {
      debugPrint('❌ Error generating workout name: $e');
      return _generateFallbackName(workout);
    }
  }

  /// Generate multiple name suggestions
  List<WorkoutNameSuggestion> generateNameSuggestions(
    Workout workout,
    List<ExerciseEntry> exerciseEntries, [
    List<Exercise>? exercises,
  ]) {
    try {
      final analysis = _analyzeWorkout(workout, exerciseEntries, exercises);
      return _generateSuggestions(analysis);
    } catch (e) {
      debugPrint('❌ Error generating name suggestions: $e');
      return [
        WorkoutNameSuggestion(
          name: _generateFallbackName(workout),
          strategy: WorkoutNamingStrategy.descriptive,
          confidence: 0.5,
          reasoning: 'Fallback name due to error',
        ),
      ];
    }
  }

  /// Analyze workout to extract meaningful data
  WorkoutAnalysis _analyzeWorkout(
    Workout workout,
    List<ExerciseEntry> exerciseEntries,
    List<Exercise>? exercises,
  ) {
    final primaryMuscleGroups = <String>{};
    final secondaryMuscleGroups = <String>{};
    final exerciseTypes = <String, int>{};

    int totalSets = 0;
    double totalVolume = 0;

    // Create exercise lookup map
    final exerciseMap = <String, Exercise>{};
    if (exercises != null) {
      for (final exercise in exercises) {
        exerciseMap[exercise.id] = exercise;
      }
    }

    // Analyze each exercise entry
    for (final entry in exerciseEntries) {
      final exercise = exerciseMap[entry.exerciseId];

      if (exercise != null) {
        // Count exercise types
        final type = exercise.category.toLowerCase();
        exerciseTypes[type] = (exerciseTypes[type] ?? 0) + 1;

        // Collect muscle groups
        if (exercise.muscleGroups.isNotEmpty) {
          primaryMuscleGroups.addAll(exercise.muscleGroups);
        }

        // Calculate volume
        for (final set in entry.sets) {
          totalSets++;
          if (set.weight != null && set.reps != null) {
            totalVolume += (set.weight! * set.reps!);
          }
        }
      } else {
        // Fallback for unknown exercises
        exerciseTypes['unknown'] = (exerciseTypes['unknown'] ?? 0) + 1;
      }
    }

    // Determine workout characteristics
    final isFullBody = primaryMuscleGroups.length >= 4;
    final isCardioHeavy = (exerciseTypes['cardio'] ?? 0) > (exerciseTypes['strength'] ?? 0);
    final isStrengthHeavy = (exerciseTypes['strength'] ?? 0) > (exerciseTypes['cardio'] ?? 0);

    // Determine difficulty based on volume and duration
    String difficulty = 'beginner';
    if (totalVolume > 5000 || workout.duration?.inMinutes ?? 0 > 60) {
      difficulty = 'advanced';
    } else if (totalVolume > 2000 || workout.duration?.inMinutes ?? 0 > 30) {
      difficulty = 'intermediate';
    }

    return WorkoutAnalysis(
      primaryMuscleGroups: primaryMuscleGroups,
      secondaryMuscleGroups: secondaryMuscleGroups,
      exerciseTypes: exerciseTypes,
      totalExercises: exerciseEntries.length,
      totalSets: totalSets,
      duration: workout.duration ?? Duration.zero,
      totalVolume: totalVolume,
      difficulty: difficulty,
      isFullBody: isFullBody,
      isCardioHeavy: isCardioHeavy,
      isStrengthHeavy: isStrengthHeavy,
    );
  }

  /// Generate name suggestions based on different strategies
  List<WorkoutNameSuggestion> _generateSuggestions(WorkoutAnalysis analysis) {
    final suggestions = <WorkoutNameSuggestion>[];

    // Muscle group based names
    suggestions.addAll(_generateMuscleGroupNames(analysis));

    // Exercise type based names
    suggestions.addAll(_generateExerciseTypeNames(analysis));

    // Duration based names
    suggestions.addAll(_generateDurationBasedNames(analysis));

    // Thematic names
    if (_config.useCreativeNames) {
      suggestions.addAll(_generateThematicNames(analysis));
    }

    // Descriptive names
    suggestions.addAll(_generateDescriptiveNames(analysis));

    // Smart combination
    suggestions.addAll(_generateSmartNames(analysis));

    // Sort by confidence and return top suggestions
    suggestions.sort((a, b) => b.confidence.compareTo(a.confidence));
    return suggestions.take(8).toList();
  }

  /// Generate muscle group based names
  List<WorkoutNameSuggestion> _generateMuscleGroupNames(WorkoutAnalysis analysis) {
    final suggestions = <WorkoutNameSuggestion>[];
    final muscles = analysis.primaryMuscleGroups.toList();

    if (muscles.isEmpty) return suggestions;

    // Single muscle focus
    if (muscles.length == 1) {
      final muscle = muscles.first;
      suggestions.add(WorkoutNameSuggestion(
        name: _capitalizeFirst(muscle) + ' Workout',
        strategy: WorkoutNamingStrategy.muscleGroups,
        confidence: 0.9,
        reasoning: 'Single muscle group focus',
      ));
    }

    // Two muscle groups
    if (muscles.length == 2) {
      suggestions.add(WorkoutNameSuggestion(
        name: '${_capitalizeFirst(muscles[0])} & ${_capitalizeFirst(muscles[1])}',
        strategy: WorkoutNamingStrategy.muscleGroups,
        confidence: 0.85,
        reasoning: 'Two muscle group combination',
      ));
    }

    // Upper/Lower body split
    final upperBody = ['chest', 'shoulders', 'triceps', 'biceps', 'back'];
    final lowerBody = ['legs', 'glutes', 'quads', 'hamstrings', 'calves'];

    final hasUpper = muscles.any((m) => upperBody.contains(m.toLowerCase()));
    final hasLower = muscles.any((m) => lowerBody.contains(m.toLowerCase()));

    if (hasUpper && hasLower) {
      suggestions.add(WorkoutNameSuggestion(
        name: 'Upper & Lower Body',
        strategy: WorkoutNamingStrategy.muscleGroups,
        confidence: 0.8,
        reasoning: 'Upper and lower body combination',
      ));
    } else if (hasUpper) {
      suggestions.add(WorkoutNameSuggestion(
        name: 'Upper Body Power',
        strategy: WorkoutNamingStrategy.muscleGroups,
        confidence: 0.8,
        reasoning: 'Upper body focus',
      ));
    } else if (hasLower) {
      suggestions.add(WorkoutNameSuggestion(
        name: 'Lower Body Blast',
        strategy: WorkoutNamingStrategy.muscleGroups,
        confidence: 0.8,
        reasoning: 'Lower body focus',
      ));
    }

    // Full body
    if (analysis.isFullBody) {
      suggestions.add(WorkoutNameSuggestion(
        name: 'Full Body Crusher',
        strategy: WorkoutNamingStrategy.muscleGroups,
        confidence: 0.75,
        reasoning: 'Full body workout',
      ));
    }

    return suggestions;
  }

  /// Generate exercise type based names
  List<WorkoutNameSuggestion> _generateExerciseTypeNames(WorkoutAnalysis analysis) {
    final suggestions = <WorkoutNameSuggestion>[];
    final types = analysis.exerciseTypes;

    // Strength focused
    if (analysis.isStrengthHeavy) {
      suggestions.add(WorkoutNameSuggestion(
        name: 'Strength Training',
        strategy: WorkoutNamingStrategy.exerciseTypes,
        confidence: 0.8,
        reasoning: 'Strength focused workout',
      ));

      if (analysis.totalVolume > 3000) {
        suggestions.add(WorkoutNameSuggestion(
          name: 'Heavy Lifting Day',
          strategy: WorkoutNamingStrategy.exerciseTypes,
          confidence: 0.85,
          reasoning: 'High volume strength workout',
        ));
      }
    }

    // Cardio focused
    if (analysis.isCardioHeavy) {
      suggestions.add(WorkoutNameSuggestion(
        name: 'Cardio Session',
        strategy: WorkoutNamingStrategy.exerciseTypes,
        confidence: 0.8,
        reasoning: 'Cardio focused workout',
      ));

      if (analysis.duration.inMinutes > 30) {
        suggestions.add(WorkoutNameSuggestion(
          name: 'Endurance Training',
          strategy: WorkoutNamingStrategy.exerciseTypes,
          confidence: 0.85,
          reasoning: 'Long duration cardio',
        ));
      }
    }

    // Mixed workout
    if (types.containsKey('strength') && types.containsKey('cardio')) {
      suggestions.add(WorkoutNameSuggestion(
        name: 'Hybrid Training',
        strategy: WorkoutNamingStrategy.exerciseTypes,
        confidence: 0.75,
        reasoning: 'Strength and cardio combination',
      ));
    }

    // HIIT
    if (types.containsKey('hiit')) {
      suggestions.add(WorkoutNameSuggestion(
        name: 'HIIT Session',
        strategy: WorkoutNamingStrategy.exerciseTypes,
        confidence: 0.9,
        reasoning: 'High intensity interval training',
      ));
    }

    return suggestions;
  }

  /// Generate duration based names
  List<WorkoutNameSuggestion> _generateDurationBasedNames(WorkoutAnalysis analysis) {
    final suggestions = <WorkoutNameSuggestion>[];
    final minutes = analysis.duration.inMinutes;

    if (minutes == 0) return suggestions;

    // Quick workout
    if (minutes <= 20) {
      suggestions.add(WorkoutNameSuggestion(
        name: 'Quick Workout',
        strategy: WorkoutNamingStrategy.durationBased,
        confidence: 0.7,
        reasoning: 'Short duration workout',
      ));
    }

    // Standard workout
    if (minutes >= 30 && minutes <= 60) {
      suggestions.add(WorkoutNameSuggestion(
        name: 'Standard Session',
        strategy: WorkoutNamingStrategy.durationBased,
        confidence: 0.6,
        reasoning: 'Standard duration workout',
      ));
    }

    // Long workout
    if (minutes > 60) {
      suggestions.add(WorkoutNameSuggestion(
        name: 'Extended Session',
        strategy: WorkoutNamingStrategy.durationBased,
        confidence: 0.7,
        reasoning: 'Long duration workout',
      ));
    }

    // Add duration to name if configured
    if (_config.includeDuration) {
      suggestions.add(WorkoutNameSuggestion(
        name: '${minutes} Minute Workout',
        strategy: WorkoutNamingStrategy.durationBased,
        confidence: 0.5,
        reasoning: 'Duration based naming',
      ));
    }

    return suggestions;
  }

  /// Generate thematic creative names
  List<WorkoutNameSuggestion> _generateThematicNames(WorkoutAnalysis analysis) {
    final suggestions = <WorkoutNameSuggestion>[];

    // Power themed
    if (analysis.isStrengthHeavy) {
      final powerNames = [
        'Power Hour',
        'Iron Paradise',
        'Strength Forge',
        'Muscle Factory',
        'Powerhouse Session',
      ];

      for (final name in powerNames) {
        suggestions.add(WorkoutNameSuggestion(
          name: name,
          strategy: WorkoutNamingStrategy.thematic,
          confidence: 0.6 + Random().nextDouble() * 0.2,
          reasoning: 'Creative strength themed name',
        ));
      }
    }

    // Speed themed
    if (analysis.isCardioHeavy) {
      final speedNames = [
        'Velocity Training',
        'Cardio Blast',
        'Speed Session',
        'Endurance Elite',
        'Cardio Thunder',
      ];

      for (final name in speedNames) {
        suggestions.add(WorkoutNameSuggestion(
          name: name,
          strategy: WorkoutNamingStrategy.thematic,
          confidence: 0.6 + Random().nextDouble() * 0.2,
          reasoning: 'Creative cardio themed name',
        ));
      }
    }

    // Intensity themed
    if (analysis.difficulty == 'advanced') {
      suggestions.add(WorkoutNameSuggestion(
        name: 'Beast Mode Session',
        strategy: WorkoutNamingStrategy.thematic,
        confidence: 0.7,
        reasoning: 'High intensity themed name',
      ));
    }

    return suggestions;
  }

  /// Generate descriptive names
  List<WorkoutNameSuggestion> _generateDescriptiveNames(WorkoutAnalysis analysis) {
    final suggestions = <WorkoutNameSuggestion>[];

    // Basic descriptive name
    String baseName = 'Workout';

    if (analysis.totalExercises > 0) {
      baseName = '${analysis.totalExercises} Exercise${analysis.totalExercises == 1 ? '' : 's'}';
    }

    suggestions.add(WorkoutNameSuggestion(
      name: baseName,
      strategy: WorkoutNamingStrategy.descriptive,
      confidence: 0.5,
      reasoning: 'Basic descriptive name',
    ));

    // Add exercise count if configured
    if (_config.includeExerciseCount && analysis.totalExercises > 1) {
      suggestions.add(WorkoutNameSuggestion(
        name: '${analysis.totalExercises} Exercise Workout',
        strategy: WorkoutNamingStrategy.descriptive,
        confidence: 0.6,
        reasoning: 'Exercise count based name',
      ));
    }

    // Add set count
    if (analysis.totalSets > 0) {
      suggestions.add(WorkoutNameSuggestion(
        name: '${analysis.totalSets} Set Workout',
        strategy: WorkoutNamingStrategy.descriptive,
        confidence: 0.5,
        reasoning: 'Set count based name',
      ));
    }

    return suggestions;
  }

  /// Generate smart combination names
  List<WorkoutNameSuggestion> _generateSmartNames(WorkoutAnalysis analysis) {
    final suggestions = <WorkoutNameSuggestion>[];

    // Combine muscle group + intensity
    if (analysis.primaryMuscleGroups.isNotEmpty) {
      final muscle = analysis.primaryMuscleGroups.first;
      String intensity = 'Basic';

      if (analysis.difficulty == 'advanced') {
        intensity = 'Intense';
      } else if (analysis.difficulty == 'intermediate') {
        intensity = 'Moderate';
      }

      suggestions.add(WorkoutNameSuggestion(
        name: '${intensity} ${_capitalizeFirst(muscle)}',
        strategy: WorkoutNamingStrategy.smart,
        confidence: 0.85,
        reasoning: 'Muscle group + intensity combination',
      ));
    }

    // Combine type + duration
    if (analysis.duration.inMinutes > 0) {
      String type = 'Workout';

      if (analysis.isStrengthHeavy) {
        type = 'Strength';
      } else if (analysis.isCardioHeavy) {
        type = 'Cardio';
      }

      suggestions.add(WorkoutNameSuggestion(
        name: '${analysis.duration.inMinutes} Min ${type}',
        strategy: WorkoutNamingStrategy.smart,
        confidence: 0.8,
        reasoning: 'Type + duration combination',
      ));
    }

    // Combine exercise count + focus
    if (analysis.totalExercises > 0) {
      String focus = 'Workout';

      if (analysis.isFullBody) {
        focus = 'Full Body';
      } else if (analysis.primaryMuscleGroups.length == 1) {
        focus = _capitalizeFirst(analysis.primaryMuscleGroups.first);
      }

      suggestions.add(WorkoutNameSuggestion(
        name: '${analysis.totalExercises} Exercise ${focus}',
        strategy: WorkoutNamingStrategy.smart,
        confidence: 0.75,
        reasoning: 'Exercise count + focus combination',
      ));
    }

    return suggestions;
  }

  /// Select best suggestion based on strategy and confidence
  WorkoutNameSuggestion _selectBestSuggestion(List<WorkoutNameSuggestion> suggestions) {
    if (suggestions.isEmpty) {
      return const WorkoutNameSuggestion(
        name: 'Workout',
        strategy: WorkoutNamingStrategy.descriptive,
        confidence: 0.1,
        reasoning: 'No suggestions available',
      );
    }

    // Filter by preferred strategy
    final strategySuggestions = suggestions
        .where((s) => s.strategy == _config.strategy)
        .toList();

    if (strategySuggestions.isNotEmpty) {
      return strategySuggestions.first;
    }

    // Fallback to highest confidence
    return suggestions.first;
  }

  /// Generate fallback name
  String _generateFallbackName(Workout workout) {
    if (workout.name.isNotEmpty && workout.name != 'Untitled Workout') {
      return workout.name;
    }

    final timestamp = DateTime.now();
    final hour = timestamp.hour;

    if (hour < 12) {
      return 'Morning Workout';
    } else if (hour < 17) {
      return 'Afternoon Workout';
    } else {
      return 'Evening Workout';
    }
  }

  /// Truncate name to maximum length
  String _truncateName(String name) {
    if (name.length <= _config.maxNameLength) {
      return name;
    }

    return name.substring(0, _config.maxNameLength - 3) + '...';
  }

  /// Capitalize first letter of string
  String _capitalizeFirst(String text) {
    if (text.isEmpty) return text;
    return text[0].toUpperCase() + text.substring(1).toLowerCase();
  }
}