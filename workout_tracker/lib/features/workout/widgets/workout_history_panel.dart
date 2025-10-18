import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../providers/mock_providers.dart';
import 'package:workout_tracker/database/app_database.dart';
import 'package:workout_tracker/providers/workout_providers.dart';
import 'package:workout_tracker/services/statistics_service.dart';

class WorkoutHistoryPanel extends ConsumerWidget {
  final Function(dynamic)? onWorkoutTapped; // Accept both Workout and WorkoutSession

  const WorkoutHistoryPanel({
    super.key,
    this.onWorkoutTapped,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Fetch workout history from the last 2 weeks, max 10 records
    // Normalize to date-only to prevent infinite loop from DateTime.now() microsecond changes
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day, 23, 59, 59);
    final twoWeeksAgo = DateTime(now.year, now.month, now.day).subtract(const Duration(days: 14));

    // Use a single provider call to prevent duplicate queries
    final workoutHistoryAsync = ref.watch(workoutHistoryProvider(
      WorkoutHistoryParams(
        startDate: twoWeeksAgo,
        endDate: today,
        limit: 10,
      ),
    ));

    final workoutStreakAsync = ref.watch(workoutStreakProvider);

    debugPrint('🏋️ WorkoutHistoryPanel: Building widget with ${workoutHistoryAsync.value?.length ?? 0} workouts');

    return Container(
      margin: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Recent Workouts',
                style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
              ),
              TextButton(
                onPressed: () {
                  // Navigate to full workout history
                },
                child: const Text('View All'),
              ),
            ],
          ),
          const SizedBox(height: 8),
          // Stats row with workout streak
          workoutStreakAsync.when(
            data: (streak) => _buildStatsRow(context, streak),
            loading: () => _buildLoadingStatsRow(context),
            error: (error, stack) {
              // Log the error for debugging
              debugPrint('⚠️ Error loading workout streak: $error');
              debugPrint('Stack trace: $stack');
              // Return a minimal stats row instead of blocking everything
              return _buildStatsRow(context, const WorkoutStreak(
                currentStreak: 0,
                longestStreak: 0,
                totalWorkouts: 0,
              ));
            },
          ),
          const SizedBox(height: 16),
          // Workout history cards
          workoutHistoryAsync.when(
            data: (workouts) {
              if (workouts.isEmpty) {
                return _buildEmptyState(context);
              }
              return Column(
                children: workouts.map((workout) {
                  return _WorkoutHistoryCardFromDatabase(
                    workout: workout,
                    onTap: () => onWorkoutTapped?.call(workout),
                    onDelete: () => _deleteWorkout(workout),
                  );
                }).toList(),
              );
            },
            loading: () => _buildLoadingCards(),
            error: (error, _) => _buildErrorState(context, error),
          ),
        ],
      ),
    );
  }

  Widget _buildStatsRow(BuildContext context, WorkoutStreak streak) {
    // Calculate this week and this month counts
    // For now, use streak data since we don't have separate week/month counts from provider
    return Row(
      children: [
        Expanded(
          child: _StatCard(
            label: 'Total',
            value: '${streak.totalWorkouts}',
            icon: Icons.fitness_center,
            color: Colors.blue,
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: _StatCard(
            label: 'Streak',
            value: '${streak.currentStreak}',
            icon: Icons.local_fire_department,
            color: Colors.orange,
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: _StatCard(
            label: 'Best',
            value: '${streak.longestStreak}',
            icon: Icons.emoji_events,
            color: Colors.green,
          ),
        ),
      ],
    );
  }

  Widget _buildLoadingStatsRow(BuildContext context) {
    return Row(
      children: [
        Expanded(child: _buildLoadingStatCard()),
        const SizedBox(width: 8),
        Expanded(child: _buildLoadingStatCard()),
        const SizedBox(width: 8),
        Expanded(child: _buildLoadingStatCard()),
      ],
    );
  }

  Widget _buildLoadingStatCard() {
    return Container(
      height: 80,
      decoration: BoxDecoration(
        color: Colors.grey.shade200,
        borderRadius: BorderRadius.circular(12),
      ),
    );
  }

  Widget _buildErrorStatsRow(BuildContext context) {
    return const Text('Unable to load stats');
  }

  Widget _buildEmptyState(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          children: [
            Icon(
              Icons.fitness_center,
              size: 64,
              color: Colors.grey.shade400,
            ),
            const SizedBox(height: 16),
            Text(
              'No workouts yet',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    color: Colors.grey.shade600,
                  ),
            ),
            const SizedBox(height: 8),
            Text(
              'Start your first workout to see it here!',
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: Colors.grey.shade500,
                  ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildLoadingCards() {
    return Column(
      children: List.generate(
        3,
        (index) => Container(
          height: 120,
          margin: const EdgeInsets.only(bottom: 12),
          decoration: BoxDecoration(
            color: Colors.grey.shade200,
            borderRadius: BorderRadius.circular(12),
          ),
        ),
      ),
    );
  }

  Widget _buildErrorState(BuildContext context, Object error) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          children: [
            Icon(
              Icons.error_outline,
              size: 64,
              color: Colors.red.shade400,
            ),
            const SizedBox(height: 16),
            Text(
              'Error loading workouts',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    color: Colors.red.shade600,
                  ),
            ),
            const SizedBox(height: 8),
            Text(
              error.toString(),
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: Colors.grey.shade600,
                  ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }

  void _deleteWorkout(Workout workout) {
    // TODO: Implement workout deletion
    debugPrint('Delete workout: ${workout.name}');
  }
}

class _StatCard extends StatelessWidget {
  final String label;
  final String value;
  final IconData icon;
  final Color color;

  const _StatCard({
    required this.label,
    required this.value,
    required this.icon,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: color.withOpacity(0.3),
          width: 1,
        ),
      ),
      child: Column(
        children: [
          Icon(
            icon,
            color: color,
            size: 24,
          ),
          const SizedBox(height: 4),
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
                  color: Colors.grey.shade600,
                ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}

class _WorkoutHistoryCard extends StatelessWidget {
  final WorkoutSession session;
  final VoidCallback onTap;

  const _WorkoutHistoryCard({
    required this.session,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      elevation: 1,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
      ),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          session.name,
                          style:
                              Theme.of(context).textTheme.titleMedium?.copyWith(
                                    fontWeight: FontWeight.bold,
                                  ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          _formatDate(session.date),
                          style:
                              Theme.of(context).textTheme.bodySmall?.copyWith(
                                    color: Colors.grey.shade600,
                                  ),
                        ),
                      ],
                    ),
                  ),
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    decoration: BoxDecoration(
                      color: Colors.green.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      _formatDuration(session.duration),
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                            color: Colors.green.shade700,
                            fontWeight: FontWeight.w600,
                          ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  _InfoChip(
                    icon: Icons.fitness_center,
                    label: '${session.exercises.length} exercises',
                    color: Colors.blue,
                  ),
                  const SizedBox(width: 8),
                  _InfoChip(
                    icon: Icons.local_fire_department,
                    label: '${session.estimatedCaloriesBurned} kcal',
                    color: Colors.orange,
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Text(
                'Exercises: ${session.exercises.map((e) => e.exerciseName).join(', ')}',
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: Colors.grey.shade700,
                    ),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ),
        ),
      ),
    );
  }

  String _formatDate(DateTime date) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final yesterday = today.subtract(const Duration(days: 1));
    final workoutDate = DateTime(date.year, date.month, date.day);

    if (workoutDate == today) {
      return 'Today';
    } else if (workoutDate == yesterday) {
      return 'Yesterday';
    } else {
      final daysAgo = today.difference(workoutDate).inDays;
      if (daysAgo < 7) {
        return '$daysAgo days ago';
      } else {
        return '${date.month}/${date.day}/${date.year}';
      }
    }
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

class _InfoChip extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color color;

  const _InfoChip({
    required this.icon,
    required this.label,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            icon,
            size: 14,
            color: color,
          ),
          const SizedBox(width: 4),
          Text(
            label,
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: color,
                  fontWeight: FontWeight.w500,
                ),
          ),
        ],
      ),
    );
  }
}

/// Workout history card that uses Workout from database instead of mock WorkoutSession
class _WorkoutHistoryCardFromDatabase extends StatelessWidget {
  final Workout workout;
  final VoidCallback onTap;
  final VoidCallback onDelete;

  const _WorkoutHistoryCardFromDatabase({
    required this.workout,
    required this.onTap,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    return Dismissible(
      key: Key('workout_${workout.id}'),
      direction: DismissDirection.endToStart,
      background: Container(
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: 20),
        decoration: BoxDecoration(
          color: Colors.red,
          borderRadius: BorderRadius.circular(12),
        ),
        child: const Icon(
          Icons.delete,
          color: Colors.white,
          size: 24,
        ),
      ),
      confirmDismiss: (direction) async {
        final bool? confirm = await showDialog<bool>(
          context: context,
          builder: (context) => AlertDialog(
            title: const Text('Delete Workout'),
            content: Text('Are you sure you want to delete "${workout.name}"? This action cannot be undone.'),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context, false),
                child: const Text('Cancel'),
              ),
              TextButton(
                onPressed: () => Navigator.pop(context, true),
                style: TextButton.styleFrom(foregroundColor: Colors.red),
                child: const Text('Delete'),
              ),
            ],
          ),
        );
        return confirm ?? false;
      },
      onDismissed: (direction) {
        onDelete();
      },
      child: Card(
        margin: const EdgeInsets.only(bottom: 12),
        elevation: 1,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(12),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Header section with title, date, time, and duration (outside grey panels)
                Row(
                  children: [
                    Icon(
                      Icons.fitness_center,
                      size: 20,
                      color: Colors.blue.shade700,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            workout.name,
                            style: Theme.of(context).textTheme.titleMedium?.copyWith(
                                  fontWeight: FontWeight.bold,
                                  color: Colors.blue.shade700,
                                ),
                            overflow: TextOverflow.ellipsis,
                          ),
                          const SizedBox(height: 2),
                          Row(
                            children: [
                              Text(
                                _formatDateWithDay(workout.startTime ?? DateTime.now()),
                                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                      color: Colors.grey.shade600,
                                    ),
                              ),
                              if (workout.startTime != null) ...[
                                const SizedBox(width: 8),
                                Text(
                                  '•',
                                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                        color: Colors.grey.shade400,
                                      ),
                                ),
                                const SizedBox(width: 8),
                                Text(
                                  _formatTime(workout.startTime!),
                                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                        color: Colors.grey.shade600,
                                      ),
                                ),
                              ],
                              if (workout.startTime != null && workout.endTime != null) ...[
                                const SizedBox(width: 8),
                                Text(
                                  '•',
                                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                        color: Colors.grey.shade400,
                                      ),
                                ),
                                const SizedBox(width: 8),
                                Builder(
                                  builder: (context) {
                                    final duration = workout.endTime!.difference(workout.startTime!);
                                    debugPrint('Workout ${workout.id}: start=${workout.startTime}, end=${workout.endTime}, duration=$duration');
                                    return Text(
                                      _formatDuration(duration),
                                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                            color: Colors.green.shade600,
                                            fontWeight: FontWeight.w500,
                                          ),
                                    );
                                  },
                                ),
                              ],
                            ],
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                // Exercise cards (each in their own grey panel)
                _buildExerciseCards(context),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildExerciseCards(BuildContext context) {
    // Use FutureBuilder to load real exercise data from database
    return FutureBuilder<List<Map<String, dynamic>>>(
      future: _loadExerciseData(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return _buildLoadingExerciseCards();
        } else if (snapshot.hasError) {
          debugPrint('Error loading exercise data: ${snapshot.error}');
          return _buildErrorExerciseCards(context, snapshot.error.toString());
        } else if (!snapshot.hasData || snapshot.data!.isEmpty) {
          return _buildEmptyExerciseCards(context);
        }

        final exercises = snapshot.data!;

        return Column(
          children: exercises.map((exercise) {
            return Padding(
              padding: const EdgeInsets.only(bottom: 4), // Reduced spacing
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.grey.shade50,
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: Colors.grey.shade200),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Exercise name header (inside grey panel)
                    Row(
                      children: [
                        Icon(
                          exercise['type'] == 'strength' 
                              ? Icons.fitness_center 
                              : Icons.directions_run,
                          size: 20,
                          color: exercise['type'] == 'strength' 
                              ? Colors.blue.shade600 
                              : Colors.orange.shade600,
                        ),
                        const SizedBox(width: 8),
                        Text(
                          exercise['name'],
                          style: Theme.of(context).textTheme.titleSmall?.copyWith(
                                fontWeight: FontWeight.bold,
                                color: Colors.black87,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8), // Reduced spacing
                    // Exercise details based on type
                    exercise['type'] == 'strength'
                        ? _buildStrengthExerciseSummary(context, exercise['sets'])
                        : _buildCardioExerciseDetails(context, exercise),
                  ],
                ),
              ),
            );
          }).toList(),
        );
      },
    );
  }

  Future<List<Map<String, dynamic>>> _loadExerciseData() async {
    try {
      // Load actual exercise data from database
      debugPrint('Loading exercise data for workout: ${workout.id}');
      
      // Get the database instance
      final database = AppDatabase();
      
      // Load exercise entries for this workout, ordered by the 'order' field
      final exerciseEntries = await database.exerciseEntryDao.getWorkoutExerciseEntries(workout.id);
      
      final List<Map<String, dynamic>> exercises = [];
      
      for (final entry in exerciseEntries) {
        // Get exercise details
        final exercise = await database.exerciseDao.getExerciseById(entry.exerciseId);
        if (exercise == null) continue;
        
        // Get sets for this exercise entry, ordered by the 'order' field
        final sets = await database.workoutSetDao.getExerciseEntrySets(entry.id);
        
        if (exercise.category.toLowerCase() == 'cardio') {
          // For cardio exercises, use duration and calories from the first set or entry
          final firstSet = sets.isNotEmpty ? sets.first : null;
          exercises.add({
            'name': exercise.name,
            'type': 'cardio',
            'duration': firstSet?.duration != null && firstSet!.duration! > 0 
                ? '${firstSet.duration}s' 
                : entry.notes?.isNotEmpty == true 
                    ? entry.notes! 
                    : 'N/A',
            'calories': 0, // WorkoutSet doesn't have caloriesBurned field
            'order': entry.order, // Include order for proper sorting
          });
        } else {
          // For strength exercises, collect all sets
          final setsData = sets.map((set) => {
            'set': set.order,
            'reps': set.reps ?? 0,
            'weight': set.weight ?? 0.0,
          }).toList();
          
          exercises.add({
            'name': exercise.name,
            'type': 'strength',
            'sets': setsData,
            'order': entry.order, // Include order for proper sorting
          });
        }
      }
      
      // Sort exercises by their order field to ensure proper sequence
      exercises.sort((a, b) => (a['order'] as int).compareTo(b['order'] as int));
      
      debugPrint('Loaded ${exercises.length} exercises for workout ${workout.id}');
      return exercises;
      
    } catch (e) {
      debugPrint('Error loading exercise data: $e');
      // Fallback to minimal data if database fails
      return [{
        'name': 'Error loading exercises',
        'type': 'error',
        'error': e.toString(),
        'order': 0,
      }];
    }
  }

  Widget _buildLoadingExerciseCards() {
    return Column(
      children: List.generate(2, (index) => 
        Container(
          margin: const EdgeInsets.only(bottom: 8),
          height: 80,
          decoration: BoxDecoration(
            color: Colors.grey.shade200,
            borderRadius: BorderRadius.circular(8),
          ),
        ),
      ),
    );
  }

  Widget _buildErrorExerciseCards(BuildContext context, String error) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.red.shade50,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: Colors.red.shade200),
      ),
      child: Row(
        children: [
          Icon(Icons.error_outline, color: Colors.red.shade600),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              'Error loading exercises: $error',
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: Colors.red.shade600,
                  ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyExerciseCards(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.grey.shade50,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: Row(
        children: [
          Icon(Icons.info_outline, color: Colors.grey.shade600),
          const SizedBox(width: 8),
          Text(
            'No exercises recorded for this workout',
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: Colors.grey.shade600,
                ),
          ),
        ],
      ),
    );
  }

  Widget _buildStrengthExerciseSummary(BuildContext context, List<Map<String, dynamic>> sets) {
    // Calculate totals
    final totalSets = sets.length;
    final totalReps = sets.fold<int>(0, (sum, set) => sum + (set['reps'] as int));
    final totalWeight = sets.fold<double>(0, (sum, set) => sum + (set['reps'] as int) * (set['weight'] as double));

    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        _buildSummaryItem(context, 'Sets', totalSets.toString(), Icons.fitness_center, Colors.blue.shade600),
        _buildSummaryItem(context, 'Reps', totalReps.toString(), Icons.repeat, Colors.green.shade600),
        _buildSummaryItem(context, 'Volume', totalWeight > 0 ? '${totalWeight}kg' : 'BW', Icons.monitor_weight, Colors.orange.shade600),
      ],
    );
  }

  Widget _buildSummaryItem(BuildContext context, String label, String value, IconData icon, Color color) {
    return Expanded(
      child: Column(
        children: [
          Icon(
            icon,
            size: 24,
            color: color,
          ),
          const SizedBox(height: 4),
          Text(
            value,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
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
      ),
    );
  }

  Widget _buildCardioExerciseDetails(BuildContext context, Map<String, dynamic> exercise) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Row(
          children: [
            Icon(
              Icons.timer,
              size: 14,
              color: Colors.orange.shade600,
            ),
            const SizedBox(width: 4),
            Text(
              exercise['duration'],
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: Colors.grey.shade700,
                  ),
            ),
          ],
        ),
        Row(
          children: [
            Icon(
              Icons.local_fire_department,
              size: 14,
              color: Colors.orange.shade600,
            ),
            const SizedBox(width: 4),
            Text(
              '${exercise['calories']} cal',
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: Colors.grey.shade700,
                  ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildExerciseSummary(BuildContext context) {
    // Show a simple workout summary with mock data for now
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.grey.shade50,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                Icons.fitness_center,
                size: 16,
                color: Colors.blue.shade600,
              ),
              const SizedBox(width: 8),
              Text(
                'Workout Summary',
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      fontWeight: FontWeight.w600,
                      color: Colors.black87,
                    ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          _buildSimpleExerciseList(context),
        ],
      ),
    );
  }

  Widget _buildCompactExerciseSummary(BuildContext context) {
    // Show a compact exercise summary with sets and weight volume for strength exercises
    // and duration/calories for cardio exercises
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.grey.shade50,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Strength exercises section
          _buildStrengthExerciseSection(context),
          const SizedBox(height: 8),
          // Cardio exercises section
          _buildCardioExerciseSection(context),
        ],
      ),
    );
  }

  Widget _buildStrengthExerciseSection(BuildContext context) {
    // Mock strength exercises data
    final strengthExercises = <Map<String, dynamic>>[
      {'name': 'Bench Press', 'sets': 3, 'totalWeight': 180}, // 60kg x 3 sets
      {'name': 'Squats', 'sets': 3, 'totalWeight': 240}, // 80kg x 3 sets
      {'name': 'Pull-ups', 'sets': 2, 'totalWeight': 0}, // Bodyweight
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(
              Icons.fitness_center,
              size: 16,
              color: Colors.blue.shade600,
            ),
            const SizedBox(width: 8),
            Text(
              'Strength',
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    fontWeight: FontWeight.w600,
                    color: Colors.black87,
                  ),
            ),
          ],
        ),
        const SizedBox(height: 6),
        Wrap(
          spacing: 8,
          runSpacing: 4,
          children: strengthExercises.map((exercise) {
            return Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(6),
                border: Border.all(color: Colors.grey.shade300),
              ),
              child: Text(
                '${exercise['name']} • ${exercise['sets']} sets${exercise['totalWeight'] > 0 ? ' • ${exercise['totalWeight']}kg total' : ' • BW'}',
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: Colors.grey.shade700,
                      fontSize: 11,
                    ),
              ),
            );
          }).toList(),
        ),
      ],
    );
  }

  Widget _buildCardioExerciseSection(BuildContext context) {
    // Mock cardio exercises data
    final cardioExercises = <Map<String, dynamic>>[
      {'name': 'Running', 'duration': '20 min', 'calories': 200},
      {'name': 'Indoor Cycling', 'duration': '15 min', 'calories': 150},
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(
              Icons.directions_run,
              size: 16,
              color: Colors.orange.shade600,
            ),
            const SizedBox(width: 8),
            Text(
              'Cardio',
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    fontWeight: FontWeight.w600,
                    color: Colors.black87,
                  ),
            ),
          ],
        ),
        const SizedBox(height: 6),
        Wrap(
          spacing: 8,
          runSpacing: 4,
          children: cardioExercises.map((exercise) {
            return Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(6),
                border: Border.all(color: Colors.grey.shade300),
              ),
              child: Text(
                '${exercise['name']} • ${exercise['duration']} • ${exercise['calories']} cal',
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: Colors.grey.shade700,
                      fontSize: 11,
                    ),
              ),
            );
          }).toList(),
        ),
      ],
    );
  }

  String _formatTime(DateTime time) {
    return '${time.hour.toString().padLeft(2, '0')}:${time.minute.toString().padLeft(2, '0')}';
  }

  Widget _buildSimpleExerciseList(BuildContext context) {
    // Create a simple exercise list with mock data for demonstration
    final exercises = <Map<String, dynamic>>[
      {'name': 'Bench Press', 'sets': 3, 'reps': '10, 10, 8', 'weight': '60 kg'},
      {'name': 'Squats', 'sets': 3, 'reps': '12, 12, 10', 'weight': '80 kg'},
      {'name': 'Pull-ups', 'sets': 2, 'reps': '8, 6', 'weight': 'Bodyweight'},
      {'name': 'Plank', 'sets': 3, 'reps': '60s, 45s, 30s', 'weight': 'Bodyweight'},
    ];

    return Column(
      children: exercises.map((exercise) {
        return Container(
          margin: const EdgeInsets.only(bottom: 6),
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(6),
            border: Border.all(color: Colors.grey.shade300),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    exercise['name']!,
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          fontWeight: FontWeight.w600,
                          color: Colors.black87,
                        ),
                  ),
                  Text(
                    '${exercise['sets']} sets',
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: Colors.grey.shade600,
                          fontWeight: FontWeight.w500,
                        ),
                  ),
                ],
              ),
              const SizedBox(height: 2),
              Text(
                '${exercise['reps']?.toString() ?? ''} • ${exercise['weight']?.toString() ?? ''}',
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: Colors.grey.shade700,
                      fontSize: 11,
                    ),
              ),
            ],
          ),
        );
      }).toList(),
    );
  }

  String _formatDateWithDay(DateTime date) {
    final now = DateTime.now();
    const weekdays = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
    const months = ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'];
    
    final weekday = weekdays[date.weekday - 1];
    final month = months[date.month - 1];
    final day = date.day;
    
    // Check if it's today, yesterday, or within the last week
    final today = DateTime(now.year, now.month, now.day);
    final yesterday = today.subtract(const Duration(days: 1));
    final workoutDate = DateTime(date.year, date.month, date.day);

    if (workoutDate == today) {
      return 'Today, $month $day';
    } else if (workoutDate == yesterday) {
      return 'Yesterday, $month $day';
    } else {
      final daysAgo = today.difference(workoutDate).inDays;
      if (daysAgo < 7) {
        return '$weekday, $month $day';
      } else {
        return '$month $day, ${date.year}';
      }
    }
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

class _TableCell extends StatelessWidget {
  final String text;
  final bool isHeader;

  const _TableCell(this.text, {this.isHeader = false});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 2, horizontal: 4),
      child: Text(
        text,
        style: Theme.of(context).textTheme.bodySmall?.copyWith(
              fontWeight: isHeader ? FontWeight.bold : FontWeight.normal,
              color: isHeader ? Colors.grey.shade700 : Colors.black87,
            ),
        textAlign: TextAlign.center,
      ),
    );
  }
}
