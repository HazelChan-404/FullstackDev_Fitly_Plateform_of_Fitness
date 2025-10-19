import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:workout_tracker/models/exercise.dart';
import 'package:workout_tracker/features/workout/widgets/create_exercise_screen.dart';

/// Example widget demonstrating how to use the full-screen exercise creation screen
class ExerciseCreationExample extends ConsumerWidget {
  const ExerciseCreationExample({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Exercise Creation Example'),
      ),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                Icons.fitness_center,
                size: 80,
                color: Colors.blue.shade600,
              ),
              const SizedBox(height: 24),
              Text(
                'Exercise Creation Demo',
                style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 16),
              Text(
                'Experience the new full-screen exercise creation interface with step-by-step guidance and polished UI.',
                style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                  color: Colors.grey.shade600,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 32),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  onPressed: () => _showCreateExerciseScreen(context),
                  icon: const Icon(Icons.add),
                  label: const Text('Create New Exercise'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.blue.shade600,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    elevation: 2,
                  ),
                ),
              ),
              const SizedBox(height: 16),
              SizedBox(
                width: double.infinity,
                child: OutlinedButton.icon(
                  onPressed: () => _showCreateExerciseScreenWithPreset(context),
                  icon: const Icon(Icons.edit),
                  label: const Text('Create with Preset Name'),
                  style: OutlinedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showCreateExerciseScreen(BuildContext context) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (context) => CreateExerciseScreen(
          onExerciseCreated: (exercise) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text('Created exercise: ${exercise.name}'),
                backgroundColor: Colors.green,
                duration: const Duration(seconds: 3),
              ),
            );
          },
        ),
      ),
    );
  }

  void _showCreateExerciseScreenWithPreset(BuildContext context) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (context) => CreateExerciseScreen(
          initialExerciseName: 'Custom Push-up',
          onExerciseCreated: (exercise) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text('Created exercise: ${exercise.name}'),
                backgroundColor: Colors.green,
                duration: const Duration(seconds: 3),
              ),
            );
          },
        ),
      ),
    );
  }
}

/// Dialog wrapper for using the exercise creation screen as a modal
class CreateExerciseDialog extends StatelessWidget {
  final String? initialExerciseName;
  final Function(Exercise) onExerciseCreated;

  const CreateExerciseDialog({
    super.key,
    this.initialExerciseName,
    required this.onExerciseCreated,
  });

  @override
  Widget build(BuildContext context) {
    return Dialog(
      insetPadding: EdgeInsets.zero,
      child: CreateExerciseScreen(
        initialExerciseName: initialExerciseName,
        onExerciseCreated: (exercise) {
          onExerciseCreated(exercise);
          Navigator.of(context).pop();
        },
      ),
    );
  }
}

/// Utility function to show the exercise creation screen as a dialog
Future<void> showCreateExerciseDialog(
  BuildContext context, {
  String? initialExerciseName,
  required Function(Exercise) onExerciseCreated,
}) {
  return showDialog(
    context: context,
    builder: (context) => CreateExerciseDialog(
      initialExerciseName: initialExerciseName,
      onExerciseCreated: onExerciseCreated,
    ),
  );
}
