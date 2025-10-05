import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:workout_tracker/widgets/naming/workout_naming_widget.dart';
import 'package:workout_tracker/models/workout.dart';
import 'package:workout_tracker/models/exercise_entry.dart';
import 'package:workout_tracker/models/exercise.dart';
import 'package:workout_tracker/widgets/common/primary_button.dart';
import 'package:workout_tracker/widgets/navigation/app_bar.dart';

/// Workout naming screen for finalizing workout names
class WorkoutNamingScreen extends ConsumerStatefulWidget {
  /// Current workout
  final Workout workout;

  /// Exercise entries in the workout
  final List<ExerciseEntry> exerciseEntries;

  /// Available exercises (for analysis)
  final List<Exercise>? exercises;

  /// Callback when name is finalized
  final Function(String, Workout) onNameFinalized;

  const WorkoutNamingScreen({
    super.key,
    required this.workout,
    required this.exerciseEntries,
    this.exercises,
    required this.onNameFinalized,
  });

  @override
  ConsumerState<WorkoutNamingScreen> createState() => _WorkoutNamingScreenState();
}

class _WorkoutNamingScreenState extends ConsumerState<WorkoutNamingScreen> {
  late String _selectedName;
  bool _isGenerating = false;

  @override
  void initState() {
    super.initState();
    _selectedName = widget.workout.name;
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Scaffold(
      appBar: CustomAppBar(
        title: 'Name Your Workout',
        showBackButton: true,
        actions: [
          if (_isGenerating)
            const Padding(
              padding: EdgeInsets.only(right: 16),
              child: Center(
                child: SizedBox(
                  width: 20,
                  height: 20,
                  child: CircularProgressIndicator(strokeWidth: 2),
                ),
              ),
            ),
        ],
      ),
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Workout summary card
                    _buildWorkoutSummary(context),

                    const SizedBox(height: 24),

                    // AI-powered naming widget
                    WorkoutNamingWidget(
                      workout: widget.workout,
                      exerciseEntries: widget.exerciseEntries,
                      exercises: widget.exercises,
                      initialName: _selectedName,
                      onNameSelected: (name) {
                        setState(() {
                          _selectedName = name;
                        });
                      },
                      showAdvancedOptions: true,
                    ),

                    const SizedBox(height: 32),

                    // Preview section
                    _buildPreviewSection(context),
                  ],
                ),
              ),
            ),

            // Bottom action bar
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: colorScheme.surface,
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.1),
                    blurRadius: 10,
                    offset: const Offset(0, -2),
                  ),
                ],
              ),
              child: SafeArea(
                top: false,
                child: Row(
                  children: [
                    // Skip button
                    Expanded(
                      child: OutlinedButton(
                        onPressed: () {
                          widget.onNameFinalized(widget.workout.name, widget.workout);
                        },
                        child: const Text('Skip'),
                      ),
                    ),
                    const SizedBox(width: 16),
                    // Continue button
                    Expanded(
                      flex: 2,
                      child: PrimaryButton(
                        text: 'Continue',
                        onPressed: _selectedName.isNotEmpty ? () {
                          _finalizeWorkoutName();
                        } : null,
                        icon: const Icon(Icons.check_circle),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildWorkoutSummary(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    // Calculate workout statistics
    final totalExercises = widget.exerciseEntries.length;
    final totalSets = widget.exerciseEntries.fold(
      0,
      (sum, entry) => sum + entry.sets.length,
    );
    final totalVolume = widget.exerciseEntries.fold(
      0.0,
      (sum, entry) => sum + (entry.totalVolume ?? 0),
    );
    final duration = widget.workout.duration ?? Duration.zero;

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: colorScheme.primary.withValues(alpha: 0.05),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: colorScheme.primary.withValues(alpha: 0.2),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header
          Row(
            children: [
              Icon(
                Icons.fitness_center,
                color: colorScheme.primary,
                size: 24,
              ),
              const SizedBox(width: 12),
              Text(
                'Workout Summary',
                style: theme.textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.bold,
                  color: colorScheme.primary,
                ),
              ),
            ],
          ),

          const SizedBox(height: 16),

          // Stats grid
          Row(
            children: [
              // Exercises
              Expanded(
                child: _buildStatCard(
                  context,
                  title: 'Exercises',
                  value: totalExercises.toString(),
                  icon: Icons.directions_run,
                  color: colorScheme.primary,
                ),
              ),
              const SizedBox(width: 12),
              // Sets
              Expanded(
                child: _buildStatCard(
                  context,
                  title: 'Sets',
                  value: totalSets.toString(),
                  icon: Icons.repeat,
                  color: colorScheme.secondary,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              // Volume
              Expanded(
                child: _buildStatCard(
                  context,
                  title: 'Volume',
                  value: totalVolume.round().toString(),
                  icon: Icons.monitor_weight,
                  color: colorScheme.tertiary,
                  suffix: 'kg',
                ),
              ),
              const SizedBox(width: 12),
              // Duration
              Expanded(
                child: _buildStatCard(
                  context,
                  title: 'Duration',
                  value: '${duration.inMinutes}m',
                  icon: Icons.timer,
                  color: Colors.orange,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildStatCard(
    BuildContext context, {
    required String title,
    required String value,
    required IconData icon,
    required Color color,
    String? suffix,
  }) {
    final theme = Theme.of(context);

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: theme.colorScheme.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: color.withValues(alpha: 0.3),
        ),
      ),
      child: Column(
        children: [
          Icon(
            icon,
            color: color,
            size: 20,
          ),
          const SizedBox(height: 4),
          Text(
            value + (suffix ?? ''),
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
          Text(
            title,
            style: theme.textTheme.bodySmall?.copyWith(
              color: theme.colorScheme.onSurface.withValues(alpha: 0.7),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPreviewSection(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Preview',
          style: theme.textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 8),
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: colorScheme.surface,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: colorScheme.outline.withValues(alpha: 0.2),
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Your workout will be saved as:',
                style: theme.textTheme.bodySmall?.copyWith(
                  color: colorScheme.onSurface.withValues(alpha: 0.7),
                ),
              ),
              const SizedBox(height: 8),
              Text(
                _selectedName.isNotEmpty ? _selectedName : 'Untitled Workout',
                style: theme.textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.bold,
                  color: colorScheme.primary,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  void _finalizeWorkoutName() async {
    if (_selectedName.isEmpty) return;

    setState(() {
      _isGenerating = true;
    });

    try {
      // Create a copy of the workout with the new name
      final finalWorkout = widget.workout.copyWith(
        name: _selectedName,
        updatedAt: DateTime.now(),
      );

      // Call the callback with the finalized name and workout
      widget.onNameFinalized(_selectedName, finalWorkout);

      // Navigate back
      if (mounted) {
        Navigator.pop(context);
      }
    } catch (e) {
      debugPrint('❌ Error finalizing workout name: $e');
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Failed to save workout name: ${e.toString()}'),
          backgroundColor: Colors.red,
        ),
      );
    } finally {
      if (mounted) {
        setState(() {
          _isGenerating = false;
        });
      }
    }
  }
}