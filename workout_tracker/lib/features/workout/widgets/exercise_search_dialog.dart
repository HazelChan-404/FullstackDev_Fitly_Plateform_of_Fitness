import 'package:flutter/material.dart';

class ExerciseSearchDialog extends StatefulWidget {
  const ExerciseSearchDialog({super.key});

  @override
  State<ExerciseSearchDialog> createState() => _ExerciseSearchDialogState();
}

class _ExerciseSearchDialogState extends State<ExerciseSearchDialog> {
  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = '';

  // Mock exercise database
  final List<Exercise> _allExercises = [
    // Strength exercises (use reps + weight)
    Exercise('Bench Press', 'Chest', 'Barbell', ExerciseType.strength),
    Exercise('Squat', 'Legs', 'Barbell', ExerciseType.strength),
    Exercise('Deadlift', 'Back', 'Barbell', ExerciseType.strength),
    Exercise('Overhead Press', 'Shoulders', 'Barbell', ExerciseType.strength),
    Exercise('Barbell Row', 'Back', 'Barbell', ExerciseType.strength),
    Exercise('Bicep Curl', 'Arms', 'Dumbbell', ExerciseType.strength),
    Exercise('Tricep Extension', 'Arms', 'Dumbbell', ExerciseType.strength),
    Exercise('Lateral Raise', 'Shoulders', 'Dumbbell', ExerciseType.strength),
    Exercise('Leg Press', 'Legs', 'Machine', ExerciseType.strength),
    Exercise('Leg Curl', 'Legs', 'Machine', ExerciseType.strength),
    Exercise('Leg Extension', 'Legs', 'Machine', ExerciseType.strength),
    Exercise('Lat Pulldown', 'Back', 'Cable', ExerciseType.strength),
    Exercise('Cable Fly', 'Chest', 'Cable', ExerciseType.strength),
    Exercise('Face Pull', 'Shoulders', 'Cable', ExerciseType.strength),

    // Bodyweight exercises (use reps only, no weight)
    Exercise('Pull-up', 'Back', 'Bodyweight', ExerciseType.bodyweight),
    Exercise('Chin-up', 'Back', 'Bodyweight', ExerciseType.bodyweight),
    Exercise('Dip', 'Chest', 'Bodyweight', ExerciseType.bodyweight),
    Exercise('Push-up', 'Chest', 'Bodyweight', ExerciseType.bodyweight),
    Exercise('Lunges', 'Legs', 'Bodyweight', ExerciseType.bodyweight),
    Exercise('Air Squat', 'Legs', 'Bodyweight', ExerciseType.bodyweight),
    Exercise('Plank', 'Core', 'Bodyweight', ExerciseType.bodyweight),
    Exercise('Russian Twist', 'Core', 'Bodyweight', ExerciseType.bodyweight),
    Exercise('Sit-ups', 'Core', 'Bodyweight', ExerciseType.bodyweight),
    Exercise('Hanging Leg Raise', 'Core', 'Bodyweight', ExerciseType.bodyweight),

    // Cardio exercises (use duration + calories)
    Exercise('Treadmill Running', 'Cardio', 'Treadmill', ExerciseType.cardio),
    Exercise('Indoor Cycling', 'Cardio', 'Stationary Bike', ExerciseType.cardio),
    Exercise('Elliptical', 'Cardio', 'Elliptical', ExerciseType.cardio),
    Exercise('Rowing Machine', 'Cardio', 'Rower', ExerciseType.cardio),
    Exercise('Stair Climber', 'Cardio', 'Stair Machine', ExerciseType.cardio),
    Exercise('Jump Rope', 'Cardio', 'Jump Rope', ExerciseType.cardio),

    // HIIT exercises (use rounds + work/rest intervals)
    Exercise('Burpees', 'Full Body', 'Bodyweight', ExerciseType.hiit),
    Exercise('Mountain Climbers', 'Full Body', 'Bodyweight', ExerciseType.hiit),
    Exercise('High Knees', 'Cardio', 'Bodyweight', ExerciseType.hiit),
    Exercise('Jumping Jacks', 'Cardio', 'Bodyweight', ExerciseType.hiit),
    Exercise('Box Jumps', 'Legs', 'Box', ExerciseType.hiit),
    Exercise('Battle Ropes', 'Full Body', 'Battle Ropes', ExerciseType.hiit),
  ];

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  List<Exercise> get _filteredExercises {
    if (_searchQuery.isEmpty) {
      return _allExercises;
    }
    return _allExercises.where((exercise) {
      return exercise.name.toLowerCase().contains(_searchQuery.toLowerCase()) ||
          exercise.category.toLowerCase().contains(_searchQuery.toLowerCase()) ||
          exercise.equipment.toLowerCase().contains(_searchQuery.toLowerCase());
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    return Dialog.fullscreen(
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Add Exercise'),
          leading: IconButton(
            icon: const Icon(Icons.close),
            onPressed: () => Navigator.pop(context),
          ),
        ),
        body: Column(
          children: [
            // Search bar
            Padding(
              padding: const EdgeInsets.all(16),
              child: TextField(
                controller: _searchController,
                style: const TextStyle(
                  fontSize: 16,
                  color: Colors.black87,
                  fontWeight: FontWeight.w500,
                ),
                decoration: InputDecoration(
                  hintText: 'Search exercises...',
                  hintStyle: TextStyle(
                    color: Colors.grey.shade500,
                    fontSize: 16,
                  ),
                  prefixIcon: Icon(Icons.search, color: Colors.blue.shade700),
                  suffixIcon: _searchQuery.isNotEmpty
                      ? IconButton(
                          icon: Icon(Icons.clear, color: Colors.grey.shade600),
                          onPressed: () {
                            setState(() {
                              _searchController.clear();
                              _searchQuery = '';
                            });
                          },
                        )
                      : null,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide(color: Colors.blue.shade400, width: 2),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide(color: Colors.blue.shade300, width: 2),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide(color: Colors.blue.shade600, width: 2.5),
                  ),
                  filled: true,
                  fillColor: Colors.blue.shade50,
                  contentPadding: const EdgeInsets.symmetric(vertical: 16, horizontal: 16),
                ),
                onChanged: (value) {
                  setState(() {
                    _searchQuery = value;
                  });
                },
              ),
            ),
            // Exercise list
            Expanded(
              child: _filteredExercises.isEmpty
                  ? Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            Icons.search_off,
                            size: 64,
                            color: Colors.grey.shade400,
                          ),
                          const SizedBox(height: 16),
                          Text(
                            'No exercises found',
                            style: Theme.of(context).textTheme.titleMedium?.copyWith(
                                  color: Colors.grey.shade600,
                                ),
                          ),
                        ],
                      ),
                    )
                  : ListView.builder(
                      itemCount: _filteredExercises.length,
                      itemBuilder: (context, index) {
                        final exercise = _filteredExercises[index];
                        return _ExerciseListItem(
                          exercise: exercise,
                          onTap: () {
                            Navigator.pop(context, exercise);
                          },
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ExerciseListItem extends StatelessWidget {
  final Exercise exercise;
  final VoidCallback onTap;

  const _ExerciseListItem({
    required this.exercise,
    required this.onTap,
  });

  Color _getCategoryColor(String category) {
    switch (category.toLowerCase()) {
      case 'chest':
        return Colors.red;
      case 'back':
        return Colors.blue;
      case 'legs':
        return Colors.green;
      case 'shoulders':
        return Colors.orange;
      case 'arms':
        return Colors.purple;
      case 'core':
        return Colors.teal;
      case 'cardio':
        return Colors.pink;
      default:
        return Colors.grey;
    }
  }

  IconData _getEquipmentIcon(String equipment) {
    switch (equipment.toLowerCase()) {
      case 'barbell':
        return Icons.fitness_center;
      case 'dumbbell':
        return Icons.fitness_center;
      case 'machine':
        return Icons.precision_manufacturing;
      case 'cable':
        return Icons.cable;
      case 'bodyweight':
        return Icons.accessibility_new;
      case 'stationary bike':
        return Icons.pedal_bike;
      case 'treadmill':
        return Icons.directions_run;
      case 'elliptical machine':
        return Icons.sync;
      case 'rower':
        return Icons.rowing;
      default:
        return Icons.fitness_center;
    }
  }

  @override
  Widget build(BuildContext context) {
    final categoryColor = _getCategoryColor(exercise.category);

    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      elevation: 1,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
      ),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              // Exercise icon
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: categoryColor.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(
                  _getEquipmentIcon(exercise.equipment),
                  color: categoryColor,
                  size: 24,
                ),
              ),
              const SizedBox(width: 16),
              // Exercise info
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      exercise.name,
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                    ),
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 2,
                          ),
                          decoration: BoxDecoration(
                            color: categoryColor.withOpacity(0.1),
                            borderRadius: BorderRadius.circular(4),
                          ),
                          child: Text(
                            exercise.category,
                            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                  color: categoryColor,
                                  fontWeight: FontWeight.w600,
                                ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Text(
                          exercise.equipment,
                          style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                color: Colors.grey.shade600,
                              ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              // Add button
              Icon(
                Icons.add_circle,
                color: Colors.green.shade600,
                size: 28,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

enum ExerciseType {
  strength,      // Uses reps + weight (Barbell, Dumbbell, Machine, Cable)
  bodyweight,    // Uses reps only (Push-ups, Pull-ups, etc.)
  cardio,        // Uses duration + calories (Treadmill, Bike, etc.)
  hiit,          // Uses rounds + work/rest intervals (HIIT exercises)
}

class Exercise {
  final String name;
  final String category;  // Muscle group (Chest, Back, Legs, etc.)
  final String equipment;
  final ExerciseType type; // Determines which UI to use

  Exercise(this.name, this.category, this.equipment, this.type);
}
