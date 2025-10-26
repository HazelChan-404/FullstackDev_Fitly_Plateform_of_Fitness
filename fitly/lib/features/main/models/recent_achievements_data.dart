/// Types of achievements for categorization
enum AchievementType {
  strength,
  cardio,
  flexibility,
  consistency,
  personalRecord,
  milestone,
}

/// Achievement categories with display properties
extension AchievementTypeExtension on AchievementType {
  String get displayName {
    switch (this) {
      case AchievementType.strength:
        return 'Strength';
      case AchievementType.cardio:
        return 'Cardio';
      case AchievementType.flexibility:
        return 'Flexibility';
      case AchievementType.consistency:
        return 'Consistency';
      case AchievementType.personalRecord:
        return 'Personal Record';
      case AchievementType.milestone:
        return 'Milestone';
    }
  }

  String get icon {
    switch (this) {
      case AchievementType.strength:
        return '💪';
      case AchievementType.cardio:
        return '🏃';
      case AchievementType.flexibility:
        return '🧘';
      case AchievementType.consistency:
        return '🔥';
      case AchievementType.personalRecord:
        return '⭐';
      case AchievementType.milestone:
        return '🎯';
    }
  }

  String get color {
    switch (this) {
      case AchievementType.strength:
        return '#2196F3';
      case AchievementType.cardio:
        return '#F44336';
      case AchievementType.flexibility:
        return '#9C27B0';
      case AchievementType.consistency:
        return '#FF9800';
      case AchievementType.personalRecord:
        return '#4CAF50';
      case AchievementType.milestone:
        return '#673AB7';
    }
  }
}

/// Individual achievement data
class Achievement {
  final String id;
  final String title;
  final String description;
  final AchievementType type;
  final DateTime achievedAt;
  final double value;
  final String unit;
  final String? exerciseId;
  final String? exerciseName;
  final bool? isPersonalRecord;
  final int? milestoneValue;
  final String? milestoneType;
  final double? progressTowardsNext;
  final String? nextMilestoneDescription;

  const Achievement({
    required this.id,
    required this.title,
    required this.description,
    required this.type,
    required this.achievedAt,
    required this.value,
    required this.unit,
    this.exerciseId,
    this.exerciseName,
    this.isPersonalRecord,
    this.milestoneValue,
    this.milestoneType,
    this.progressTowardsNext,
    this.nextMilestoneDescription,
  });
}

/// Achievement category with achievements and progress
class AchievementCategory {
  final AchievementType type;
  final String displayName;
  final String icon;
  final String color;
  final List<Achievement> achievements;
  final int totalCount;
  final double progressTowardsNext;
  final String? nextMilestoneDescription;

  const AchievementCategory({
    required this.type,
    required this.displayName,
    required this.icon,
    required this.color,
    required this.achievements,
    required this.totalCount,
    required this.progressTowardsNext,
    this.nextMilestoneDescription,
  });
}

/// Recent achievements data model
class RecentAchievementsData {
  final List<Achievement> recentAchievements;
  final List<AchievementCategory> categories;
  final int totalAchievements;
  final DateTime lastUpdated;
  final List<Achievement> weeklyHighlights;
  final List<Achievement> monthlyHighlights;

  const RecentAchievementsData({
    required this.recentAchievements,
    required this.categories,
    required this.totalAchievements,
    required this.lastUpdated,
    required this.weeklyHighlights,
    required this.monthlyHighlights,
  });
}

/// Achievement progress tracking
class AchievementProgress {
  final String milestoneId;
  final String title;
  final String description;
  final double currentProgress;
  final double targetProgress;
  final double percentageComplete;
  final AchievementType type;
  final String unit;
  final DateTime? estimatedCompletion;
  final bool? isOnTrack;

  const AchievementProgress({
    required this.milestoneId,
    required this.title,
    required this.description,
    required this.currentProgress,
    required this.targetProgress,
    required this.percentageComplete,
    required this.type,
    required this.unit,
    this.estimatedCompletion,
    this.isOnTrack,
  });
}
