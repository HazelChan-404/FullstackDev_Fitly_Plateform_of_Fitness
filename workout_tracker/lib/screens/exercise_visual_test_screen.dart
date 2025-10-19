import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:workout_tracker/database/app_database.dart';
import 'package:workout_tracker/models/exercise.dart' as models;
import 'package:workout_tracker/features/workout/widgets/bodyweight_set_row.dart';
import 'package:workout_tracker/features/workout/widgets/interval_set_row.dart';
import 'package:workout_tracker/features/workout/screens/workout_session_screen.dart';
import 'package:workout_tracker/providers/database_providers.dart';

/// Visual test screen to see all exercises being added to a workout
///
/// This screen allows you to:
/// 1. See all 75 default exercises loaded from the database
/// 2. Add them one by one to see how they render
/// 3. Auto-add all exercises to test layout at once
/// 4. Filter by exercise type to test specific types
class ExerciseVisualTestScreen extends ConsumerStatefulWidget {
  const ExerciseVisualTestScreen({super.key});

  @override
  ConsumerState<ExerciseVisualTestScreen> createState() => _ExerciseVisualTestScreenState();
}

class _ExerciseVisualTestScreenState extends ConsumerState<ExerciseVisualTestScreen> {
  final List<WorkoutExercise> _exercises = [];
  List<models.Exercise> _allExercises = [];
  bool _isLoading = true;
  String? _filterType;
  bool _autoAddInProgress = false;
  int _currentAutoAddIndex = 0;

  @override
  void initState() {
    super.initState();
    _loadExercises();
  }

  Future<void> _loadExercises() async {
    setState(() => _isLoading = true);

    final database = ref.read(databaseProvider);
    final exercises = await database.exerciseDao.getAllExercises();

    setState(() {
      _allExercises = exercises.map((e) => models.Exercise.fromTableData(e)).toList();
      _isLoading = false;
    });
  }

  List<models.Exercise> get _filteredExercises {
    if (_filterType == null) return _allExercises;
    return _allExercises.where((e) => e.exerciseType == _filterType).toList();
  }

  void _addExercise(models.Exercise exercise) {
    final exerciseType = models.ExerciseType.fromJson(exercise.exerciseType);
    ExerciseSet defaultSet;

    switch (exerciseType) {
      case models.ExerciseType.cardio:
        defaultSet = ExerciseSet(
          reps: 1,
          weight: 0,
          isCompleted: false,
          duration: 30.0,
          calories: 200,
        );
        break;
      case models.ExerciseType.hiit:
        defaultSet = ExerciseSet(
          reps: 1,
          weight: 0,
          isCompleted: false,
          rounds: 3,
          workDuration: 30.0,
          restDuration: 15.0,
        );
        break;
      case models.ExerciseType.bodyweight:
        defaultSet = ExerciseSet(
          reps: 10,
          weight: 0,
          isCompleted: false,
        );
        break;
      case models.ExerciseType.strength:
      default:
        defaultSet = ExerciseSet(
          reps: 10,
          weight: 20,
          isCompleted: false,
        );
        break;
    }

    final hybridExercise = HybridExercise(
      id: exercise.id,
      name: exercise.name,
      category: exercise.category,
      equipment: exercise.equipment ?? 'None',
      type: exerciseType,
    );

    setState(() {
      _exercises.add(WorkoutExercise(
        exercise: hybridExercise,
        sets: [defaultSet],
        exerciseEntryId: null,
      ));
    });

    // Scroll to bottom after adding
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _scrollToBottom();
    });
  }

  void _scrollToBottom() {
    // This will be called after the widget is built
    if (_scrollController.hasClients) {
      _scrollController.animateTo(
        _scrollController.position.maxScrollExtent,
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeOut,
      );
    }
  }

  Future<void> _autoAddAll() async {
    setState(() {
      _autoAddInProgress = true;
      _currentAutoAddIndex = 0;
    });

    final filtered = _filteredExercises;

    for (int i = 0; i < filtered.length; i++) {
      if (!_autoAddInProgress) break; // Stop if user cancels

      setState(() => _currentAutoAddIndex = i);
      _addExercise(filtered[i]);

      // Add delay so user can see the animation
      await Future.delayed(const Duration(milliseconds: 200));
    }

    setState(() => _autoAddInProgress = false);
  }

  void _stopAutoAdd() {
    setState(() => _autoAddInProgress = false);
  }

  void _clearAll() {
    setState(() {
      _exercises.clear();
      _currentAutoAddIndex = 0;
    });
  }

  final ScrollController _scrollController = ScrollController();

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Exercise Visual Test'),
        actions: [
          // Filter dropdown
          PopupMenuButton<String?>(
            icon: const Icon(Icons.filter_list),
            onSelected: (value) {
              setState(() => _filterType = value);
            },
            itemBuilder: (context) => [
              const PopupMenuItem(value: null, child: Text('All Types')),
              const PopupMenuItem(value: 'strength', child: Text('Strength Only')),
              const PopupMenuItem(value: 'bodyweight', child: Text('Bodyweight Only')),
              const PopupMenuItem(value: 'cardio', child: Text('Cardio Only')),
              const PopupMenuItem(value: 'hiit', child: Text('HIIT Only')),
            ],
          ),
          // Clear button
          IconButton(
            icon: const Icon(Icons.clear_all),
            onPressed: _exercises.isEmpty ? null : _clearAll,
            tooltip: 'Clear All',
          ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : Column(
              children: [
                // Stats header
                Container(
                  padding: const EdgeInsets.all(16),
                  color: Colors.blue.shade50,
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceAround,
                    children: [
                      _StatChip(
                        label: 'Available',
                        value: '${_filteredExercises.length}',
                        color: Colors.blue,
                      ),
                      _StatChip(
                        label: 'Added',
                        value: '${_exercises.length}',
                        color: Colors.green,
                      ),
                      _StatChip(
                        label: 'Filter',
                        value: _filterType ?? 'All',
                        color: Colors.orange,
                      ),
                    ],
                  ),
                ),

                // Exercise list (added exercises)
                Expanded(
                  child: _exercises.isEmpty
                      ? Center(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(Icons.fitness_center, size: 64, color: Colors.grey.shade400),
                              const SizedBox(height: 16),
                              Text(
                                'No exercises added yet',
                                style: Theme.of(context).textTheme.titleLarge?.copyWith(
                                      color: Colors.grey.shade600,
                                    ),
                              ),
                              const SizedBox(height: 8),
                              Text(
                                'Tap "Add Next" or "Auto Add All" below',
                                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                                      color: Colors.grey.shade500,
                                    ),
                              ),
                            ],
                          ),
                        )
                      : ListView.builder(
                          controller: _scrollController,
                          padding: const EdgeInsets.all(16),
                          itemCount: _exercises.length,
                          itemBuilder: (context, index) {
                            final exercise = _exercises[index];
                            return _ExerciseTestCard(
                              exercise: exercise,
                              exerciseIndex: index,
                              onRemove: () {
                                setState(() => _exercises.removeAt(index));
                              },
                            );
                          },
                        ),
                ),

                // Control buttons
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.1),
                        blurRadius: 10,
                        offset: const Offset(0, -2),
                      ),
                    ],
                  ),
                  child: SafeArea(
                    top: false,
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        // Progress indicator during auto-add
                        if (_autoAddInProgress) ...[
                          LinearProgressIndicator(
                            value: _currentAutoAddIndex / _filteredExercises.length,
                          ),
                          const SizedBox(height: 8),
                          Text(
                            'Adding exercise ${_currentAutoAddIndex + 1} of ${_filteredExercises.length}',
                            style: Theme.of(context).textTheme.bodySmall,
                          ),
                          const SizedBox(height: 12),
                        ],

                        Row(
                          children: [
                            // Add Next button
                            Expanded(
                              child: OutlinedButton.icon(
                                onPressed: _autoAddInProgress || _exercises.length >= _filteredExercises.length
                                    ? null
                                    : () => _addExercise(_filteredExercises[_exercises.length]),
                                icon: const Icon(Icons.add),
                                label: const Text('Add Next'),
                              ),
                            ),
                            const SizedBox(width: 8),
                            // Auto Add All / Stop button
                            Expanded(
                              flex: 2,
                              child: FilledButton.icon(
                                onPressed: _exercises.length >= _filteredExercises.length
                                    ? null
                                    : (_autoAddInProgress ? _stopAutoAdd : _autoAddAll),
                                icon: Icon(_autoAddInProgress ? Icons.stop : Icons.play_arrow),
                                label: Text(_autoAddInProgress ? 'Stop Auto-Add' : 'Auto Add All'),
                                style: FilledButton.styleFrom(
                                  backgroundColor: _autoAddInProgress ? Colors.red : Colors.green,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
    );
  }
}

class _StatChip extends StatelessWidget {
  final String label;
  final String value;
  final Color color;

  const _StatChip({
    required this.label,
    required this.value,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(
          value,
          style: Theme.of(context).textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.bold,
                color: color,
              ),
        ),
        Text(
          label,
          style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: Colors.grey.shade600,
              ),
        ),
      ],
    );
  }
}

class _ExerciseTestCard extends StatelessWidget {
  final WorkoutExercise exercise;
  final int exerciseIndex;
  final VoidCallback onRemove;

  const _ExerciseTestCard({
    required this.exercise,
    required this.exerciseIndex,
    required this.onRemove,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      elevation: 2,
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header
            Row(
              children: [
                // Exercise number badge
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: Colors.blue.shade100,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    '#${exerciseIndex + 1}',
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      color: Colors.blue.shade700,
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        exercise.exercise.name,
                        style: Theme.of(context).textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.bold,
                            ),
                      ),
                      const SizedBox(height: 4),
                      Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                            decoration: BoxDecoration(
                              color: exercise.exercise.type.color.withOpacity(0.1),
                              borderRadius: BorderRadius.circular(4),
                            ),
                            child: Text(
                              exercise.exercise.type.displayName,
                              style: TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w600,
                                color: exercise.exercise.type.color,
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Text(
                            exercise.exercise.category,
                            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                  color: Colors.grey.shade600,
                                ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.delete_outline),
                  color: Colors.red,
                  onPressed: onRemove,
                ),
              ],
            ),
            const SizedBox(height: 12),

            // Set row preview
            _buildSetPreview(context),
          ],
        ),
      ),
    );
  }

  Widget _buildSetPreview(BuildContext context) {
    final set = exercise.sets.first;
    final exerciseType = exercise.exercise.type;

    switch (exerciseType) {
      case models.ExerciseType.hiit:
        return IntervalSetRow(
          setNumber: 1,
          set: set,
          onToggle: () {},
          onRemove: () {},
          onUpdateRounds: (rounds) {},
          onUpdateWorkDuration: (duration) {},
          onUpdateRestDuration: (duration) {},
        );
      case models.ExerciseType.bodyweight:
        return BodyweightSetRow(
          setNumber: 1,
          set: set,
          onToggle: () {},
          onRemove: () {},
          onUpdateReps: (reps) {},
        );
      case models.ExerciseType.cardio:
        return Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: Colors.pink.shade50,
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: Colors.pink.shade200),
          ),
          child: Row(
            children: [
              Icon(Icons.timer, color: Colors.pink.shade600),
              const SizedBox(width: 8),
              Text('${set.duration?.toInt() ?? 30} min'),
              const SizedBox(width: 16),
              Icon(Icons.local_fire_department, color: Colors.orange.shade600),
              const SizedBox(width: 8),
              Text('${set.calories ?? 200} cal'),
            ],
          ),
        );
      case models.ExerciseType.strength:
      default:
        return Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: Colors.blue.shade50,
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: Colors.blue.shade200),
          ),
          child: Row(
            children: [
              Text('${set.reps} reps', style: const TextStyle(fontWeight: FontWeight.bold)),
              const SizedBox(width: 16),
              Text('@ ${set.weight} kg', style: const TextStyle(fontWeight: FontWeight.bold)),
            ],
          ),
        );
    }
  }
}
