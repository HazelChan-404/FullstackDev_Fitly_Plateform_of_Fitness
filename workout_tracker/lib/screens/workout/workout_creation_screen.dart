import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:workout_tracker/providers/exercise_providers_mock.dart';
import 'package:workout_tracker/providers/workout_providers_mock.dart';
import 'package:workout_tracker/widgets/app_bar.dart';
import 'package:workout_tracker/widgets/loading_widget.dart';
import 'package:workout_tracker/widgets/primary_button.dart';

/// Workout exercise entry model
class WorkoutExerciseEntry {
  final String exerciseId;
  final String exerciseName;
  final List<WorkoutSet> sets;
  final String notes;

  WorkoutExerciseEntry({
    required this.exerciseId,
    required this.exerciseName,
    required this.sets,
    this.notes = '',
  });

  WorkoutExerciseEntry copyWith({
    String? exerciseId,
    String? exerciseName,
    List<WorkoutSet>? sets,
    String? notes,
  }) {
    return WorkoutExerciseEntry(
      exerciseId: exerciseId ?? this.exerciseId,
      exerciseName: exerciseName ?? this.exerciseName,
      sets: sets ?? this.sets,
      notes: notes ?? this.notes,
    );
  }
}

/// Workout set model
class WorkoutSet {
  final int reps;
  final double weight;
  final String? notes;

  WorkoutSet({
    required this.reps,
    required this.weight,
    this.notes,
  });
}

/// Workout creation screen
class WorkoutCreationScreen extends ConsumerStatefulWidget {
  const WorkoutCreationScreen({super.key});

  @override
  ConsumerState<WorkoutCreationScreen> createState() => _WorkoutCreationScreenState();
}

class _WorkoutCreationScreenState extends ConsumerState<WorkoutCreationScreen> {
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _notesController = TextEditingController();
  final TextEditingController _searchController = TextEditingController();

  List<WorkoutExerciseEntry> _exercises = [];
  String _searchQuery = '';
  bool _isCreating = false;

  @override
  void dispose() {
    _nameController.dispose();
    _notesController.dispose();
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppAppBar(
        title: 'Create Workout',
        actions: [
          TextButton(
            onPressed: _exercises.isEmpty ? null : _saveWorkout,
            child: Text(
              'Save',
              style: TextStyle(
                color: _exercises.isEmpty ? Colors.grey : Theme.of(context).primaryColor,
              ),
            ),
          ),
        ],
      ),
      body: Column(
        children: [
          // Workout Details Section
          Container(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                TextField(
                  controller: _nameController,
                  decoration: const InputDecoration(
                    labelText: 'Workout Name',
                    hintText: 'e.g., Morning Strength Training',
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 16),
                TextField(
                  controller: _notesController,
                  decoration: const InputDecoration(
                    labelText: 'Workout Notes (Optional)',
                    hintText: 'Any additional notes...',
                    border: OutlineInputBorder(),
                  ),
                  maxLines: 2,
                ),
              ],
            ),
          ),
          const Divider(),

          // Exercise Search
          Container(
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
                          _searchController.clear();
                          setState(() => _searchQuery = '');
                        },
                      )
                    : null,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              onChanged: (value) {
                setState(() => _searchQuery = value);
              },
            ),
          ),

          // Exercise List
          Expanded(
            child: _buildExerciseList(),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: _showExerciseSelection,
        child: const Icon(Icons.add),
      ),
    );
  }

  Widget _buildExerciseList() {
    if (_exercises.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.fitness_center,
              size: 64,
              color: Colors.grey[400],
            ),
            const SizedBox(height: 16),
            Text(
              'No exercises added yet',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 8),
            Text(
              'Tap the + button to add exercises',
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: Colors.grey[600],
              ),
            ),
          ],
        ),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 100),
      itemCount: _exercises.length,
      itemBuilder: (context, index) {
        final entry = _exercises[index];
        return _buildExerciseCard(entry, index);
      },
    );
  }

  Widget _buildExerciseCard(WorkoutExerciseEntry entry, int index) {
    final totalVolume = entry.sets.fold<double>(
      0, (sum, set) => sum + (set.reps * set.weight),
    );

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    entry.exerciseName,
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.edit, size: 20),
                  onPressed: () => _editExercise(index),
                ),
                IconButton(
                  icon: const Icon(Icons.delete, size: 20),
                  onPressed: () => _removeExercise(index),
                ),
              ],
            ),

            if (entry.sets.isNotEmpty) ...[
              const SizedBox(height: 8),
              Text(
                'Sets: ${entry.sets.length}',
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  fontWeight: FontWeight.w500,
                ),
              ),
              const SizedBox(height: 8),
              ...entry.sets.asMap().entries.map((setEntry) {
                final setIndex = setEntry.key;
                final set = setEntry.value;
                return Padding(
                  padding: const EdgeInsets.only(bottom: 4),
                  child: Row(
                    children: [
                      Text(
                        'Set ${setIndex + 1}:',
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                      const SizedBox(width: 8),
                      Text(
                        '${set.reps} reps × ${set.weight}kg',
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      const Spacer(),
                      Text(
                        '${(set.reps * set.weight).toStringAsFixed(1)}kg',
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: Theme.of(context).primaryColor,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                );
              }).toList(),
              const SizedBox(height: 8),
              Text(
                'Total Volume: ${totalVolume.toStringAsFixed(1)}kg',
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                  color: Theme.of(context).primaryColor,
                ),
              ),
            ] else ...[
              const SizedBox(height: 8),
              Text(
                'No sets added yet',
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: Colors.grey[600],
                ),
              ),
              const SizedBox(height: 8),
              OutlinedButton(
                onPressed: () => _addSet(index),
                child: const Text('Add Set'),
              ),
            ],

            if (entry.notes.isNotEmpty) ...[
              const SizedBox(height: 8),
              Text(
                'Notes: ${entry.notes}',
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  fontStyle: FontStyle.italic,
                ),
              ),
            ],

            const SizedBox(height: 8),
            ElevatedButton(
              onPressed: () => _addSet(index),
              child: const Text('Add Set'),
            ),
          ],
        ),
      ),
    );
  }

  void _showExerciseSelection() {
    final searchParams = ExerciseSearchParams(
      searchQuery: _searchQuery.isEmpty ? null : _searchQuery,
    );

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (context) => DraggableScrollableSheet(
        initialChildSize: 0.8,
        maxChildSize: 0.95,
        builder: (context, scrollController) => Container(
          padding: const EdgeInsets.all(16),
          child: Column(
            children: [
              Center(
                child: Container(
                  width: 40,
                  height: 4,
                  margin: const EdgeInsets.only(bottom: 16),
                  decoration: BoxDecoration(
                    color: Colors.grey[300],
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              Text(
                'Add Exercise',
                style: Theme.of(context).textTheme.titleLarge,
              ),
              const SizedBox(height: 16),
              Expanded(
                child: Consumer(
                  builder: (context, ref, child) {
                    final exercisesAsync = ref.watch(exerciseSearchProvider(searchParams));

                    return exercisesAsync.when(
                      data: (exercises) => ListView.builder(
                        controller: scrollController,
                        itemCount: exercises.length,
                        itemBuilder: (context, index) {
                          final exercise = exercises[index];
                          return ListTile(
                            title: Text(exercise.name),
                            subtitle: Text(exercise.description),
                            trailing: const Icon(Icons.add),
                            onTap: () {
                              Navigator.of(context).pop();
                              _addExercise(exercise);
                            },
                          );
                        },
                      ),
                      loading: () => const LoadingWidget(message: 'Loading exercises...'),
                      error: (error, stackTrace) => Center(
                        child: Text('Error: $error'),
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _addExercise(SimpleExercise exercise) {
    setState(() {
      _exercises.add(WorkoutExerciseEntry(
        exerciseId: exercise.id,
        exerciseName: exercise.name,
        sets: [],
      ));
    });
  }

  void _editExercise(int index) {
    final entry = _exercises[index];

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (context) => DraggableScrollableSheet(
        initialChildSize: 0.6,
        maxChildSize: 0.8,
        builder: (context, scrollController) => Container(
          padding: const EdgeInsets.all(16),
          child: Column(
            children: [
              Text(
                'Edit ${entry.exerciseName}',
                style: Theme.of(context).textTheme.titleLarge,
              ),
              const SizedBox(height: 16),
              Expanded(
                child: ListView.builder(
                  controller: scrollController,
                  itemCount: entry.sets.length + 1,
                  itemBuilder: (context, index) {
                    if (index == entry.sets.length) {
                      return ListTile(
                        leading: const Icon(Icons.add),
                        title: const Text('Add New Set'),
                        onTap: () => _addSetModal(_exercises.indexOf(entry)),
                      );
                    }

                    final set = entry.sets[index];
                    return ListTile(
                      title: Text('Set ${index + 1}'),
                      subtitle: Text('${set.reps} reps × ${set.weight}kg'),
                      trailing: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          IconButton(
                            icon: const Icon(Icons.edit),
                            onPressed: () => _editSetModal(_exercises.indexOf(entry), index),
                          ),
                          IconButton(
                            icon: const Icon(Icons.delete),
                            onPressed: () => _removeSet(_exercises.indexOf(entry), index),
                          ),
                        ],
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _addSet(int exerciseIndex) {
    _addSetModal(exerciseIndex);
  }

  void _addSetModal(int exerciseIndex) {
    final repsController = TextEditingController();
    final weightController = TextEditingController();

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Add Set'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: repsController,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                labelText: 'Reps',
                hintText: 'e.g., 10',
              ),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: weightController,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                labelText: 'Weight (kg)',
                hintText: 'e.g., 20.5',
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              final reps = int.tryParse(repsController.text);
              final weight = double.tryParse(weightController.text);

              if (reps != null && weight != null && reps > 0 && weight >= 0) {
                setState(() {
                  _exercises[exerciseIndex] = _exercises[exerciseIndex].copyWith(
                    sets: [..._exercises[exerciseIndex].sets, WorkoutSet(reps: reps, weight: weight)],
                  );
                });
                Navigator.of(context).pop();
              } else {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Please enter valid reps and weight'),
                    backgroundColor: Colors.red,
                  ),
                );
              }
            },
            child: const Text('Add'),
          ),
        ],
      ),
    );
  }

  void _editSetModal(int exerciseIndex, int setIndex) {
    final set = _exercises[exerciseIndex].sets[setIndex];
    final repsController = TextEditingController(text: set.reps.toString());
    final weightController = TextEditingController(text: set.weight.toString());

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Edit Set'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: repsController,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                labelText: 'Reps',
                hintText: 'e.g., 10',
              ),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: weightController,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                labelText: 'Weight (kg)',
                hintText: 'e.g., 20.5',
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              final reps = int.tryParse(repsController.text);
              final weight = double.tryParse(weightController.text);

              if (reps != null && weight != null && reps > 0 && weight >= 0) {
                setState(() {
                  final updatedSets = List<WorkoutSet>.from(_exercises[exerciseIndex].sets);
                  updatedSets[setIndex] = WorkoutSet(reps: reps, weight: weight);
                  _exercises[exerciseIndex] = _exercises[exerciseIndex].copyWith(sets: updatedSets);
                });
                Navigator.of(context).pop();
              } else {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Please enter valid reps and weight'),
                    backgroundColor: Colors.red,
                  ),
                );
              }
            },
            child: const Text('Save'),
          ),
        ],
      ),
    );
  }

  void _removeSet(int exerciseIndex, int setIndex) {
    setState(() {
      final updatedSets = List<WorkoutSet>.from(_exercises[exerciseIndex].sets);
      updatedSets.removeAt(setIndex);
      _exercises[exerciseIndex] = _exercises[exerciseIndex].copyWith(sets: updatedSets);
    });
  }

  void _removeExercise(int index) {
    setState(() {
      _exercises.removeAt(index);
    });
  }

  void _saveWorkout() async {
    if (_nameController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please enter a workout name'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    if (_exercises.isEmpty || _exercises.every((e) => e.sets.isEmpty)) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please add at least one exercise with a set'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    setState(() => _isCreating = true);

    try {
      // Simulate workout creation
      await Future.delayed(const Duration(seconds: 1));

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Workout created successfully!'),
            backgroundColor: Colors.green,
          ),
        );
        Navigator.of(context).pop();
      }
    } catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error creating workout: $error'),
            backgroundColor: Colors.red,
          ),
        );
      }
    } finally {
      setState(() => _isCreating = false);
    }
  }
}