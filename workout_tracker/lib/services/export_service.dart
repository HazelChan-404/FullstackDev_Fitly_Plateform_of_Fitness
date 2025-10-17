import 'dart:convert';
import 'dart:io';
import 'dart:math';
import 'package:uuid/uuid.dart';
import 'package:workout_tracker/database/app_database.dart';
import 'package:workout_tracker/services/workout_manager.dart';

/// Simplified Data Export Service
///
/// Handles exporting workout data in JSON format
/// Focuses on core functionality without external dependencies
class ExportService {
  final AppDatabase _database;
  final WorkoutManager _workoutManager;
  final Uuid _uuid;
  final String _baseUrl;

  ExportService({
    required AppDatabase database,
    required WorkoutManager workoutManager,
    String baseUrl = 'https://api.workouttracker.com/v1',
  })  : _database = database,
        _workoutManager = workoutManager,
        _uuid = const Uuid(),
        _baseUrl = baseUrl;

  /// Export workout data in JSON format
  Future<ExportResult> exportWorkoutDataToJson({
    required String userId,
    required DateTimeRange dateRange,
    bool includeNotes = true,
    bool includeStats = true,
    bool includeSets = true,
  }) async {
    try {
      // Validate date range
      if (dateRange.start.isAfter(dateRange.end)) {
        return ExportResult.failure(
          error: 'Invalid date range',
          message: 'Start date must be before end date',
        );
      }

      // Collect workout data
      final workouts = await _workoutManager.getWorkoutHistory(
        userId,
        startDate: dateRange.start,
        endDate: dateRange.end,
      );

      if (workouts.isEmpty) {
        return ExportResult.failure(
          error: 'No data found',
          message: 'No workouts found in the specified date range',
        );
      }

      // Generate export data
      final exportData = await _generateExportData(
        userId,
        workouts,
        dateRange,
        includeNotes,
        includeStats,
        includeSets,
      );

      // Convert to JSON
      final jsonData = exportData.toJson();

      // Save to local file (simplified approach)
      final exportDir = Directory.systemTemp;
      final fileName = 'workout_export_${DateTime.now().millisecondsSinceEpoch}.json';
      final exportFile = File('${exportDir.path}/$fileName');

      await exportFile.writeAsString(
        const JsonEncoder.withIndent('  ').convert(jsonData),
      );

      // In a real implementation, you would upload to cloud storage
      // For now, return the local file info

      return ExportResult.success(
        format: 'json',
        downloadUrl: exportFile.path,
        expiresAt: DateTime.now().add(const Duration(days: 7)),
        size: exportFile.lengthSync(),
        localPath: exportFile.path,
      );
    } catch (e) {
      return ExportResult.failure(
        error: e.toString(),
        message: 'Failed to export workout data',
      );
    }
  }

  /// Generate export data structure
  Future<ExportData> _generateExportData(
    String userId,
    List<dynamic> workouts,
    DateTimeRange dateRange,
    bool includeNotes,
    bool includeStats,
    bool includeSets,
  ) async {
    final workoutExports = <WorkoutExport>[];

    for (final workout in workouts) {
      final workoutWithDetails = await _workoutManager
          .getWorkoutWithDetails(workout.id);

      if (workoutWithDetails != null) {
        workoutExports.add(await _createWorkoutExport(
          workoutWithDetails,
          includeNotes: includeNotes,
          includeSets: includeSets,
        ));
      }
    }

    // Calculate statistics if requested
    Map<String, dynamic>? statistics;
    if (includeStats) {
      statistics = _calculateExportStatistics(workoutExports);
    }

    return ExportData(
      exportId: _uuid.v4(),
      userId: userId,
      exportDate: DateTime.now(),
      dateRange: dateRange,
      workouts: workoutExports,
      statistics: statistics,
      totalWorkouts: workouts.length,
      totalVolume: workoutExports.fold(0, (sum, w) => sum + w.totalVolume),
      totalDuration: workoutExports.fold(0, (sum, w) => sum + (w.duration ?? 0)),
      totalSets: workoutExports.fold(0, (sum, w) => sum + w.totalSets),
      totalExercises: workoutExports.fold(0, (sum, w) => sum + w.exercises.length),
    );
  }

  /// Create workout export structure
  Future<WorkoutExport> _createWorkoutExport(
    WorkoutWithDetails workoutWithDetails, {
    bool includeNotes = true,
    bool includeSets = true,
  }) async {
    final workout = workoutWithDetails.workout;
    final exerciseExports = <ExerciseExport>[];

    for (final entryWithSets in workoutWithDetails.exerciseEntries) {
      // Simplified exercise export without database lookup
      exerciseExports.add(ExerciseExport(
        exerciseId: entryWithSets.entry.exerciseId,
        exerciseName: 'Exercise ${entryWithSets.entry.exerciseId}', // Fallback name
        category: 'general', // Fallback category
        notes: includeNotes ? entryWithSets.entry.notes : null,
        completed: entryWithSets.entry.completed,
        totalVolume: entryWithSets.entry.totalVolume,
        totalSets: entryWithSets.entry.totalSets,
        order: entryWithSets.entry.order,
        sets: includeSets
            ? entryWithSets.sets.map((set) => WorkoutSetExport(
                  id: set.id,
                  type: set.type ?? 'unknown',
                  weight: set.weight,
                  reps: set.reps,
                  duration: set.duration,
                  distance: set.distance,
                  workTime: set.workTime,
                  restTime: set.restTime,
                  perceivedExertion: set.perceivedExertion,
                  completed: set.completed,
                  timestamp: set.timestamp,
                  notes: set.notes,
                )).toList()
            : null,
      ));
    }

    return WorkoutExport(
      id: workout.id,
      name: workout.name,
      startTime: workout.startTime,
      endTime: workout.endTime,
      status: workout.status,
      duration: workout.duration,
      notes: includeNotes ? workout.notes : null,
      totalVolume: workout.totalVolume,
      totalExercises: workout.totalExercises,
      totalSets: workout.totalSets,
      exercises: exerciseExports,
    );
  }

  /// Calculate export statistics
  Map<String, dynamic> _calculateExportStatistics(
    List<WorkoutExport> workouts,
  ) {
    // Personal records
    final maxWeights = <String, double>{};
    final maxReps = <String, int>{};
    final maxVolume = <String, double>{};

    // Exercise frequencies
    final exerciseCounts = <String, int>{};

    // Workout frequency by week
    final weeklyWorkouts = <String, int>{};

    for (final workout in workouts) {
      final weekKey = '${workout.startTime.year}-${_weekNumber(workout.startTime)}';
      weeklyWorkouts[weekKey] = (weeklyWorkouts[weekKey] ?? 0) + 1;

      for (final exercise in workout.exercises) {
        exerciseCounts[exercise.exerciseName] =
            (exerciseCounts[exercise.exerciseName] ?? 0) + 1;

        if (exercise.sets != null) {
          for (final set in exercise.sets!) {
            if (set.weight != null && set.reps != null) {
              final volume = set.weight! * set.reps!;

              // Update max weight
              maxWeights[exercise.exerciseName] = max(
                maxWeights[exercise.exerciseName] ?? 0,
                set.weight!,
              );

              // Update max reps
              maxReps[exercise.exerciseName] = max(
                maxReps[exercise.exerciseName] ?? 0,
                set.reps!,
              );

              // Update max volume
              maxVolume[exercise.exerciseName] = max(
                maxVolume[exercise.exerciseName] ?? 0,
                volume,
              );
            }
          }
        }
      }
    }

    // Sort exercises by frequency
    final sortedExercises = exerciseCounts.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));

    return {
      'totalWorkouts': workouts.length,
      'totalVolume': workouts.fold(0.0, (sum, w) => sum + w.totalVolume),
      'totalDuration': workouts.fold(0, (sum, w) => sum + (w.duration ?? 0)),
      'averageWorkoutDuration': workouts.isNotEmpty
          ? workouts.fold(0, (sum, w) => sum + (w.duration ?? 0)) / workouts.length
          : 0,
      'mostFrequentExercises': sortedExercises
          .take(5)
          .map((e) => {'exercise': e.key, 'count': e.value})
          .toList(),
      'personalRecords': {
        'maxWeights': maxWeights,
        'maxReps': maxReps,
        'maxVolume': maxVolume,
      },
      'weeklyWorkouts': weeklyWorkouts,
      'earliestWorkout': workouts.isNotEmpty
          ? workouts.map((w) => w.startTime).reduce((a, b) => a.isBefore(b) ? a : b)
          : null,
      'latestWorkout': workouts.isNotEmpty
          ? workouts.map((w) => w.startTime).reduce((a, b) => a.isAfter(b) ? a : b)
          : null,
    };
  }

  /// Get week number from date
  int _weekNumber(DateTime date) {
    final firstDayOfYear = DateTime(date.year, 1, 1);
    final dayOfYear = date.difference(firstDayOfYear).inDays;
    return ((dayOfYear + firstDayOfYear.weekday - 1) / 7).ceil();
  }

  /// Validate export parameters
  ExportValidationResult validateExportParameters({
    required DateTimeRange dateRange,
    DateTime? earliestDate,
    DateTime? latestDate,
  }) {
    // Validate date range
    if (dateRange.start.isAfter(dateRange.end)) {
      return ExportValidationResult(
        isValid: false,
        errors: ['Start date must be before end date'],
      );
    }

    // Validate date bounds
    if (earliestDate != null && dateRange.start.isBefore(earliestDate)) {
      return ExportValidationResult(
        isValid: false,
        errors: ['Start date cannot be before ${earliestDate}'],
      );
    }

    if (latestDate != null && dateRange.end.isAfter(latestDate)) {
      return ExportValidationResult(
        isValid: false,
        errors: ['End date cannot be after ${latestDate}'],
      );
    }

    // Validate date range duration (max 1 year)
    if (dateRange.end.difference(dateRange.start).inDays > 365) {
      return ExportValidationResult(
        isValid: false,
        errors: ['Date range cannot exceed 1 year'],
      );
    }

    return const ExportValidationResult(isValid: true, errors: []);
  }
}

/// Date range helper class
class DateTimeRange {
  final DateTime start;
  final DateTime end;

  DateTimeRange({required this.start, required this.end});
}

/// Export data structure
class ExportData {
  final String exportId;
  final String userId;
  final DateTime exportDate;
  final DateTimeRange dateRange;
  final List<WorkoutExport> workouts;
  final Map<String, dynamic>? statistics;
  final int totalWorkouts;
  final double totalVolume;
  final int totalDuration;
  final int totalSets;
  final int totalExercises;

  ExportData({
    required this.exportId,
    required this.userId,
    required this.exportDate,
    required this.dateRange,
    required this.workouts,
    this.statistics,
    required this.totalWorkouts,
    required this.totalVolume,
    required this.totalDuration,
    required this.totalSets,
    required this.totalExercises,
  });

  Map<String, dynamic> toJson() {
    return {
      'exportId': exportId,
      'userId': userId,
      'exportDate': exportDate.toIso8601String(),
      'dateRange': {
        'start': dateRange.start.toIso8601String(),
        'end': dateRange.end.toIso8601String(),
      },
      'workouts': workouts.map((w) => w.toJson()).toList(),
      'statistics': statistics,
      'summary': {
        'totalWorkouts': totalWorkouts,
        'totalVolume': totalVolume,
        'totalDuration': totalDuration,
        'totalSets': totalSets,
        'totalExercises': totalExercises,
      },
    };
  }
}

/// Workout export structure
class WorkoutExport {
  final String id;
  final String name;
  final DateTime startTime;
  final DateTime? endTime;
  final String status;
  final int? duration;
  final String? notes;
  final double totalVolume;
  final int totalExercises;
  final int totalSets;
  final List<ExerciseExport> exercises;

  WorkoutExport({
    required this.id,
    required this.name,
    required this.startTime,
    this.endTime,
    required this.status,
    this.duration,
    this.notes,
    required this.totalVolume,
    required this.totalExercises,
    required this.totalSets,
    required this.exercises,
  });

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'startTime': startTime.toIso8601String(),
      'endTime': endTime?.toIso8601String(),
      'status': status,
      'duration': duration,
      'notes': notes,
      'totalVolume': totalVolume,
      'totalExercises': totalExercises,
      'totalSets': totalSets,
      'exercises': exercises.map((e) => e.toJson()).toList(),
    };
  }
}

/// Exercise export structure
class ExerciseExport {
  final String exerciseId;
  final String exerciseName;
  final String category;
  final String? notes;
  final bool completed;
  final double totalVolume;
  final int totalSets;
  final int order;
  final List<WorkoutSetExport>? sets;

  ExerciseExport({
    required this.exerciseId,
    required this.exerciseName,
    required this.category,
    this.notes,
    required this.completed,
    required this.totalVolume,
    required this.totalSets,
    required this.order,
    this.sets,
  });

  Map<String, dynamic> toJson() {
    return {
      'exerciseId': exerciseId,
      'exerciseName': exerciseName,
      'category': category,
      'notes': notes,
      'completed': completed,
      'totalVolume': totalVolume,
      'totalSets': totalSets,
      'order': order,
      'sets': sets?.map((s) => s.toJson()).toList(),
    };
  }
}

/// Workout set export structure
class WorkoutSetExport {
  final String id;
  final String type;
  final double? weight;
  final int? reps;
  final int? duration;
  final double? distance;
  final int? workTime;
  final int? restTime;
  final double? perceivedExertion;
  final bool completed;
  final DateTime timestamp;
  final String? notes;

  WorkoutSetExport({
    required this.id,
    required this.type,
    this.weight,
    this.reps,
    this.duration,
    this.distance,
    this.workTime,
    this.restTime,
    this.perceivedExertion,
    required this.completed,
    required this.timestamp,
    this.notes,
  });

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'type': type,
      'weight': weight,
      'reps': reps,
      'duration': duration,
      'distance': distance,
      'workTime': workTime,
      'restTime': restTime,
      'perceivedExertion': perceivedExertion,
      'completed': completed,
      'timestamp': timestamp.toIso8601String(),
      'notes': notes,
    };
  }
}

/// Export result
class ExportResult {
  final bool success;
  final String? format;
  final String? downloadUrl;
  final DateTime? expiresAt;
  final int? size;
  final String? localPath;
  final String? error;
  final String? message;

  ExportResult._({
    required this.success,
    this.format,
    this.downloadUrl,
    this.expiresAt,
    this.size,
    this.localPath,
    this.error,
    this.message,
  });

  factory ExportResult.success({
    required String format,
    required String downloadUrl,
    required DateTime expiresAt,
    required int size,
    String? localPath,
  }) {
    return ExportResult._(
      success: true,
      format: format,
      downloadUrl: downloadUrl,
      expiresAt: expiresAt,
      size: size,
      localPath: localPath,
      message: 'Export completed successfully',
    );
  }

  factory ExportResult.failure({
    required String error,
    required String message,
  }) {
    return ExportResult._(
      success: false,
      error: error,
      message: message,
    );
  }
}

/// Export validation result
class ExportValidationResult {
  final bool isValid;
  final List<String> errors;

  const ExportValidationResult({
    required this.isValid,
    required this.errors,
  });
}