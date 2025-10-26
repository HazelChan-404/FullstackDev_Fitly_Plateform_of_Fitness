import 'package:flutter/material.dart';

class AppColors {
  // Primary brand colors
  static const MaterialColor primary = Colors.blue;
  static const MaterialColor secondary = Colors.orange;

  // Semantic colors
  static const Color success = Colors.green;
  static const Color warning = Colors.amber;
  static const Color error = Colors.red;

  // Neutral colors
  static const Color background = Color(0xFFF5F5F5);
  static const Color surface = Colors.white;
  static const Color onPrimary = Colors.white;
  static const Color onSecondary = Colors.white;
  static const Color onSurface = Color(0xFF1F1F1F);

  // Fitness-specific colors
  static const Color calorieGreen = Color(0xFF4CAF50);
  static const Color calorieOrange = Color(0xFFFF9800);
  static const Color calorieRed = Color(0xFFF44336);
  static const Color proteinBlue = Color(0xFF2196F3);
  static const Color carbsPurple = Color(0xFF9C27B0);
  static const Color fatsYellow = Color(0xFFFFEB3B);

  // Workout colors
  static const Color workoutPrimary = Color(0xFF4CAF50);
  static const Color workoutSecondary = Color(0xFF2196F3);
  static const Color restColor = Color(0xFF9E9E9E);

  // Diet colors
  static const Color dietPrimary = Color(0xFFFF9800);
  static const Color dietSecondary = Color(0xFF4CAF50);
}

class AppColorScheme {
  static ColorScheme light() {
    return ColorScheme.fromSeed(
      seedColor: AppColors.primary,
      brightness: Brightness.light,
      primary: AppColors.primary,
      secondary: AppColors.secondary,
      surface: AppColors.surface,
      error: AppColors.error,
      onPrimary: AppColors.onPrimary,
      onSecondary: AppColors.onSecondary,
      onSurface: AppColors.onSurface,
      onError: Colors.white,
    );
  }

  static ColorScheme dark() {
    return ColorScheme.fromSeed(
      seedColor: AppColors.primary,
      brightness: Brightness.dark,
      primary: AppColors.primary.shade300,
      secondary: AppColors.secondary.shade300,
      surface: const Color(0xFF1E1E1E),
      error: AppColors.error,
      onPrimary: Colors.black,
      onSecondary: Colors.black,
      onSurface: Colors.white,
      onError: Colors.white,
    );
  }
}