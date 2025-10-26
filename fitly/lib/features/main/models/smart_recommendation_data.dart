import 'package:freezed_annotation/freezed_annotation.dart';

part 'smart_recommendation_data.freezed.dart';

/// Data model for smart workout recommendations
/// Provides personalized suggestions based on training patterns
@freezed
class SmartRecommendationData with _$SmartRecommendationData {
  const factory SmartRecommendationData({
    /// List of active recommendations
    required List<Recommendation> recommendations,
  }) = _SmartRecommendationData;
}

/// Individual recommendation
@freezed
class Recommendation with _$Recommendation {
  const factory Recommendation({
    /// Recommendation type
    required RecommendationType type,

    /// Title of the recommendation
    required String title,

    /// Detailed message
    required String message,

    /// Primary action label
    required String primaryAction,

    /// Secondary action label (optional)
    String? secondaryAction,

    /// Icon for the recommendation
    required String icon,

    /// Priority (1-5, where 1 is highest)
    required int priority,
  }) = _Recommendation;
}

/// Types of recommendations
enum RecommendationType {
  /// Balance correction (undertrained muscles)
  trainingBalance,

  /// Progress goal tracking
  progressGoal,

  /// Recovery suggestion
  recovery,

  /// Consistency building
  consistency,

  /// Personal record opportunity
  personalRecord;

  /// Get display color for this type
  String get colorHex {
    switch (this) {
      case RecommendationType.trainingBalance:
        return '#FF9800'; // Orange
      case RecommendationType.progressGoal:
        return '#2196F3'; // Blue
      case RecommendationType.recovery:
        return '#4CAF50'; // Green
      case RecommendationType.consistency:
        return '#9C27B0'; // Purple
      case RecommendationType.personalRecord:
        return '#F44336'; // Red
    }
  }

  /// Get default icon
  String get defaultIcon {
    switch (this) {
      case RecommendationType.trainingBalance:
        return '⚖️';
      case RecommendationType.progressGoal:
        return '🎯';
      case RecommendationType.recovery:
        return '🔄';
      case RecommendationType.consistency:
        return '🔥';
      case RecommendationType.personalRecord:
        return '🏆';
    }
  }
}
