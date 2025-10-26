import 'package:flutter/material.dart';

/// Categories of workouts with different measurement approaches
enum WorkoutCategory {
  strengthResistance,
  bodyweightCalisthenics,
  cardioEndurance,
  hiit,
  circuit,
  crossfit,
}

extension WorkoutCategoryExtension on WorkoutCategory {
  String get displayName {
    switch (this) {
      case WorkoutCategory.strengthResistance:
        return 'Strength / Resistance Training';
      case WorkoutCategory.bodyweightCalisthenics:
        return 'Bodyweight Calisthenics';
      case WorkoutCategory.cardioEndurance:
        return 'Cardio Endurance';
      case WorkoutCategory.hiit:
        return 'HIIT';
      case WorkoutCategory.circuit:
        return 'Circuit Training';
      case WorkoutCategory.crossfit:
        return 'CrossFit';
    }
  }

  String get description {
    switch (this) {
      case WorkoutCategory.strengthResistance:
        return 'Track sets, reps, and weight for resistance exercises';
      case WorkoutCategory.bodyweightCalisthenics:
        return 'Track reps and sets for bodyweight movements';
      case WorkoutCategory.cardioEndurance:
        return 'Track duration, distance, and calories';
      case WorkoutCategory.hiit:
        return 'Track intervals, work/rest periods, and rounds';
      case WorkoutCategory.circuit:
        return 'Track exercises, rounds, and total time';
      case WorkoutCategory.crossfit:
        return 'Track varied movements, time, and rounds';
    }
  }

  IconData get icon {
    switch (this) {
      case WorkoutCategory.strengthResistance:
        return Icons.fitness_center;
      case WorkoutCategory.bodyweightCalisthenics:
        return Icons.accessibility_new;
      case WorkoutCategory.cardioEndurance:
        return Icons.directions_run;
      case WorkoutCategory.hiit:
        return Icons.electric_bolt;
      case WorkoutCategory.circuit:
        return Icons.loop;
      case WorkoutCategory.crossfit:
        return Icons.sports_gymnastics;
    }
  }

  Color get color {
    switch (this) {
      case WorkoutCategory.strengthResistance:
        return Colors.blue;
      case WorkoutCategory.bodyweightCalisthenics:
        return Colors.purple;
      case WorkoutCategory.cardioEndurance:
        return Colors.pink;
      case WorkoutCategory.hiit:
        return Colors.orange;
      case WorkoutCategory.circuit:
        return Colors.teal;
      case WorkoutCategory.crossfit:
        return Colors.red;
    }
  }

  /// Returns true if this category uses traditional sets and reps
  bool get usesSetsAndReps {
    return this == WorkoutCategory.strengthResistance ||
        this == WorkoutCategory.bodyweightCalisthenics;
  }

  /// Returns true if this category uses weight tracking
  bool get usesWeight {
    return this == WorkoutCategory.strengthResistance ||
        this == WorkoutCategory.crossfit;
  }

  /// Returns true if this category uses time-based tracking
  bool get usesTimeBased {
    return this == WorkoutCategory.cardioEndurance ||
        this == WorkoutCategory.hiit ||
        this == WorkoutCategory.circuit;
  }

  /// Returns true if this category uses interval tracking
  bool get usesIntervals {
    return this == WorkoutCategory.hiit || this == WorkoutCategory.circuit;
  }
}
