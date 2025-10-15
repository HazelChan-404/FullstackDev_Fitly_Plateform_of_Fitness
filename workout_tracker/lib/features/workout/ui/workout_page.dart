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

class WorkoutPage extends ConsumerWidget {
  const WorkoutPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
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
            onWorkoutTapped: (session) {
              _showWorkoutDetails(context, session);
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
    final allSessions = ref.read(workoutSessionsProvider);
    final sessionsOnDate = allSessions.where((session) {
      return session.date.year == date.year &&
          session.date.month == date.month &&
          session.date.day == date.day;
    }).toList();

    if (sessionsOnDate.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('No workouts on ${_formatDate(date)}'),
          duration: const Duration(seconds: 2),
        ),
      );
      return;
    }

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
            ...sessionsOnDate.map((session) => ListTile(
                  leading: const Icon(Icons.fitness_center, color: Colors.green),
                  title: Text(session.name),
                  subtitle: Text(
                    '${session.exercises.length} exercises • ${_formatDuration(session.duration)}',
                  ),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () {
                    Navigator.pop(context);
                    _showWorkoutDetails(context, session);
                  },
                )),
          ],
        ),
      ),
    );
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
