import 'dart:async';
import 'dart:convert';
import 'dart:math';
import 'package:meta/meta.dart';
import 'package:workout_tracker/database/app_database.dart';
import 'package:workout_tracker/models/workout.dart';
import 'package:workout_tracker/models/exercise_entry.dart';
import 'package:workout_tracker/models/workout_set.dart';

/// Statistics Service
///
/// Calculates workout analytics, personal records, and progress tracking
/// Handles complex aggregations and trend analysis with intelligent caching
class StatisticsService {
  final AppDatabase _database;

  // Cache storage
  final Map<String, CachedStatistics> _cache = {};
  final Map<String, CachedPersonalRecords> _prCache = {};
  final Map<String, CachedWorkoutTrends> _trendsCache = {};
  final Map<String, CachedMuscleGroupStats> _muscleGroupCache = {};

  // Cache TTL (time to live) in minutes
  static const int _cacheTTL = 15;
  static const int _longTermCacheTTL = 60; // For less frequently changing data

  StatisticsService({required AppDatabase database}) : _database = database;

  /// Get comprehensive workout statistics for user
  Future<WorkoutStatistics> getWorkoutStatistics(
    String userId, {
    DateTime? startDate,
    DateTime? endDate,
  }) async {
    final cacheKey = _generateCacheKey('workout_stats', userId, startDate, endDate);

    // Check cache first
    final cached = _cache[cacheKey];
    if (cached != null && !_isCacheExpired(cached.timestamp)) {
      return cached.data;
    }

    // Calculate statistics
    final workouts = await _getWorkoutsInDateRange(userId, startDate, endDate);

    if (workouts.isEmpty) {
      final emptyStats = WorkoutStatistics.empty();
      _cache[cacheKey] = CachedStatistics(
        data: emptyStats,
        timestamp: DateTime.now(),
      );
      return emptyStats;
    }

    // Basic counts
    final totalWorkouts = workouts.length;
    final completedWorkouts = workouts
        .where((w) => w.status == WorkoutStatus.completed.name)
        .length;

    // Duration calculations
    final totalDuration = workouts
        .where((w) => w.duration != null)
        .fold<int>(0, (sum, w) => sum + w.duration!);

    final avgDuration = completedWorkouts > 0
        ? (totalDuration / completedWorkouts).round()
        : 0;

    // Volume calculations
    final totalVolume = workouts.fold<double>(0, (sum, w) => sum + w.totalVolume);

    // Exercise and set counts
    final totalExercises = workouts.fold<int>(0, (sum, w) => sum + w.totalExercises);
    final totalSets = workouts.fold<int>(0, (sum, w) => sum + w.totalSets);

    // Calculate frequency (workouts per week)
    final frequency = _calculateWorkoutFrequency(workouts, startDate, endDate);

    // Calculate completion rate
    final completionRate = totalWorkouts > 0
        ? (completedWorkouts / totalWorkouts) * 100
        : 0.0;

    final stats = WorkoutStatistics(
      totalWorkouts: totalWorkouts,
      completedWorkouts: completedWorkouts,
      totalDuration: totalDuration,
      averageDuration: avgDuration,
      totalVolume: totalVolume,
      totalExercises: totalExercises,
      totalSets: totalSets,
      workoutFrequency: frequency,
      completionRate: completionRate,
      startDate: startDate,
      endDate: endDate,
    );

    // Cache the result
    _cache[cacheKey] = CachedStatistics(
      data: stats,
      timestamp: DateTime.now(),
    );

    return stats;
  }

  /// Get exercise-specific statistics
  Future<ExerciseStatistics> getExerciseStatistics(
    String userId,
    String exerciseId, {
    DateTime? startDate,
    DateTime? endDate,
  }) async {
    // Get all workout entries for this exercise
    final entries = await _database.exerciseEntryDao.getExerciseEntriesForUser(
      userId,
      exerciseId,
      startDate: startDate,
      endDate: endDate,
    );

    if (entries.isEmpty) {
      return ExerciseStatistics.empty(exerciseId);
    }

    // Get all sets for these entries
    final List<WorkoutSet> allSets = [];
    for (final entry in entries) {
      final sets = await _database.workoutSetDao.getExerciseEntrySets(entry.id);
      allSets.addAll(sets.where((s) => s.completed));
    }

    if (allSets.isEmpty) {
      return ExerciseStatistics.empty(exerciseId);
    }

    // Calculate personal records
    final heaviestWeight = allSets
        .where((s) => s.weight != null)
        .fold<double>(0, (maxVal, s) => max(maxVal, s.weight!));

    final mostReps = allSets
        .where((s) => s.reps != null)
        .fold<int>(0, (maxVal, s) => max(maxVal, s.reps!));

    // Calculate best volume (weight × reps)
    final bestVolume = allSets
        .where((s) => s.weight != null && s.reps != null)
        .fold<double>(0, (maxVal, s) => max(maxVal, s.weight! * s.reps!));

    // Calculate averages
    final avgWeight = allSets
        .where((s) => s.weight != null)
        .isEmpty
        ? 0.0
        : allSets
            .where((s) => s.weight != null)
            .fold<double>(0, (sum, s) => sum + s.weight!) /
            allSets.where((s) => s.weight != null).length;

    final avgReps = allSets
        .where((s) => s.reps != null)
        .isEmpty
        ? 0.0
        : allSets
            .where((s) => s.reps != null)
            .fold<int>(0, (sum, s) => sum + s.reps!) /
            allSets.where((s) => s.reps != null).length;

    // Total volume
    final totalVolume = allSets.fold<double>(0, (sum, s) {
      if (s.weight != null && s.reps != null) {
        return sum + (s.weight! * s.reps!);
      }
      return sum;
    });

    // Frequency (how often this exercise is performed)
    final workoutDays = entries.map((e) => DateTime(
      e.createdAt.year,
      e.createdAt.month,
      e.createdAt.day,
    )).toSet();

    final frequency = _calculateFrequency(workoutDays, startDate, endDate);

    return ExerciseStatistics(
      exerciseId: exerciseId,
      totalWorkouts: entries.length,
      totalSets: allSets.length,
      totalVolume: totalVolume,
      heaviestWeight: heaviestWeight,
      avgWeight: avgWeight,
      mostReps: mostReps,
      avgReps: avgReps.toDouble(),
      bestVolume: bestVolume,
      frequency: frequency,
      firstWorkoutDate: entries.first.createdAt,
      lastWorkoutDate: entries.last.createdAt,
    );
  }

  /// Get personal records for all exercises
  Future<List<PersonalRecord>> getPersonalRecords(String userId) async {
    final cacheKey = 'personal_records_$userId';

    // Check cache first
    final cached = _prCache[cacheKey];
    if (cached != null && !_isCacheExpired(cached.timestamp, _longTermCacheTTL)) {
      return cached.data;
    }

    final workouts = await _database.workoutDao.getUserWorkouts(userId);
    if (workouts.isEmpty) {
      final emptyRecords = <PersonalRecord>[];
      _prCache[cacheKey] = CachedPersonalRecords(
        data: emptyRecords,
        timestamp: DateTime.now(),
      );
      return emptyRecords;
    }

    final Map<String, PersonalRecord> records = {};

    for (final workout in workouts) {
      final entries = await _database.exerciseEntryDao
          .getWorkoutExerciseEntries(workout.id);

      for (final entry in entries) {
        final sets = await _database.workoutSetDao
            .getExerciseEntrySets(entry.id);
        final completedSets = sets.where((s) => s.completed);

        for (final set in completedSets) {
          if (set.weight != null && set.reps != null) {
            final weight = set.weight!;
            final reps = set.reps!;
            final volume = weight * reps;

            // Update heaviest weight record
            records.putIfAbsent(
              '${entry.exerciseId}_weight',
              () => PersonalRecord(
                exerciseId: entry.exerciseId,
                recordType: RecordType.heaviestWeight,
                value: weight,
                date: set.timestamp,
                workoutId: workout.id,
                details: 'Weight: ${weight.toStringAsFixed(1)} kg/lbs',
              ),
            );

            final weightRecord = records['${entry.exerciseId}_weight']!;
            if (weight > weightRecord.value) {
              records['${entry.exerciseId}_weight'] = PersonalRecord(
                exerciseId: entry.exerciseId,
                recordType: RecordType.heaviestWeight,
                value: weight,
                date: set.timestamp,
                workoutId: workout.id,
                details: 'Weight: ${weight.toStringAsFixed(1)} kg/lbs',
              );
            }

            // Update most reps record
            records.putIfAbsent(
              '${entry.exerciseId}_reps',
              () => PersonalRecord(
                exerciseId: entry.exerciseId,
                recordType: RecordType.mostReps,
                value: reps.toDouble(),
                date: set.timestamp,
                workoutId: workout.id,
                details: 'Reps: $reps',
              ),
            );

            final repsRecord = records['${entry.exerciseId}_reps']!;
            if (reps > repsRecord.value) {
              records['${entry.exerciseId}_reps'] = PersonalRecord(
                exerciseId: entry.exerciseId,
                recordType: RecordType.mostReps,
                value: reps.toDouble(),
                date: set.timestamp,
                workoutId: workout.id,
                details: 'Reps: $reps',
              );
            }

            // Update best volume record
            records.putIfAbsent(
              '${entry.exerciseId}_volume',
              () => PersonalRecord(
                exerciseId: entry.exerciseId,
                recordType: RecordType.bestVolume,
                value: volume,
                date: set.timestamp,
                workoutId: workout.id,
                details: 'Volume: ${volume.toStringAsFixed(1)} kg/lbs × reps',
              ),
            );

            final volumeRecord = records['${entry.exerciseId}_volume']!;
            if (volume > volumeRecord.value) {
              records['${entry.exerciseId}_volume'] = PersonalRecord(
                exerciseId: entry.exerciseId,
                recordType: RecordType.bestVolume,
                value: volume,
                date: set.timestamp,
                workoutId: workout.id,
                details: 'Volume: ${volume.toStringAsFixed(1)} kg/lbs × reps',
              );
            }
          }
        }
      }
    }

    final personalRecords = records.values.toList()
      ..sort((a, b) => b.date.compareTo(a.date));

    // Cache the result
    _prCache[cacheKey] = CachedPersonalRecords(
      data: personalRecords,
      timestamp: DateTime.now(),
    );

    return personalRecords;
  }

  /// Get workout trends over time
  Future<List<WorkoutTrend>> getWorkoutTrends(
    String userId, {
    required TrendPeriod period,
    DateTime? startDate,
    DateTime? endDate,
  }) async {
    final cacheKey = _generateCacheKey('trends', userId, startDate, endDate, period.name);

    // Check cache first
    final cached = _trendsCache[cacheKey];
    if (cached != null && !_isCacheExpired(cached.timestamp)) {
      return cached.data;
    }

    final workouts = await _getWorkoutsInDateRange(userId, startDate, endDate);
    if (workouts.isEmpty) {
      final emptyTrends = <WorkoutTrend>[];
      _trendsCache[cacheKey] = CachedWorkoutTrends(
        data: emptyTrends,
        timestamp: DateTime.now(),
      );
      return emptyTrends;
    }

    final groupedWorkouts = _groupWorkoutsByPeriod(workouts, period);
    final trends = <WorkoutTrend>[];

    for (final entry in groupedWorkouts.entries) {
      final periodWorkouts = entry.value;
      final totalVolume = periodWorkouts.fold<double>(
        0, (sum, w) => sum + w.totalVolume);
      final totalDuration = periodWorkouts
          .where((w) => w.duration != null)
          .fold<int>(0, (sum, w) => sum + w.duration!);

      trends.add(WorkoutTrend(
        period: entry.key,
        workoutCount: periodWorkouts.length,
        totalVolume: totalVolume,
        totalDuration: totalDuration,
        averageVolume: periodWorkouts.isNotEmpty
            ? totalVolume / periodWorkouts.length
            : 0.0,
        averageDuration: periodWorkouts.isNotEmpty
            ? totalDuration / periodWorkouts.length
            : 0.0,
      ));
    }

    final sortedTrends = trends..sort((a, b) => a.period.compareTo(b.period));

    // Cache the result
    _trendsCache[cacheKey] = CachedWorkoutTrends(
      data: sortedTrends,
      timestamp: DateTime.now(),
    );

    return sortedTrends;
  }

  /// Get muscle group training frequency
  Future<Map<String, MuscleGroupStats>> getMuscleGroupStats(
    String userId, {
    DateTime? startDate,
    DateTime? endDate,
  }) async {
    final cacheKey = _generateCacheKey('muscle_groups', userId, startDate, endDate);

    // Check cache first
    final cached = _muscleGroupCache[cacheKey];
    if (cached != null && !_isCacheExpired(cached.timestamp)) {
      return cached.data;
    }

    final workouts = await _getWorkoutsInDateRange(userId, startDate, endDate);
    final Map<String, MuscleGroupStats> stats = {};

    for (final workout in workouts) {
      final entries = await _database.exerciseEntryDao
          .getWorkoutExerciseEntries(workout.id);

      for (final entry in entries) {
        // Get exercise details to find muscle groups
        final exercises = await _database.exerciseDao
            .getExercisesByIds([entry.exerciseId]);

        if (exercises.isNotEmpty) {
          final exercise = exercises.first;
          final muscleGroups = _parseJsonList(exercise.muscleGroups);

          for (final muscleGroup in muscleGroups) {
            final existing = stats.putIfAbsent(
              muscleGroup,
              () => MuscleGroupStats(
                muscleGroup: muscleGroup,
                workoutCount: 0,
                setCount: 0,
                totalVolume: 0.0,
                lastTrained: DateTime(1900),
              ),
            );

            stats[muscleGroup] = existing.copyWith(
              workoutCount: existing.workoutCount + 1,
              lastTrained: existing.lastTrained.isAfter(workout.startTime)
                  ? existing.lastTrained
                  : workout.startTime,
            );

            // Add volume from sets
            final sets = await _database.workoutSetDao
                .getExerciseEntrySets(entry.id);
            final completedSets = sets.where((s) => s.completed);

            stats[muscleGroup] = stats[muscleGroup]!.copyWith(
              setCount: existing.setCount + completedSets.length,
              totalVolume: existing.totalVolume + completedSets.fold<double>(
                0, (sum, s) => s.weight != null && s.reps != null
                    ? sum + (s.weight! * s.reps!)
                    : sum),
            );
          }
        }
      }
    }

    // Cache the result
    _muscleGroupCache[cacheKey] = CachedMuscleGroupStats(
      data: stats,
      timestamp: DateTime.now(),
    );

    return stats;
  }

  /// Get workout streak information
  Future<WorkoutStreak> getWorkoutStreak(String userId) async {
    final workouts = await _database.workoutDao.getUserWorkouts(userId);
    final completedWorkouts = workouts
        .where((w) => w.status == WorkoutStatus.completed.name)
        .toList();

    if (completedWorkouts.isEmpty) {
      return const WorkoutStreak(
        currentStreak: 0,
        longestStreak: 0,
        totalWorkouts: 0,
      );
    }

    // Sort workouts by date
    completedWorkouts.sort((a, b) => a.startTime.compareTo(b.startTime));

    // Group by workout days
    final workoutDays = completedWorkouts
        .map((w) => DateTime(w.startTime.year, w.startTime.month, w.startTime.day))
        .toSet()
        .toList()
      ..sort();

    int currentStreak = 0;
    int longestStreak = 0;
    int tempStreak = 1;

    // Calculate streaks
    for (int i = 0; i < workoutDays.length; i++) {
      if (i == 0) {
        tempStreak = 1;
      } else {
        final difference = workoutDays[i].difference(workoutDays[i - 1]).inDays;
        if (difference == 1) {
          // Consecutive day
          tempStreak++;
        } else if (difference == 0) {
          // Same day (shouldn't happen with Set, but just in case)
          continue;
        } else {
          // Break in streak
          longestStreak = max(longestStreak, tempStreak);
          tempStreak = 1;
        }
      }
    }

    longestStreak = max(longestStreak, tempStreak);

    // Check if current streak is still active
    final today = DateTime.now();
    final yesterday = today.subtract(const Duration(days: 1));
    final mostRecentWorkout = workoutDays.last;

    if (mostRecentWorkout.year == today.year &&
        mostRecentWorkout.month == today.month &&
        mostRecentWorkout.day == today.day) {
      currentStreak = tempStreak;
    } else if (mostRecentWorkout.year == yesterday.year &&
        mostRecentWorkout.month == yesterday.month &&
        mostRecentWorkout.day == yesterday.day) {
      currentStreak = tempStreak;
    } else {
      currentStreak = 0; // Streak broken
    }

    return WorkoutStreak(
      currentStreak: currentStreak,
      longestStreak: longestStreak,
      totalWorkouts: completedWorkouts.length,
      lastWorkoutDate: mostRecentWorkout,
    );
  }

  /// Get progress comparison between two time periods
  Future<ProgressComparison> comparePeriods(
    String userId, {
    required DateTime period1Start,
    required DateTime period1End,
    required DateTime period2Start,
    required DateTime period2End,
  }) async {
    final period1Stats = await getWorkoutStatistics(
      userId,
      startDate: period1Start,
      endDate: period1End,
    );

    final period2Stats = await getWorkoutStatistics(
      userId,
      startDate: period2Start,
      endDate: period2End,
    );

    final workoutChange = _calculatePercentageChange(
      period1Stats.totalWorkouts.toDouble(),
      period2Stats.totalWorkouts.toDouble(),
    );

    final volumeChange = _calculatePercentageChange(
      period1Stats.totalVolume,
      period2Stats.totalVolume,
    );

    final frequencyChange = _calculatePercentageChange(
      period1Stats.workoutFrequency,
      period2Stats.workoutFrequency,
    );

    return ProgressComparison(
      period1: PeriodStats(
        start: period1Start,
        end: period1End,
        stats: period1Stats,
      ),
      period2: PeriodStats(
        start: period2Start,
        end: period2End,
        stats: period2Stats,
      ),
      workoutChange: workoutChange,
      volumeChange: volumeChange,
      frequencyChange: frequencyChange,
    );
  }

  // Helper methods

  Future<List<Workout>> _getWorkoutsInDateRange(
    String userId,
    DateTime? startDate,
    DateTime? endDate,
  ) async {
    if (startDate != null && endDate != null) {
      return await _database.workoutDao.getWorkoutsByDateRange(
        userId,
        startDate,
        endDate,
      );
    }
    return await _database.workoutDao.getUserWorkouts(userId);
  }

  double _calculateWorkoutFrequency(
    List<Workout> workouts,
    DateTime? startDate,
    DateTime? endDate,
  ) {
    if (workouts.isEmpty) return 0.0;

    final workoutDays = workouts
        .where((w) => w.status == WorkoutStatus.completed.name)
        .map((w) => DateTime(w.startTime.year, w.startTime.month, w.startTime.day))
        .toSet()
        .length;

    final periodLength = endDate?.difference(startDate ?? workouts.first.startTime).inDays ??
        30; // Default to 30 days if no range specified

    return periodLength > 0 ? (workoutDays / periodLength) * 7 : 0.0; // Workouts per week
  }

  double _calculateFrequency(
    Set<DateTime> workoutDays,
    DateTime? startDate,
    DateTime? endDate,
  ) {
    if (workoutDays.isEmpty) return 0.0;

    final periodLength = endDate?.difference(startDate ?? DateTime.now()).inDays ??
        30; // Default to 30 days

    return periodLength > 0 ? (workoutDays.length / periodLength) * 7 : 0.0;
  }

  Map<DateTime, List<Workout>> _groupWorkoutsByPeriod(
    List<Workout> workouts,
    TrendPeriod period,
  ) {
    final Map<DateTime, List<Workout>> grouped = {};

    for (final workout in workouts) {
      DateTime periodKey;

      switch (period) {
        case TrendPeriod.daily:
          periodKey = DateTime(
            workout.startTime.year,
            workout.startTime.month,
            workout.startTime.day,
          );
          break;
        case TrendPeriod.weekly:
          // Find start of week (Monday)
          final date = workout.startTime;
          final daysFromMonday = date.weekday - 1;
          periodKey = DateTime(
            date.year,
            date.month,
            date.day - daysFromMonday,
          );
          break;
        case TrendPeriod.monthly:
          periodKey = DateTime(
            workout.startTime.year,
            workout.startTime.month,
            1,
          );
          break;
        case TrendPeriod.yearly:
          periodKey = DateTime(
            workout.startTime.year,
            1,
            1,
          );
          break;
      }

      grouped.putIfAbsent(periodKey, () => []).add(workout);
    }

    return grouped;
  }

  double _calculatePercentageChange(double oldValue, double newValue) {
    if (oldValue == 0) return newValue > 0 ? 100.0 : 0.0;
    return ((newValue - oldValue) / oldValue) * 100;
  }

  List<String> _parseJsonList(String jsonString) {
    try {
      final dynamic parsed = jsonDecode(jsonString);
      if (parsed is List) {
        return parsed.map((item) => item.toString()).toList();
      }
      return [];
    } catch (e) {
      return [];
    }
  }

  /// Generate cache key
  String _generateCacheKey(String type, String userId, DateTime? startDate, DateTime? endDate, [String? extra]) {
    final buffer = StringBuffer()
      ..write(type)
      ..write('_')
      ..write(userId);

    if (startDate != null) {
      buffer
        ..write('_')
        ..write(startDate.millisecondsSinceEpoch);
    }

    if (endDate != null) {
      buffer
        ..write('_')
        ..write(endDate.millisecondsSinceEpoch);
    }

    if (extra != null) {
      buffer
        ..write('_')
        ..write(extra);
    }

    return buffer.toString();
  }

  /// Check if cache is expired
  bool _isCacheExpired(DateTime cacheTime, [int ttl = _cacheTTL]) {
    final now = DateTime.now();
    final difference = now.difference(cacheTime);
    return difference.inMinutes > ttl;
  }

  /// Clear all caches
  void clearAllCaches() {
    _cache.clear();
    _prCache.clear();
    _trendsCache.clear();
    _muscleGroupCache.clear();
  }

  /// Clear specific cache type
  void clearCache<T>(Map<String, T> cache) {
    cache.clear();
  }

  /// Get cache statistics
  Map<String, int> getCacheStats() {
    return {
      'workout_stats': _cache.length,
      'personal_records': _prCache.length,
      'workout_trends': _trendsCache.length,
      'muscle_group_stats': _muscleGroupCache.length,
    };
  }

  /// Invalidate cache for specific user
  void invalidateUserCache(String userId) {
    final keysToRemove = <String>[];

    // Remove all keys containing the user ID
    for (final key in _cache.keys) {
      if (key.contains(userId)) {
        keysToRemove.add(key);
      }
    }
    for (final key in _prCache.keys) {
      if (key.contains(userId)) {
        keysToRemove.add(key);
      }
    }
    for (final key in _trendsCache.keys) {
      if (key.contains(userId)) {
        keysToRemove.add(key);
      }
    }
    for (final key in _muscleGroupCache.keys) {
      if (key.contains(userId)) {
        keysToRemove.add(key);
      }
    }

    for (final key in keysToRemove) {
      _cache.remove(key);
      _prCache.remove(key);
      _trendsCache.remove(key);
      _muscleGroupCache.remove(key);
    }
  }

  /// Invalidate cache for specific date range
  void invalidateDateRangeCache(DateTime startDate, DateTime endDate) {
    final startMs = startDate.millisecondsSinceEpoch;
    final endMs = endDate.millisecondsSinceEpoch;

    final keysToRemove = <String>[];

    // Remove keys with matching date ranges
    for (final key in _cache.keys) {
      if (key.contains(startMs.toString()) || key.contains(endMs.toString())) {
        keysToRemove.add(key);
      }
    }
    for (final key in _prCache.keys) {
      if (key.contains(startMs.toString()) || key.contains(endMs.toString())) {
        keysToRemove.add(key);
      }
    }
    for (final key in _trendsCache.keys) {
      if (key.contains(startMs.toString()) || key.contains(endMs.toString())) {
        keysToRemove.add(key);
      }
    }
    for (final key in _muscleGroupCache.keys) {
      if (key.contains(startMs.toString()) || key.contains(endMs.toString())) {
        keysToRemove.add(key);
      }
    }

    for (final key in keysToRemove) {
      _cache.remove(key);
      _prCache.remove(key);
      _trendsCache.remove(key);
      _muscleGroupCache.remove(key);
    }
  }
}

// Data models for statistics

class WorkoutStatistics {
  final int totalWorkouts;
  final int completedWorkouts;
  final int totalDuration;
  final int averageDuration;
  final double totalVolume;
  final int totalExercises;
  final int totalSets;
  final double workoutFrequency; // Workouts per week
  final double completionRate; // Percentage
  final DateTime? startDate;
  final DateTime? endDate;

  const WorkoutStatistics({
    required this.totalWorkouts,
    required this.completedWorkouts,
    required this.totalDuration,
    required this.averageDuration,
    required this.totalVolume,
    required this.totalExercises,
    required this.totalSets,
    required this.workoutFrequency,
    required this.completionRate,
    this.startDate,
    this.endDate,
  });

  factory WorkoutStatistics.empty() {
    return const WorkoutStatistics(
      totalWorkouts: 0,
      completedWorkouts: 0,
      totalDuration: 0,
      averageDuration: 0,
      totalVolume: 0.0,
      totalExercises: 0,
      totalSets: 0,
      workoutFrequency: 0.0,
      completionRate: 0.0,
    );
  }
}

class ExerciseStatistics {
  final String exerciseId;
  final int totalWorkouts;
  final int totalSets;
  final double totalVolume;
  final double heaviestWeight;
  final double avgWeight;
  final int mostReps;
  final double avgReps;
  final double bestVolume;
  final double frequency; // Workouts per week
  final DateTime firstWorkoutDate;
  final DateTime lastWorkoutDate;

  const ExerciseStatistics({
    required this.exerciseId,
    required this.totalWorkouts,
    required this.totalSets,
    required this.totalVolume,
    required this.heaviestWeight,
    required this.avgWeight,
    required this.mostReps,
    required this.avgReps,
    required this.bestVolume,
    required this.frequency,
    required this.firstWorkoutDate,
    required this.lastWorkoutDate,
  });

  factory ExerciseStatistics.empty(String exerciseId) {
    return ExerciseStatistics(
      exerciseId: exerciseId,
      totalWorkouts: 0,
      totalSets: 0,
      totalVolume: 0.0,
      heaviestWeight: 0.0,
      avgWeight: 0.0,
      mostReps: 0,
      avgReps: 0.0,
      bestVolume: 0.0,
      frequency: 0.0,
      firstWorkoutDate: DateTime.now(),
      lastWorkoutDate: DateTime.now(),
    );
  }
}

class PersonalRecord {
  final String exerciseId;
  final RecordType recordType;
  final double value;
  final DateTime date;
  final String workoutId;
  final String details;

  const PersonalRecord({
    required this.exerciseId,
    required this.recordType,
    required this.value,
    required this.date,
    required this.workoutId,
    required this.details,
  });
}

enum RecordType {
  heaviestWeight,
  mostReps,
  bestVolume,
  longestDuration,
  fastestTime,
}

class WorkoutTrend {
  final DateTime period;
  final int workoutCount;
  final double totalVolume;
  final int totalDuration;
  final double averageVolume;
  final double averageDuration;

  const WorkoutTrend({
    required this.period,
    required this.workoutCount,
    required this.totalVolume,
    required this.totalDuration,
    required this.averageVolume,
    required this.averageDuration,
  });
}

enum TrendPeriod {
  daily,
  weekly,
  monthly,
  yearly,
}

class MuscleGroupStats {
  final String muscleGroup;
  final int workoutCount;
  final int setCount;
  final double totalVolume;
  final DateTime lastTrained;

  const MuscleGroupStats({
    required this.muscleGroup,
    required this.workoutCount,
    required this.setCount,
    required this.totalVolume,
    required this.lastTrained,
  });

  MuscleGroupStats copyWith({
    String? muscleGroup,
    int? workoutCount,
    int? setCount,
    double? totalVolume,
    DateTime? lastTrained,
  }) {
    return MuscleGroupStats(
      muscleGroup: muscleGroup ?? this.muscleGroup,
      workoutCount: workoutCount ?? this.workoutCount,
      setCount: setCount ?? this.setCount,
      totalVolume: totalVolume ?? this.totalVolume,
      lastTrained: lastTrained ?? this.lastTrained,
    );
  }
}

class WorkoutStreak {
  final int currentStreak;
  final int longestStreak;
  final int totalWorkouts;
  final DateTime? lastWorkoutDate;

  const WorkoutStreak({
    required this.currentStreak,
    required this.longestStreak,
    required this.totalWorkouts,
    this.lastWorkoutDate,
  });
}

class ProgressComparison {
  final PeriodStats period1;
  final PeriodStats period2;
  final double workoutChange;
  final double volumeChange;
  final double frequencyChange;

  const ProgressComparison({
    required this.period1,
    required this.period2,
    required this.workoutChange,
    required this.volumeChange,
    required this.frequencyChange,
  });
}

class PeriodStats {
  final DateTime start;
  final DateTime end;
  final WorkoutStatistics stats;

  const PeriodStats({
    required this.start,
    required this.end,
    required this.stats,
  });
}

/// Cache data classes
@immutable
class CachedStatistics {
  final WorkoutStatistics data;
  final DateTime timestamp;

  const CachedStatistics({
    required this.data,
    required this.timestamp,
  });
}

@immutable
class CachedPersonalRecords {
  final List<PersonalRecord> data;
  final DateTime timestamp;

  const CachedPersonalRecords({
    required this.data,
    required this.timestamp,
  });
}

@immutable
class CachedWorkoutTrends {
  final List<WorkoutTrend> data;
  final DateTime timestamp;

  const CachedWorkoutTrends({
    required this.data,
    required this.timestamp,
  });
}

@immutable
class CachedMuscleGroupStats {
  final Map<String, MuscleGroupStats> data;
  final DateTime timestamp;

  const CachedMuscleGroupStats({
    required this.data,
    required this.timestamp,
  });
}
