import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../providers/mock_providers.dart';
import '../widgets/start_workout_button.dart';
import '../widgets/routine_template_panel.dart';
import '../widgets/workout_history_calendar.dart';
import '../widgets/workout_history_panel.dart';
import '../widgets/workout_stats_panel.dart';
import 'package:workout_tracker/providers/workout_providers.dart';
import 'package:workout_tracker/features/main/providers/workout_metrics_provider.dart';
import 'package:workout_tracker/database/app_database.dart';
import '../screens/workout_details_screen.dart';
import 'package:workout_tracker/screens/exercise_visual_test_screen.dart';
import '../services/debug_data_generator.dart';
import 'package:workout_tracker/providers/database_providers.dart';

class WorkoutPage extends ConsumerWidget {
  const WorkoutPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // No need to watch workoutHistoryProvider here - WorkoutHistoryPanel will handle it
    return SingleChildScrollView(
      child: Column(
        children: [
          const SizedBox(height: 16),
          // Visual Test button (only in debug mode)
          if (kDebugMode) ...[
            Container(
              margin: const EdgeInsets.symmetric(horizontal: 16),
              child: FilledButton.icon(
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => const ExerciseVisualTestScreen(),
                    ),
                  );
                },
                icon: const Icon(Icons.science, size: 18),
                label: const Text('Exercise Visual Test'),
                style: FilledButton.styleFrom(
                  backgroundColor: Colors.purple,
                  foregroundColor: Colors.white,
                  minimumSize: const Size(double.infinity, 48),
                ),
              ),
            ),
            const SizedBox(height: 8),
            // Debug Data Controls
            Container(
              margin: const EdgeInsets.symmetric(horizontal: 16),
              child: Row(
                children: [
                  Expanded(
                    child: FilledButton.icon(
                      onPressed: () => _injectDebugData(context, ref),
                      icon: const Icon(Icons.add_circle_outline, size: 18),
                      label: const Text('Inject Data'),
                      style: FilledButton.styleFrom(
                        backgroundColor: Colors.orange,
                        foregroundColor: Colors.white,
                        minimumSize: const Size.fromHeight(48),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: FilledButton.icon(
                      onPressed: () => _clearDebugData(context, ref),
                      icon: const Icon(Icons.delete_outline, size: 18),
                      label: const Text('Clear Data'),
                      style: FilledButton.styleFrom(
                        backgroundColor: Colors.red,
                        foregroundColor: Colors.white,
                        minimumSize: const Size.fromHeight(48),
                      ),
                    ),
                  ),
                ],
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
          const SizedBox(height: 16),
          // Workout Stats Panel with Week/Month toggle and 4 panels
          const WorkoutStatsPanel(),
          const SizedBox(height: 16),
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
          // Routine Template Panel (Quick Start Routines) - moved to bottom
          RoutineTemplatePanel(
            onRoutineSelected: (routine) {
              _startWorkoutWithRoutine(context, routine);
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

  /// Inject random workout history data for testing (debug mode only)
  Future<void> _injectDebugData(BuildContext context, WidgetRef ref) async {
    if (!DebugDataGenerator.isDebugMode) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Debug data injection only available in debug mode'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    // Show loading
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Injecting debug data...'),
        duration: Duration(seconds: 2),
      ),
    );

    try {
      final database = ref.read(databaseProvider);
      final userId = ref.read(currentUserIdProvider);

      if (userId == null) {
        throw Exception('No user logged in');
      }

      final generator = DebugDataGenerator(database: database);

      await generator.generateWorkoutHistory(
        userId: userId,
        numberOfWorkouts: 20,
        daysBack: 30,
      );

      // Invalidate providers to refresh UI
      ref.invalidate(workoutHistoryProvider);
      ref.invalidate(workoutMetricsProvider);

      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('✓ Successfully injected 20 workouts'),
            backgroundColor: Colors.green,
            duration: Duration(seconds: 2),
          ),
        );
      }
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error injecting data: $e'),
            backgroundColor: Colors.red,
            duration: const Duration(seconds: 3),
          ),
        );
      }
    }
  }

  /// Clear all workout history data for testing (debug mode only)
  Future<void> _clearDebugData(BuildContext context, WidgetRef ref) async {
    if (!DebugDataGenerator.isDebugMode) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Debug data clearing only available in debug mode'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    // Show confirmation dialog
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Clear All Workout Data?'),
        content: const Text(
          'This will permanently delete all workout sessions, exercises, and sets. This action cannot be undone.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            style: FilledButton.styleFrom(backgroundColor: Colors.red),
            child: const Text('Delete All'),
          ),
        ],
      ),
    );

    if (confirm != true || !context.mounted) return;

    // Show loading
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Clearing workout data...'),
        duration: Duration(seconds: 2),
      ),
    );

    try {
      final database = ref.read(databaseProvider);
      final userId = ref.read(currentUserIdProvider);

      if (userId == null) {
        throw Exception('No user logged in');
      }

      final generator = DebugDataGenerator(database: database);

      await generator.clearWorkoutHistory(userId: userId);

      // Invalidate providers to refresh UI
      ref.invalidate(workoutHistoryProvider);
      ref.invalidate(workoutMetricsProvider);

      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('✓ All workout data cleared'),
            backgroundColor: Colors.green,
            duration: Duration(seconds: 2),
          ),
        );
      }
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error clearing data: $e'),
            backgroundColor: Colors.red,
            duration: const Duration(seconds: 3),
          ),
        );
      }
    }
  }
}
