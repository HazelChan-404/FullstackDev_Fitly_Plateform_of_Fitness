import 'package:flutter_riverpod/flutter_riverpod.dart';

// Mock data models based on data-model.md
class MainMetrics {
  final int remainingCalories;
  final int consumedCalories;
  final int dailyCalorieGoal;
  final double proteinPercentage;
  final double carbsPercentage;
  final double fatsPercentage;
  final bool isOverCalorieGoal;

  MainMetrics({
    required this.remainingCalories,
    required this.consumedCalories,
    required this.dailyCalorieGoal,
    required this.proteinPercentage,
    required this.carbsPercentage,
    required this.fatsPercentage,
    required this.isOverCalorieGoal,
  });
}

class DietEntry {
  final String foodName;
  final int calories;
  final double protein;
  final double carbs;
  final double fats;
  final DateTime timestamp;
  final String servingSize;

  DietEntry({
    required this.foodName,
    required this.calories,
    required this.protein,
    required this.carbs,
    required this.fats,
    required this.timestamp,
    required this.servingSize,
  });
}

class DailyNutrition {
  final int totalCalories;
  final double totalProtein;
  final double totalCarbs;
  final double totalFats;
  final int proteinGoal;
  final int carbsGoal;
  final int fatsGoal;

  DailyNutrition({
    required this.totalCalories,
    required this.totalProtein,
    required this.totalCarbs,
    required this.totalFats,
    required this.proteinGoal,
    required this.carbsGoal,
    required this.fatsGoal,
  });
}

// Mock data providers
final mainMetricsProvider = Provider<MainMetrics>((ref) {
  return MainMetrics(
    remainingCalories: 650,
    consumedCalories: 1850,
    dailyCalorieGoal: 2500,
    proteinPercentage: 0.85, // 85% of daily protein goal
    carbsPercentage: 0.70, // 70% of daily carbs goal
    fatsPercentage: 0.60, // 60% of daily fats goal
    isOverCalorieGoal: false,
  );
});

final todayDietEntriesProvider = Provider<List<DietEntry>>((ref) {
  return [
    DietEntry(
      foodName: "Oatmeal with Berries",
      calories: 320,
      protein: 12.5,
      carbs: 45.2,
      fats: 8.1,
      timestamp: DateTime.now().subtract(const Duration(hours: 6)),
      servingSize: "1 bowl",
    ),
    DietEntry(
      foodName: "Grilled Chicken Salad",
      calories: 450,
      protein: 38.2,
      carbs: 18.5,
      fats: 22.3,
      timestamp: DateTime.now().subtract(const Duration(hours: 3)),
      servingSize: "1 plate",
    ),
    DietEntry(
      foodName: "Greek Yogurt",
      calories: 180,
      protein: 15.8,
      carbs: 12.1,
      fats: 6.5,
      timestamp: DateTime.now().subtract(const Duration(hours: 1)),
      servingSize: "1 cup",
    ),
    DietEntry(
      foodName: "Protein Shake",
      calories: 280,
      protein: 25.0,
      carbs: 8.3,
      fats: 3.2,
      timestamp: DateTime.now().subtract(const Duration(minutes: 30)),
      servingSize: "1 shake",
    ),
    DietEntry(
      foodName: "Almonds",
      calories: 160,
      protein: 6.1,
      carbs: 6.0,
      fats: 14.2,
      timestamp: DateTime.now().subtract(const Duration(minutes: 15)),
      servingSize: "1 oz",
    ),
    DietEntry(
      foodName: "Apple",
      calories: 95,
      protein: 0.5,
      carbs: 25.1,
      fats: 0.3,
      timestamp: DateTime.now().subtract(const Duration(minutes: 45)),
      servingSize: "1 medium",
    ),
    DietEntry(
      foodName: "Whole Wheat Toast",
      calories: 180,
      protein: 7.6,
      carbs: 30.2,
      fats: 4.8,
      timestamp: DateTime.now().subtract(const Duration(hours: 5)),
      servingSize: "2 slices",
    ),
    DietEntry(
      foodName: "Hard-boiled Eggs",
      calories: 155,
      protein: 12.6,
      carbs: 1.1,
      fats: 10.6,
      timestamp: DateTime.now().subtract(const Duration(hours: 4)),
      servingSize: "2 eggs",
    ),
  ];
});

final dailyNutritionProvider = Provider<DailyNutrition>((ref) {
  return DailyNutrition(
    totalCalories: 1850,
    totalProtein: 145.3,
    totalCarbs: 198.7,
    totalFats: 85.4,
    proteinGoal: 170, // grams
    carbsGoal: 284, // grams
    fatsGoal: 142, // grams
  );
});

// Quick stats for main dashboard
final quickStatsProvider = Provider<Map<String, dynamic>>((ref) {
  return {
    'stepsToday': 8432,
    'stepsGoal': 10000,
    'waterIntake': 6, // glasses
    'waterGoal': 8,
    'activeMinutes': 45,
    'activeGoal': 60,
    'weightToday': 72.5, // kg
    'weightGoal': 70.0, // kg
    'workoutsThisWeek': 3,
    'workoutGoal': 4,
  };
});