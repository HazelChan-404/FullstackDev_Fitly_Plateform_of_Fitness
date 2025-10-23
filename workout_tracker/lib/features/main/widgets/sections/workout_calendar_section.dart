import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:workout_tracker/providers/workout_providers.dart';
import 'package:workout_tracker/providers/database_providers.dart';
import 'package:workout_tracker/database/app_database.dart';
import 'package:workout_tracker/services/workout_manager.dart';
import 'package:workout_tracker/models/exercise.dart' as exercise_model;

class WorkoutCalendarSection extends ConsumerStatefulWidget {
  const WorkoutCalendarSection({super.key});

  @override
  ConsumerState<WorkoutCalendarSection> createState() => _WorkoutCalendarSectionState();
}

class _WorkoutCalendarSectionState extends ConsumerState<WorkoutCalendarSection> {
  DateTime _focusedMonth = DateTime.now();
  DateTime? _selectedDate;
  List<WorkoutWithDetails> _selectedDateWorkouts = [];

  @override
  Widget build(BuildContext context) {
    // Fetch workout history for the focused month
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
              // Convert List<Workout> to Set<DateTime>
              final workoutDates = workouts.map((workout) {
                final date = workout.startTime ?? DateTime.now();
                return DateTime(date.year, date.month, date.day);
              }).toSet();
              return _buildCalendarGrid(workoutDates);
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

  Widget _buildCalendarGrid(Set<DateTime> workoutDates) {
    final firstDayOfMonth = DateTime(_focusedMonth.year, _focusedMonth.month, 1);
    final lastDayOfMonth =
        DateTime(_focusedMonth.year, _focusedMonth.month + 1, 0);
    final startingWeekday = firstDayOfMonth.weekday % 7;

    final List<Widget> dayWidgets = [];

    // Add empty spaces for days before the month starts
    for (int i = 0; i < startingWeekday; i++) {
      dayWidgets.add(const SizedBox(width: 40, height: 40));
    }

    // Add day widgets
    for (int day = 1; day <= lastDayOfMonth.day; day++) {
      final date = DateTime(_focusedMonth.year, _focusedMonth.month, day);
      final hasWorkout = workoutDates.any((workoutDate) =>
          workoutDate.year == date.year &&
          workoutDate.month == date.month &&
          workoutDate.day == date.day);
      final isSelected = _selectedDate != null &&
          _selectedDate!.year == date.year &&
          _selectedDate!.month == date.month &&
          _selectedDate!.day == date.day;
      final isToday = _isToday(date);

      dayWidgets.add(_buildDayWidget(date, hasWorkout, isSelected, isToday));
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
      DateTime date, bool hasWorkout, bool isSelected, bool isToday) {
    return InkWell(
      onTap: () {
        setState(() {
          _selectedDate = date;
        });
        _loadWorkoutsForDate(date);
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
              Positioned(
                bottom: 4,
                left: 0,
                right: 0,
                child: Center(
                  child: Container(
                    width: 4,
                    height: 4,
                    decoration: BoxDecoration(
                      color: Colors.green.shade600,
                      shape: BoxShape.circle,
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildCompactExerciseView() {
    return Container(
      padding: const EdgeInsets.all(16),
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
          Row(
            children: [
              Icon(
                Icons.fitness_center,
                size: 20,
                color: Theme.of(context).colorScheme.primary,
              ),
              const SizedBox(width: 8),
              Text(
                'Workouts on ${_formatDate(_selectedDate!)}',
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          ..._selectedDateWorkouts.map((workout) => _buildWorkoutItem(workout)),
        ],
      ),
    );
  }

  Widget _buildWorkoutItem(WorkoutWithDetails workout) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(12),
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
              Text(
                _formatWorkoutTime(workout.workout),
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: Colors.grey.shade600,
                    ),
              ),
            ],
          ),
          if (workout.exerciseEntries.isNotEmpty) ...[
            const SizedBox(height: 8),
            ...workout.exerciseEntries.map((exerciseWithSets) => _buildExerciseItem(exerciseWithSets)),
          ],
        ],
      ),
    );
  }

  Widget _buildExerciseItem(ExerciseEntryWithSets exerciseWithSets) {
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
            final exerciseCategory = exerciseDetails?.categoryEnum ?? exercise_model.ExerciseCategory.strength;
            
            // Get exercise-specific colors and icons
            final typeColor = exerciseType.color;
            final typeIcon = exerciseType.icon;
            final categoryColor = exerciseCategory.color;
            
            return Container(
              margin: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    typeColor.withOpacity(0.1),
                    typeColor.withOpacity(0.05),
                  ],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(
                  color: typeColor.withOpacity(0.2),
                ),
              ),
              child: Row(
                children: [
                  // Exercise icon
                  Container(
                    padding: const EdgeInsets.all(6),
                    decoration: BoxDecoration(
                      color: typeColor.withOpacity(0.2),
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: Icon(
                      typeIcon,
                      size: 18,
                      color: typeColor.withOpacity(0.8),
                    ),
                  ),
                  const SizedBox(width: 12),
                  // Exercise name and sets info in compact layout
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          exerciseName,
                          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                                fontWeight: FontWeight.w600,
                                color: typeColor.withOpacity(0.9),
                              ),
                        ),
                        if (exerciseSets.isNotEmpty) ...[
                          const SizedBox(height: 4),
                          Text(
                            _formatSetsSummary(exerciseSets),
                            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                  color: Colors.grey.shade600,
                                  fontSize: 11,
                                  fontWeight: FontWeight.w500,
                                ),
                          ),
                        ],
                      ],
                    ),
                  ),
                  // Exercise type indicator
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                    decoration: BoxDecoration(
                      color: categoryColor.withOpacity(0.15),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Text(
                      exerciseType.displayName.split(' ')[0], // Show first word only
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            color: categoryColor.withOpacity(0.8),
                            fontSize: 10,
                            fontWeight: FontWeight.w600,
                          ),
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


  String _formatSetsSummary(List<WorkoutSet> sets) {
    if (sets.isEmpty) return 'No sets';
    
    final completedSets = sets.where((set) => set.completed).length;
    final totalSets = sets.length;
    
    // Get representative set data (first completed set or first set)
    final representativeSet = sets.firstWhere(
      (set) => set.completed,
      orElse: () => sets.first,
    );
    
    final parts = <String>[];
    
    if (representativeSet.weight != null && representativeSet.weight! > 0) {
      parts.add('${representativeSet.weight!.toStringAsFixed(1)} kg');
    }
    if (representativeSet.reps != null && representativeSet.reps! > 0) {
      parts.add('${representativeSet.reps} reps');
    }
    if (representativeSet.duration != null && representativeSet.duration! > 0) {
      parts.add('${representativeSet.duration}s');
    }
    
    final setInfo = parts.isNotEmpty ? parts.join(' • ') : 'No data';
    return '$completedSets/$totalSets sets • $setInfo';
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
