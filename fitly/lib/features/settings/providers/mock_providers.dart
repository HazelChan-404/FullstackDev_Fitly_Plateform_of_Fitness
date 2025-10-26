import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter/material.dart';

// Mock data models based on data-model.md
enum Gender { male, female, other, preferNotToSay }

class UserProfile {
  final String name;
  final String profilePictureUrl;
  final Gender gender;
  final DateTime birthday;
  final double currentWeight;
  final double targetWeight;
  final String units;
  final int height;
  final String activityLevel;
  final String fitnessGoal;

  UserProfile({
    required this.name,
    required this.profilePictureUrl,
    required this.gender,
    required this.birthday,
    required this.currentWeight,
    required this.targetWeight,
    required this.units,
    required this.height,
    required this.activityLevel,
    required this.fitnessGoal,
  });

  int get age {
    final now = DateTime.now();
    int age = now.year - birthday.year;
    if (now.month < birthday.month ||
        (now.month == birthday.month && now.day < birthday.day)) {
      age--;
    }
    return age;
  }

  double get weightDifference => currentWeight - targetWeight;
  bool get isAtGoalWeight => (currentWeight - targetWeight).abs() < 1.0;
}

class Feedback {
  final String id;
  final String message;
  final DateTime timestamp;
  final String userEmail;
  final FeedbackStatus status;

  Feedback({
    required this.id,
    required this.message,
    required this.timestamp,
    required this.userEmail,
    required this.status,
  });
}

enum FeedbackStatus { submitted, reviewing, resolved, closed }

class AppSettings {
  final bool notificationsEnabled;
  final bool darkModeEnabled;
  final bool biometricEnabled;
  final String defaultUnits;
  final bool autoStartWorkout;
  final bool showAdvancedStats;
  final int restTimeSeconds;
  final String language;

  AppSettings({
    required this.notificationsEnabled,
    required this.darkModeEnabled,
    required this.biometricEnabled,
    required this.defaultUnits,
    required this.autoStartWorkout,
    required this.showAdvancedStats,
    required this.restTimeSeconds,
    required this.language,
  });
}

// Mock user profile provider
final userProfileProvider = Provider<UserProfile>((ref) {
  return UserProfile(
    name: 'Alex Johnson',
    profilePictureUrl: 'https://picsum.photos/seed/user123/200/200.jpg',
    gender: Gender.male,
    birthday: DateTime(1990, 5, 15),
    currentWeight: 72.5,
    targetWeight: 70.0,
    units: 'metric',
    height: 178,
    activityLevel: 'moderate',
    fitnessGoal: 'build_muscle',
  );
});

// Mock feedback provider
final feedbackListProvider = Provider<List<Feedback>>((ref) {
  return [
    Feedback(
      id: 'feedback_1',
      message: 'Great app! Love the workout tracking features. Would love to see more exercise variations added.',
      timestamp: DateTime.now().subtract(const Duration(days: 2)),
      userEmail: 'alex.johnson@email.com',
      status: FeedbackStatus.resolved,
    ),
    Feedback(
      id: 'feedback_2',
      message: 'The nutrition tracking is helpful but scanning barcodes would make it much easier.',
      timestamp: DateTime.now().subtract(const Duration(days: 7)),
      userEmail: 'alex.johnson@email.com',
      status: FeedbackStatus.reviewing,
    ),
    Feedback(
      id: 'feedback_3',
      message: 'App crashes sometimes when adding custom exercises. Please fix this.',
      timestamp: DateTime.now().subtract(const Duration(days: 14)),
      userEmail: 'alex.johnson@email.com',
      status: FeedbackStatus.closed,
    ),
  ];
});

// Mock app settings provider
final appSettingsProvider = Provider<AppSettings>((ref) {
  return AppSettings(
    notificationsEnabled: true,
    darkModeEnabled: false,
    biometricEnabled: true,
    defaultUnits: 'metric',
    autoStartWorkout: false,
    showAdvancedStats: true,
    restTimeSeconds: 90,
    language: 'en',
  );
});

// Mock theme mode provider for settings
final themeModeProvider = Provider<ThemeMode>((ref) {
  final settings = ref.watch(appSettingsProvider);
  return settings.darkModeEnabled ? ThemeMode.dark : ThemeMode.light;
});

// Mock notification preferences provider
final notificationPreferencesProvider = Provider<Map<String, bool>>((ref) {
  return {
    'workout_reminders': true,
    'meal_logging': true,
    'water_intake': true,
    'achievement_unlocks': true,
    'weekly_reports': false,
    'social_updates': false,
  };
});

// Mock privacy settings provider
final privacySettingsProvider = Provider<Map<String, bool>>((ref) {
  return {
    'share_workouts': false,
    'share_progress': false,
    'public_profile': false,
    'analytics_tracking': true,
    'crash_reporting': true,
  };
});

// Mock subscription info provider (for future features)
final subscriptionProvider = Provider<Map<String, dynamic>>((ref) {
  return {
    'isPremium': false,
    'trialActive': false,
    'subscriptionType': 'free',
    'features': {
      'advanced_analytics': false,
      'custom_workout_plans': false,
      'nutrition_planning': false,
      'unlimited_workouts': true,
      'basic_tracking': true,
    },
    'trialDaysLeft': 0,
  };
});