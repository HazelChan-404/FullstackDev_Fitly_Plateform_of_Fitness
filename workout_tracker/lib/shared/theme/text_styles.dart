import 'package:flutter/material.dart';

class AppTextStyles {
  // Headlines
  static TextStyle h1(BuildContext context) {
    return Theme.of(context).textTheme.displayLarge?.copyWith(
          fontSize: 32,
          fontWeight: FontWeight.bold,
          height: 1.2,
        ) ??
        const TextStyle(
          fontSize: 32,
          fontWeight: FontWeight.bold,
          height: 1.2,
        );
  }

  static TextStyle h2(BuildContext context) {
    return Theme.of(context).textTheme.displayMedium?.copyWith(
          fontSize: 28,
          fontWeight: FontWeight.bold,
          height: 1.3,
        ) ??
        const TextStyle(
          fontSize: 28,
          fontWeight: FontWeight.bold,
          height: 1.3,
        );
  }

  static TextStyle h3(BuildContext context) {
    return Theme.of(context).textTheme.headlineSmall?.copyWith(
          fontSize: 24,
          fontWeight: FontWeight.w600,
          height: 1.3,
        ) ??
        const TextStyle(
          fontSize: 24,
          fontWeight: FontWeight.w600,
          height: 1.3,
        );
  }

  // Body text
  static TextStyle bodyLarge(BuildContext context) {
    return Theme.of(context).textTheme.bodyLarge?.copyWith(
          fontSize: 16,
          fontWeight: FontWeight.normal,
          height: 1.5,
        ) ??
        const TextStyle(
          fontSize: 16,
          fontWeight: FontWeight.normal,
          height: 1.5,
        );
  }

  static TextStyle bodyMedium(BuildContext context) {
    return Theme.of(context).textTheme.bodyMedium?.copyWith(
          fontSize: 14,
          fontWeight: FontWeight.normal,
          height: 1.4,
        ) ??
        const TextStyle(
          fontSize: 14,
          fontWeight: FontWeight.normal,
          height: 1.4,
        );
  }

  static TextStyle bodySmall(BuildContext context) {
    return Theme.of(context).textTheme.bodySmall?.copyWith(
          fontSize: 12,
          fontWeight: FontWeight.normal,
          height: 1.4,
        ) ??
        const TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.normal,
          height: 1.4,
        );
  }

  // UI elements
  static TextStyle caption(BuildContext context) {
    return Theme.of(context).textTheme.labelSmall?.copyWith(
          fontSize: 11,
          fontWeight: FontWeight.normal,
          height: 1.3,
        ) ??
        const TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.normal,
          height: 1.3,
        );
  }

  static TextStyle button(BuildContext context) {
    return Theme.of(context).textTheme.labelLarge?.copyWith(
          fontSize: 14,
          fontWeight: FontWeight.w600,
          height: 1.2,
        ) ??
        const TextStyle(
          fontSize: 14,
          fontWeight: FontWeight.w600,
          height: 1.2,
        );
  }

  // Fitness-specific styles
  static TextStyle metricValue(BuildContext context) {
    return TextStyle(
      fontSize: 36,
      fontWeight: FontWeight.bold,
      height: 1.1,
      color: Theme.of(context).colorScheme.primary,
    );
  }

  static TextStyle metricLabel(BuildContext context) {
    return TextStyle(
      fontSize: 14,
      fontWeight: FontWeight.w500,
      height: 1.3,
      color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.7),
    );
  }

  static TextStyle progressPercentage(BuildContext context) {
    return TextStyle(
      fontSize: 16,
      fontWeight: FontWeight.w600,
      height: 1.2,
      color: Theme.of(context).colorScheme.primary,
    );
  }

  static TextStyle tabLabel(BuildContext context) {
    return TextStyle(
      fontSize: 12,
      fontWeight: FontWeight.w500,
      height: 1.2,
    );
  }

  static TextStyle workoutExercise(BuildContext context) {
    return TextStyle(
      fontSize: 16,
      fontWeight: FontWeight.w600,
      height: 1.3,
      color: Theme.of(context).colorScheme.onSurface,
    );
  }

  static TextStyle workoutSet(BuildContext context) {
    return TextStyle(
      fontSize: 14,
      fontWeight: FontWeight.normal,
      height: 1.4,
      color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.8),
    );
  }
}