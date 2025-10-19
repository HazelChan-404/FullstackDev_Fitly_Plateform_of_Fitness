import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:workout_tracker/services/exercise_library.dart' as exercise_lib;
import 'package:workout_tracker/services/statistics_service.dart' as stats;
import 'package:workout_tracker/database/app_database.dart';
import 'package:workout_tracker/models/exercise.dart' as exercise_model;
import 'package:workout_tracker/providers/database_providers.dart';
import 'package:workout_tracker/providers/workout_providers.dart';

/// Provider for ExerciseLibraryService
final exerciseLibraryServiceProvider = Provider<exercise_lib.ExerciseLibraryService>((ref) {
  final database = ref.watch(databaseProvider);
  return exercise_lib.ExerciseLibraryService(database: database);
});

/// Provider for all exercises
final allExercisesProvider = FutureProvider<List<exercise_model.Exercise>>((ref) async {
  final exerciseLibrary = ref.watch(exerciseLibraryServiceProvider);
  final exercises = await exerciseLibrary.getAllExercises();
  return exercises.map((e) => exercise_model.Exercise.fromTableData(e)).toList();
});

/// Provider for exercises by category
final exercisesByCategoryProvider = FutureProvider.family<List<exercise_model.Exercise>, String>((ref, category) async {
  final exerciseLibrary = ref.watch(exerciseLibraryServiceProvider);
  final exercises = await exerciseLibrary.getExercisesByCategory(category);
  return exercises.map((e) => exercise_model.Exercise.fromTableData(e)).toList();
});

/// Provider for exercise search results
final exerciseSearchProvider = FutureProvider.family<List<exercise_model.Exercise>, String>((ref, query) async {
  final exerciseLibrary = ref.watch(exerciseLibraryServiceProvider);
  final exercises = await exerciseLibrary.searchExercises(query);
  return exercises.map((e) => exercise_model.Exercise.fromTableData(e)).toList();
});

/// Provider for advanced exercise search with multiple criteria
final advancedExerciseSearchProvider = FutureProvider.family<List<exercise_model.Exercise>, exercise_lib.ExerciseSearchCriteria>((ref, criteria) async {
  final exerciseLibrary = ref.watch(exerciseLibraryServiceProvider);
  final exercises = await exerciseLibrary.advancedSearchExercises(criteria);
  return exercises.map((e) => exercise_model.Exercise.fromTableData(e)).toList();
});

/// Provider for search suggestions
final searchSuggestionsProvider = FutureProvider.family<List<String>, String>((ref, partialQuery) async {
  final exerciseLibrary = ref.watch(exerciseLibraryServiceProvider);
  return await exerciseLibrary.getSearchSuggestions(partialQuery);
});

/// Provider for popular searches
final popularSearchesProvider = FutureProvider<List<String>>((ref) async {
  final exerciseLibrary = ref.watch(exerciseLibraryServiceProvider);
  return await exerciseLibrary.getPopularSearches();
});

/// Provider for exercise details by ID
final exerciseByIdProvider = FutureProvider.family<exercise_model.Exercise?, String>((ref, exerciseId) async {
  final exerciseLibrary = ref.watch(exerciseLibraryServiceProvider);
  final exercise = await exerciseLibrary.getExerciseById(exerciseId);
  return exercise != null ? exercise_model.Exercise.fromTableData(exercise) : null;
});

/// Provider for exercise with detailed information
final exerciseWithDetailsProvider = FutureProvider.family<exercise_lib.ExerciseWithDetails?, String>((ref, exerciseId) async {
  final exerciseLibrary = ref.watch(exerciseLibraryServiceProvider);
  return await exerciseLibrary.getExerciseWithDetails(exerciseId);
});

/// Provider for exercises by muscle groups
final exercisesByMuscleGroupsProvider = FutureProvider.family<List<exercise_model.Exercise>, List<String>>((ref, muscleGroups) async {
  final exerciseLibrary = ref.watch(exerciseLibraryServiceProvider);
  final exercises = await exerciseLibrary.getExercisesByMuscleGroups(muscleGroups);
  return exercises.map((e) => exercise_model.Exercise.fromTableData(e)).toList();
});

/// Provider for exercises by equipment
final exercisesByEquipmentProvider = FutureProvider.family<List<exercise_model.Exercise>, List<String>>((ref, equipment) async {
  final exerciseLibrary = ref.watch(exerciseLibraryServiceProvider);
  final exercises = await exerciseLibrary.getExercisesByEquipment(equipment);
  return exercises.map((e) => exercise_model.Exercise.fromTableData(e)).toList();
});

/// Provider for favorite exercises
final favoriteExercisesProvider = FutureProvider<List<exercise_model.Exercise>>((ref) async {
  final exerciseLibrary = ref.watch(exerciseLibraryServiceProvider);
  final exercises = await exerciseLibrary.getFavoriteExercises();
  return exercises.map((e) => exercise_model.Exercise.fromTableData(e)).toList();
});

/// Provider for exercises by workout type
final exercisesByWorkoutTypeProvider = FutureProvider.family<List<exercise_model.Exercise>, exercise_lib.WorkoutType>((ref, workoutType) async {
  final exerciseLibrary = ref.watch(exerciseLibraryServiceProvider);
  final exercises = await exerciseLibrary.getExercisesForWorkoutType(workoutType);
  return exercises.map((e) => exercise_model.Exercise.fromTableData(e)).toList();
});

/// Provider for recommended exercises
final recommendedExercisesProvider = FutureProvider<List<exercise_model.Exercise>>((ref) async {
  final exerciseLibrary = ref.watch(exerciseLibraryServiceProvider);
  final currentUserId = ref.watch(currentUserIdProvider);

  if (currentUserId == null) return [];

  final exercises = await exerciseLibrary.getRecommendedExercises(currentUserId);
  return exercises.map((e) => exercise_model.Exercise.fromTableData(e)).toList();
});

/// Provider for exercise statistics
final exerciseStatisticsProvider = FutureProvider.family<stats.ExerciseStatistics, String>((ref, exerciseId) async {
  final statisticsService = ref.watch(statisticsServiceProvider);
  final currentUserId = ref.watch(currentUserIdProvider);

  if (currentUserId == null) {
    return stats.ExerciseStatistics.empty(exerciseId);
  }

  return await statisticsService.getExerciseStatistics(currentUserId, exerciseId);
});

/// Provider for exercise statistics with date range
final exerciseStatisticsWithRangeProvider = FutureProvider.family<stats.ExerciseStatistics, ExerciseStatisticsParams>((ref, params) async {
  final statisticsService = ref.watch(statisticsServiceProvider);
  final currentUserId = ref.watch(currentUserIdProvider);

  if (currentUserId == null) {
    return stats.ExerciseStatistics.empty(params.exerciseId);
  }

  return await statisticsService.getExerciseStatistics(
    currentUserId,
    params.exerciseId,
    startDate: params.startDate,
    endDate: params.endDate,
  );
});

/// Parameters for exercise statistics query
class ExerciseStatisticsParams {
  final String exerciseId;
  final DateTime? startDate;
  final DateTime? endDate;

  const ExerciseStatisticsParams({
    required this.exerciseId,
    this.startDate,
    this.endDate,
  });

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is ExerciseStatisticsParams &&
        other.exerciseId == exerciseId &&
        other.startDate == startDate &&
        other.endDate == endDate;
  }

  @override
  int get hashCode => exerciseId.hashCode ^ startDate.hashCode ^ endDate.hashCode;
}

/// Provider for exercise library statistics
final exerciseLibraryStatsProvider = FutureProvider<exercise_lib.ExerciseStatistics>((ref) async {
  final exerciseLibrary = ref.watch(exerciseLibraryServiceProvider);
  return await exerciseLibrary.getExerciseStatistics();
});

/// Provider for all exercise categories
final allCategoriesProvider = Provider<List<exercise_model.ExerciseCategory>>((ref) {
  return exercise_model.ExerciseCategory.values;
});

/// Provider for all muscle groups
final allMuscleGroupsProvider = Provider<List<String>>((ref) {
  final exerciseLibrary = ref.watch(exerciseLibraryServiceProvider);
  return exerciseLibrary.getAllMuscleGroups();
});

/// Provider for all equipment types
final allEquipmentTypesProvider = Provider<List<String>>((ref) {
  final exerciseLibrary = ref.watch(exerciseLibraryServiceProvider);
  return exerciseLibrary.getAllEquipmentTypes();
});

/// Exercise filter notifier for managing exercise filtering
class ExerciseFilterNotifier extends StateNotifier<ExerciseFilterState> {
  final exercise_lib.ExerciseLibraryService _exerciseLibrary;

  ExerciseFilterNotifier(this._exerciseLibrary) : super(const ExerciseFilterState.initial());

  /// Update search query
  void updateSearchQuery(String query) {
    state = state.copyWith(searchQuery: query);
    _applyFilters();
  }

  /// Update selected categories
  void updateCategories(List<String> categories) {
    state = state.copyWith(selectedCategories: categories);
    _applyFilters();
  }

  /// Update selected muscle groups
  void updateMuscleGroups(List<String> muscleGroups) {
    state = state.copyWith(selectedMuscleGroups: muscleGroups);
    _applyFilters();
  }

  /// Update selected equipment
  void updateEquipment(List<String> equipment) {
    state = state.copyWith(selectedEquipment: equipment);
    _applyFilters();
  }

  /// Update equipment requirement filter
  void updateRequiresEquipment(bool? requiresEquipment) {
    state = state.copyWith(requiresEquipment: requiresEquipment);
    _applyFilters();
  }

  /// Clear all filters
  void clearFilters() {
    state = const ExerciseFilterState.initial();
    _applyFilters();
  }

  /// Apply filters and update filtered exercises
  Future<void> _applyFilters() async {
    state = state.copyWith(isLoading: true);

    try {
      final filteredExercises = await _exerciseLibrary.filterExercises(
        category: state.selectedCategories.isNotEmpty ? state.selectedCategories.first : null,
        muscleGroups: state.selectedMuscleGroups,
        equipment: state.selectedEquipment,
        searchQuery: state.searchQuery,
        requiresEquipment: state.requiresEquipment,
      );

      // Convert ExercisesTableData to Exercise model
      final convertedExercises = filteredExercises
          .map((e) => exercise_model.Exercise.fromTableData(e))
          .toList();

      state = state.copyWith(
        filteredExercises: convertedExercises,
        isLoading: false,
      );
    } catch (e) {
      state = state.copyWith(
        error: 'Failed to apply filters: ${e.toString()}',
        isLoading: false,
      );
    }
  }

  /// Initialize with all exercises
  Future<void> initialize() async {
    state = state.copyWith(isLoading: true);

    try {
      final allExercises = await _exerciseLibrary.getAllExercises();
      
      // Convert ExercisesTableData to Exercise model
      final convertedExercises = allExercises
          .map((e) => exercise_model.Exercise.fromTableData(e))
          .toList();
      
      state = state.copyWith(
        allExercises: convertedExercises,
        filteredExercises: convertedExercises,
        isLoading: false,
      );
    } catch (e) {
      state = state.copyWith(
        error: 'Failed to load exercises: ${e.toString()}',
        isLoading: false,
      );
    }
  }
}

/// Provider for ExerciseFilterNotifier
final exerciseFilterNotifierProvider = StateNotifierProvider<ExerciseFilterNotifier, ExerciseFilterState>((ref) {
  final exerciseLibrary = ref.watch(exerciseLibraryServiceProvider);
  final notifier = ExerciseFilterNotifier(exerciseLibrary);

  // Initialize on first use
  Future.microtask(() => notifier.initialize());

  return notifier;
});

/// Exercise filter state class
class ExerciseFilterState {
  final List<exercise_model.Exercise> allExercises;
  final List<exercise_model.Exercise> filteredExercises;
  final String searchQuery;
  final List<String> selectedCategories;
  final List<String> selectedMuscleGroups;
  final List<String> selectedEquipment;
  final bool? requiresEquipment;
  final bool isLoading;
  final String? error;

  const ExerciseFilterState._({
    this.allExercises = const [],
    this.filteredExercises = const [],
    this.searchQuery = '',
    this.selectedCategories = const [],
    this.selectedMuscleGroups = const [],
    this.selectedEquipment = const [],
    this.requiresEquipment,
    this.isLoading = false,
    this.error,
  });

  const ExerciseFilterState.initial()
      : allExercises = const [],
        filteredExercises = const [],
        searchQuery = '',
        selectedCategories = const [],
        selectedMuscleGroups = const [],
        selectedEquipment = const [],
        requiresEquipment = null,
        isLoading = false,
        error = null;

  ExerciseFilterState copyWith({
    List<exercise_model.Exercise>? allExercises,
    List<exercise_model.Exercise>? filteredExercises,
    String? searchQuery,
    List<String>? selectedCategories,
    List<String>? selectedMuscleGroups,
    List<String>? selectedEquipment,
    bool? requiresEquipment,
    bool? isLoading,
    String? error,
  }) {
    return ExerciseFilterState._(
      allExercises: allExercises ?? this.allExercises,
      filteredExercises: filteredExercises ?? this.filteredExercises,
      searchQuery: searchQuery ?? this.searchQuery,
      selectedCategories: selectedCategories ?? this.selectedCategories,
      selectedMuscleGroups: selectedMuscleGroups ?? this.selectedMuscleGroups,
      selectedEquipment: selectedEquipment ?? this.selectedEquipment,
      requiresEquipment: requiresEquipment ?? this.requiresEquipment,
      isLoading: isLoading ?? this.isLoading,
      error: error ?? this.error,
    );
  }

  bool get hasActiveFilters =>
      searchQuery.isNotEmpty ||
      selectedCategories.isNotEmpty ||
      selectedMuscleGroups.isNotEmpty ||
      selectedEquipment.isNotEmpty ||
      requiresEquipment != null;

  bool get isEmpty => filteredExercises.isEmpty && !isLoading;

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is ExerciseFilterState &&
        other.allExercises == allExercises &&
        other.filteredExercises == filteredExercises &&
        other.searchQuery == searchQuery &&
        other.selectedCategories == selectedCategories &&
        other.selectedMuscleGroups == selectedMuscleGroups &&
        other.selectedEquipment == selectedEquipment &&
        other.requiresEquipment == requiresEquipment &&
        other.isLoading == isLoading &&
        other.error == error;
  }

  @override
  int get hashCode {
    return allExercises.hashCode ^
        filteredExercises.hashCode ^
        searchQuery.hashCode ^
        selectedCategories.hashCode ^
        selectedMuscleGroups.hashCode ^
        selectedEquipment.hashCode ^
        requiresEquipment.hashCode ^
        isLoading.hashCode ^
        error.hashCode;
  }

  @override
  String toString() {
    return 'ExerciseFilterState('
        'allExercises: ${allExercises.length}, '
        'filteredExercises: ${filteredExercises.length}, '
        'searchQuery: $searchQuery, '
        'selectedCategories: $selectedCategories, '
        'selectedMuscleGroups: $selectedMuscleGroups, '
        'selectedEquipment: $selectedEquipment, '
        'requiresEquipment: $requiresEquipment, '
        'isLoading: $isLoading, '
        'error: $error'
        ')';
  }
}

/// Exercise notes notifier for managing exercise user notes
class ExerciseNotesNotifier extends StateNotifier<Map<String, String>> {
  final exercise_lib.ExerciseLibraryService _exerciseLibrary;

  ExerciseNotesNotifier(this._exerciseLibrary) : super({});

  /// Update notes for an exercise
  Future<void> updateNotes(String exerciseId, String notes) async {
    try {
      await _exerciseLibrary.updateExerciseNotes(exerciseId, notes);
      state = {...state, exerciseId: notes};
    } catch (e) {
      // Could emit error state if needed
    }
  }

  /// Get notes for an exercise
  String? getNotes(String exerciseId) {
    return state[exerciseId];
  }

  /// Clear notes for an exercise
  Future<void> clearNotes(String exerciseId) async {
    await updateNotes(exerciseId, '');
  }
}

/// Provider for ExerciseNotesNotifier
final exerciseNotesNotifierProvider = StateNotifierProvider<ExerciseNotesNotifier, Map<String, String>>((ref) {
  final exerciseLibrary = ref.watch(exerciseLibraryServiceProvider);
  return ExerciseNotesNotifier(exerciseLibrary);
});

/// Exercise categories provider for filtering UI
final exerciseCategoriesProvider = Provider<List<ExerciseCategoryItem>>((ref) {
  return exercise_model.ExerciseCategory.values.map((category) {
    return ExerciseCategoryItem(
      category: category,
      displayName: _getCategoryDisplayName(category),
      icon: _getCategoryIcon(category),
    );
  }).toList();
});

/// Exercise category item for UI
class ExerciseCategoryItem {
  final exercise_model.ExerciseCategory category;
  final String displayName;
  final String icon;

  const ExerciseCategoryItem({
    required this.category,
    required this.displayName,
    required this.icon,
  });
}

/// Get display name for exercise category
String _getCategoryDisplayName(exercise_model.ExerciseCategory category) {
  switch (category) {
    case exercise_model.ExerciseCategory.strength:
      return 'Strength Training';
    case exercise_model.ExerciseCategory.cardio:
      return 'Cardio';
    case exercise_model.ExerciseCategory.bodyweight:
      return 'Bodyweight';
    case exercise_model.ExerciseCategory.flexibility:
      return 'Flexibility';
    case exercise_model.ExerciseCategory.hiit:
      return 'HIIT';
    case exercise_model.ExerciseCategory.circuit:
      return 'Circuit Training';
    case exercise_model.ExerciseCategory.crossfit:
      return 'CrossFit';
  }
}

/// Get icon for exercise category
String _getCategoryIcon(exercise_model.ExerciseCategory category) {
  switch (category) {
    case exercise_model.ExerciseCategory.strength:
      return '💪';
    case exercise_model.ExerciseCategory.cardio:
      return '🏃';
    case exercise_model.ExerciseCategory.bodyweight:
      return '🤸';
    case exercise_model.ExerciseCategory.flexibility:
      return '🧘';
    case exercise_model.ExerciseCategory.hiit:
      return '⚡';
    case exercise_model.ExerciseCategory.circuit:
      return '🔄';
    case exercise_model.ExerciseCategory.crossfit:
      return '🏋️';
  }
}

/// Muscle group provider for filtering UI
final muscleGroupsProvider = Provider<List<MuscleGroupItem>>((ref) {
  return [
    const MuscleGroupItem(name: 'chest', displayName: 'Chest', icon: '👕'),
    const MuscleGroupItem(name: 'shoulders', displayName: 'Shoulders', icon: '💪'),
    const MuscleGroupItem(name: 'triceps', displayName: 'Triceps', icon: '💪'),
    const MuscleGroupItem(name: 'biceps', displayName: 'Biceps', icon: '💪'),
    const MuscleGroupItem(name: 'back', displayName: 'Back', icon: '🔙'),
    const MuscleGroupItem(name: 'quadriceps', displayName: 'Quadriceps', icon: '🦵'),
    const MuscleGroupItem(name: 'hamstrings', displayName: 'Hamstrings', icon: '🦵'),
    const MuscleGroupItem(name: 'glutes', displayName: 'Glutes', icon: '🍑'),
    const MuscleGroupItem(name: 'calves', displayName: 'Calves', icon: '🦵'),
    const MuscleGroupItem(name: 'abs', displayName: 'Abs', icon: '🎯'),
    const MuscleGroupItem(name: 'core', displayName: 'Core', icon: '🎯'),
    const MuscleGroupItem(name: 'cardio', displayName: 'Cardio', icon: '❤️'),
    const MuscleGroupItem(name: 'full_body', displayName: 'Full Body', icon: '🏃'),
  ];
});

/// Muscle group item for UI
class MuscleGroupItem {
  final String name;
  final String displayName;
  final String icon;

  const MuscleGroupItem({
    required this.name,
    required this.displayName,
    required this.icon,
  });
}

/// Equipment provider for filtering UI
final equipmentProvider = Provider<List<EquipmentItem>>((ref) {
  return [
    const EquipmentItem(name: 'none', displayName: 'None', icon: '🖐️'),
    const EquipmentItem(name: 'barbell', displayName: 'Barbell', icon: '🏋️'),
    const EquipmentItem(name: 'dumbbells', displayName: 'Dumbbells', icon: '🏋️'),
    const EquipmentItem(name: 'bench', displayName: 'Bench', icon: '🪑'),
    const EquipmentItem(name: 'squat_rack', displayName: 'Squat Rack', icon: '🏋️'),
    const EquipmentItem(name: 'pull_up_bar', displayName: 'Pull-up Bar', icon: '🔗'),
    const EquipmentItem(name: 'dip_bars', displayName: 'Dip Bars', icon: '🔗'),
    const EquipmentItem(name: 'kettlebell', displayName: 'Kettlebell', icon: '🔔'),
    const EquipmentItem(name: 'resistance_bands', displayName: 'Resistance Bands', icon: '🎗️'),
    const EquipmentItem(name: 'medicine_ball', displayName: 'Medicine Ball', icon: '⚽'),
    const EquipmentItem(name: 'jump_rope', displayName: 'Jump Rope', icon: '🪢'),
    const EquipmentItem(name: 'stationary_bike', displayName: 'Stationary Bike', icon: '🚴'),
    const EquipmentItem(name: 'treadmill', displayName: 'Treadmill', icon: '🏃'),
    const EquipmentItem(name: 'elliptical', displayName: 'Elliptical', icon: '🏃'),
    const EquipmentItem(name: 'rowing_machine', displayName: 'Rowing Machine', icon: '🚣'),
    const EquipmentItem(name: 'yoga_mat', displayName: 'Yoga Mat', icon: '🧘'),
    const EquipmentItem(name: 'foam_roller', displayName: 'Foam Roller', icon: '🔲'),
    const EquipmentItem(name: 'timer', displayName: 'Timer', icon: '⏱️'),
    const EquipmentItem(name: 'outdoor_bike', displayName: 'Outdoor Bike', icon: '🚴'),
  ];
});

/// Equipment item for UI
class EquipmentItem {
  final String name;
  final String displayName;
  final String icon;

  const EquipmentItem({
    required this.name,
    required this.displayName,
    required this.icon,
  });
}
