import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter/material.dart';

// Import shared models to avoid duplication
import '../../main/providers/mock_providers.dart' show DietEntry, DailyNutrition, mainMetricsProvider;

// Additional diet-specific models
class NutritionTarget {
  final String name;
  final double current;
  final double goal;
  final String unit;
  final Color color;

  NutritionTarget({
    required this.name,
    required this.current,
    required this.goal,
    required this.unit,
    required this.color,
  });

  double get percentage => goal > 0 ? current / goal : 0.0;
  bool get isOverGoal => current > goal;
  double get remaining => (goal - current).clamp(0, double.infinity);
}

class MealPlan {
  final String name;
  final int calories;
  final double protein;
  final double carbs;
  final double fats;
  final List<String> foods;
  final String time;

  MealPlan({
    required this.name,
    required this.calories,
    required this.protein,
    required this.carbs,
    required this.fats,
    required this.foods,
    required this.time,
  });
}

// Diet-specific providers
final nutritionTargetsProvider = Provider<List<NutritionTarget>>((ref) {
  final mainMetrics = ref.watch(mainMetricsProvider);

  return [
    NutritionTarget(
      name: 'Calories',
      current: mainMetrics.consumedCalories.toDouble(),
      goal: mainMetrics.dailyCalorieGoal.toDouble(),
      unit: 'kcal',
      color: const Color(0xFFFF9800), // Orange
    ),
    NutritionTarget(
      name: 'Protein',
      current: 145.3,
      goal: 170.0,
      unit: 'g',
      color: const Color(0xFF2196F3), // Blue
    ),
    NutritionTarget(
      name: 'Carbs',
      current: 198.7,
      goal: 284.0,
      unit: 'g',
      color: const Color(0xFF9C27B0), // Purple
    ),
    NutritionTarget(
      name: 'Fats',
      current: 85.4,
      goal: 142.0,
      unit: 'g',
      color: const Color(0xFFFFEB3B), // Yellow
    ),
  ];
});

final mealPlansProvider = Provider<List<MealPlan>>((ref) {
  return [
    MealPlan(
      name: 'Breakfast',
      calories: 420,
      protein: 18.5,
      carbs: 52.3,
      fats: 14.2,
      foods: ['Oatmeal', 'Berries', 'Greek Yogurt', 'Almonds'],
      time: '7:00 AM',
    ),
    MealPlan(
      name: 'Snack',
      calories: 180,
      protein: 6.1,
      carbs: 25.1,
      fats: 8.1,
      foods: ['Apple', 'Almonds'],
      time: '10:00 AM',
    ),
    MealPlan(
      name: 'Lunch',
      calories: 580,
      protein: 42.8,
      carbs: 48.5,
      fats: 25.3,
      foods: ['Grilled Chicken', 'Quinoa', 'Mixed Greens', 'Olive Oil'],
      time: '12:30 PM',
    ),
    MealPlan(
      name: 'Snack',
      calories: 160,
      protein: 15.8,
      carbs: 12.1,
      fats: 6.5,
      foods: ['Greek Yogurt', 'Honey'],
      time: '3:30 PM',
    ),
    MealPlan(
      name: 'Dinner',
      calories: 680,
      protein: 45.2,
      carbs: 58.3,
      fats: 28.7,
      foods: ['Salmon', 'Brown Rice', 'Broccoli', 'Avocado'],
      time: '6:30 PM',
    ),
  ];
});

final recentFoodsProvider = Provider<List<String>>((ref) {
  return [
    'Oatmeal with Berries',
    'Grilled Chicken Salad',
    'Greek Yogurt',
    'Protein Shake',
    'Almonds',
    'Apple',
    'Whole Wheat Toast',
    'Hard-boiled Eggs',
    'Banana',
    'Salmon',
    'Brown Rice',
    'Mixed Greens',
    'Avocado',
    'Quinoa',
    'Broccoli',
  ];
});

final waterIntakeProvider = Provider<Map<String, dynamic>>((ref) {
  return {
    'currentGlasses': 6,
    'goalGlasses': 8,
    'currentML': 1500, // 250ml per glass
    'goalML': 2000,
    'lastDrinkTime': DateTime.now().subtract(const Duration(minutes: 45)),
  };
});


// Fix the DailyNutrition class to include dailyCalorieGoal
class DailyNutritionExtended extends DailyNutrition {
  final int dailyCalorieGoal;

  DailyNutritionExtended({
    required super.totalCalories,
    required super.totalProtein,
    required super.totalCarbs,
    required super.totalFats,
    required super.proteinGoal,
    required super.carbsGoal,
    required super.fatsGoal,
    required this.dailyCalorieGoal,
  });
}