import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../providers/mock_providers.dart';
import '../widgets/start_workout_button.dart';
import '../widgets/routine_template_panel.dart';
import '../widgets/workout_history_calendar.dart';
import '../widgets/workout_history_panel.dart';
import '../models/workout_category.dart';
import '../widgets/workout_category_selection_dialog.dart';
import 'package:workout_tracker/providers/workout_providers.dart';
import 'package:workout_tracker/database/app_database.dart';

class WorkoutPage extends ConsumerWidget {
  const WorkoutPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // No need to watch workoutHistoryProvider here - WorkoutHistoryPanel will handle it
    return SingleChildScrollView(
      child: Column(
        children: [
          const SizedBox(height: 16),
          // Start Workout Button
          StartWorkoutButton(
            onPressed: () {
              _showStartWorkoutDialog(context);
            },
          ),
          const SizedBox(height: 8),
          // Routine Template Panel
          RoutineTemplatePanel(
            onRoutineSelected: (routine) {
              _startWorkoutWithRoutine(context, routine);
            },
          ),
          // Workout History Calendar
          WorkoutHistoryCalendar(
            onDateSelected: (date) {
              _showWorkoutsForDate(context, date, ref);
            },
          ),
          // Workout History Panel
          WorkoutHistoryPanel(
            onWorkoutTapped: (workout) {
              _showWorkoutDetailsFromDatabase(context, workout);
            },
          ),
          const SizedBox(height: 100), // Extra space for FAB
        ],
      ),
    );
  }

  void _showStartWorkoutDialog(BuildContext context) {
    // Navigate directly to workout session
    // Exercise type will be determined by each individual exercise
    context.push('/workout-session');
  }

  void _startWorkoutWithRoutine(
      BuildContext context, WorkoutRoutine routine) {
    // Navigate directly to workout session with routine name
    // Exercise type will be determined by each individual exercise
    context.push('/workout-session?routineName=${Uri.encodeComponent(routine.name)}');
  }

  void _showWorkoutsForDate(
      BuildContext context, DateTime date, WidgetRef ref) {
    final workoutHistoryAsync = ref.read(workoutHistoryProvider(
      WorkoutHistoryParams(
        startDate: DateTime(date.year, date.month, date.day),
        endDate: DateTime(date.year, date.month, date.day, 23, 59, 59),
      ),
    ));

    // Handle async data
    workoutHistoryAsync.when(
      data: (workouts) {
        if (workouts.isEmpty) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('No workouts on ${_formatDate(date)}'),
              duration: const Duration(seconds: 2),
            ),
          );
          return;
        }

        _showWorkoutsBottomSheet(context, date, workouts);
      },
      loading: () {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Loading workouts...'),
            duration: Duration(seconds: 1),
          ),
        );
      },
      error: (error, _) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error loading workouts: $error'),
            duration: const Duration(seconds: 2),
          ),
        );
      },
    );
  }

  void _showWorkoutsBottomSheet(BuildContext context, DateTime date, List<Workout> workouts) {
    showModalBottomSheet(
      context: context,
      builder: (context) => Container(
        padding: const EdgeInsets.all(16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Workouts on ${_formatDate(date)}',
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
            ),
            const SizedBox(height: 16),
            ...workouts.map((workout) => ListTile(
                  leading: Icon(
                    Icons.fitness_center,
                    color: workout.status == 'completed' ? Colors.green : Colors.orange,
                  ),
                  title: Text(workout.name),
                  subtitle: Text(
                    _formatWorkoutSubtitle(workout),
                  ),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () {
                    Navigator.pop(context);
                    _showWorkoutDetailsFromDatabase(context, workout);
                  },
                )),
          ],
        ),
      ),
    );
  }

  String _formatWorkoutSubtitle(Workout workout) {
    final startTime = workout.startTime;
    final endTime = workout.endTime;

    if (startTime != null && endTime != null) {
      final duration = endTime.difference(startTime);
      return '${workout.status} • ${_formatDuration(duration)}';
    } else {
      return workout.status;
    }
  }

  void _showWorkoutDetailsFromDatabase(BuildContext context, Workout workout) {
    showDialog(
      context: context,
      builder: (context) => Consumer(
        builder: (context, ref, child) {
          final workoutDetailsAsync = ref.watch(workoutWithDetailsProvider(workout.id));

          return AlertDialog(
            title: Text(workout.name),
            content: workoutDetailsAsync.when(
              data: (workoutDetails) {
                if (workoutDetails == null) {
                  return const Text('Workout details not found');
                }

                return SingleChildScrollView(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _buildDetailRow(
                          Icons.calendar_today, 'Date', _formatDate(workout.startTime ?? DateTime.now())),
                      if (workout.startTime != null && workout.endTime != null)
                        _buildDetailRow(
                            Icons.timer, 'Duration', _formatDuration(workout.endTime!.difference(workout.startTime!))),
                      _buildDetailRow(
                          Icons.info, 'Status', workout.status),
                      _buildDetailRow(
                          Icons.fitness_center, 'Exercises', '${workoutDetails.exerciseEntries.length}'),
                      _buildDetailRow(
                          Icons.list, 'Total Sets', '${workoutDetails.totalSets}'),
                      if (workout.notes != null && workout.notes!.isNotEmpty)
                        Padding(
                          padding: const EdgeInsets.only(top: 16.0),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text(
                                'Notes:',
                                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                              ),
                              const SizedBox(height: 8),
                              Text(workout.notes!),
                            ],
                          ),
                        ),
                      const SizedBox(height: 16),
                      const Text(
                        'Exercises:',
                        style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                      ),
                      const SizedBox(height: 8),
                      ...workoutDetails.exerciseEntries.map((entryWithSets) {
                        // entryWithSets is ExerciseEntryWithSets which contains entry and sets
                        final exerciseEntry = entryWithSets.entry;
                        final exerciseSets = entryWithSets.sets;

                        return Padding(
                          padding: const EdgeInsets.only(bottom: 12),
                          child: Container(
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              color: Colors.grey.shade100,
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  exerciseEntry.exerciseId, // TODO: Should fetch exercise name
                                  style: const TextStyle(fontWeight: FontWeight.w600),
                                ),
                                const SizedBox(height: 8),
                                ...exerciseSets.asMap().entries.map((entry) {
                                  final index = entry.key;
                                  final set = entry.value;
                                  return Padding(
                                    padding: const EdgeInsets.only(bottom: 4),
                                    child: Text(
                                      'Set ${index + 1}: ${_formatSetDetails(set)}',
                                      style: TextStyle(
                                        color: Colors.grey.shade700,
                                        fontSize: 13,
                                      ),
                                    ),
                                  );
                                }),
                                if (exerciseEntry.notes != null && exerciseEntry.notes!.isNotEmpty)
                                  Padding(
                                    padding: const EdgeInsets.only(top: 4),
                                    child: Text(
                                      'Note: ${exerciseEntry.notes}',
                                      style: TextStyle(
                                        color: Colors.grey.shade600,
                                        fontSize: 12,
                                        fontStyle: FontStyle.italic,
                                      ),
                                    ),
                                  ),
                              ],
                            ),
                          ),
                        );
                      }),
                    ],
                  ),
                );
              },
              loading: () => const Center(
                child: Padding(
                  padding: EdgeInsets.all(24.0),
                  child: CircularProgressIndicator(),
                ),
              ),
              error: (error, _) => Center(
                child: Text('Error loading workout details: $error'),
              ),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: const Text('Close'),
              ),
            ],
          );
        },
      ),
    );
  }

  String _formatSetDetails(dynamic set) {
    // set is a WorkoutSet from the database
    final parts = <String>[];

    if (set.weight != null && set.weight! > 0) {
      parts.add('${set.weight!.toStringAsFixed(1)} kg');
    }
    if (set.reps != null && set.reps! > 0) {
      parts.add('${set.reps} reps');
    }
    if (set.duration != null && set.duration! > 0) {
      parts.add('${set.duration}s');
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

  void _showWorkoutDetails(BuildContext context, WorkoutSession session) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(session.name),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildDetailRow(
                  Icons.calendar_today, 'Date', _formatDate(session.date)),
              _buildDetailRow(
                  Icons.timer, 'Duration', _formatDuration(session.duration)),
              _buildDetailRow(Icons.local_fire_department, 'Calories',
                  '${session.estimatedCaloriesBurned} kcal'),
              _buildDetailRow(Icons.fitness_center, 'Total Volume',
                  '${session.totalVolume.toStringAsFixed(0)} kg'),
              const SizedBox(height: 16),
              const Text(
                'Exercises:',
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
              ),
              const SizedBox(height: 8),
              ...session.exercises.map((exercise) => Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: Colors.grey.shade100,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            exercise.exerciseName,
                            style: const TextStyle(fontWeight: FontWeight.w600),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            '${exercise.sets} sets × ${exercise.reps} reps @ ${exercise.weight} kg',
                            style: TextStyle(
                              color: Colors.grey.shade700,
                              fontSize: 13,
                            ),
                          ),
                        ],
                      ),
                    ),
                  )),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }

  Widget _buildDetailRow(IconData icon, String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        children: [
          Icon(icon, size: 20, color: Colors.grey.shade600),
          const SizedBox(width: 8),
          Text(
            '$label: ',
            style: TextStyle(
              color: Colors.grey.shade600,
              fontWeight: FontWeight.w500,
            ),
          ),
          Text(
            value,
            style: const TextStyle(fontWeight: FontWeight.bold),
          ),
        ],
      ),
    );
  }

  String _formatDate(DateTime date) {
    const months = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'May',
      'Jun',
      'Jul',
      'Aug',
      'Sep',
      'Oct',
      'Nov',
      'Dec'
    ];
    return '${months[date.month - 1]} ${date.day}, ${date.year}';
  }

  String _formatDuration(Duration duration) {
    final hours = duration.inHours;
    final minutes = duration.inMinutes.remainder(60);
    if (hours > 0) {
      return '${hours}h ${minutes}m';
    } else {
      return '${minutes}m';
    }
  }
}
