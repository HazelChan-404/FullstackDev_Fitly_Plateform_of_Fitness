import 'package:freezed_annotation/freezed_annotation.dart';

part 'training_breakdown_data.freezed.dart';

/// Data model for training breakdown analysis
/// Shows how training is distributed across exercise types and muscle groups
@freezed
class TrainingBreakdownData with _$TrainingBreakdownData {
  const factory TrainingBreakdownData({
    /// Exercise type distribution (Strength, Cardio, HIIT, etc.)
    required List<ExerciseTypeBreakdown> exerciseTypes,

    /// Muscle group distribution
    required List<MuscleGroupBreakdown> muscleGroups,

    /// Focus areas for the week with recommendations
    required List<FocusArea> focusAreas,

    /// Overall training balance score (0-100%)
    required double balanceScore,

    /// Balance status message
    required String balanceStatus,
  }) = _TrainingBreakdownData;
}

/// Exercise type breakdown entry
@freezed
class ExerciseTypeBreakdown with _$ExerciseTypeBreakdown {
  const factory ExerciseTypeBreakdown({
    /// Type name (e.g., "Strength", "Cardio", "HIIT")
    required String typeName,

    /// Percentage of total workouts (0-100)
    required double percentage,

    /// Number of exercises of this type
    required int exerciseCount,

    /// Color for visualization
    required String colorHex,
  }) = _ExerciseTypeBreakdown;
}

/// Muscle group breakdown entry
@freezed
class MuscleGroupBreakdown with _$MuscleGroupBreakdown {
  const factory MuscleGroupBreakdown({
    /// Muscle group name (e.g., "Chest", "Legs", "Back")
    required String groupName,

    /// Percentage of total volume (0-100)
    required double percentage,

    /// Number of sets for this muscle group
    required int setCount,

    /// Color for donut chart
    required String colorHex,
  }) = _MuscleGroupBreakdown;
}

/// Focus area with status and recommendations
@freezed
class FocusArea with _$FocusArea {
  const factory FocusArea({
    /// Area name (e.g., "Chest & Triceps", "Back & Biceps")
    required String areaName,

    /// Status: well_trained, undertrained, overtrained
    required FocusAreaStatus status,

    /// Number of exercises this week
    required int exerciseCount,

    /// Number of sessions this week
    required int sessionCount,

    /// Recommendation message
    required String recommendation,
  }) = _FocusArea;
}

/// Focus area training status
enum FocusAreaStatus {
  /// Well balanced training
  wellTrained,

  /// Needs more attention
  undertrained,

  /// May need recovery
  overtrained;

  /// Get display icon for this status
  String get icon {
    switch (this) {
      case FocusAreaStatus.wellTrained:
        return '✅';
      case FocusAreaStatus.undertrained:
        return '⚠️';
      case FocusAreaStatus.overtrained:
        return '🔥';
    }
  }

  /// Get display label
  String get label {
    switch (this) {
      case FocusAreaStatus.wellTrained:
        return 'Well Trained';
      case FocusAreaStatus.undertrained:
        return 'Needs Attention';
      case FocusAreaStatus.overtrained:
        return 'High Volume';
    }
  }
}
