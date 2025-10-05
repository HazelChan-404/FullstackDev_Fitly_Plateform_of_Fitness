import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Simple exercise model for mock providers
class SimpleExercise {
  final String id;
  final String name;
  final String category;
  final String description;
  final String instructions;
  final String? equipment;
  final List<String> muscleGroups;
  final List<String> images;
  final String? userNotes;
  final DateTime createdAt;

  SimpleExercise({
    required this.id,
    required this.name,
    required this.category,
    required this.description,
    required this.instructions,
    this.equipment,
    required this.muscleGroups,
    required this.images,
    this.userNotes,
    required this.createdAt,
  });
}

/// Parameters for exercise search and filtering
class ExerciseSearchParams {
  final String? searchQuery;
  final String? category;
  final String? muscleGroup;
  final String? equipment;
  final int? limit;

  const ExerciseSearchParams({
    this.searchQuery,
    this.category,
    this.muscleGroup,
    this.equipment,
    this.limit,
  });
}

/// Mock exercise data for development
final List<SimpleExercise> _mockExercises = [
  SimpleExercise(
    id: 'exercise-1',
    name: 'Push-ups',
    category: 'strength',
    description: 'Classic bodyweight exercise for chest, shoulders, and triceps',
    instructions: 'Start in plank position with hands shoulder-width apart. Lower your body until your chest nearly touches the floor, then push back up.',
    equipment: 'None',
    muscleGroups: ['Chest', 'Shoulders', 'Triceps'],
    images: ['https://example.com/pushup.jpg'],
    createdAt: DateTime.now().subtract(const Duration(days: 30)),
  ),
  SimpleExercise(
    id: 'exercise-2',
    name: 'Squats',
    category: 'strength',
    description: 'Fundamental lower body exercise for legs and glutes',
    instructions: 'Stand with feet shoulder-width apart. Lower your body by bending your knees and hips, then return to standing position.',
    equipment: 'None',
    muscleGroups: ['Quadriceps', 'Glutes', 'Hamstrings'],
    images: ['https://example.com/squat.jpg'],
    createdAt: DateTime.now().subtract(const Duration(days: 30)),
  ),
  SimpleExercise(
    id: 'exercise-3',
    name: 'Deadlifts',
    category: 'strength',
    description: 'Compound exercise targeting the entire posterior chain',
    instructions: 'Stand with feet hip-width apart, bend at hips and knees to grab the bar. Drive through heels to stand up straight, keeping back flat.',
    equipment: 'Barbell',
    muscleGroups: ['Hamstrings', 'Glutes', 'Lower Back', 'Quadriceps'],
    images: ['https://example.com/deadlift.jpg'],
    createdAt: DateTime.now().subtract(const Duration(days: 25)),
  ),
  SimpleExercise(
    id: 'exercise-4',
    name: 'Pull-ups',
    category: 'strength',
    description: 'Upper body exercise for back and biceps',
    instructions: 'Hang from a bar with hands slightly wider than shoulder-width. Pull your body up until your chin clears the bar, then lower with control.',
    equipment: 'Pull-up Bar',
    muscleGroups: ['Latissimus Dorsi', 'Biceps', 'Rhomboids'],
    images: ['https://example.com/pullup.jpg'],
    createdAt: DateTime.now().subtract(const Duration(days: 25)),
  ),
  SimpleExercise(
    id: 'exercise-5',
    name: 'Plank',
    category: 'core',
    description: 'Isometric core strengthening exercise',
    instructions: 'Hold a push-up position but on your forearms. Keep your body in a straight line from head to heels. Engage your core muscles.',
    equipment: 'None',
    muscleGroups: ['Core', 'Shoulders', 'Lower Back'],
    images: ['https://example.com/plank.jpg'],
    createdAt: DateTime.now().subtract(const Duration(days: 20)),
  ),
  SimpleExercise(
    id: 'exercise-6',
    name: 'Bench Press',
    category: 'strength',
    description: 'Upper body strength exercise for chest development',
    instructions: 'Lie on a bench with feet flat on floor. Lower the bar to your chest, then press it back up to starting position.',
    equipment: 'Barbell, Bench',
    muscleGroups: ['Chest', 'Shoulders', 'Triceps'],
    images: ['https://example.com/benchpress.jpg'],
    createdAt: DateTime.now().subtract(const Duration(days: 20)),
  ),
  SimpleExercise(
    id: 'exercise-7',
    name: 'Running',
    category: 'cardio',
    description: 'Cardiovascular exercise for endurance and calorie burning',
    instructions: 'Start with a light warm-up, then maintain a steady pace. Keep good posture and breathe rhythmically.',
    equipment: 'None',
    muscleGroups: ['Full Body', 'Cardiovascular'],
    images: ['https://example.com/running.jpg'],
    createdAt: DateTime.now().subtract(const Duration(days: 15)),
  ),
  SimpleExercise(
    id: 'exercise-8',
    name: 'Bicep Curls',
    category: 'strength',
    description: 'Isolation exercise for biceps development',
    instructions: 'Stand with feet shoulder-width apart, holding dumbbells. Curl the weights up by bending elbows, then lower with control.',
    equipment: 'Dumbbells',
    muscleGroups: ['Biceps', 'Forearms'],
    images: ['https://example.com/bicepcurl.jpg'],
    createdAt: DateTime.now().subtract(const Duration(days: 15)),
  ),
  SimpleExercise(
    id: 'exercise-9',
    name: 'Lunges',
    category: 'strength',
    description: 'Unilateral leg exercise for balance and strength',
    instructions: 'Step forward with one leg and lower your hips until both knees are bent at 90 degrees. Push back to starting position and alternate legs.',
    equipment: 'None',
    muscleGroups: ['Quadriceps', 'Glutes', 'Hamstrings'],
    images: ['https://example.com/lunge.jpg'],
    createdAt: DateTime.now().subtract(const Duration(days: 10)),
  ),
  SimpleExercise(
    id: 'exercise-10',
    name: 'Shoulder Press',
    category: 'strength',
    description: 'Overhead press exercise for shoulder development',
    instructions: 'Press dumbbells or barbell overhead until arms are fully extended. Lower with control back to shoulder height.',
    equipment: 'Dumbbells or Barbell',
    muscleGroups: ['Shoulders', 'Triceps', 'Upper Chest'],
    images: ['https://example.com/shoulderpress.jpg'],
    createdAt: DateTime.now().subtract(const Duration(days: 10)),
  ),
];

/// Provider for exercise search and filtering
final exerciseSearchProvider = FutureProvider.family<List<SimpleExercise>, ExerciseSearchParams>(
  (ref, params) async {
    // Simulate network delay
    await Future.delayed(const Duration(milliseconds: 300));

    // Filter exercises based on parameters
    var exercises = _mockExercises.where((exercise) {
      if (params.searchQuery != null && params.searchQuery!.isNotEmpty) {
        final query = params.searchQuery!.toLowerCase();
        if (!exercise.name.toLowerCase().contains(query) &&
            !exercise.description.toLowerCase().contains(query) &&
            !exercise.muscleGroups.any((muscle) => muscle.toLowerCase().contains(query))) {
          return false;
        }
      }
      if (params.category != null && exercise.category != params.category) {
        return false;
      }
      if (params.muscleGroup != null && !exercise.muscleGroups.contains(params.muscleGroup)) {
        return false;
      }
      if (params.equipment != null && exercise.equipment != params.equipment) {
        return false;
      }
      return true;
    }).toList();

    // Sort by name
    exercises.sort((a, b) => a.name.compareTo(b.name));

    // Apply limit
    if (params.limit != null && params.limit! > 0) {
      exercises = exercises.take(params.limit!).toList();
    }

    return exercises;
  },
);

/// Provider for exercise categories
final exerciseCategoriesProvider = Provider<List<String>>((ref) {
  return ['strength', 'cardio', 'core', 'flexibility', 'balance'];
});

/// Provider for muscle groups
final muscleGroupsProvider = Provider<List<String>>((ref) {
  return [
    'Chest',
    'Shoulders',
    'Triceps',
    'Biceps',
    'Back',
    'Core',
    'Quadriceps',
    'Hamstrings',
    'Glutes',
    'Calves',
    'Forearms',
    'Cardiovascular',
  ];
});

/// Provider for equipment types
final equipmentTypesProvider = Provider<List<String>>((ref) {
  return [
    'None',
    'Dumbbells',
    'Barbell',
    'Pull-up Bar',
    'Bench',
    'Resistance Bands',
    'Kettlebell',
    'Medicine Ball',
  ];
});

/// Provider for exercise by ID
final exerciseByIdProvider = FutureProvider.family<SimpleExercise?, String>(
  (ref, id) async {
    await Future.delayed(const Duration(milliseconds: 100));
    return _mockExercises.firstWhere(
      (exercise) => exercise.id == id,
      orElse: () => throw Exception('Exercise not found'),
    );
  },
);

/// Provider for featured exercises
final featuredExercisesProvider = FutureProvider<List<SimpleExercise>>(
  (ref) async {
    await Future.delayed(const Duration(milliseconds: 200));
    // Return a subset of exercises as featured
    return _mockExercises.take(4).toList();
  },
);