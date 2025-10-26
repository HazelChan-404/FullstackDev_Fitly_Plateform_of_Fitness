import 'package:flutter/foundation.dart';
import 'package:uuid/uuid.dart';
import 'package:fitly/database/app_database.dart';
import 'package:fitly/models/exercise_creation_form.dart';

/// Provider for managing exercise state and operations
/// 
/// Handles exercise creation, updating, deletion, and search functionality
/// with proper validation and error handling
class ExerciseProvider extends ChangeNotifier {
  final AppDatabase _database;
  final String _userId;
  
  ExerciseProvider(this._database, this._userId);

  // State
  List<ExercisesTableData> _exercises = [];
  List<ExercisesTableData> _userExercises = [];
  List<ExercisesTableData> _defaultExercises = [];
  List<ExercisesTableData> _searchResults = [];
  
  bool _isLoading = false;
  bool _isCreating = false;
  bool _isUpdating = false;
  bool _isDeleting = false;
  
  String? _error;
  String? _searchQuery;
  String? _selectedCategory;
  String? _selectedExerciseType;
  
  // Getters
  List<ExercisesTableData> get exercises => List.unmodifiable(_exercises);
  List<ExercisesTableData> get userExercises => List.unmodifiable(_userExercises);
  List<ExercisesTableData> get defaultExercises => List.unmodifiable(_defaultExercises);
  List<ExercisesTableData> get searchResults => List.unmodifiable(_searchResults);
  
  bool get isLoading => _isLoading;
  bool get isCreating => _isCreating;
  bool get isUpdating => _isUpdating;
  bool get isDeleting => _isDeleting;
  
  String? get error => _error;
  String? get searchQuery => _searchQuery;
  String? get selectedCategory => _selectedCategory;
  String? get selectedExerciseType => _selectedExerciseType;
  
  bool get hasError => _error != null;
  bool get isSearching => _searchQuery != null && _searchQuery!.isNotEmpty;
  
  /// Load all exercises (both default and user-created)
  Future<void> loadExercises() async {
    await _performOperation(() async {
      _exercises = await _database.exerciseDao.getAllActiveExercises();
      _exercises.sort((a, b) => a.name.toLowerCase().compareTo(b.name.toLowerCase()));
    });
  }
  
  /// Load user-specific exercises
  Future<void> loadUserExercises() async {
    await _performOperation(() async {
      _userExercises = await _database.exerciseDao.getUserExercises(_userId);
    });
  }
  
  /// Load default exercises
  Future<void> loadDefaultExercises() async {
    await _performOperation(() async {
      _defaultExercises = await _database.exerciseDao.getDefaultExercises();
    });
  }
  
  /// Load all exercise data
  Future<void> loadAllExerciseData() async {
    await _performOperation(() async {
      await Future.wait([
        loadExercises(),
        loadUserExercises(),
        loadDefaultExercises(),
      ]);
    });
  }
  
  /// Search exercises with optional filters
  Future<void> searchExercises({
    String? query,
    String? category,
    String? exerciseType,
    bool? isUserCreated,
  }) async {
    _searchQuery = query;
    _selectedCategory = category;
    _selectedExerciseType = exerciseType;
    
    await _performOperation(() async {
      _searchResults = await _database.exerciseDao.searchExercisesWithFilters(
        query: query,
        category: category,
        exerciseType: exerciseType,
        userId: isUserCreated == true ? _userId : null,
        isUserCreated: isUserCreated,
      );
    });
  }
  
  /// Clear search results
  void clearSearch() {
    _searchResults = [];
    _searchQuery = null;
    _selectedCategory = null;
    _selectedExerciseType = null;
    _error = null;
    notifyListeners();
  }
  
  /// Create a new custom exercise
  Future<bool> createExercise(ExerciseCreationForm form) async {
    if (!form.isValid) {
      _error = 'Please fix the validation errors before creating the exercise';
      notifyListeners();
      return false;
    }
    
    // Check if exercise name already exists
    final nameExists = await _database.exerciseDao.doesExerciseNameExist(form.name, _userId);
    if (nameExists) {
      _error = 'An exercise with this name already exists';
      notifyListeners();
      return false;
    }
    
    try {
      _isCreating = true;
      _error = null;
      notifyListeners();
      
      final exerciseId = const Uuid().v4();
      
      await _database.exerciseDao.createCustomExercise(
        id: exerciseId,
        name: form.name.trim(),
        category: form.category,
        exerciseType: form.exerciseType.toJson,
        description: form.description.trim(),
        instructions: form.instructions,
        muscleGroups: form.muscleGroups,
        equipment: form.equipment.isEmpty ? null : form.equipment,
        images: [], // TODO: Add image support later
        userId: _userId,
      );
      
      // Refresh data
      await loadAllExerciseData();
      
      _isCreating = false;
      notifyListeners();
      
      debugPrint('✅ Created exercise: ${form.name}');
      return true;
      
    } catch (e) {
      _isCreating = false;
      _error = 'Failed to create exercise: ${e.toString()}';
      notifyListeners();
      debugPrint('❌ Failed to create exercise: $e');
      return false;
    }
  }
  
  /// Update an existing custom exercise
  Future<bool> updateExercise(String exerciseId, ExerciseCreationForm form) async {
    if (!form.isValid) {
      _error = 'Please fix the validation errors before updating the exercise';
      notifyListeners();
      return false;
    }
    
    // Check if exercise exists and belongs to user
    final exercise = await _database.exerciseDao.getExerciseById(exerciseId);
    if (exercise == null) {
      _error = 'Exercise not found';
      notifyListeners();
      return false;
    }
    
    if (exercise.isUserCreated != true || exercise.userId != _userId) {
      _error = 'You can only edit your own exercises';
      notifyListeners();
      return false;
    }
    
    // Check if new name conflicts with existing exercises (excluding current one)
    if (form.name.trim() != exercise.name) {
      final nameExists = await _database.exerciseDao.doesExerciseNameExist(form.name, _userId);
      if (nameExists) {
        _error = 'An exercise with this name already exists';
        notifyListeners();
        return false;
      }
    }
    
    try {
      _isUpdating = true;
      _error = null;
      notifyListeners();
      
      await _database.exerciseDao.updateCustomExercise(
        id: exerciseId,
        name: form.name.trim(),
        category: form.category,
        exerciseType: form.exerciseType.toJson,
        description: form.description.trim(),
        instructions: form.instructions,
        muscleGroups: form.muscleGroups,
        equipment: form.equipment.isEmpty ? null : form.equipment,
        images: [], // TODO: Add image support later
      );
      
      // Refresh data
      await loadAllExerciseData();
      
      _isUpdating = false;
      notifyListeners();
      
      debugPrint('✅ Updated exercise: ${form.name}');
      return true;
      
    } catch (e) {
      _isUpdating = false;
      _error = 'Failed to update exercise: ${e.toString()}';
      notifyListeners();
      debugPrint('❌ Failed to update exercise: $e');
      return false;
    }
  }
  
  /// Soft delete an exercise
  Future<bool> deleteExercise(String exerciseId) async {
    // Check if exercise exists and belongs to user
    final exercise = await _database.exerciseDao.getExerciseById(exerciseId);
    if (exercise == null) {
      _error = 'Exercise not found';
      notifyListeners();
      return false;
    }
    
    if (exercise.userId != _userId) {
      _error = 'You can only delete your own exercises';
      notifyListeners();
      return false;
    }
    
    try {
      _isDeleting = true;
      _error = null;
      notifyListeners();
      
      await _database.exerciseDao.softDeleteExercise(exerciseId);
      
      // Refresh data
      await loadAllExerciseData();
      
      _isDeleting = false;
      notifyListeners();
      
      debugPrint('✅ Deleted exercise: ${exercise.name}');
      return true;
      
    } catch (e) {
      _isDeleting = false;
      _error = 'Failed to delete exercise: ${e.toString()}';
      notifyListeners();
      debugPrint('❌ Failed to delete exercise: $e');
      return false;
    }
  }
  
  /// Update user notes for an exercise
  Future<bool> updateExerciseNotes(String exerciseId, String notes) async {
    try {
      await _database.exerciseDao.updateExerciseNotes(exerciseId, notes.trim());
      
      // Refresh data
      await loadAllExerciseData();
      
      debugPrint('✅ Updated notes for exercise: $exerciseId');
      return true;
      
    } catch (e) {
      _error = 'Failed to update exercise notes: ${e.toString()}';
      notifyListeners();
      debugPrint('❌ Failed to update exercise notes: $e');
      return false;
    }
  }
  
  /// Get exercise by ID
  Future<ExercisesTableData?> getExerciseById(String exerciseId) async {
    try {
      return await _database.exerciseDao.getActiveExerciseById(exerciseId);
    } catch (e) {
      _error = 'Failed to get exercise: ${e.toString()}';
      notifyListeners();
      return null;
    }
  }
  
  /// Get exercises by category
  Future<List<ExercisesTableData>> getExercisesByCategory(String category) async {
    try {
      return await _database.exerciseDao.getExercisesByCategory(category);
    } catch (e) {
      _error = 'Failed to get exercises by category: ${e.toString()}';
      notifyListeners();
      return [];
    }
  }
  
  /// Get exercises by type
  Future<List<ExercisesTableData>> getExercisesByType(String exerciseType) async {
    try {
      return await _database.exerciseDao.getExercisesByType(exerciseType);
    } catch (e) {
      _error = 'Failed to get exercises by type: ${e.toString()}';
      notifyListeners();
      return [];
    }
  }
  
  /// Get exercise statistics
  Future<Map<String, int>> getExerciseStatistics() async {
    try {
      return await _database.exerciseDao.getExerciseStatistics();
    } catch (e) {
      _error = 'Failed to get exercise statistics: ${e.toString()}';
      notifyListeners();
      return {};
    }
  }
  
  /// Clear any error state
  void clearError() {
    _error = null;
    notifyListeners();
  }
  
  /// Refresh all data
  Future<void> refresh() async {
    await loadAllExerciseData();
  }
  
  /// Perform an operation with loading state management
  Future<void> _performOperation(Future<void> Function() operation) async {
    try {
      _isLoading = true;
      _error = null;
      notifyListeners();
      
      await operation();
      
      _isLoading = false;
      notifyListeners();
      
    } catch (e) {
      _isLoading = false;
      _error = e.toString();
      notifyListeners();
      debugPrint('❌ Operation failed: $e');
    }
  }
  
  /// Dispose method for cleanup
  @override
  void dispose() {
    super.dispose();
  }
}

/// Exercise search filters
class ExerciseSearchFilters {
  final String? query;
  final String? category;
  final String? exerciseType;
  final bool? isUserCreated;
  
  const ExerciseSearchFilters({
    this.query,
    this.category,
    this.exerciseType,
    this.isUserCreated,
  });
  
  ExerciseSearchFilters copyWith({
    String? query,
    String? category,
    String? exerciseType,
    bool? isUserCreated,
  }) {
    return ExerciseSearchFilters(
      query: query ?? this.query,
      category: category ?? this.category,
      exerciseType: exerciseType ?? this.exerciseType,
      isUserCreated: isUserCreated ?? this.isUserCreated,
    );
  }
  
  bool get hasActiveFilters => 
      (query?.isNotEmpty == true) ||
      (category?.isNotEmpty == true) ||
      (exerciseType?.isNotEmpty == true) ||
      (isUserCreated != null);
  
  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is ExerciseSearchFilters &&
        other.query == query &&
        other.category == category &&
        other.exerciseType == exerciseType &&
        other.isUserCreated == isUserCreated;
  }
  
  @override
  int get hashCode {
    return Object.hash(query, category, exerciseType, isUserCreated);
  }
}
