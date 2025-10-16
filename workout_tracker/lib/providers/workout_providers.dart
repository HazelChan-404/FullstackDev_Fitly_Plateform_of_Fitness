import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:workout_tracker/services/workout_manager.dart';
import 'package:workout_tracker/services/statistics_service.dart';
import 'package:workout_tracker/services/export_service.dart';
import 'package:workout_tracker/database/app_database.dart';
import 'package:workout_tracker/providers/database_providers.dart';

/// Provider for WorkoutManager service
final workoutManagerProvider = Provider<WorkoutManager>((ref) {
  final database = ref.watch(databaseProvider);
  return WorkoutManager(database: database);
});

/// Provider for StatisticsService
final statisticsServiceProvider = Provider<StatisticsService>((ref) {
  final database = ref.watch(databaseProvider);
  return StatisticsService(database: database);
});

/// Provider for ExportService
final exportServiceProvider = Provider<ExportService>((ref) {
  final database = ref.watch(databaseProvider);
  final workoutManager = ref.watch(workoutManagerProvider);
  return ExportService(database: database, workoutManager: workoutManager);
});

/// Provider for active workout
final activeWorkoutProvider = FutureProvider<Workout?>((ref) async {
  final workoutManager = ref.watch(workoutManagerProvider);
  final currentUserId = ref.watch(currentUserIdProvider);

  if (currentUserId == null) return null;

  return await workoutManager.getActiveWorkout(currentUserId);
});

/// Provider for workout history
final workoutHistoryProvider = FutureProvider.family<List<Workout>, WorkoutHistoryParams>((ref, params) async {
  final workoutManager = ref.watch(workoutManagerProvider);
  final currentUserId = ref.watch(currentUserIdProvider);

  print('📋 workoutHistoryProvider called:');
  print('   Current user ID: $currentUserId');
  print('   Date range: ${params.startDate} to ${params.endDate}');
  print('   Limit: ${params.limit}');

  if (currentUserId == null) {
    print('❌ No user ID - returning empty list');
    return [];
  }

  final workouts = await workoutManager.getWorkoutHistory(
    currentUserId,
    limit: params.limit,
    startDate: params.startDate,
    endDate: params.endDate,
  );

  print('📊 Query returned ${workouts.length} workouts');
  for (final w in workouts) {
    print('   - ${w.name} (${w.status}) - ${w.startTime}');
  }

  return workouts;
});

/// Parameters for workout history query
class WorkoutHistoryParams {
  final int? limit;
  final DateTime? startDate;
  final DateTime? endDate;

  const WorkoutHistoryParams({
    this.limit,
    this.startDate,
    this.endDate,
  });

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is WorkoutHistoryParams &&
        other.limit == limit &&
        other.startDate == startDate &&
        other.endDate == endDate;
  }

  @override
  int get hashCode => limit.hashCode ^ startDate.hashCode ^ endDate.hashCode;
}

/// Provider for workout statistics
final workoutStatisticsProvider = FutureProvider.family<WorkoutStatistics, StatisticsParams>((ref, params) async {
  final statisticsService = ref.watch(statisticsServiceProvider);
  final currentUserId = ref.watch(currentUserIdProvider);

  if (currentUserId == null) {
    return WorkoutStatistics.empty();
  }

  return await statisticsService.getWorkoutStatistics(
    currentUserId,
    startDate: params.startDate,
    endDate: params.endDate,
  );
});

/// Parameters for statistics query
class StatisticsParams {
  final DateTime? startDate;
  final DateTime? endDate;

  const StatisticsParams({
    this.startDate,
    this.endDate,
  });

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is StatisticsParams &&
        other.startDate == startDate &&
        other.endDate == endDate;
  }

  @override
  int get hashCode => startDate.hashCode ^ endDate.hashCode;
}

/// Provider for workout with details (including exercises and sets)
final workoutWithDetailsProvider = FutureProvider.family<WorkoutWithDetails?, String>((ref, workoutId) async {
  final workoutManager = ref.watch(workoutManagerProvider);
  return await workoutManager.getWorkoutWithDetails(workoutId);
});

/// Provider for personal records
final personalRecordsProvider = FutureProvider<List<PersonalRecord>>((ref) async {
  final statisticsService = ref.watch(statisticsServiceProvider);
  final currentUserId = ref.watch(currentUserIdProvider);

  if (currentUserId == null) return [];

  return await statisticsService.getPersonalRecords(currentUserId);
});

/// Provider for workout trends
final workoutTrendsProvider = FutureProvider.family<List<WorkoutTrend>, TrendsParams>((ref, params) async {
  final statisticsService = ref.watch(statisticsServiceProvider);
  final currentUserId = ref.watch(currentUserIdProvider);

  if (currentUserId == null) return [];

  return await statisticsService.getWorkoutTrends(
    currentUserId,
    period: params.period,
    startDate: params.startDate,
    endDate: params.endDate,
  );
});

/// Parameters for trends query
class TrendsParams {
  final TrendPeriod period;
  final DateTime? startDate;
  final DateTime? endDate;

  const TrendsParams({
    required this.period,
    this.startDate,
    this.endDate,
  });

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is TrendsParams &&
        other.period == period &&
        other.startDate == startDate &&
        other.endDate == endDate;
  }

  @override
  int get hashCode => period.hashCode ^ startDate.hashCode ^ endDate.hashCode;
}

/// Provider for workout streak
final workoutStreakProvider = FutureProvider<WorkoutStreak>((ref) async {
  final statisticsService = ref.watch(statisticsServiceProvider);
  final currentUserId = ref.watch(currentUserIdProvider);

  if (currentUserId == null) {
    return const WorkoutStreak(
      currentStreak: 0,
      longestStreak: 0,
      totalWorkouts: 0,
    );
  }

  return await statisticsService.getWorkoutStreak(currentUserId);
});

/// Provider for muscle group statistics
final muscleGroupStatsProvider = FutureProvider.family<Map<String, MuscleGroupStats>, StatisticsParams>((ref, params) async {
  final statisticsService = ref.watch(statisticsServiceProvider);
  final currentUserId = ref.watch(currentUserIdProvider);

  if (currentUserId == null) return {};

  return await statisticsService.getMuscleGroupStats(
    currentUserId,
    startDate: params.startDate,
    endDate: params.endDate,
  );
});

/// Workout session notifier for managing active workouts
class WorkoutSessionNotifier extends StateNotifier<WorkoutSessionState> {
  final WorkoutManager _workoutManager;

  WorkoutSessionNotifier(this._workoutManager) : super(const WorkoutSessionState.initial());

  /// Create new workout session
  Future<void> createWorkout() async {
    state = const WorkoutSessionState.loading();

    try {
      final workout = await _workoutManager.createWorkout('temp_user_id'); // TODO: Get actual user ID
      state = WorkoutSessionState.active(workout: workout);
    } catch (e) {
      state = WorkoutSessionState.error(error: 'Failed to create workout: ${e.toString()}');
    }
  }

  /// Add exercise to current workout
  Future<void> addExercise(String exerciseId, {String? notes}) async {
    final currentWorkout = state.maybeWhen(
      active: (workout, _, __) => workout,
      orElse: () => null,
    );

    if (currentWorkout == null) {
      state = const WorkoutSessionState.error(error: 'No active workout');
      return;
    }

    try {
      final exerciseEntry = await _workoutManager.addExerciseToWorkout(
        currentWorkout.id,
        exerciseId,
        notes: notes,
      );

      state.maybeWhen(
        active: (workout, exercises, sets) {
          final updatedExercises = [...exercises, exerciseEntry];
          state = WorkoutSessionState.active(
            workout: workout,
            exerciseEntries: updatedExercises,
            workoutSets: sets,
          );
        },
        orElse: () {},
      );
    } catch (e) {
      state = WorkoutSessionState.error(error: 'Failed to add exercise: ${e.toString()}');
    }
  }

  /// Add set to exercise entry
  Future<void> addSet(String exerciseEntryId, {
    double? weight,
    int? reps,
    int? duration,
    double? distance,
    int? workTime,
    int? restTime,
    double? perceivedExertion,
    String? notes,
    String setType = 'strength',
  }) async {
    try {
      final workoutSet = await _workoutManager.addSetToExerciseEntry(
        exerciseEntryId,
        weight: weight,
        reps: reps,
        duration: duration,
        distance: distance,
        workTime: workTime,
        restTime: restTime,
        perceivedExertion: perceivedExertion,
        notes: notes,
        setType: setType,
      );

      state.maybeWhen(
        active: (workout, exercises, sets) {
          final updatedSets = [...sets, workoutSet];
          state = WorkoutSessionState.active(
            workout: workout,
            exerciseEntries: exercises,
            workoutSets: updatedSets,
          );
        },
        orElse: () {},
      );
    } catch (e) {
      state = WorkoutSessionState.error(error: 'Failed to add set: ${e.toString()}');
    }
  }

  /// Complete a set
  Future<void> completeSet(String setId) async {
    try {
      await _workoutManager.completeSet(setId);

      state.maybeWhen(
        active: (workout, exercises, sets) {
          final updatedSets = sets.map((set) {
            return set.id == setId ? set.copyWith(completed: true) : set;
          }).toList();

          state = WorkoutSessionState.active(
            workout: workout,
            exerciseEntries: exercises,
            workoutSets: updatedSets,
          );
        },
        orElse: () {},
      );
    } catch (e) {
      state = WorkoutSessionState.error(error: 'Failed to complete set: ${e.toString()}');
    }
  }

  /// Pause workout
  Future<void> pauseWorkout() async {
    final currentWorkout = state.maybeWhen(
      active: (workout, _, __) => workout,
      orElse: () => null,
    );

    if (currentWorkout == null) return;

    try {
      await _workoutManager.pauseWorkout(currentWorkout.id);

      state.maybeWhen(
        active: (workout, exercises, sets) {
          state = WorkoutSessionState.paused(
            workout: workout,
            exerciseEntries: exercises,
            workoutSets: sets,
          );
        },
        orElse: () {},
      );
    } catch (e) {
      state = WorkoutSessionState.error(error: 'Failed to pause workout: ${e.toString()}');
    }
  }

  /// Resume workout
  Future<void> resumeWorkout() async {
    final currentWorkout = state.maybeWhen(
      paused: (workout, _, __) => workout,
      orElse: () => null,
    );

    if (currentWorkout == null) return;

    try {
      await _workoutManager.resumeWorkout(currentWorkout.id);

      state.maybeWhen(
        paused: (workout, exercises, sets) {
          state = WorkoutSessionState.active(
            workout: workout,
            exerciseEntries: exercises,
            workoutSets: sets,
          );
        },
        orElse: () {},
      );
    } catch (e) {
      state = WorkoutSessionState.error(error: 'Failed to resume workout: ${e.toString()}');
    }
  }

  /// Complete workout
  Future<void> completeWorkout({String? notes}) async {
    final currentWorkout = state.maybeWhen(
      active: (workout, _, __) => workout,
      paused: (workout, _, __) => workout,
      orElse: () => null,
    );

    if (currentWorkout == null) return;

    try {
      await _workoutManager.completeWorkout(currentWorkout.id, notes: notes);
      final exerciseList = state.maybeWhen<List<ExerciseEntry>>(
        active: (_, exercises, __) => exercises,
        paused: (_, exercises, __) => exercises,
        orElse: () => <ExerciseEntry>[],
      ) ?? <ExerciseEntry>[];

      final setsList = state.maybeWhen<List<WorkoutSet>>(
        active: (_, __, sets) => sets,
        paused: (_, __, sets) => sets,
        orElse: () => <WorkoutSet>[],
      ) ?? <WorkoutSet>[];

      state = WorkoutSessionState.completed(
        workout: currentWorkout,
        exerciseEntries: exerciseList,
        workoutSets: setsList,
      );
    } catch (e) {
      state = WorkoutSessionState.error(error: 'Failed to complete workout: ${e.toString()}');
    }
  }

  /// Discard workout
  Future<void> discardWorkout() async {
    final currentWorkout = state.maybeWhen(
      active: (workout, _, __) => workout,
      paused: (workout, _, __) => workout,
      orElse: () => null,
    );

    if (currentWorkout == null) return;

    try {
      await _workoutManager.discardWorkout(currentWorkout.id);
      state = const WorkoutSessionState.discarded();
    } catch (e) {
      state = WorkoutSessionState.error(error: 'Failed to discard workout: ${e.toString()}');
    }
  }

  /// Reset session state
  void reset() {
    state = const WorkoutSessionState.initial();
  }
}

/// Provider for WorkoutSessionNotifier
final workoutSessionNotifierProvider = StateNotifierProvider<WorkoutSessionNotifier, WorkoutSessionState>((ref) {
  final workoutManager = ref.watch(workoutManagerProvider);
  return WorkoutSessionNotifier(workoutManager);
});

/// Workout session state class
class WorkoutSessionState {
  final WorkoutSessionStatus status;
  final Workout? workout;
  final List<ExerciseEntry> exerciseEntries;
  final List<WorkoutSet> workoutSets;
  final String? error;

  const WorkoutSessionState._({
    required this.status,
    this.workout,
    this.exerciseEntries = const [],
    this.workoutSets = const [],
    this.error,
  });

  const WorkoutSessionState.initial() : status = WorkoutSessionStatus.initial, workout = null, exerciseEntries = const [], workoutSets = const [], error = null;

  const WorkoutSessionState.loading() : status = WorkoutSessionStatus.loading, workout = null, exerciseEntries = const [], workoutSets = const [], error = null;

  const WorkoutSessionState.active({
    required this.workout,
    this.exerciseEntries = const [],
    this.workoutSets = const [],
  }) : status = WorkoutSessionStatus.active, error = null;

  const WorkoutSessionState.paused({
    required this.workout,
    this.exerciseEntries = const [],
    this.workoutSets = const [],
  }) : status = WorkoutSessionStatus.paused, error = null;

  const WorkoutSessionState.completed({
    required this.workout,
    this.exerciseEntries = const [],
    this.workoutSets = const [],
  }) : status = WorkoutSessionStatus.completed, error = null;

  const WorkoutSessionState.discarded() : status = WorkoutSessionStatus.discarded, workout = null, exerciseEntries = const [], workoutSets = const [], error = null;

  const WorkoutSessionState.error({
    required this.error,
  }) : status = WorkoutSessionStatus.error, workout = null, exerciseEntries = const [], workoutSets = const [];

  bool get isActive => status == WorkoutSessionStatus.active;
  bool get isPaused => status == WorkoutSessionStatus.paused;
  bool get isCompleted => status == WorkoutSessionStatus.completed;
  bool get isDiscarded => status == WorkoutSessionStatus.discarded;
  bool get isLoading => status == WorkoutSessionStatus.loading;
  bool get hasError => status == WorkoutSessionStatus.error;
  bool get hasWorkout => workout != null;

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is WorkoutSessionState &&
        other.status == status &&
        other.workout == workout &&
        other.exerciseEntries == exerciseEntries &&
        other.workoutSets == workoutSets &&
        other.error == error;
  }

  @override
  int get hashCode {
    return status.hashCode ^
        workout.hashCode ^
        exerciseEntries.hashCode ^
        workoutSets.hashCode ^
        error.hashCode;
  }

  @override
  String toString() {
    return 'WorkoutSessionState(status: $status, workout: $workout, exercises: ${exerciseEntries.length}, sets: ${workoutSets.length}, error: $error)';
  }

  T? when<T>({
    T Function()? initial,
    T Function()? loading,
    T Function(Workout workout, List<ExerciseEntry> exercises, List<WorkoutSet> sets)? active,
    T Function(Workout workout, List<ExerciseEntry> exercises, List<WorkoutSet> sets)? paused,
    T Function(Workout workout, List<ExerciseEntry> exercises, List<WorkoutSet> sets)? completed,
    T Function()? discarded,
    T Function(String error)? error,
  }) {
    switch (status) {
      case WorkoutSessionStatus.initial:
        return initial?.call();
      case WorkoutSessionStatus.loading:
        return loading?.call();
      case WorkoutSessionStatus.active:
        return active?.call(workout!, exerciseEntries, workoutSets);
      case WorkoutSessionStatus.paused:
        return paused?.call(workout!, exerciseEntries, workoutSets);
      case WorkoutSessionStatus.completed:
        return completed?.call(workout!, exerciseEntries, workoutSets);
      case WorkoutSessionStatus.discarded:
        return discarded?.call();
      case WorkoutSessionStatus.error:
        return error?.call(this.error!);
    }
  }

  T? maybeWhen<T>({
    T Function()? initial,
    T Function()? loading,
    T Function(Workout workout, List<ExerciseEntry> exercises, List<WorkoutSet> sets)? active,
    T Function(Workout workout, List<ExerciseEntry> exercises, List<WorkoutSet> sets)? paused,
    T Function(Workout workout, List<ExerciseEntry> exercises, List<WorkoutSet> sets)? completed,
    T Function()? discarded,
    T Function(String error)? error,
    T Function()? orElse,
  }) {
    return when(
      initial: initial,
      loading: loading,
      active: active,
      paused: paused,
      completed: completed,
      discarded: discarded,
      error: error,
    ) ?? orElse?.call();
  }
}

/// Workout session status enum
enum WorkoutSessionStatus {
  initial,
  loading,
  active,
  paused,
  completed,
  discarded,
  error,
}