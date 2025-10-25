import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../providers/mock_providers.dart';
import 'package:workout_tracker/providers/workout_providers.dart';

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

    // Add empty spaces for days before the month starts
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
}
