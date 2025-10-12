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
    Exercise('Bench Press', 'Chest', 'Barbell'),
    Exercise('Squat', 'Legs', 'Barbell'),
    Exercise('Deadlift', 'Back', 'Barbell'),
    Exercise('Overhead Press', 'Shoulders', 'Barbell'),
    Exercise('Barbell Row', 'Back', 'Barbell'),
    Exercise('Pull-up', 'Back', 'Bodyweight'),
    Exercise('Dip', 'Chest', 'Bodyweight'),
    Exercise('Bicep Curl', 'Arms', 'Dumbbell'),
    Exercise('Tricep Extension', 'Arms', 'Dumbbell'),
    Exercise('Lateral Raise', 'Shoulders', 'Dumbbell'),
    Exercise('Leg Press', 'Legs', 'Machine'),
    Exercise('Leg Curl', 'Legs', 'Machine'),
    Exercise('Leg Extension', 'Legs', 'Machine'),
    Exercise('Lat Pulldown', 'Back', 'Cable'),
    Exercise('Cable Fly', 'Chest', 'Cable'),
    Exercise('Face Pull', 'Shoulders', 'Cable'),
    Exercise('Lunges', 'Legs', 'Bodyweight'),
    Exercise('Push-up', 'Chest', 'Bodyweight'),
    Exercise('Plank', 'Core', 'Bodyweight'),
    Exercise('Russian Twist', 'Core', 'Bodyweight'),
    Exercise('Indoor Cycling', 'Cardio', 'Stationary Bike'),
    Exercise('Treadmill Running', 'Cardio', 'Treadmill'),
    Exercise('Elliptical', 'Cardio', 'Elliptical Machine'),
    Exercise('Rowing Machine', 'Cardio', 'Rower'),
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
                decoration: InputDecoration(
                  hintText: 'Search exercises...',
                  prefixIcon: const Icon(Icons.search),
                  suffixIcon: _searchQuery.isNotEmpty
                      ? IconButton(
                          icon: const Icon(Icons.clear),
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
                  ),
                  filled: true,
                  fillColor: Colors.grey.shade100,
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

class Exercise {
  final String name;
  final String category;
  final String equipment;

  Exercise(this.name, this.category, this.equipment);
}
