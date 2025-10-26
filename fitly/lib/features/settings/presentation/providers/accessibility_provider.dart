import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../data/models/accessibility_model.dart';

/// Provider for accessibility settings
final accessibilitySettingsProvider = StateProvider<AccessibilitySettings>((ref) {
  return AccessibilitySettings.defaultSettings();
});

/// Provider for font size
final fontSizeProvider = Provider<FontSizeOption>((ref) {
  return ref.watch(accessibilitySettingsProvider).fontSize;
});

/// Provider for color blind mode
final colorBlindModeProvider = Provider<ColorBlindMode>((ref) {
  return ref.watch(accessibilitySettingsProvider).colorBlindMode;
});

/// Provider for screen reader settings
final screenReaderSettingsProvider = Provider<ScreenReaderSettings>((ref) {
  return ref.watch(accessibilitySettingsProvider).screenReader;
});

/// Provider for voice control settings
final voiceControlSettingsProvider = Provider<VoiceControlSettings>((ref) {
  return ref.watch(accessibilitySettingsProvider).voiceControl;
});

/// Provider for haptic feedback settings
final hapticFeedbackSettingsProvider = Provider<HapticFeedbackSettings>((ref) {
  return ref.watch(accessibilitySettingsProvider).hapticFeedback;
});

/// Provider for high contrast settings
final highContrastSettingsProvider = Provider<HighContrastSettings>((ref) {
  return ref.watch(accessibilitySettingsProvider).highContrast;
});

/// Provider for layout accessibility settings
final layoutAccessibilitySettingsProvider = Provider<LayoutAccessibilitySettings>((ref) {
  return ref.watch(accessibilitySettingsProvider).layout;
});

/// Provider for accessibility features list
final accessibilityFeaturesProvider = Provider<List<AccessibilityFeature>>((ref) {
  return [
    AccessibilityFeature(
      id: 'text_scaling',
      name: 'Text Scaling',
      description: 'Increase text size for better readability',
      category: AccessibilityCategory.vision,
      enabled: true,
    ),
    AccessibilityFeature(
      id: 'high_contrast',
      name: 'High Contrast',
      description: 'Increase contrast for better visibility',
      category: AccessibilityCategory.vision,
      enabled: false,
    ),
    AccessibilityFeature(
      id: 'color_blind_support',
      name: 'Color Blind Support',
      description: 'Color-blind friendly color schemes',
      category: AccessibilityCategory.vision,
      enabled: false,
    ),
    AccessibilityFeature(
      id: 'screen_reader',
      name: 'Screen Reader',
      description: 'Voice assistance for visual content',
      category: AccessibilityCategory.vision,
      enabled: false,
    ),
    AccessibilityFeature(
      id: 'voice_control',
      name: 'Voice Control',
      description: 'Control app with voice commands',
      category: AccessibilityCategory.motor,
      enabled: false,
    ),
    AccessibilityFeature(
      id: 'haptic_feedback',
      name: 'Haptic Feedback',
      description: 'Vibration feedback for interactions',
      category: AccessibilityCategory.motor,
      enabled: true,
    ),
    AccessibilityFeature(
      id: 'reduced_motion',
      name: 'Reduced Motion',
      description: 'Minimize animations and transitions',
      category: AccessibilityCategory.motor,
      enabled: false,
    ),
    AccessibilityFeature(
      id: 'larger_targets',
      name: 'Larger Touch Targets',
      description: 'Increase touch target sizes',
      category: AccessibilityCategory.motor,
      enabled: false,
    ),
    AccessibilityFeature(
      id: 'simplified_ui',
      name: 'Simplified UI',
      description: 'Streamlined interface for easier use',
      category: AccessibilityCategory.cognitive,
      enabled: false,
    ),
  ];
});

/// Accessibility settings notifier
class AccessibilityNotifier extends StateNotifier<AccessibilitySettings> {
  final Ref _ref;

  AccessibilityNotifier(this._ref) : super(AccessibilitySettings.defaultSettings());

  /// Update font size
  void updateFontSize(FontSizeOption fontSize) {
    state = state.copyWith(fontSize: fontSize);
  }

  /// Update color blind mode
  void updateColorBlindMode(ColorBlindMode colorBlindMode) {
    state = state.copyWith(colorBlindMode: colorBlindMode);
  }

  /// Update screen reader settings
  void updateScreenReaderSettings(ScreenReaderSettings screenReader) {
    state = state.copyWith(screenReader: screenReader);
  }

  /// Update voice control settings
  void updateVoiceControlSettings(VoiceControlSettings voiceControl) {
    state = state.copyWith(voiceControl: voiceControl);
  }

  /// Update haptic feedback settings
  void updateHapticFeedbackSettings(HapticFeedbackSettings hapticFeedback) {
    state = state.copyWith(hapticFeedback: hapticFeedback);
  }

  /// Update high contrast settings
  void updateHighContrastSettings(HighContrastSettings highContrast) {
    state = state.copyWith(highContrast: highContrast);
  }

  /// Update layout accessibility settings
  void updateLayoutAccessibilitySettings(LayoutAccessibilitySettings layout) {
    state = state.copyWith(layout: layout);
  }

  /// Update complete accessibility settings
  void updateAccessibilitySettings(AccessibilitySettings settings) {
    state = settings;
  }

  /// Reset to default settings
  void resetToDefaults() {
    state = AccessibilitySettings.defaultSettings();
  }

  /// Enable/disable accessibility feature
  void toggleFeature(String featureId, bool enabled) {
    final features = [..._ref.read(accessibilityFeaturesProvider)];
    final updatedFeatures = features.map((feature) {
      if (feature.id == featureId) {
        return feature.copyWith(enabled: enabled);
      }
      return feature;
    }).toList();
    
    // Note: This would typically update a separate features store
    // For now, we'll update the main settings based on feature changes
    _updateSettingsFromFeatures(updatedFeatures);
  }

  void _updateSettingsFromFeatures(List<AccessibilityFeature> features) {
    final currentSettings = state;
    
    // Find specific features and update corresponding settings
    final highContrastFeature = features.firstWhere(
      (f) => f.id == 'high_contrast',
      orElse: () => const AccessibilityFeature(id: '', name: '', description: '', category: AccessibilityCategory.vision),
    );

    final reducedMotionFeature = features.firstWhere(
      (f) => f.id == 'reduced_motion',
      orElse: () => const AccessibilityFeature(id: '', name: '', description: '', category: AccessibilityCategory.motor),
    );

    final largerTargetsFeature = features.firstWhere(
      (f) => f.id == 'larger_targets',
      orElse: () => const AccessibilityFeature(id: '', name: '', description: '', category: AccessibilityCategory.motor),
    );

    final simplifiedUIFeature = features.firstWhere(
      (f) => f.id == 'simplified_ui',
      orElse: () => const AccessibilityFeature(id: '', name: '', description: '', category: AccessibilityCategory.cognitive),
    );

    state = currentSettings.copyWith(
      highContrast: currentSettings.highContrast.copyWith(
        enabled: highContrastFeature.enabled,
      ),
      layout: currentSettings.layout.copyWith(
        reduceMotion: reducedMotionFeature.enabled,
        largerTouchTargets: largerTargetsFeature.enabled,
        simplifiedUI: simplifiedUIFeature.enabled,
      ),
    );
  }
}

/// Provider for accessibility notifier
final accessibilityNotifierProvider = StateNotifierProvider<AccessibilityNotifier, AccessibilitySettings>((ref) {
  return AccessibilityNotifier(ref);
});

/// Provider for text scaling factor
final textScaleFactorProvider = Provider<double>((ref) {
  return ref.watch(fontSizeProvider).scale;
});

/// Provider for color blind mode color mapping
final colorBlindColorMappingProvider = Provider<Map<String, Color>>((ref) {
  final colorBlindMode = ref.watch(colorBlindModeProvider);
  
  return colorBlindMode.when(
    protanopia: () => ColorBlindMappings.protanopiaMapping,
    deuteranopia: () => ColorBlindMappings.deuteranopiaMapping,
    tritanopia: () => ColorBlindMappings.tritanopiaMapping,
    achromatopsia: () => ColorBlindMappings.achromatopsiaMapping,
    none: () => <String, Color>{}, // Return empty map for normal color vision
  );
});

/// Provider for quick accessibility actions
final quickAccessibilityActionsProvider = Provider<List<QuickAccessibilityAction>>((ref) {
  return [
    QuickAccessibilityAction(
      id: 'increase_font',
      name: 'Increase Font Size',
      icon: Icons.zoom_in,
      onTap: () {
        // Handle font size increase
        final notifier = ref.read(accessibilityNotifierProvider.notifier);
        final currentSize = ref.read(fontSizeProvider);
        final newScale = (currentSize.scale + 0.1).clamp(0.5, 2.0);
        notifier.updateFontSize(FontSizeOption.custom(newScale));
      },
      isEnabled: true,
    ),
    QuickAccessibilityAction(
      id: 'decrease_font',
      name: 'Decrease Font Size',
      icon: Icons.zoom_out,
      onTap: () {
        // Handle font size decrease
        final notifier = ref.read(accessibilityNotifierProvider.notifier);
        final currentSize = ref.read(fontSizeProvider);
        final newScale = (currentSize.scale - 0.1).clamp(0.5, 2.0);
        notifier.updateFontSize(FontSizeOption.custom(newScale));
      },
      isEnabled: true,
    ),
    QuickAccessibilityAction(
      id: 'toggle_high_contrast',
      name: 'Toggle High Contrast',
      icon: Icons.contrast,
      onTap: () {
        // Handle high contrast toggle
        final notifier = ref.read(accessibilityNotifierProvider.notifier);
        final currentHighContrast = ref.read(highContrastSettingsProvider);
        notifier.updateHighContrastSettings(
          currentHighContrast.copyWith(enabled: !currentHighContrast.enabled),
        );
      },
      isEnabled: true,
    ),
    QuickAccessibilityAction(
      id: 'toggle_screen_reader',
      name: 'Toggle Screen Reader',
      icon: Icons.record_voice_over,
      onTap: () {
        // Handle screen reader toggle
        final notifier = ref.read(accessibilityNotifierProvider.notifier);
        final currentScreenReader = ref.read(screenReaderSettingsProvider);
        notifier.updateScreenReaderSettings(
          currentScreenReader.copyWith(enabled: !currentScreenReader.enabled),
        );
      },
      isEnabled: true,
    ),
  ];
});
