import 'dart:convert';
import 'dart:math';
import 'package:workout_tracker/database/app_database.dart';
import 'package:workout_tracker/models/exercise.dart' as exercise_model;

/// Exercise Library Service
///
/// Manages exercise library data, search, filtering, and user preferences
/// Handles exercise data seeding and user notes management
class ExerciseLibraryService {
  final AppDatabase _database;

  ExerciseLibraryService({required AppDatabase database}) : _database = database;

  /// Get all exercises
  Future<List<Exercise>> getAllExercises() async {
    return await _database.exerciseDao.getAllExercises();
  }

  /// Get exercises by category
  Future<List<Exercise>> getExercisesByCategory(String category) async {
    return await _database.exerciseDao.getExercisesByCategory(category);
  }

  /// Search exercises by name or description
  Future<List<Exercise>> searchExercises(String query) async {
    if (query.trim().isEmpty) {
      return await getAllExercises();
    }

    return await _database.exerciseDao.searchExercises(query.trim());
  }

  /// Advanced search with fuzzy matching and multiple fields
  Future<List<Exercise>> advancedSearchExercises(ExerciseSearchCriteria criteria) async {
    var exercises = await getAllExercises();

    // Apply search query with fuzzy matching
    if (criteria.query?.isNotEmpty == true) {
      exercises = _applyFuzzySearch(exercises, criteria.query!);
    }

    // Apply category filter
    if (criteria.categories?.isNotEmpty == true) {
      exercises = exercises.where((e) =>
          criteria.categories!.contains(e.category)).toList();
    }

    // Apply muscle groups filter
    if (criteria.muscleGroups?.isNotEmpty == true) {
      exercises = exercises.where((exercise) {
        final exerciseMuscleGroups = _parseJsonList(exercise.muscleGroups);
        return criteria.muscleGroups!.any((mg) => exerciseMuscleGroups.contains(mg));
      }).toList();
    }

    // Apply equipment filter
    if (criteria.equipment?.isNotEmpty == true) {
      exercises = exercises.where((exercise) {
        if (exercise.equipment == null || exercise.equipment!.isEmpty) {
          return criteria.equipment!.contains('none');
        }
        final exerciseEquipment = _parseJsonList(exercise.equipment!);
        return criteria.equipment!.any((eq) => exerciseEquipment.contains(eq));
      }).toList();
    }

    // Apply difficulty filter - not supported in current model
    // TODO: Add difficulty field to Exercise model if needed
    if (criteria.difficultyLevels?.isNotEmpty == true) {
      // Skip difficulty filtering for now
    }

    // Apply equipment requirement filter
    if (criteria.requiresEquipment != null) {
      if (criteria.requiresEquipment!) {
        exercises = exercises.where((e) =>
            e.equipment != null && e.equipment!.isNotEmpty &&
            !_parseJsonList(e.equipment!).contains('none')).toList();
      } else {
        exercises = exercises.where((e) =>
            e.equipment == null || e.equipment!.isEmpty ||
            _parseJsonList(e.equipment!).contains('none')).toList();
      }
    }

    // Apply sorting
    exercises = _sortExercises(exercises, criteria.sortBy, criteria.sortAscending);

    // Apply pagination
    if (criteria.offset != null && criteria.limit != null) {
      final start = criteria.offset!;
      final end = min(start + criteria.limit!, exercises.length);
      exercises = exercises.sublist(start, end.clamp(0, exercises.length));
    }

    return exercises;
  }

  /// Apply fuzzy search to exercises
  List<Exercise> _applyFuzzySearch(List<Exercise> exercises, String query) {
    final queryLower = query.toLowerCase();
    final results = <Exercise, double>{};

    for (final exercise in exercises) {
      double score = 0.0;

      // Exact name match gets highest score
      if (exercise.name.toLowerCase() == queryLower) {
        score += 100.0;
      }
      // Name starts with query
      else if (exercise.name.toLowerCase().startsWith(queryLower)) {
        score += 50.0;
      }
      // Name contains query
      else if (exercise.name.toLowerCase().contains(queryLower)) {
        score += 25.0;
      }
      // Levenshtein distance for fuzzy matching
      else {
        final distance = _levenshteinDistance(queryLower, exercise.name.toLowerCase());
        final similarity = 1.0 - (distance / max(query.length, exercise.name.length));
        if (similarity > 0.6) { // Threshold for fuzzy matching
          score += similarity * 20.0;
        }
      }

      // Description matching
      if (exercise.description.toLowerCase().contains(queryLower)) {
        score += 15.0;
      }

      // Muscle group matching
      final muscleGroups = _parseJsonList(exercise.muscleGroups);
      if (muscleGroups.any((mg) => mg.toLowerCase().contains(queryLower))) {
        score += 10.0;
      }

      // Equipment matching
      if (exercise.equipment != null) {
        final equipment = _parseJsonList(exercise.equipment!);
        if (equipment.any((eq) => eq.toLowerCase().contains(queryLower))) {
          score += 5.0;
        }
      }

      if (score > 0) {
        results[exercise] = score;
      }
    }

    // Sort by score (descending) and return exercises
    final sortedResults = results.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));

    return sortedResults.map((e) => e.key).toList();
  }

  /// Calculate Levenshtein distance between two strings
  int _levenshteinDistance(String s1, String s2) {
    final len1 = s1.length;
    final len2 = s2.length;
    final matrix = List.generate(len1 + 1, (i) => List.filled(len2 + 1, 0));

    for (int i = 0; i <= len1; i++) {
      matrix[i][0] = i;
    }
    for (int j = 0; j <= len2; j++) {
      matrix[0][j] = j;
    }

    for (int i = 1; i <= len1; i++) {
      for (int j = 1; j <= len2; j++) {
        final cost = s1[i - 1] == s2[j - 1] ? 0 : 1;
        matrix[i][j] = min(
          matrix[i - 1][j] + 1, // deletion
          min(
            matrix[i][j - 1] + 1, // insertion
            matrix[i - 1][j - 1] + cost, // substitution
          ),
        );
      }
    }

    return matrix[len1][len2];
  }

  /// Sort exercises based on criteria
  List<Exercise> _sortExercises(List<Exercise> exercises, ExerciseSortBy sortBy, bool ascending) {
    exercises.sort((a, b) {
      int comparison;
      switch (sortBy) {
        case ExerciseSortBy.name:
          comparison = a.name.compareTo(b.name);
          break;
        case ExerciseSortBy.category:
          comparison = a.category.compareTo(b.category);
          break;
        case ExerciseSortBy.difficulty:
          // Not supported in current model - sort by name instead
          comparison = a.name.compareTo(b.name);
          break;
        case ExerciseSortBy.favorite:
          // Not supported in current model - sort by name instead
          comparison = a.name.compareTo(b.name);
          break;
        case ExerciseSortBy.recentlyUsed:
          // Not supported in current model - sort by creation date
          comparison = a.createdAt.compareTo(b.createdAt);
          break;
        case ExerciseSortBy.mostUsed:
          // Not supported in current model - sort by name instead
          comparison = a.name.compareTo(b.name);
          break;
      }
      return ascending ? comparison : -comparison;
    });
    return exercises;
  }

  /// Get search suggestions based on partial input
  Future<List<String>> getSearchSuggestions(String partialQuery, {int limit = 10}) async {
    if (partialQuery.length < 2) return [];

    final allExercises = await getAllExercises();
    final suggestions = <String>{};
    final queryLower = partialQuery.toLowerCase();

    for (final exercise in allExercises) {
      // Check exercise names
      if (exercise.name.toLowerCase().contains(queryLower)) {
        suggestions.add(exercise.name);
      }

      // Check muscle groups
      final muscleGroups = _parseJsonList(exercise.muscleGroups);
      for (final muscleGroup in muscleGroups) {
        if (muscleGroup.toLowerCase().startsWith(queryLower)) {
          suggestions.add(muscleGroup);
        }
      }

      // Check equipment
      if (exercise.equipment != null) {
        final equipment = _parseJsonList(exercise.equipment!);
        for (final eq in equipment) {
          if (eq.toLowerCase().startsWith(queryLower)) {
            suggestions.add(eq);
          }
        }
      }
    }

    final suggestionList = suggestions.toList()
      ..sort((a, b) => a.length.compareTo(b.length)); // Shorter suggestions first

    return suggestionList.take(limit).toList();
  }

  /// Save search history
  Future<void> saveSearchHistory(String userId, String query) async {
    // TODO: Implement search history storage
  }

  /// Get popular searches
  Future<List<String>> getPopularSearches({int limit = 10}) async {
    // TODO: Implement popular searches based on usage analytics
    return [
      'bench press',
      'squat',
      'deadlift',
      'bicep curl',
      'tricep dip',
      'lunge',
      'plank',
      'push up',
      'pull up',
      'burpee',
    ];
  }

  /// Get exercise by ID
  Future<Exercise?> getExerciseById(String exerciseId) async {
    return await _database.exerciseDao.getExerciseById(exerciseId);
  }

  /// Get exercises by muscle groups
  Future<List<Exercise>> getExercisesByMuscleGroups(List<String> muscleGroups) async {
    return await _database.exerciseDao.getExercisesByMuscleGroup(muscleGroups);
  }

  /// Get exercises with specific equipment
  Future<List<Exercise>> getExercisesByEquipment(List<String> equipment) async {
    // TODO: Implement equipment filtering in DAO
    final allExercises = await getAllExercises();
    return allExercises.where((exercise) {
      if (exercise.equipment == null || exercise.equipment!.isEmpty) {
        return equipment.contains('none');
      }

      final exerciseEquipment = List<String>.from(jsonDecode(exercise.equipment!));
      return exerciseEquipment.any((eq) => equipment.contains(eq));
    }).toList();
  }

  /// Get favorite exercises
  Future<List<Exercise>> getFavoriteExercises() async {
    // TODO: Implement favorites feature
    return await getAllExercises();
  }

  /// Update user notes for exercise
  Future<void> updateExerciseNotes(String exerciseId, String notes) async {
    await _database.exerciseDao.updateExerciseNotes(exerciseId, notes);
  }

  /// Get exercise with detailed information
  Future<ExerciseWithDetails?> getExerciseWithDetails(String exerciseId) async {
    final exercise = await getExerciseById(exerciseId);
    if (exercise == null) return null;

    // Parse JSON fields
    final instructions = _parseJsonList(exercise.instructions);
    final equipment = exercise.equipment != null
        ? _parseJsonList(exercise.equipment!)
        : <String>[];
    final muscleGroups = _parseJsonList(exercise.muscleGroups);
    final images = _parseJsonList(exercise.images);

    return ExerciseWithDetails(
      exercise: exercise,
      instructions: instructions,
      equipment: equipment,
      muscleGroups: muscleGroups,
      images: images,
    );
  }

  /// Parse JSON list safely
  List<String> _parseJsonList(String jsonString) {
    try {
      final dynamic parsed = jsonDecode(jsonString);
      if (parsed is List) {
        return parsed.map((item) => item.toString()).toList();
      }
      return [];
    } catch (e) {
      return [];
    }
  }

  /// Get all exercise categories
  List<exercise_model.ExerciseCategory> getAllCategories() {
    return exercise_model.ExerciseCategory.values;
  }

  /// Get all muscle groups
  List<String> getAllMuscleGroups() {
    return [
      'chest',
      'shoulders',
      'triceps',
      'biceps',
      'back',
      'quadriceps',
      'hamstrings',
      'glutes',
      'calves',
      'abs',
      'core',
      'cardio',
      'full_body',
    ];
  }

  /// Get all equipment types
  List<String> getAllEquipmentTypes() {
    return [
      'none',
      'barbell',
      'dumbbells',
      'bench',
      'squat_rack',
      'pull_up_bar',
      'dip_bars',
      'kettlebell',
      'resistance_bands',
      'medicine_ball',
      'jump_rope',
      'stationary_bike',
      'treadmill',
      'elliptical',
      'rowing_machine',
      'yoga_mat',
      'foam_roller',
      'timer',
      'outdoor_bike',
    ];
  }

  /// Get exercises for specific workout type
  Future<List<Exercise>> getExercisesForWorkoutType(WorkoutType workoutType) async {
    switch (workoutType) {
      case WorkoutType.strength:
        return await getExercisesByCategory('strength');
      case WorkoutType.cardio:
        return await getExercisesByCategory('cardio');
      case WorkoutType.bodyweight:
        return await getExercisesByCategory('bodyweight');
      case WorkoutType.mixed:
        return await getExercisesByCategory('strength');
      case WorkoutType.flexibility:
        return await getExercisesByCategory('flexibility');
    }
  }

  /// Get recommended exercises based on user history
  Future<List<Exercise>> getRecommendedExercises(String userId) async {
    // TODO: Implement recommendation algorithm based on user workout history
    return await getExercisesByCategory('strength');
  }

  /// Filter exercises with multiple criteria
  Future<List<Exercise>> filterExercises({
    String? category,
    List<String>? muscleGroups,
    List<String>? equipment,
    String? searchQuery,
    bool? requiresEquipment,
  }) async {
    var exercises = await getAllExercises();

    // Apply category filter
    if (category != null) {
      exercises = exercises.where((e) => e.category == category).toList();
    }

    // Apply muscle groups filter
    if (muscleGroups != null && muscleGroups.isNotEmpty) {
      exercises = exercises.where((exercise) {
        final exerciseMuscleGroups = _parseJsonList(exercise.muscleGroups);
        return muscleGroups.any((mg) => exerciseMuscleGroups.contains(mg));
      }).toList();
    }

    // Apply equipment filter
    if (equipment != null && equipment.isNotEmpty) {
      exercises = exercises.where((exercise) {
        if (exercise.equipment == null || exercise.equipment!.isEmpty) {
          return equipment.contains('none');
        }

        final exerciseEquipment = _parseJsonList(exercise.equipment!);
        return exerciseEquipment.any((eq) => equipment.contains(eq));
      }).toList();
    }

    // Apply equipment requirement filter
    if (requiresEquipment != null) {
      if (requiresEquipment!) {
        exercises = exercises.where((e) =>
            e.equipment != null && e.equipment!.isNotEmpty &&
            !_parseJsonList(e.equipment!).contains('none')).toList();
      } else {
        exercises = exercises.where((e) =>
            e.equipment == null || e.equipment!.isEmpty ||
            _parseJsonList(e.equipment!).contains('none')).toList();
      }
    }

    // Apply search query
    if (searchQuery != null && searchQuery.trim().isNotEmpty) {
      final query = searchQuery.trim().toLowerCase();
      exercises = exercises.where((e) =>
          e.name.toLowerCase().contains(query) ||
          e.description.toLowerCase().contains(query)).toList();
    }

    return exercises;
  }

  /// Get exercise statistics
  Future<ExerciseStatistics> getExerciseStatistics() async {
    final allExercises = await getAllExercises();

    final categoryCounts = <String, int>{};
    final muscleGroupCounts = <String, int>{};
    final equipmentCounts = <String, int>{};

    for (final exercise in allExercises) {
      // Count categories
      categoryCounts[exercise.category] =
          (categoryCounts[exercise.category] ?? 0) + 1;

      // Count muscle groups
      final muscleGroups = _parseJsonList(exercise.muscleGroups);
      for (final muscleGroup in muscleGroups) {
        muscleGroupCounts[muscleGroup] =
            (muscleGroupCounts[muscleGroup] ?? 0) + 1;
      }

      // Count equipment
      if (exercise.equipment != null && exercise.equipment!.isNotEmpty) {
        final equipment = _parseJsonList(exercise.equipment!);
        for (final eq in equipment) {
          equipmentCounts[eq] = (equipmentCounts[eq] ?? 0) + 1;
        }
      }
    }

    return ExerciseStatistics(
      totalExercises: allExercises.length,
      categoryCounts: categoryCounts,
      muscleGroupCounts: muscleGroupCounts,
      equipmentCounts: equipmentCounts,
    );
  }

  /// Initialize exercise library (call on first app launch)
  Future<void> initializeExerciseLibrary() async {
    final exercises = await getAllExercises();
    if (exercises.isEmpty) {
      // Database should have been seeded during migration
      // If empty, there might be an issue
      print('Warning: Exercise library is empty');
    }
  }
}

/// Exercise with detailed parsed information
class ExerciseWithDetails {
  final Exercise exercise;
  final List<String> instructions;
  final List<String> equipment;
  final List<String> muscleGroups;
  final List<String> images;

  ExerciseWithDetails({
    required this.exercise,
    required this.instructions,
    required this.equipment,
    required this.muscleGroups,
    required this.images,
  });

  exercise_model.ExerciseCategory get category => exercise_model.ExerciseCategory.fromString(exercise.category);

  bool get hasEquipment => equipment.isNotEmpty && !equipment.contains('none');

  String get equipmentDisplay => hasEquipment
      ? equipment.where((e) => e != 'none').join(', ')
      : 'None';
}

/// Workout types for exercise recommendations
enum WorkoutType {
  strength,
  cardio,
  bodyweight,
  mixed,
  flexibility;
}

/// Exercise library statistics
class ExerciseStatistics {
  final int totalExercises;
  final Map<String, int> categoryCounts;
  final Map<String, int> muscleGroupCounts;
  final Map<String, int> equipmentCounts;

  ExerciseStatistics({
    required this.totalExercises,
    required this.categoryCounts,
    required this.muscleGroupCounts,
    required this.equipmentCounts,
  });

  int getCategoryCount(String category) => categoryCounts[category] ?? 0;
  int getMuscleGroupCount(String muscleGroup) => muscleGroupCounts[muscleGroup] ?? 0;
  int getEquipmentCount(String equipment) => equipmentCounts[equipment] ?? 0;
}

/// Exercise search criteria
class ExerciseSearchCriteria {
  final String? query;
  final List<String>? categories;
  final List<String>? muscleGroups;
  final List<String>? equipment;
  final List<ExerciseDifficulty>? difficultyLevels;
  final bool? requiresEquipment;
  final ExerciseSortBy sortBy;
  final bool sortAscending;
  final int? limit;
  final int? offset;

  const ExerciseSearchCriteria({
    this.query,
    this.categories,
    this.muscleGroups,
    this.equipment,
    this.difficultyLevels,
    this.requiresEquipment,
    this.sortBy = ExerciseSortBy.name,
    this.sortAscending = true,
    this.limit,
    this.offset,
  });

  ExerciseSearchCriteria copyWith({
    String? query,
    List<String>? categories,
    List<String>? muscleGroups,
    List<String>? equipment,
    List<ExerciseDifficulty>? difficultyLevels,
    bool? requiresEquipment,
    ExerciseSortBy? sortBy,
    bool? sortAscending,
    int? limit,
    int? offset,
  }) {
    return ExerciseSearchCriteria(
      query: query ?? this.query,
      categories: categories ?? this.categories,
      muscleGroups: muscleGroups ?? this.muscleGroups,
      equipment: equipment ?? this.equipment,
      difficultyLevels: difficultyLevels ?? this.difficultyLevels,
      requiresEquipment: requiresEquipment ?? this.requiresEquipment,
      sortBy: sortBy ?? this.sortBy,
      sortAscending: sortAscending ?? this.sortAscending,
      limit: limit ?? this.limit,
      offset: offset ?? this.offset,
    );
  }
}

/// Exercise sorting options
enum ExerciseSortBy {
  name,
  category,
  difficulty,
  favorite,
  recentlyUsed,
  mostUsed,
}

/// Exercise difficulty levels
enum ExerciseDifficulty {
  beginner,
  intermediate,
  advanced,
  expert,
}
