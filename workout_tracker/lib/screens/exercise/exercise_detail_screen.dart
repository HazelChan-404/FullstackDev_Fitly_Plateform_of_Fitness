import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:workout_tracker/models/exercise.dart';
import 'package:workout_tracker/providers/exercise_providers.dart';
import 'package:workout_tracker/widgets/common/loading_widget.dart';
import 'package:workout_tracker/widgets/common/error_widget.dart';
import 'package:workout_tracker/widgets/common/primary_button.dart';
import 'package:workout_tracker/widgets/navigation/app_bar.dart';

/// Exercise detail screen showing comprehensive exercise information
class ExerciseDetailScreen extends ConsumerWidget {
  final String exerciseId;

  const ExerciseDetailScreen({
    super.key,
    required this.exerciseId,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final exerciseState = ref.watch(exerciseByIdProvider(exerciseId));

    return Scaffold(
      appBar: CustomAppBar(
        title: 'Exercise Details',
        actions: [
          IconButton(
            onPressed: () => _toggleFavorite(context, ref),
            icon: exerciseState.when(
              data: (exercise) => Icon(
                exercise?.isFavorite ?? false
                    ? Icons.favorite
                    : Icons.favorite_border,
              ),
              loading: () => const Icon(Icons.favorite_border),
              error: (_, __) => const Icon(Icons.favorite_border),
            ),
          ),
        ],
      ),
      body: exerciseState.when(
        data: (exercise) {
          if (exercise == null) {
            return _buildNotFound(context);
          }

          return _buildExerciseDetail(context, exercise);
        },
        loading: () => const LoadingWidget(message: 'Loading exercise...'),
        error: (error, stack) => ErrorDisplayWidget(
          message: 'Failed to load exercise',
          details: error.toString(),
          onRetry: () => ref.refresh(exerciseByIdProvider(exerciseId)),
        ),
      ),
      bottomNavigationBar: exerciseState.when(
        data: (exercise) {
          if (exercise == null) return null;

          return Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Theme.of(context).colorScheme.surface,
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.1),
                  blurRadius: 10,
                  offset: const Offset(0, -2),
                ),
              ],
            ),
            child: PrimaryButton(
              text: 'Add to Workout',
              icon: const Icon(Icons.add),
              onPressed: () => _addToWorkout(context, exercise),
              isFullWidth: true,
            ),
          );
        },
        loading: () => null,
        error: (_, __) => null,
      ),
    );
  }

  Widget _buildNotFound(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.fitness_center,
            size: 64,
            color: Theme.of(context).colorScheme.primary.withValues(alpha: 0.5),
          ),
          const SizedBox(height: 16),
          Text(
            'Exercise Not Found',
            style: Theme.of(context).textTheme.titleLarge,
          ),
          const SizedBox(height: 8),
          Text(
            'The exercise you\'re looking for doesn\'t exist',
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
              color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.7),
            ),
          ),
          const SizedBox(height: 24),
          OutlinedButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Go Back'),
          ),
        ],
      ),
    );
  }

  Widget _buildExerciseDetail(BuildContext context, Exercise exercise) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Exercise Header
          _buildExerciseHeader(context, exercise),
          const SizedBox(height: 24),

          // Exercise Information
          _buildExerciseInfo(context, exercise),
          const SizedBox(height: 24),

          // Instructions
          if (exercise.instructions.isNotEmpty) ...[
            _buildInstructions(context, exercise),
            const SizedBox(height: 24),
          ],

          // Muscle Groups Targeted
          if (exercise.muscleGroups.isNotEmpty) ...[
            _buildMuscleGroups(context, exercise),
            const SizedBox(height: 24),
          ],

          // Equipment Required
          if (exercise.equipment.isNotEmpty) ...[
            _buildEquipment(context, exercise),
            const SizedBox(height: 24),
          ],

          // Progression Tips
          if (exercise.tips.isNotEmpty) ...[
            _buildTips(context, exercise),
            const SizedBox(height: 24),
          ],

          // Similar Exercises
          _buildSimilarExercises(context, exercise),
        ],
      ),
    );
  }

  Widget _buildExerciseHeader(BuildContext context, Exercise exercise) {
    return Row(
      children: [
        // Exercise Icon
        Container(
          width: 80,
          height: 80,
          decoration: BoxDecoration(
            color: _getCategoryColor(exercise.category).withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(16),
          ),
          child: Icon(
            _getCategoryIcon(exercise.category),
            size: 40,
            color: _getCategoryColor(exercise.category),
          ),
        ),

        const SizedBox(width: 16),

        // Exercise Name and Category
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                exercise.name,
                style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 4),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                decoration: BoxDecoration(
                  color: _getCategoryColor(exercise.category).withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  _getCategoryDisplay(exercise.category),
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: _getCategoryColor(exercise.category),
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildExerciseInfo(BuildContext context, Exercise exercise) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Exercise Information',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 12),
            _buildInfoRow(context, 'Difficulty', exercise.difficulty),
            _buildInfoRow(context, 'Duration', _formatDuration(exercise.duration)),
            if (exercise.sets != null)
              _buildInfoRow(context, 'Sets', '${exercise.sets}'),
            if (exercise.reps != null)
              _buildInfoRow(context, 'Reps', '${exercise.reps}'),
            if (exercise.weight != null)
              _buildInfoRow(context, 'Suggested Weight', '${exercise.weight} kg'),
            if (exercise.caloriesPerMinute != null)
              _buildInfoRow(
                context,
                'Calories/Min',
                '${exercise.caloriesPerMinute}',
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildInfoRow(BuildContext context, String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
              color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.7),
            ),
          ),
          Text(
            value,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInstructions(BuildContext context, Exercise exercise) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Instructions',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 12),
            ...exercise.instructions.asMap().entries.map((entry) {
              final index = entry.key;
              final instruction = entry.value;

              return Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      width: 24,
                      height: 24,
                      decoration: BoxDecoration(
                        color: Theme.of(context).primaryColor,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Center(
                        child: Text(
                          '${index + 1}',
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 12,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        instruction,
                        style: Theme.of(context).textTheme.bodyMedium,
                      ),
                    ),
                  ],
                ),
              );
            }).toList(),
          ],
        ),
      ),
    );
  }

  Widget _buildMuscleGroups(BuildContext context, Exercise exercise) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Muscle Groups Targeted',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              runSpacing: 4,
              children: exercise.muscleGroups.map((muscle) {
                return Chip(
                  label: Text(muscle),
                  backgroundColor: Colors.blue.withValues(alpha: 0.1),
                  labelStyle: TextStyle(
                    color: Colors.blue.shade700,
                    fontWeight: FontWeight.w500,
                  ),
                );
              }).toList(),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEquipment(BuildContext context, Exercise exercise) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Equipment Required',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              runSpacing: 4,
              children: exercise.equipment.map((item) {
                return Chip(
                  label: Text(item),
                  backgroundColor: Colors.green.withValues(alpha: 0.1),
                  labelStyle: TextStyle(
                    color: Colors.green.shade700,
                    fontWeight: FontWeight.w500,
                  ),
                );
              }).toList(),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTips(BuildContext context, Exercise exercise) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Tips & Progression',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 12),
            ...exercise.tips.map((tip) {
              return Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(
                      Icons.lightbulb_outline,
                      size: 20,
                      color: Colors.amber.shade600,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        tip,
                        style: Theme.of(context).textTheme.bodyMedium,
                      ),
                    ),
                  ],
                ),
              );
            }).toList(),
          ],
        ),
      ),
    );
  }

  Widget _buildSimilarExercises(BuildContext context, Exercise exercise) {
    final similarExercises = ref.watch(similarExercisesProvider(exercise.id));

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Similar Exercises',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 12),
            similarExercises.when(
              data: (exercises) {
                if (exercises.isEmpty) {
                  return Text(
                    'No similar exercises found',
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.7),
                    ),
                  );
                }

                return Column(
                  children: exercises.take(5).map((similarExercise) {
                    return ListTile(
                      title: Text(similarExercise.name),
                      subtitle: Text(_getCategoryDisplay(similarExercise.category)),
                      trailing: const Icon(Icons.arrow_forward_ios, size: 16),
                      onTap: () {
                        Navigator.pushReplacementNamed(
                          context,
                          '/exercise_detail',
                          arguments: similarExercise.id,
                        );
                      },
                    );
                  }).toList(),
                );
              },
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (_, __) => const Text('Failed to load similar exercises'),
            ),
          ],
        ),
      ),
    );
  }

  void _toggleFavorite(BuildContext context, WidgetRef ref) {
    ref.read(exerciseByIdProvider(exerciseId).notifier).toggleFavorite();
  }

  void _addToWorkout(BuildContext context, Exercise exercise) {
    // This would navigate to workout selection or add to current workout
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('${exercise.name} added to workout'),
        duration: const Duration(seconds: 2),
      ),
    );
  }

  Color _getCategoryColor(String category) {
    switch (category.toLowerCase()) {
      case 'strength':
        return Colors.blue;
      case 'cardio':
        return Colors.green;
      case 'hiit':
        return Colors.orange;
      case 'flexibility':
        return Colors.purple;
      default:
        return Colors.grey;
    }
  }

  IconData _getCategoryIcon(String category) {
    switch (category.toLowerCase()) {
      case 'strength':
        return Icons.fitness_center;
      case 'cardio':
        return Icons.directions_run;
      case 'hiit':
        return Icons.timer;
      case 'flexibility':
        return Icons.self_improvement;
      default:
        return Icons.sports;
    }
  }

  String _getCategoryDisplay(String category) {
    switch (category.toLowerCase()) {
      case 'strength':
        return 'Strength Training';
      case 'cardio':
        return 'Cardio Exercise';
      case 'hiit':
        return 'HIIT Training';
      case 'flexibility':
        return 'Flexibility & Mobility';
      default:
        return 'Exercise';
    }
  }

  String _formatDuration(int? seconds) {
    if (seconds == null) return 'N/A';

    final minutes = seconds ~/ 60;
    final remainingSeconds = seconds % 60;

    if (minutes > 0) {
      return '${minutes}m ${remainingSeconds}s';
    } else {
      return '${remainingSeconds}s';
    }
  }
}