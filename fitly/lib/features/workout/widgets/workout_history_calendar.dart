import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:fitly/providers/workout_providers.dart';
import 'package:fitly/providers/database_providers.dart';
import 'package:fitly/database/app_database.dart';
import 'package:fitly/services/workout_manager.dart';
import 'package:fitly/models/exercise.dart' as exercise_model;
import '../screens/workout_session_detail_screen.dart';
import '../providers/mock_providers.dart';

class WorkoutHistoryCalendar extends ConsumerStatefulWidget {
  final Function(DateTime)? onDateSelected;

  const WorkoutHistoryCalendar({
    super.key,
    this.onDateSelected,
  });

  @override
  ConsumerState<WorkoutHistoryCalendar> createState() =>
      _WorkoutHistoryCalendarState();
}

class _WorkoutHistoryCalendarState
    extends ConsumerState<WorkoutHistoryCalendar> {
  DateTime _focusedMonth = DateTime.now();
  DateTime? _selectedDate;
  List<WorkoutWithDetails> _selectedDateWorkouts = [];

  @override
  Widget build(BuildContext context) {
    // Fetch workout history for focused month
    final firstDayOfMonth = DateTime(_focusedMonth.year, _focusedMonth.month, 1);
    final lastDayOfMonth = DateTime(_focusedMonth.year, _focusedMonth.month + 1, 0);

    final workoutHistoryAsync = ref.watch(workoutHistoryProvider(
      WorkoutHistoryParams(
        startDate: firstDayOfMonth,
        endDate: lastDayOfMonth,
      ),
    ));

    return Container(
      margin: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        children: [
          _buildHeader(),
          _buildWeekdayHeaders(),
          workoutHistoryAsync.when(
            data: (workouts) {
              // Convert List<Workout> to Map<DateTime, int> to count sessions per day
              final Map<DateTime, int> workoutCounts = {};
              for (final workout in workouts) {
                final date = workout.startTime ?? DateTime.now();
                final normalizedDate = DateTime(date.year, date.month, date.day);
                workoutCounts[normalizedDate] = (workoutCounts[normalizedDate] ?? 0) + 1;
              }
              return _buildCalendarGrid(workoutCounts);
            },
            loading: () => _buildLoadingCalendar(),
            error: (error, _) => _buildErrorCalendar(),
          ),
          // Compact exercise view below calendar
          if (_selectedDate != null && _selectedDateWorkouts.isNotEmpty)
            _buildCompactExerciseView(),
        ],
      ),
    );
  }

  Widget _buildLoadingCalendar() {
    return Container(
      height: 250,
      padding: const EdgeInsets.all(16),
      child: const Center(
        child: CircularProgressIndicator(),
      ),
    );
  }

  Widget _buildErrorCalendar() {
    return Container(
      height: 250,
      padding: const EdgeInsets.all(16),
      child: const Center(
        child: Text('Unable to load calendar'),
      ),
    );
  }

  Widget _buildHeader() {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          IconButton(
            icon: const Icon(Icons.chevron_left),
            onPressed: () {
              setState(() {
                _focusedMonth =
                    DateTime(_focusedMonth.year, _focusedMonth.month - 1);
              });
            },
          ),
          Text(
            _getMonthYearString(_focusedMonth),
            style: Theme.of(context).textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
          ),
          IconButton(
            icon: const Icon(Icons.chevron_right),
            onPressed: () {
              setState(() {
                _focusedMonth =
                    DateTime(_focusedMonth.year, _focusedMonth.month + 1);
              });
            },
          ),
        ],
      ),
    );
  }

  Widget _buildWeekdayHeaders() {
    const weekdays = ['S', 'M', 'T', 'W', 'T', 'F', 'S'];
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: weekdays.map((day) {
          return SizedBox(
            width: 40,
            child: Center(
              child: Text(
                day,
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: Colors.grey.shade600,
                      fontWeight: FontWeight.w600,
                    ),
              ),
            ),
          );
        }).toList(),
      ),
    );
  }

  Widget _buildCalendarGrid(Map<DateTime, int> workoutCounts) {
    final firstDayOfMonth = DateTime(_focusedMonth.year, _focusedMonth.month, 1);
    final lastDayOfMonth =
        DateTime(_focusedMonth.year, _focusedMonth.month + 1, 0);
    final startingWeekday = firstDayOfMonth.weekday % 7;

    final List<Widget> dayWidgets = [];

    // Add empty spaces for days before month starts
    for (int i = 0; i < startingWeekday; i++) {
      dayWidgets.add(const SizedBox(width: 40, height: 40));
    }

    // Add day widgets
    for (int day = 1; day <= lastDayOfMonth.day; day++) {
      final date = DateTime(_focusedMonth.year, _focusedMonth.month, day);
      final workoutCount = workoutCounts[date] ?? 0;
      final isSelected = _selectedDate != null &&
          _selectedDate!.year == date.year &&
          _selectedDate!.month == date.month &&
          _selectedDate!.day == date.day;
      final isToday = _isToday(date);

      dayWidgets.add(_buildDayWidget(date, workoutCount, isSelected, isToday));
    }

    return Padding(
      padding: const EdgeInsets.only(left: 16, right: 16, bottom: 16),
      child: Wrap(
        spacing: 4,
        runSpacing: 4,
        children: dayWidgets,
      ),
    );
  }

  Widget _buildDayWidget(
      DateTime date, int workoutCount, bool isSelected, bool isToday) {
    final hasWorkout = workoutCount > 0;

    return InkWell(
      onTap: () {
        setState(() {
          _selectedDate = date;
        });
        _loadWorkoutsForDate(date);
        widget.onDateSelected?.call(date);
      },
      borderRadius: BorderRadius.circular(20),
      child: Container(
        width: 40,
        height: 40,
        decoration: BoxDecoration(
          color: isSelected
              ? Theme.of(context).colorScheme.primary
              : hasWorkout
                  ? Colors.green.withOpacity(0.2)
                  : null,
          border: isToday
              ? Border.all(
                  color: Theme.of(context).colorScheme.primary,
                  width: 2,
                )
              : null,
          borderRadius: BorderRadius.circular(20),
        ),
        child: Stack(
          children: [
            Center(
              child: Text(
                date.day.toString(),
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: isSelected
                          ? Colors.white
                          : hasWorkout
                              ? Colors.green.shade700
                              : null,
                      fontWeight: hasWorkout || isToday || isSelected
                          ? FontWeight.bold
                          : FontWeight.normal,
                    ),
              ),
            ),
            if (hasWorkout && !isSelected)
              ..._buildWorkoutDots(workoutCount),
          ],
        ),
      ),
    );
  }

  /// Build workout indicator dots in clock positions
  /// 1 dot: 1 o'clock
  /// 2 dots: 1, 2 o'clock
  /// 3 dots: 1, 2, 3 o'clock, etc.
  List<Widget> _buildWorkoutDots(int count) {
    final dots = <Widget>[];
    final radius = 14.0; // Distance from center
    final dotSize = 3.5;

    // Limit to max 12 dots (full clock)
    final displayCount = math.min(count, 12);

    for (int i = 0; i < displayCount; i++) {
      // Clock positions: 1 o'clock = 30°, 2 o'clock = 60°, etc.
      // Convert to radians: start at 1 o'clock (30° = π/6) and go clockwise
      final angleInDegrees = 30.0 + (i * 30.0); // 30°, 60°, 90°, ...
      final angleInRadians = angleInDegrees * math.pi / 180.0;

      // Calculate position (rotate around center)
      // x = center + radius * sin(angle)
      // y = center - radius * cos(angle) (negative because y increases downward)
      final x = 20.0 + radius * math.sin(angleInRadians);
      final y = 20.0 - radius * math.cos(angleInRadians);

      dots.add(
        Positioned(
          left: x - dotSize / 2,
          top: y - dotSize / 2,
          child: Container(
            width: dotSize,
            height: dotSize,
            decoration: BoxDecoration(
              color: Colors.green.shade600,
              shape: BoxShape.circle,
            ),
          ),
        ),
      );
    }

    return dots;
  }

  bool _isToday(DateTime date) {
    final now = DateTime.now();
    return date.year == now.year &&
        date.month == now.month &&
        date.day == now.day;
  }

  String _getMonthYearString(DateTime date) {
    const months = [
      'January',
      'February',
      'March',
      'April',
      'May',
      'June',
      'July',
      'August',
      'September',
      'October',
      'November',
      'December'
    ];
    return '${months[date.month - 1]} ${date.year}';
  }

  Widget _buildCompactExerciseView() {
    return Container(
      padding: const EdgeInsets.only(top: 16, bottom: 16),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surfaceVariant.withOpacity(0.3),
        borderRadius: const BorderRadius.only(
          bottomLeft: Radius.circular(12),
          bottomRight: Radius.circular(12),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ..._selectedDateWorkouts.map((workout) => _buildWorkoutItem(workout)),
        ],
      ),
    );
  }

  Widget _buildWorkoutItem(WorkoutWithDetails workout) {
    return InkWell(
      onTap: () async {
        await Navigator.of(context).push(
          MaterialPageRoute(
            builder: (context) => WorkoutSessionDetailScreen(
              workoutDetails: workout,
            ),
          ),
        );
        // Refresh the screen after coming back
        if (mounted) {
          // Invalidate the workout history provider to force a refresh
          ref.invalidate(workoutHistoryProvider);
          setState(() {
            // This will trigger a rebuild with fresh data
          });
        }
      },
      borderRadius: BorderRadius.circular(8),
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        decoration: BoxDecoration(
          color: Theme.of(context).colorScheme.surface,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(
            color: Theme.of(context).colorScheme.outline.withOpacity(0.2),
          ),
        ),
        child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Workout Header
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Workout Name Row
                Row(
                  children: [
                    Icon(
                      Icons.circle,
                      size: 8,
                      color: workout.workout.status == 'completed'
                          ? Colors.green
                          : workout.workout.status == 'active'
                              ? Colors.orange
                              : Colors.grey,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        workout.workout.name,
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                              fontWeight: FontWeight.w600,
                            ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                // Date and Duration Row
                Row(
                  children: [
                    Text(
                      _formatDate(workout.workout.startTime ?? DateTime.now()),
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            color: Colors.grey.shade600,
                            fontSize: 11,
                          ),
                    ),
                    const Spacer(),
                    RichText(
                      text: TextSpan(
                        style: Theme.of(context).textTheme.bodySmall,
                        children: [
                          TextSpan(
                            text: 'Duration ',
                            style: TextStyle(
                              color: Colors.grey.shade600,
                              fontSize: 11,
                            ),
                          ),
                          TextSpan(
                            text: _formatWorkoutTime(workout.workout),
                            style: TextStyle(
                              color: Colors.grey.shade700,
                              fontWeight: FontWeight.w600,
                              fontSize: 11,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          // Exercise Table
          if (workout.exerciseEntries.isNotEmpty) ...[
            // Table Header
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
              decoration: BoxDecoration(
                color: Theme.of(context).colorScheme.primaryContainer.withOpacity(0.3),
                border: Border(
                  top: BorderSide(
                    color: Theme.of(context).colorScheme.outline.withOpacity(0.1),
                    width: 0.5,
                  ),
                ),
              ),
              child: Row(
                children: [
                  const SizedBox(width: 30), // Icon column
                  Expanded(
                    flex: 3,
                    child: Text(
                      'Exercise',
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            fontWeight: FontWeight.bold,
                            fontSize: 11,
                          ),
                    ),
                  ),
                  Expanded(
                    flex: 7,
                    child: Text(
                      'Sets x Weight x Reps = Volume',
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            fontWeight: FontWeight.bold,
                            fontSize: 11,
                          ),
                      textAlign: TextAlign.right,
                    ),
                  ),
                ],
              ),
            ),
            // Table Rows
            ...workout.exerciseEntries.asMap().entries.map((entry) {
              final index = entry.key;
              final isLast = index == workout.exerciseEntries.length - 1;
              return _buildExerciseTableRow(entry.value, isLast);
            }),
          ],
        ],
        ),
      ),
    );
  }

  Widget _buildExerciseTableRow(ExerciseEntryWithSets exerciseWithSets, bool isLast) {
    final exercise = exerciseWithSets.entry;
    final exerciseSets = exerciseWithSets.sets;

    return FutureBuilder<String?>(
      future: _getExerciseName(exercise.exerciseId),
      builder: (context, nameSnapshot) {
        return FutureBuilder<exercise_model.Exercise?>(
          future: _getExerciseDetails(exercise.exerciseId),
          builder: (context, exerciseSnapshot) {
            final exerciseName = nameSnapshot.data ?? 'Loading...';
            final exerciseDetails = exerciseSnapshot.data;
            final exerciseType = exerciseDetails?.typeEnum ?? exercise_model.ExerciseType.strength;

            // Get exercise-specific colors and icons
            final typeColor = exerciseType.color;
            final typeIcon = exerciseType.icon;

            return Container(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                decoration: BoxDecoration(
                  border: isLast ? null : Border(
                    bottom: BorderSide(
                      color: Theme.of(context).colorScheme.outline.withOpacity(0.1),
                      width: 0.5,
                    ),
                  ),
                ),
                child: Row(
                  children: [
                    // Exercise icon
                    Container(
                      padding: const EdgeInsets.all(4),
                      decoration: BoxDecoration(
                        color: typeColor.withOpacity(0.15),
                        borderRadius: BorderRadius.circular(4),
                      ),
                      child: Icon(
                        typeIcon,
                        size: 16,
                        color: typeColor.withOpacity(0.8),
                      ),
                    ),
                    const SizedBox(width: 8),
                    // Exercise name (50% of space)
                    Expanded(
                      flex: 5,
                      child: Text(
                        exerciseName,
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                              fontWeight: FontWeight.w600,
                              fontSize: 12,
                            ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    // Details (50% of space)
                    Expanded(
                      flex: 5,
                      child: Text(
                        _formatExerciseDetails(exerciseSets, exerciseType),
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                              color: Colors.grey.shade600,
                              fontSize: 12,
                            ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        textAlign: TextAlign.right,
                      ),
                    ),
                  ],
                ),
              );
            },
          );
        },
      );
  }

  Future<String?> _getExerciseName(String exerciseId) async {
    try {
      final database = ref.read(databaseProvider);
      final exercise = await database.exerciseDao.getExerciseById(exerciseId);
      return exercise?.name;
    } catch (e) {
      return 'Exercise $exerciseId';
    }
  }

  Future<exercise_model.Exercise?> _getExerciseDetails(String exerciseId) async {
    try {
      final database = ref.read(databaseProvider);
      final exerciseTableData = await database.exerciseDao.getExerciseById(exerciseId);
      if (exerciseTableData != null) {
        return exercise_model.Exercise.fromTableData(exerciseTableData);
      }
      return null;
    } catch (e) {
      return null;
    }
  }

  String _formatExerciseDetails(List<WorkoutSet> sets, exercise_model.ExerciseType exerciseType) {
    if (sets.isEmpty) return 'No data';

    final completedSets = sets.where((set) => set.completed).toList();
    if (completedSets.isEmpty) return 'No completed sets';

    // For Cardio exercises: show duration and calories
    if (exerciseType == exercise_model.ExerciseType.cardio) {
      // Sum up all completed sets
      int totalMinutes = 0; // duration is stored as integer minutes

      for (final set in completedSets) {
        if (set.duration != null) {
          totalMinutes += set.duration!;
        }
        // TODO: Add actual calories field if available in database
      }

      // Convert minutes to hours and minutes
      final hours = totalMinutes ~/ 60;
      final minutes = totalMinutes % 60;

      String durationStr = '';
      if (hours > 0) {
        durationStr = '${hours}hr ${minutes}min';
      } else {
        durationStr = '${minutes}min';
      }

      // Estimate calories (rough estimate: ~10 cal/min for moderate cardio)
      final estimatedCalories = totalMinutes * 10;

      return '$durationStr     est: $estimatedCalories cal';
    }

    // For Strength/Weight exercises: show sets x weight x reps = volume
    // Calculate total volume
    double totalVolume = 0;
    double avgWeight = 0;
    int totalReps = 0;
    double totalWeight = 0;
    int weightCount = 0;

    for (final set in completedSets) {
      final weight = set.weight ?? 0;
      final reps = set.reps ?? 0;
      totalVolume += weight * reps;
      totalReps += reps;
      if (weight > 0) {
        totalWeight += weight;
        weightCount++;
      }
    }

    // Calculate average reps across all completed sets
    final avgReps = completedSets.isNotEmpty ? totalReps ~/ completedSets.length : 0;

    // Format: 5 x 50 x 4 = 1000
    if (weightCount > 0 && totalVolume > 0) {
      avgWeight = totalWeight / weightCount;
      return '${completedSets.length} x ${avgWeight.toStringAsFixed(0)} x $avgReps = ${totalVolume.toStringAsFixed(0)}';
    }

    // For bodyweight exercises (no weight)
    if (totalReps > 0) {
      return '${completedSets.length} sets x $avgReps reps';
    }

    return 'No data';
  }

  Future<void> _loadWorkoutsForDate(DateTime date) async {
    final startOfDay = DateTime(date.year, date.month, date.day);
    final endOfDay = DateTime(date.year, date.month, date.day, 23, 59, 59);

    try {
      final workouts = await ref.read(workoutHistoryProvider(
        WorkoutHistoryParams(
          startDate: startOfDay,
          endDate: endOfDay,
        ),
      ).future);

      // Load detailed information for each workout
      final workoutsWithDetails = <WorkoutWithDetails>[];
      
      for (final workout in workouts) {
        final workoutManager = ref.read(workoutManagerProvider);
        final workoutWithDetails = await workoutManager.getWorkoutWithDetails(workout.id);
        if (workoutWithDetails != null) {
          workoutsWithDetails.add(workoutWithDetails);
        }
      }

      setState(() {
        _selectedDateWorkouts = workoutsWithDetails;
      });
    } catch (e) {
      // Handle error silently or show a message
      setState(() {
        _selectedDateWorkouts = [];
      });
    }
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

  String _formatWorkoutTime(Workout workout) {
    if (workout.startTime != null && workout.endTime != null) {
      final duration = workout.endTime!.difference(workout.startTime!);
      if (duration.inHours > 0) {
        return '${duration.inHours}h ${duration.inMinutes.remainder(60)}m';
      } else {
        return '${duration.inMinutes}m';
      }
    } else if (workout.startTime != null) {
      return '${workout.startTime!.hour}:${workout.startTime!.minute.toString().padLeft(2, '0')}';
    }
    return '';
  }
}
