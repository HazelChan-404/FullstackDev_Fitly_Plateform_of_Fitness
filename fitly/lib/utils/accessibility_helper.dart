import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart';

/// Accessibility Helper
///
/// Provides utilities for improving app accessibility
/// Includes semantic labels, screen reader support, and accessibility optimizations
class AccessibilityHelper {
  /// Check if accessibility is enabled
  static bool get isAccessibilityEnabled {
    return WidgetsBinding.instance.window.accessibilityFeatures.accessibleNavigation;
  }

  /// Get semantic label for workout
  static String getWorkoutSemanticLabel({
    required String workoutName,
    required Duration? duration,
    required int exerciseCount,
    required bool isCompleted,
  }) {
    final parts = <String>[
      workoutName,
      '$exerciseCount ${exerciseCount == 1 ? 'exercise' : 'exercises'}',
    ];

    if (duration != null) {
      final hours = duration.inHours;
      final minutes = duration.inMinutes.remainder(60);
      if (hours > 0) {
        parts.add('${hours}h ${minutes}min');
      } else {
        parts.add('${minutes}min');
      }
    }

    if (isCompleted) {
      parts.add('completed');
    } else {
      parts.add('in progress');
    }

    return parts.join(', ');
  }

  /// Get semantic label for exercise
  static String getExerciseSemanticLabel({
    required String exerciseName,
    required String category,
    required String? equipment,
    required String? difficulty,
  }) {
    final parts = <String>[
      exerciseName,
      category,
    ];

    if (equipment != null && equipment.isNotEmpty) {
      parts.add('using $equipment');
    }

    if (difficulty != null && difficulty.isNotEmpty) {
      parts.add('difficulty: $difficulty');
    }

    return parts.join(', ');
  }

  /// Get semantic label for workout set
  static String getWorkoutSetSemanticLabel({
    required int reps,
    required double weight,
    required bool isCompleted,
    int? setNumber,
  }) {
    final parts = <String>[];

    if (setNumber != null) {
      parts.add('Set $setNumber');
    }

    parts.add('$reps ${reps == 1 ? 'rep' : 'reps'}');
    parts.add('${weight.toStringAsFixed(1)} kg');

    if (isCompleted) {
      parts.add('completed');
    } else {
      parts.add('not completed');
    }

    return parts.join(', ');
  }

  /// Get semantic label for button
  static String getButtonSemanticLabel({
    required String label,
    required String action,
    String? additionalInfo,
  }) {
    final parts = <String>[
      'Button: $label',
      action,
    ];

    if (additionalInfo != null && additionalInfo.isNotEmpty) {
      parts.add(additionalInfo);
    }

    return parts.join('. ');
  }

  /// Get semantic label for form field
  static String getFormFieldSemanticLabel({
    required String label,
    required String? value,
    required String? error,
    required bool isRequired,
    String? hint,
  }) {
    final parts = <String>[];

    parts.add(label);

    if (value != null && value.isNotEmpty) {
      parts.add('Current value: $value');
    }

    if (isRequired) {
      parts.add('Required field');
    }

    if (hint != null && hint.isNotEmpty) {
      parts.add('Hint: $hint');
    }

    if (error != null && error.isNotEmpty) {
      parts.add('Error: $error');
    }

    return parts.join('. ');
  }

  /// Get semantic label for timer
  static String getTimerSemanticLabel({
    required Duration duration,
    required TimerState state,
    String? description,
  }) {
    final parts = <String>[];

    final minutes = duration.inMinutes.remainder(60);
    final seconds = duration.inSeconds.remainder(60);

    parts.add('${minutes.toString().padLeft(2, '0')}:${seconds.toString().padLeft(2, '0')}');

    switch (state) {
      case TimerState.running:
        parts.add('timer running');
        break;
      case TimerState.paused:
        parts.add('timer paused');
        break;
      case TimerState.completed:
        parts.add('timer completed');
        break;
      case TimerState.stopped:
        parts.add('timer stopped');
        break;
    }

    if (description != null && description.isNotEmpty) {
      parts.add(description);
    }

    return parts.join('. ');
  }

  /// Get semantic label for list item
  static String getListItemSemanticLabel({
    required String title,
    required int index,
    required int totalItems,
    String? subtitle,
    String? trailingInfo,
  }) {
    final parts = <String>[];

    parts.add('Item ${index + 1} of $totalItems');
    parts.add(title);

    if (subtitle != null && subtitle.isNotEmpty) {
      parts.add(subtitle);
    }

    if (trailingInfo != null && trailingInfo.isNotEmpty) {
      parts.add(trailingInfo);
    }

    return parts.join(', ');
  }

  /// Create accessible button with proper semantic label
  static Widget createAccessibleButton({
    required VoidCallback onPressed,
    required Widget child,
    required String semanticLabel,
    String? hint,
    bool enabled = true,
  }) {
    return Semantics(
      button: true,
      enabled: enabled,
      label: semanticLabel,
      hint: hint,
      excludeSemantics: true,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: enabled ? onPressed : null,
          child: child,
        ),
      ),
    );
  }

  /// Create accessible icon button
  static Widget createAccessibleIconButton({
    required VoidCallback onPressed,
    required IconData icon,
    required String semanticLabel,
    String? hint,
    bool enabled = true,
  }) {
    return Semantics(
      button: true,
      enabled: enabled,
      label: semanticLabel,
      hint: hint,
      excludeSemantics: true,
      child: Material(
        color: Colors.transparent,
        child: IconButton(
          onPressed: enabled ? onPressed : null,
          icon: Icon(icon),
          iconSize: 24,
        ),
      ),
    );
  }

  /// Create accessible text field
  static Widget createAccessibleTextField({
    required TextEditingController controller,
    required String label,
    String? hint,
    String? error,
    bool enabled = true,
    bool obscureText = false,
    TextInputType? keyboardType,
    ValueChanged<String>? onChanged,
    VoidCallback? onSubmitted,
  }) {
    return Semantics(
      textField: true,
      enabled: enabled,
      label: getFormFieldSemanticLabel(
        label: label,
        value: controller.text,
        error: error,
        isRequired: true,
        hint: hint,
      ),
      excludeSemantics: true,
      child: TextField(
        controller: controller,
        decoration: InputDecoration(
          labelText: label,
          hintText: hint,
          errorText: error,
          border: const OutlineInputBorder(),
        ),
        enabled: enabled,
        obscureText: obscureText,
        keyboardType: keyboardType,
        onChanged: onChanged,
        onSubmitted: (_) => onSubmitted?.call(),
      ),
    );
  }

  /// Create accessible list item
  static Widget createAccessibleListItem({
    required Widget child,
    required String semanticLabel,
    required int index,
    required int totalItems,
    VoidCallback? onTap,
    bool selected = false,
  }) {
    return Semantics(
      selected: selected,
      button: onTap != null,
      label: semanticLabel,
      excludeSemantics: true,
      child: InkWell(
        onTap: onTap,
        child: child,
      ),
    );
  }

  /// Create accessible card
  static Widget createAccessibleCard({
    required Widget child,
    required String semanticLabel,
    VoidCallback? onTap,
  }) {
    return Semantics(
      button: onTap != null,
      label: semanticLabel,
      excludeSemantics: true,
      child: Card(
        child: InkWell(
          onTap: onTap,
          child: child,
        ),
      ),
    );
  }

  /// Add accessibility announcement for screen readers
  static void announceForAccessibility(BuildContext context, String message) {
    // Use the default announce for accessibility
    SemanticsService.announce(message, TextDirection.ltr);
  }

  /// Create accessible slider
  static Widget createAccessibleSlider({
    required double value,
    required ValueChanged<double> onChanged,
    required String semanticLabel,
    double min = 0.0,
    double max = 1.0,
    int? divisions,
  }) {
    return Semantics(
      slider: true,
      value: value,
      minimum: min,
      maximum: max,
      label: semanticLabel,
      excludeSemantics: true,
      child: Slider(
        value: value,
        onChanged: onChanged,
        min: min,
        max: max,
        divisions: divisions,
      ),
    );
  }

  /// Create accessible switch
  static Widget createAccessibleSwitch({
    required bool value,
    required ValueChanged<bool> onChanged,
    required String semanticLabel,
    bool enabled = true,
  }) {
    return Semantics(
      toggled: true,
      checked: value,
      enabled: enabled,
      label: semanticLabel,
      excludeSemantics: true,
      child: Switch(
        value: value,
        onChanged: enabled ? onChanged : null,
      ),
    );
  }

  /// Create accessible checkbox
  static Widget createAccessibleCheckbox({
    required bool value,
    required ValueChanged<bool> onChanged,
    required String semanticLabel,
    bool enabled = true,
  }) {
    return Semantics(
      checkbox: true,
      checked: value,
      enabled: enabled,
      label: semanticLabel,
      excludeSemantics: true,
      child: Checkbox(
        value: value,
        onChanged: enabled ? onChanged : null,
      ),
    );
  }

  /// Create accessible progress indicator
  static Widget createAccessibleProgressIndicator({
    required double value,
    required String semanticLabel,
  }) {
    return Semantics(
      value: value,
      label: semanticLabel,
      excludeSemantics: true,
      child: LinearProgressIndicator(value: value),
    );
  }

  /// Create accessible circular progress indicator
  static Widget createAccessibleCircularProgressIndicator({
    required String semanticLabel,
  }) {
    return Semantics(
      label: semanticLabel,
      excludeSemantics: true,
      child: const CircularProgressIndicator(),
    );
  }

  /// Get color contrast ratio for accessibility
  static double getContrastRatio(Color foreground, Color background) {
    // Calculate relative luminance
    final foregroundLuminance = _calculateRelativeLuminance(foreground);
    final backgroundLuminance = _calculateRelativeLuminance(background);

    // Calculate contrast ratio
    final lighter = foregroundLuminance > backgroundLuminance
        ? foregroundLuminance
        : backgroundLuminance;
    final darker = foregroundLuminance > backgroundLuminance
        ? backgroundLuminance
        : foregroundLuminance;

    return (lighter + 0.05) / (darker + 0.05);
  }

  /// Check if color contrast meets WCAG standards
  static bool meetsWCAGStandards(Color foreground, Color background) {
    final contrastRatio = getContrastRatio(foreground, background);
    return contrastRatio >= 4.5; // WCAG AA standard
  }

  /// Calculate relative luminance of a color
  static double _calculateRelativeLuminance(Color color) {
    final r = _adjustColorComponent(color.red / 255.0);
    final g = _adjustColorComponent(color.green / 255.0);
    final b = _adjustColorComponent(color.blue / 255.0);

    return 0.2126 * r + 0.7152 * g + 0.0722 * b;
  }

  /// Adjust color component for luminance calculation
  static double _adjustColorComponent(double component) {
    return component <= 0.03928
        ? component / 12.92
        : pow((component + 0.055) / 1.055, 2.4);
  }
}

/// Timer state for accessibility labels
enum TimerState {
  running,
  paused,
  completed,
  stopped,
}