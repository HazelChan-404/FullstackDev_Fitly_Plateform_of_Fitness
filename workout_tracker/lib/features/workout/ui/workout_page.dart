import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../providers/mock_providers.dart';
import '../widgets/start_workout_button.dart';
import '../widgets/routine_template_panel.dart';
import '../widgets/workout_history_calendar.dart';
import '../widgets/workout_history_panel.dart';
import 'package:workout_tracker/providers/workout_providers.dart';
import 'package:workout_tracker/database/app_database.dart';
import '../screens/workout_details_screen.dart';
import 'package:workout_tracker/utils/workout_data_fixer.dart';

class WorkoutPage extends ConsumerWidget {
  const WorkoutPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // No need to watch workoutHistoryProvider here - WorkoutHistoryPanel will handle it
    return SingleChildScrollView(
      child: Column(
        children: [
          const SizedBox(height: 16),
          // Debug button to fix workout durations (only in debug mode)
          if (kDebugMode) ...[
            Container(
              margin: const EdgeInsets.symmetric(horizontal: 16),
              child: ElevatedButton.icon(
                onPressed: () => _fixWorkoutDurations(context, ref),
                icon: const Icon(Icons.build, size: 16),
                label: const Text('Fix Workout Durations'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.orange,
                  foregroundColor: Colors.white,
                ),
              ),
            ),
            const SizedBox(height: 8),
            Container(
              margin: const EdgeInsets.symmetric(horizontal: 16),
              child: ElevatedButton.icon(
                onPressed: () => _clearAllWorkoutData(context, ref),
                icon: const Icon(Icons.delete_sweep, size: 16),
                label: const Text('Clear All Workout Data'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.red,
                  foregroundColor: Colors.white,
                ),
              ),
            ),
            const SizedBox(height: 8),
          ],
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
    Navigator.of(context).push(
      PageRouteBuilder(
        pageBuilder: (context, animation, secondaryAnimation) => WorkoutDetailsScreen(
          workout: workout,
        ),
        transitionsBuilder: (context, animation, secondaryAnimation, child) {
          return SlideTransition(
            position: Tween<Offset>(
              begin: const Offset(0.0, 1.0),
              end: Offset.zero,
            ).animate(CurvedAnimation(
              parent: animation,
              curve: Curves.easeInOut,
            )),
            child: child,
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

  void _fixWorkoutDurations(BuildContext context, WidgetRef ref) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Fix Workout Durations'),
        content: const Text(
          'This will fix any workouts with unrealistic durations (more than 6 hours). '
          'The workouts will be updated with more realistic end times based on their type and content.\n\n'
          'Continue?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              WorkoutDataFixer.fixWorkoutDurations().then((_) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Workout durations fixed! Check the console for details.'),
                    duration: Duration(seconds: 3),
                  ),
                );
                // Refresh the workout history
                ref.invalidate(workoutHistoryProvider);
              });
            },
            child: const Text('Fix'),
          ),
        ],
      ),
    );
  }

  void _clearAllWorkoutData(BuildContext context, WidgetRef ref) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Clear All Workout Data'),
        content: const Text(
          'This will permanently delete ALL workout data including:\n'
          '• All workouts\n'
          '• All exercise entries\n'
          '• All workout sets\n\n'
          'This action cannot be undone. Are you sure you want to continue?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              WorkoutDataFixer.clearAllWorkoutData().then((_) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('All workout data cleared!'),
                    duration: Duration(seconds: 3),
                  ),
                );
                // Refresh the workout history
                ref.invalidate(workoutHistoryProvider);
              });
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
              foregroundColor: Colors.white,
            ),
            child: const Text('Clear All'),
          ),
        ],
      ),
    );
  }
}
