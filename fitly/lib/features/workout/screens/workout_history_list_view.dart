import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:fitly/database/app_database.dart';
import 'package:fitly/providers/workout_providers.dart';
import 'package:fitly/providers/database_providers.dart';
import 'package:fitly/services/workout_manager.dart';

class WorkoutHistoryListView extends ConsumerWidget {
  final Workout workout;

  const WorkoutHistoryListView({
    super.key,
    required this.workout,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final workoutDetailsAsync = ref.watch(workoutWithDetailsProvider(workout.id));

    return Scaffold(
      appBar: AppBar(
        title: Text(
          'View Past Workout Session',
          style: const TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w600,
          ),
        ),
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
        leading: IconButton(
          icon: const Icon(Icons.close),
          onPressed: () => Navigator.of(context).pop(),
        ),
      ),
      body: workoutDetailsAsync.when(
        data: (workoutDetails) {
          if (workoutDetails == null) {
            return const Center(
              child: Text('Workout details not found'),
            );
          }

          return FutureBuilder<Map<String, String>>(
            future: _fetchExerciseNames(ref),
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) {
                return const Center(child: CircularProgressIndicator());
              }

              final exerciseNames = snapshot.data ?? {};

              return SingleChildScrollView(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Workout Header Card
                    _buildWorkoutHeader(context, workout),
                    const SizedBox(height: 24),
                    
                    // Workout Stats
                    _buildWorkoutStats(context, workout, workoutDetails),
                    const SizedBox(height: 24),
                    
                    // Notes Section
                    if (workout.notes != null && workout.notes!.isNotEmpty) ...[
                      _buildNotesSection(context, workout.notes!),
                      const SizedBox(height: 24),
                    ],
                    
                    // Exercises Section
                    _buildExercisesSection(context, workoutDetails, exerciseNames),
                  ],
                ),
              );
            },
          );
        },
        loading: () => const Center(
          child: CircularProgressIndicator(),
        ),
        error: (error, _) => Center(
          child: Padding(
            padding: const EdgeInsets.all(24.0),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  Icons.error_outline,
                  size: 64,
                  color: Colors.red.shade400,
                ),
                const SizedBox(height: 16),
                Text(
                  'Error loading workout details',
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                        color: Colors.red.shade600,
                      ),
                ),
                const SizedBox(height: 8),
                Text(
                  error.toString(),
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: Colors.grey.shade600,
                      ),
                  textAlign: TextAlign.center,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildWorkoutHeader(BuildContext context, Workout workout) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Theme.of(context).colorScheme.primary.withOpacity(0.1),
            Theme.of(context).colorScheme.secondary.withOpacity(0.1),
          ],
        ),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: Theme.of(context).colorScheme.outline.withOpacity(0.2),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            workout.name,
            style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.bold,
                  color: Theme.of(context).colorScheme.primary,
                ),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Icon(
                Icons.calendar_today,
                size: 20,
                color: Theme.of(context).colorScheme.onSurface.withOpacity(0.7),
              ),
              const SizedBox(width: 8),
              Text(
                _formatFullDate(workout.startTime ?? DateTime.now()),
                style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                      color: Theme.of(context).colorScheme.onSurface.withOpacity(0.8),
                    ),
              ),
              const SizedBox(width: 16),
              Icon(
                Icons.access_time,
                size: 20,
                color: Theme.of(context).colorScheme.onSurface.withOpacity(0.7),
              ),
              const SizedBox(width: 8),
              Text(
                _formatTimeWithSeconds(workout.startTime ?? DateTime.now()),
                style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                      color: Theme.of(context).colorScheme.onSurface.withOpacity(0.8),
                    ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildWorkoutStats(BuildContext context, Workout workout, WorkoutWithDetails workoutDetails) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: Theme.of(context).colorScheme.outline.withOpacity(0.2),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Workout Statistics',
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
          ),
          const SizedBox(height: 16),
          // All 3 stats in one row for compact layout
          Row(
            children: [
              Expanded(
                child: _buildStatItem(
                  context,
                  Icons.fitness_center,
                  'Exercises',
                  '${workoutDetails.exerciseEntries.length}',
                  Colors.blue,
                ),
              ),
              Expanded(
                child: _buildStatItem(
                  context,
                  Icons.list,
                  'Total Sets',
                  '${workoutDetails.totalSets}',
                  Colors.green,
                ),
              ),
              if (workout.startTime != null && workout.endTime != null)
                Expanded(
                  child: _buildStatItem(
                    context,
                    Icons.timer,
                    'Duration',
                    _formatDuration(workout.endTime!.difference(workout.startTime!)),
                    Colors.orange,
                  ),
                ),
            ],
          ),
          if (workout.totalVolume != null && workout.totalVolume! > 0) ...[
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: _buildStatItem(
                    context,
                    Icons.trending_up,
                    'Volume',
                    '${workout.totalVolume!.toStringAsFixed(0)} kg',
                    Colors.purple,
                  ),
                ),
                // Empty spacer to balance the layout
                const Expanded(child: SizedBox()),
                const Expanded(child: SizedBox()),
              ],
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildStatItem(BuildContext context, IconData icon, String label, String value, Color color) {
    return Column(
      children: [
        Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: color.withOpacity(0.1),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Icon(
            icon,
            color: color,
            size: 24,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          value,
          style: Theme.of(context).textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.bold,
                color: color,
              ),
        ),
        Text(
          label,
          style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: Theme.of(context).colorScheme.onSurface.withOpacity(0.6),
              ),
        ),
      ],
    );
  }

  Widget _buildNotesSection(BuildContext context, String notes) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: Theme.of(context).colorScheme.outline.withOpacity(0.2),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                Icons.note,
                size: 20,
                color: Theme.of(context).colorScheme.primary,
              ),
              const SizedBox(width: 8),
              Text(
                'Workout Notes',
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            notes,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: Theme.of(context).colorScheme.onSurface.withOpacity(0.8),
                ),
          ),
        ],
      ),
    );
  }

  Future<Map<String, String>> _fetchExerciseNames(WidgetRef ref) async {
    try {
      final database = ref.read(databaseProvider);
      final exercises = await database.exerciseDao.getAllExercises();
      return {for (var exercise in exercises) exercise.id: exercise.name};
    } catch (e) {
      debugPrint('Error fetching exercise names: $e');
      return {};
    }
  }

  Widget _buildExercisesSection(BuildContext context, WorkoutWithDetails workoutDetails, Map<String, String> exerciseNames) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(
              Icons.fitness_center,
              size: 20,
              color: Theme.of(context).colorScheme.primary,
            ),
            const SizedBox(width: 8),
            Text(
              'Exercises & Sets',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
            ),
          ],
        ),
        const SizedBox(height: 16),
        // Compact Table Layout
        Container(
          decoration: BoxDecoration(
            color: Theme.of(context).colorScheme.surface,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: Theme.of(context).colorScheme.outline.withOpacity(0.2),
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.05),
                blurRadius: 4,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: Column(
            children: [
              // Table Header
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                decoration: BoxDecoration(
                  color: Theme.of(context).colorScheme.primaryContainer.withOpacity(0.3),
                  borderRadius: const BorderRadius.only(
                    topLeft: Radius.circular(12),
                    topRight: Radius.circular(12),
                  ),
                ),
                child: Row(
                  children: [
                    const SizedBox(width: 40), // Exercise number column
                    Expanded(
                      flex: 2,
                      child: Text(
                        'Exercise',
                        style: Theme.of(context).textTheme.titleSmall?.copyWith(
                              fontWeight: FontWeight.bold,
                            ),
                      ),
                    ),
                    Expanded(
                      child: Text(
                        'Sets',
                        style: Theme.of(context).textTheme.titleSmall?.copyWith(
                              fontWeight: FontWeight.bold,
                            ),
                        textAlign: TextAlign.center,
                      ),
                    ),
                    Expanded(
                      child: Text(
                        'Details',
                        style: Theme.of(context).textTheme.titleSmall?.copyWith(
                              fontWeight: FontWeight.bold,
                            ),
                      ),
                    ),
                    const SizedBox(width: 80), // Status column
                  ],
                ),
              ),
              // Table Rows
              ...workoutDetails.exerciseEntries.asMap().entries.map((entry) {
                final index = entry.key;
                final exerciseEntryWithSets = entry.value;
                
                return _CompactExerciseRow(
                  exerciseEntryWithSets: exerciseEntryWithSets,
                  exerciseNumber: index + 1,
                  exerciseName: exerciseNames[exerciseEntryWithSets.entry.exerciseId] ?? 'Unknown Exercise',
                );
              }),
            ],
          ),
        ),
      ],
    );
  }

  String _formatFullDate(DateTime date) {
    const months = [
      'January', 'February', 'March', 'April', 'May', 'June',
      'July', 'August', 'September', 'October', 'November', 'December'
    ];
    return '${months[date.month - 1]} ${date.day}, ${date.year}';
  }

  String _formatTimeWithSeconds(DateTime date) {
    final hour = date.hour.toString().padLeft(2, '0');
    final minute = date.minute.toString().padLeft(2, '0');
    final second = date.second.toString().padLeft(2, '0');
    return '$hour:$minute:$second';
  }

  String _formatDuration(Duration duration) {
    final hours = duration.inHours;
    final minutes = duration.inMinutes.remainder(60);
    final seconds = duration.inSeconds.remainder(60);
    
    if (hours > 0) {
      return '${hours}h ${minutes}m ${seconds}s';
    } else if (minutes > 0) {
      return '${minutes}m ${seconds}s';
    } else {
      return '${seconds}s';
    }
  }
}

class _CompactExerciseRow extends StatelessWidget {
  final ExerciseEntryWithSets exerciseEntryWithSets;
  final int exerciseNumber;
  final String exerciseName;

  const _CompactExerciseRow({
    required this.exerciseEntryWithSets,
    required this.exerciseNumber,
    required this.exerciseName,
  });

  @override
  Widget build(BuildContext context) {
    final exerciseEntry = exerciseEntryWithSets.entry;
    final sets = exerciseEntryWithSets.sets;
    final completedSets = sets.where((set) => set.completed).length;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 3),
      decoration: BoxDecoration(
        border: Border(
          bottom: BorderSide(
            color: Theme.of(context).colorScheme.outline.withOpacity(0.1),
            width: 0.5,
          ),
        ),
      ),
      child: Row(
        children: [
          // Exercise Number
          SizedBox(
            width: 40,
            child: Text(
              '$exerciseNumber',
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
              textAlign: TextAlign.center,
            ),
          ),
          
          // Exercise Name
          Expanded(
            flex: 2,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  exerciseName,
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                if (exerciseEntry.notes != null && exerciseEntry.notes!.isNotEmpty)
                  Padding(
                    padding: const EdgeInsets.only(top: 2),
                    child: Text(
                      exerciseEntry.notes!,
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            color: Theme.of(context).colorScheme.onSurface.withOpacity(0.6),
                            fontStyle: FontStyle.italic,
                            fontSize: 11,
                          ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
              ],
            ),
          ),
          
          // Sets Count
          Expanded(
            child: Text(
              '$completedSets/${sets.length}',
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: completedSets == sets.length 
                        ? Colors.green 
                        : Colors.orange,
                    fontWeight: FontWeight.w600,
                  ),
              textAlign: TextAlign.center,
            ),
          ),
          
          // Details (compact set info)
          Expanded(
            child: Text(
              _getCompactSetDetails(sets),
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: Theme.of(context).colorScheme.onSurface.withOpacity(0.7),
                    fontSize: 11,
                  ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
          
          // Status
          SizedBox(
            width: 80,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 3),
              decoration: BoxDecoration(
                color: exerciseEntry.completed
                    ? Colors.green.withOpacity(0.1)
                    : Colors.orange.withOpacity(0.1),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Text(
                exerciseEntry.completed ? 'Done' : 'Partial',
                style: TextStyle(
                  color: exerciseEntry.completed ? Colors.green : Colors.orange,
                  fontWeight: FontWeight.w600,
                  fontSize: 10,
                ),
                textAlign: TextAlign.center,
              ),
            ),
          ),
        ],
      ),
    );
  }

  String _getCompactSetDetails(List<WorkoutSet> sets) {
    if (sets.isEmpty) return 'No sets';
    
    // Get representative set info
    final firstSet = sets.first;
    final parts = <String>[];
    
    if (sets.length > 1) {
      parts.add('${sets.length} sets');
    }
    
    if (firstSet.weight != null && firstSet.weight! > 0) {
      parts.add('${firstSet.weight!.toStringAsFixed(0)}kg');
    }
    if (firstSet.reps != null && firstSet.reps! > 0) {
      parts.add('${firstSet.reps} reps');
    }
    if (firstSet.duration != null && firstSet.duration! > 0) {
      parts.add('Duration ${firstSet.duration}s');
    }
    if (firstSet.distance != null && firstSet.distance! > 0) {
      parts.add('${firstSet.distance!.toStringAsFixed(0)}m');
    }
    
    return parts.isEmpty ? 'No data' : parts.join(' • ');
  }
}

class _ExerciseCard extends StatelessWidget {
  final ExerciseEntryWithSets exerciseEntryWithSets;
  final int exerciseNumber;
  final String exerciseName;

  const _ExerciseCard({
    required this.exerciseEntryWithSets,
    required this.exerciseNumber,
    required this.exerciseName,
  });

  @override
  Widget build(BuildContext context) {
    final exerciseEntry = exerciseEntryWithSets.entry;
    final sets = exerciseEntryWithSets.sets;
    final completedSets = sets.where((set) => set.completed).length;

    return Container(
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: Theme.of(context).colorScheme.outline.withOpacity(0.2),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 4,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Exercise Header
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Theme.of(context).colorScheme.primaryContainer.withOpacity(0.3),
              borderRadius: const BorderRadius.only(
                topLeft: Radius.circular(12),
                topRight: Radius.circular(12),
              ),
            ),
            child: Row(
              children: [
                Container(
                  width: 32,
                  height: 32,
                  decoration: BoxDecoration(
                    color: Theme.of(context).colorScheme.primary,
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Center(
                    child: Text(
                      '$exerciseNumber',
                      style: TextStyle(
                        color: Theme.of(context).colorScheme.onPrimary,
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        exerciseName,
                        style: Theme.of(context).textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.bold,
                            ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        '$completedSets of ${sets.length} sets completed',
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                              color: Theme.of(context).colorScheme.onSurface.withOpacity(0.7),
                            ),
                      ),
                    ],
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    color: exerciseEntry.completed 
                        ? Colors.green.withOpacity(0.1)
                        : Colors.orange.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    exerciseEntry.completed ? 'Completed' : 'Incomplete',
                    style: TextStyle(
                      color: exerciseEntry.completed ? Colors.green : Colors.orange,
                      fontWeight: FontWeight.w600,
                      fontSize: 12,
                    ),
                  ),
                ),
              ],
            ),
          ),
          
          // Sets List
          if (sets.isNotEmpty) ...[
            const SizedBox(height: 12),
            ...sets.asMap().entries.map((entry) {
              final setIndex = entry.key;
              final set = entry.value;
              
              return Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                child: _SetRow(
                  setNumber: setIndex + 1,
                  workoutSet: set,
                ),
              );
            }),
          ],
          
          // Exercise Notes
          if (exerciseEntry.notes != null && exerciseEntry.notes!.isNotEmpty) ...[
            const SizedBox(height: 12),
            Container(
              margin: const EdgeInsets.symmetric(horizontal: 16),
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Theme.of(context).colorScheme.surfaceVariant.withOpacity(0.3),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Row(
                children: [
                  Icon(
                    Icons.note_alt,
                    size: 16,
                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      exerciseEntry.notes!,
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            color: Theme.of(context).colorScheme.onSurfaceVariant,
                            fontStyle: FontStyle.italic,
                          ),
                    ),
                  ),
                ],
              ),
            ),
          ],
          
          const SizedBox(height: 8),
        ],
      ),
    );
  }
}

class _SetRow extends StatelessWidget {
  final int setNumber;
  final WorkoutSet workoutSet;

  const _SetRow({
    required this.setNumber,
    required this.workoutSet,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: workoutSet.completed 
            ? Colors.green.withOpacity(0.05)
            : Colors.grey.withOpacity(0.05),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(
          color: workoutSet.completed 
              ? Colors.green.withOpacity(0.2)
              : Colors.grey.withOpacity(0.2),
        ),
      ),
      child: Row(
        children: [
          // Set Number
          Container(
            width: 24,
            height: 24,
            decoration: BoxDecoration(
              color: workoutSet.completed 
                  ? Colors.green
                  : Colors.grey,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Center(
              child: Text(
                '$setNumber',
                style: TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                  fontSize: 12,
                ),
              ),
            ),
          ),
          const SizedBox(width: 12),
          
          // Set Details
          Expanded(
            child: Text(
              _formatSetDetails(workoutSet),
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    fontWeight: workoutSet.completed ? FontWeight.w600 : FontWeight.normal,
                    color: workoutSet.completed 
                        ? Theme.of(context).colorScheme.onSurface
                        : Theme.of(context).colorScheme.onSurface.withOpacity(0.7),
                  ),
            ),
          ),
          
          // Completion Status
          Icon(
            workoutSet.completed ? Icons.check_circle : Icons.circle_outlined,
            size: 20,
            color: workoutSet.completed ? Colors.green : Colors.grey,
          ),
        ],
      ),
    );
  }

  String _formatSetDetails(WorkoutSet set) {
    final parts = <String>[];

    if (set.weight != null && set.weight! > 0) {
      parts.add('${set.weight!.toStringAsFixed(1)} kg');
    }
    if (set.reps != null && set.reps! > 0) {
      parts.add('${set.reps} reps');
    }
    if (set.duration != null && set.duration! > 0) {
      parts.add('Duration ${set.duration}s');
    }
    if (set.distance != null && set.distance! > 0) {
      parts.add('${set.distance!.toStringAsFixed(1)} m');
    }
    if (set.workTime != null && set.workTime! > 0) {
      parts.add('${set.workTime}s work');
    }
    if (set.restTime != null && set.restTime! > 0) {
      parts.add('${set.restTime}s rest');
    }

    return parts.isEmpty ? 'No data' : parts.join(' • ');
  }
}
