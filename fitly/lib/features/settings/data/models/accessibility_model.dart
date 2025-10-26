import 'package:flutter/material.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'accessibility_model.freezed.dart';

/// Font size options for accessibility
@freezed
class FontSizeOption with _$FontSizeOption {
  const factory FontSizeOption.small() = _SmallFontSize;
  const factory FontSizeOption.medium() = _MediumFontSize;
  const factory FontSizeOption.large() = _LargeFontSize;
  const factory FontSizeOption.extraLarge() = _ExtraLargeFontSize;
  const factory FontSizeOption.custom(double scale) = _CustomFontSize;
  
  const FontSizeOption._();
  
  double get scale {
    return when(
      small: () => 0.85,
      medium: () => 1.0,
      large: () => 1.15,
      extraLarge: () => 1.3,
      custom: (scale) => scale,
    );
  }
  
  String get displayName {
    return when(
      small: () => 'Small',
      medium: () => 'Medium',
      large: () => 'Large',
      extraLarge: () => 'Extra Large',
      custom: (scale) => 'Custom (${scale.toStringAsFixed(2)}x)',
    );
  }
}

/// Color blind mode options
@freezed
class ColorBlindMode with _$ColorBlindMode {
  const factory ColorBlindMode.none() = _NoneColorBlindMode;
  const factory ColorBlindMode.protanopia() = _ProtanopiaColorBlindMode;
  const factory ColorBlindMode.deuteranopia() = _DeuteranopiaColorBlindMode;
  const factory ColorBlindMode.tritanopia() = _TritanopiaColorBlindMode;
  const factory ColorBlindMode.achromatopsia() = _AchromatopsiaColorBlindMode;
  
  const ColorBlindMode._();
  
  String get displayName {
    return when(
      none: () => 'None',
      protanopia: () => 'Red-blind (Protanopia)',
      deuteranopia: () => 'Green-blind (Deuteranopia)',
      tritanopia: () => 'Blue-blind (Tritanopia)',
      achromatopsia: () => 'Complete Color Blindness',
    );
  }
  
  String get description {
    return when(
      none: () => 'Standard color vision',
      protanopia: () => 'Difficulty distinguishing red colors',
      deuteranopia: () => 'Difficulty distinguishing green colors',
      tritanopia: () => 'Difficulty distinguishing blue colors',
      achromatopsia: () => 'Complete inability to see colors',
    );
  }
}

/// Screen reader settings
@freezed
class ScreenReaderSettings with _$ScreenReaderSettings {
  const factory ScreenReaderSettings({
    @Default(false) bool enabled,
    @Default(true) bool announceButtonActions,
    @Default(true) bool announceStateChanges,
    @Default(true) bool announceErrors,
    @Default(1.0) double speechRate,
    @Default(1.0) double speechPitch,
  }) = _ScreenReaderSettings;
}

/// Voice control settings
@freezed
class VoiceControlSettings with _$VoiceControlSettings {
  const factory VoiceControlSettings({
    @Default(false) bool enabled,
    @Default(true) bool wakeWordDetection,
    @Default('Hey Fitness') String wakeWord,
    @Default(true) bool voiceFeedback,
    @Default(true) bool confirmActions,
  }) = _VoiceControlSettings;
}

/// Haptic feedback settings
@freezed
class HapticFeedbackSettings with _$HapticFeedbackSettings {
  const factory HapticFeedbackSettings({
    @Default(true) bool enabled,
    @Default(true) bool lightHaptics,
    @Default(true) bool mediumHaptics,
    @Default(true) bool heavyHaptics,
    @Default(true) bool selectionHaptics,
    @Default(true) bool notificationHaptics,
    @Default(1.0) double intensity,
  }) = _HapticFeedbackSettings;
}

/// High contrast mode settings
@freezed
class HighContrastSettings with _$HighContrastSettings {
  const factory HighContrastSettings({
    @Default(false) bool enabled,
    @Default(false) bool reduceTransparency,
    @Default(false) bool increaseContrast,
    @Default(false) bool reduceMotion,
  }) = _HighContrastSettings;
}

/// Layout settings for accessibility
@freezed
class LayoutAccessibilitySettings with _$LayoutAccessibilitySettings {
  const factory LayoutAccessibilitySettings({
    @Default(false) bool reduceMotion,
    @Default(false) bool largerTouchTargets,
    @Default(false) bool showButtonLabels,
    @Default(1.0) double spacingMultiplier,
    @Default(false) bool simplifiedUI,
  }) = _LayoutAccessibilitySettings;
}

/// Comprehensive accessibility settings
@freezed
class AccessibilitySettings with _$AccessibilitySettings {
  const AccessibilitySettings._();

  const factory AccessibilitySettings({
    required FontSizeOption fontSize,
    required ColorBlindMode colorBlindMode,
    required ScreenReaderSettings screenReader,
    required VoiceControlSettings voiceControl,
    required HapticFeedbackSettings hapticFeedback,
    required HighContrastSettings highContrast,
    required LayoutAccessibilitySettings layout,
  }) = _AccessibilitySettings;

  /// Create default accessibility settings
  factory AccessibilitySettings.defaultSettings() => const AccessibilitySettings(
    fontSize: FontSizeOption.medium(),
    colorBlindMode: ColorBlindMode.none(),
    screenReader: ScreenReaderSettings(),
    voiceControl: VoiceControlSettings(),
    hapticFeedback: HapticFeedbackSettings(),
    highContrast: HighContrastSettings(),
    layout: LayoutAccessibilitySettings(),
  );
}

/// Accessibility preference categories
enum AccessibilityCategory {
  vision,
  hearing,
  motor,
  cognitive,
  general,
}

/// Accessibility feature
@freezed
class AccessibilityFeature with _$AccessibilityFeature {
  const factory AccessibilityFeature({
    required String id,
    required String name,
    required String description,
    required AccessibilityCategory category,
    @Default(false) bool enabled,
    @Default('') String iconPath,
  }) = _AccessibilityFeature;
}

/// Quick accessibility actions
@freezed
class QuickAccessibilityAction with _$QuickAccessibilityAction {
  const factory QuickAccessibilityAction({
    required String id,
    required String name,
    required IconData icon,
    required VoidCallback onTap,
    @Default(false) bool isEnabled,
  }) = _QuickAccessibilityAction;
}

/// Color blind color mappings for different types
class ColorBlindMappings {
  static const Map<String, Color> protanopiaMapping = {
    'primary': Colors.blue,
    'secondary': Colors.orange,
    'accent': Colors.green,
    'error': Colors.purple,
    'warning': Colors.brown,
    'success': Colors.teal,
  };
  
  static const Map<String, Color> deuteranopiaMapping = {
    'primary': Colors.blue,
    'secondary': Colors.purple,
    'accent': Colors.orange,
    'error': Colors.pink,
    'warning': Colors.brown,
    'success': Colors.teal,
  };
  
  static const Map<String, Color> tritanopiaMapping = {
    'primary': Colors.red,
    'secondary': Colors.orange,
    'accent': Colors.yellow,
    'error': Colors.purple,
    'warning': Colors.amber,
    'success': Colors.green,
  };
  
  static Map<String, Color> achromatopsiaMapping = {
    'primary': Colors.black,
    'secondary': Colors.grey,
    'accent': Colors.white,
    'error': Colors.grey.shade700,
    'warning': Colors.grey,
    'success': Colors.grey.shade300,
  };
}
