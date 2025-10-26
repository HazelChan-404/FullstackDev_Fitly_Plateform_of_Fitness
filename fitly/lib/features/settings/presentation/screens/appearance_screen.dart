import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../widgets/shared/settings_card.dart';
import '../providers/accessibility_provider.dart';
import '../../data/models/accessibility_model.dart';

/// Appearance & Accessibility screen
class AppearanceScreen extends ConsumerStatefulWidget {
  const AppearanceScreen({super.key});

  @override
  ConsumerState<AppearanceScreen> createState() => _AppearanceScreenState();
}

class _AppearanceScreenState extends ConsumerState<AppearanceScreen> {
  @override
  Widget build(BuildContext context) {
    final accessibilitySettings = ref.watch(accessibilitySettingsProvider);
    final quickActions = ref.watch(quickAccessibilityActionsProvider);
    
    return Scaffold(
      appBar: AppBar(
        title: const Text('Appearance & Accessibility'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: () {
              ref.read(accessibilityNotifierProvider.notifier).resetToDefaults();
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Settings reset to defaults')),
              );
            },
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Quick Actions
            _buildQuickActionsSection(context, ref, quickActions),
            
            const SizedBox(height: 16),
            
            // Text Settings
            _buildTextSettingsSection(context, ref, accessibilitySettings),
            
            const SizedBox(height: 16),
            
            // Vision Settings
            _buildVisionSettingsSection(context, ref, accessibilitySettings),
            
            const SizedBox(height: 16),
            
            // Hearing Settings
            _buildHearingSettingsSection(context, ref, accessibilitySettings),
            
            const SizedBox(height: 16),
            
            // Motor Settings
            _buildMotorSettingsSection(context, ref, accessibilitySettings),
            
            const SizedBox(height: 16),
            
            // Cognitive Settings
            _buildCognitiveSettingsSection(context, ref, accessibilitySettings),
            
            const SizedBox(height: 16),
            
            // Advanced Settings
            _buildAdvancedSettingsSection(context, ref, accessibilitySettings),
          ],
        ),
      ),
    );
  }

  Widget _buildQuickActionsSection(BuildContext context, WidgetRef ref, List<QuickAccessibilityAction> actions) {
    return SettingsCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Quick Actions',
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            children: actions.map((action) => ActionChip(
              avatar: Icon(action.icon, size: 20),
              label: Text(action.name),
              onPressed: action.onTap,
            )).toList(),
          ),
        ],
      ),
    );
  }

  Widget _buildTextSettingsSection(BuildContext context, WidgetRef ref, AccessibilitySettings settings) {
    return SettingsCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Text Settings',
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: 16),
          
          // Font Size
          ListTile(
            leading: const Icon(Icons.text_fields),
            title: const Text('Font Size'),
            subtitle: Text(settings.fontSize.displayName),
            trailing: DropdownButton<FontSizeOption>(
              value: settings.fontSize,
              items: const [
                DropdownMenuItem(value: FontSizeOption.small(), child: Text('Small')),
                DropdownMenuItem(value: FontSizeOption.medium(), child: Text('Medium')),
                DropdownMenuItem(value: FontSizeOption.large(), child: Text('Large')),
                DropdownMenuItem(value: FontSizeOption.extraLarge(), child: Text('Extra Large')),
              ],
              onChanged: (value) {
                if (value != null) {
                  ref.read(accessibilityNotifierProvider.notifier).updateFontSize(value);
                }
              },
            ),
          ),
          
          const Divider(),
          
          // Custom Font Size Slider
          if (settings.fontSize is FontSizeOption && 
              (settings.fontSize as FontSizeOption).scale > 1.3) ...[
            ListTile(
              leading: const Icon(Icons.tune),
              title: const Text('Custom Size'),
              subtitle: Text('${((settings.fontSize as FontSizeOption).scale * 100).toInt()}%'),
              trailing: SizedBox(
                width: 200,
                child: Slider(
                  value: (settings.fontSize as FontSizeOption).scale,
                  min: 0.5,
                  max: 2.0,
                  divisions: 15,
                  onChanged: (value) {
                    ref.read(accessibilityNotifierProvider.notifier)
                        .updateFontSize(FontSizeOption.custom(value));
                  },
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildVisionSettingsSection(BuildContext context, WidgetRef ref, AccessibilitySettings settings) {
    return SettingsCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Vision Settings',
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: 16),
          
          // Color Blind Mode
          ListTile(
            leading: const Icon(Icons.visibility),
            title: const Text('Color Blind Support'),
            subtitle: Text(settings.colorBlindMode.description),
            trailing: DropdownButton<ColorBlindMode>(
              value: settings.colorBlindMode,
              items: [
                DropdownMenuItem(
                  value: const ColorBlindMode.none(),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('None'),
                      Text(
                        'Standard color vision',
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                    ],
                  ),
                ),
                DropdownMenuItem(
                  value: const ColorBlindMode.protanopia(),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('Red-blind (Protanopia)'),
                      Text(
                        'Difficulty distinguishing red colors',
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                    ],
                  ),
                ),
                DropdownMenuItem(
                  value: const ColorBlindMode.deuteranopia(),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('Green-blind (Deuteranopia)'),
                      Text(
                        'Difficulty distinguishing green colors',
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                    ],
                  ),
                ),
                DropdownMenuItem(
                  value: const ColorBlindMode.tritanopia(),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('Blue-blind (Tristanopia)'),
                      Text(
                        'Difficulty distinguishing blue colors',
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                    ],
                  ),
                ),
                DropdownMenuItem(
                  value: const ColorBlindMode.achromatopsia(),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('Complete Color Blindness'),
                      Text(
                        'Complete inability to see colors',
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                    ],
                  ),
                ),
              ],
              onChanged: (value) {
                if (value != null) {
                  ref.read(accessibilityNotifierProvider.notifier).updateColorBlindMode(value);
                }
              },
            ),
          ),
          
          const Divider(),
          
          // High Contrast
          SwitchListTile(
            secondary: const Icon(Icons.contrast),
            title: const Text('High Contrast'),
            subtitle: const Text('Increase contrast for better visibility'),
            value: settings.highContrast.enabled,
            onChanged: (value) {
              ref.read(accessibilityNotifierProvider.notifier).updateHighContrastSettings(
                settings.highContrast.copyWith(enabled: value),
              );
            },
          ),
          
          const Divider(),
          
          // Reduce Transparency
          SwitchListTile(
            secondary: const Icon(Icons.opacity),
            title: const Text('Reduce Transparency'),
            subtitle: const Text('Reduce transparency effects'),
            value: settings.highContrast.reduceTransparency,
            onChanged: (value) {
              ref.read(accessibilityNotifierProvider.notifier).updateHighContrastSettings(
                settings.highContrast.copyWith(reduceTransparency: value),
              );
            },
          ),
          
          const Divider(),
          
          // Screen Reader
          SwitchListTile(
            secondary: const Icon(Icons.record_voice_over),
            title: const Text('Screen Reader'),
            subtitle: const Text('Voice assistance for visual content'),
            value: settings.screenReader.enabled,
            onChanged: (value) {
              ref.read(accessibilityNotifierProvider.notifier).updateScreenReaderSettings(
                settings.screenReader.copyWith(enabled: value),
              );
            },
          ),
          
          if (settings.screenReader.enabled) ...[
            ListTile(
              leading: const Icon(Icons.speed),
              title: const Text('Speech Rate'),
              trailing: SizedBox(
                width: 200,
                child: Slider(
                  value: settings.screenReader.speechRate,
                  min: 0.5,
                  max: 2.0,
                  divisions: 6,
                  onChanged: (value) {
                    ref.read(accessibilityNotifierProvider.notifier).updateScreenReaderSettings(
                      settings.screenReader.copyWith(speechRate: value),
                    );
                  },
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildHearingSettingsSection(BuildContext context, WidgetRef ref, AccessibilitySettings settings) {
    return SettingsCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Hearing Settings',
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: 16),
          
          // Voice Control
          SwitchListTile(
            secondary: const Icon(Icons.mic),
            title: const Text('Voice Control'),
            subtitle: const Text('Control app with voice commands'),
            value: settings.voiceControl.enabled,
            onChanged: (value) {
              ref.read(accessibilityNotifierProvider.notifier).updateVoiceControlSettings(
                settings.voiceControl.copyWith(enabled: value),
              );
            },
          ),
          
          if (settings.voiceControl.enabled) ...[
            ListTile(
              leading: const Icon(Icons.settings_voice),
              title: const Text('Wake Word'),
              subtitle: Text(settings.voiceControl.wakeWord),
              trailing: TextButton(
                onPressed: () => _showWakeWordDialog(context, ref, settings),
                child: const Text('Change'),
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildMotorSettingsSection(BuildContext context, WidgetRef ref, AccessibilitySettings settings) {
    return SettingsCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Motor Settings',
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: 16),
          
          // Haptic Feedback
          SwitchListTile(
            secondary: const Icon(Icons.vibration),
            title: const Text('Haptic Feedback'),
            subtitle: const Text('Vibration feedback for interactions'),
            value: settings.hapticFeedback.enabled,
            onChanged: (value) {
              ref.read(accessibilityNotifierProvider.notifier).updateHapticFeedbackSettings(
                settings.hapticFeedback.copyWith(enabled: value),
              );
            },
          ),
          
          const Divider(),
          
          // Larger Touch Targets
          SwitchListTile(
            secondary: const Icon(Icons.touch_app),
            title: const Text('Larger Touch Targets'),
            subtitle: const Text('Increase touch target sizes'),
            value: settings.layout.largerTouchTargets,
            onChanged: (value) {
              ref.read(accessibilityNotifierProvider.notifier).updateLayoutAccessibilitySettings(
                settings.layout.copyWith(largerTouchTargets: value),
              );
            },
          ),
          
          const Divider(),
          
          // Reduced Motion
          SwitchListTile(
            secondary: const Icon(Icons.motion_photos_on),
            title: const Text('Reduced Motion'),
            subtitle: const Text('Minimize animations and transitions'),
            value: settings.layout.reduceMotion,
            onChanged: (value) {
              ref.read(accessibilityNotifierProvider.notifier).updateLayoutAccessibilitySettings(
                settings.layout.copyWith(reduceMotion: value),
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _buildCognitiveSettingsSection(BuildContext context, WidgetRef ref, AccessibilitySettings settings) {
    return SettingsCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Cognitive Settings',
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: 16),
          
          // Simplified UI
          SwitchListTile(
            secondary: const Icon(Icons.dashboard),
            title: const Text('Simplified UI'),
            subtitle: const Text('Streamlined interface for easier use'),
            value: settings.layout.simplifiedUI,
            onChanged: (value) {
              ref.read(accessibilityNotifierProvider.notifier).updateLayoutAccessibilitySettings(
                settings.layout.copyWith(simplifiedUI: value),
              );
            },
          ),
          
          const Divider(),
          
          // Show Button Labels
          SwitchListTile(
            secondary: const Icon(Icons.label),
            title: const Text('Show Button Labels'),
            subtitle: const Text('Display text labels on buttons'),
            value: settings.layout.showButtonLabels,
            onChanged: (value) {
              ref.read(accessibilityNotifierProvider.notifier).updateLayoutAccessibilitySettings(
                settings.layout.copyWith(showButtonLabels: value),
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _buildAdvancedSettingsSection(BuildContext context, WidgetRef ref, AccessibilitySettings settings) {
    return SettingsCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Advanced Settings',
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: 16),
          
          ListTile(
            leading: const Icon(Icons.info),
            title: const Text('About Accessibility'),
            subtitle: const Text('Learn more about accessibility features'),
            trailing: const Icon(Icons.arrow_forward_ios),
            onTap: () => _showAccessibilityInfo(context),
          ),
          
          const Divider(),
          
          ListTile(
            leading: const Icon(Icons.feedback),
            title: const Text('Accessibility Feedback'),
            subtitle: const Text('Share feedback about accessibility'),
            trailing: const Icon(Icons.arrow_forward_ios),
            onTap: () => _showAccessibilityFeedback(context),
          ),
        ],
      ),
    );
  }

  void _showWakeWordDialog(BuildContext context, WidgetRef ref, AccessibilitySettings settings) {
    final controller = TextEditingController(text: settings.voiceControl.wakeWord);
    
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Wake Word'),
        content: TextField(
          controller: controller,
          decoration: const InputDecoration(
            labelText: 'Wake Word',
            hintText: 'e.g., Hey Fitness',
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              ref.read(accessibilityNotifierProvider.notifier).updateVoiceControlSettings(
                settings.voiceControl.copyWith(wakeWord: controller.text),
              );
              Navigator.of(context).pop();
            },
            child: const Text('Save'),
          ),
        ],
      ),
    );
  }

  void _showAccessibilityInfo(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Accessibility Features'),
        content: const SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                'Text Settings:',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
              SizedBox(height: 8),
              Text('• Adjust font size for better readability'),
              Text('• Support for custom font scaling'),
              SizedBox(height: 16),
              
              Text(
                'Vision Settings:',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
              SizedBox(height: 8),
              Text('• Color blind support modes'),
              Text('• High contrast option'),
              Text('• Screen reader integration'),
              Text('• Reduce transparency effects'),
              SizedBox(height: 16),
              
              Text(
                'Motor Settings:',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
              SizedBox(height: 8),
              Text('• Larger touch targets'),
              Text('• Reduced motion animations'),
              Text('• Haptic feedback control'),
              SizedBox(height: 16),
              
              Text(
                'Cognitive Settings:',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
              SizedBox(height: 8),
              Text('• Simplified user interface'),
              Text('• Button labels for clarity'),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Got it'),
          ),
        ],
      ),
    );
  }

  void _showAccessibilityFeedback(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Accessibility Feedback'),
        content: const Text(
          'Thank you for helping us improve accessibility! Your feedback helps us make the app better for everyone.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Close'),
          ),
          TextButton(
            onPressed: () {
              // TODO: Implement feedback system
              Navigator.of(context).pop();
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Feedback feature coming soon!')),
              );
            },
            child: const Text('Send Feedback'),
          ),
        ],
      ),
    );
  }
}
