import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:workout_tracker/core/timer/rest_timer_service.dart';
import 'package:workout_tracker/providers/auth_providers.dart';

/// Rest timer settings screen for configuring timer preferences
class RestTimerSettingsScreen extends ConsumerStatefulWidget {
  const RestTimerSettingsScreen({super.key});

  @override
  ConsumerState<RestTimerSettingsScreen> createState() => _RestTimerSettingsScreenState();
}

class _RestTimerSettingsScreenState extends ConsumerState<RestTimerSettingsScreen> {
  late RestTimerConfig _config;
  final _defaultDurationController = TextEditingController();
  final _volumeController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _config = ref.read(restTimerServiceProvider).config;
    _initializeControllers();
  }

  @override
  void dispose() {
    _defaultDurationController.dispose();
    _volumeController.dispose();
    super.dispose();
  }

  void _initializeControllers() {
    _defaultDurationController.text = _config.defaultDuration.toString();
    _volumeController.text = (_config.volume * 100).round().toString();
  }

  void _updateConfig() {
    final service = ref.read(restTimerServiceProvider);
    service.updateConfig(_config);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Rest Timer Settings'),
        backgroundColor: colorScheme.surface,
        foregroundColor: colorScheme.onSurface,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.pop(context),
        ),
        actions: [
          TextButton(
            onPressed: () {
              _updateConfig();
              Navigator.pop(context);
            },
            child: const Text('Save'),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // Timer Configuration Section
          _buildSection(
            context,
            title: 'Timer Configuration',
            icon: Icons.timer,
            children: [
              _buildDurationSetting(
                context,
                title: 'Default Rest Duration',
                subtitle: 'Time between exercises in seconds',
                value: _config.defaultDuration,
                controller: _defaultDurationController,
                onChanged: (value) {
                  setState(() {
                    _config = _config.copyWith(defaultDuration: value);
                  });
                },
                range: const RangeValues(10, 300),
              ),

              const Divider(),

              _buildSliderSetting(
                context,
                title: 'Sound Volume',
                subtitle: 'Volume for timer notifications',
                value: _config.volume,
                onChanged: (value) {
                  setState(() {
                    _config = _config.copyWith(volume: value);
                  });
                  _volumeController.text = (value * 100).round().toString();
                },
                controller: _volumeController,
                min: 0.0,
                max: 1.0,
                divisions: 20,
              ),
            ],
          ),

          const SizedBox(height: 24),

          // Notification Settings Section
          _buildSection(
            context,
            title: 'Notifications',
            icon: Icons.notifications,
            children: [
              _buildSwitchSetting(
                context,
                title: 'Play Sound Notifications',
                subtitle: 'Play sounds for timer events',
                value: _config.playSounds,
                onChanged: (value) {
                  setState(() {
                    _config = _config.copyWith(playSounds: value);
                  });
                },
              ),

              const Divider(),

              _buildSwitchSetting(
                context,
                title: 'Vibrate on Timer Events',
                subtitle: 'Vibrate for timer notifications',
                value: _config.vibrate,
                onChanged: (value) {
                  setState(() {
                    _config = _config.copyWith(vibrate: value);
                  });
                },
              ),
            ],
          ),

          const SizedBox(height: 24),

          // Exercise-Specific Settings Section
          _buildSection(
            context,
            title: 'Exercise-Specific Settings',
            icon: Icons.fitness_center,
            children: [
              _buildExerciseTypeList(context),
            ],
          ),

          const SizedBox(height: 24),

          // Quick Actions Section
          _buildSection(
            context,
            title: 'Quick Actions',
            icon: Icons.speed,
            children: [
              _buildQuickDurationsList(context),
            ],
          ),

          const SizedBox(height: 32),

          // Test Timer Section
          _buildSection(
            context,
            title: 'Test Timer',
            icon: Icons.play_circle,
            children: [
              _buildTestTimerSection(context),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildSection(
    BuildContext context, {
    required String title,
    required IconData icon,
    required List<Widget> children,
  }) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Container(
      decoration: BoxDecoration(
        color: colorScheme.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: colorScheme.outline.withValues(alpha: 0.2),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Section Header
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: colorScheme.primary.withValues(alpha: 0.1),
              borderRadius: const BorderRadius.vertical(
                top: Radius.circular(16),
              ),
            ),
            child: Row(
              children: [
                Icon(
                  icon,
                  color: colorScheme.primary,
                  size: 24,
                ),
                const SizedBox(width: 12),
                Text(
                  title,
                  style: theme.textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.bold,
                    color: colorScheme.primary,
                  ),
                ),
              ],
            ),
          ),

          // Section Content
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: children,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDurationSetting(
    BuildContext context, {
    required String title,
    required String subtitle,
    required int value,
    required TextEditingController controller,
    required Function(int) onChanged,
    required RangeValues range,
  }) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  Text(
                    subtitle,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: colorScheme.onSurface.withValues(alpha: 0.7),
                    ),
                  ),
                ],
              ),
            ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              decoration: BoxDecoration(
                color: colorScheme.primary.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text(
                '${value}s',
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                  color: colorScheme.primary,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Slider(
          value: value.toDouble(),
          min: range.start,
          max: range.end,
          divisions: ((range.end - range.start) / 10).round(),
          label: '${value}s',
          onChanged: (newValue) {
            onChanged(newValue.round());
          },
        ),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              '${range.start.round()}s',
              style: theme.textTheme.bodySmall?.copyWith(
                color: colorScheme.onSurface.withValues(alpha: 0.5),
              ),
            ),
            Text(
              '${range.end.round()}s',
              style: theme.textTheme.bodySmall?.copyWith(
                color: colorScheme.onSurface.withValues(alpha: 0.5),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildSliderSetting(
    BuildContext context, {
    required String title,
    required String subtitle,
    required double value,
    required Function(double) onChanged,
    required TextEditingController controller,
    required double min,
    required double max,
    required int divisions,
  }) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  Text(
                    subtitle,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: colorScheme.onSurface.withValues(alpha: 0.7),
                    ),
                  ),
                ],
              ),
            ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              decoration: BoxDecoration(
                color: colorScheme.primary.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text(
                '${(value * 100).round()}%',
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                  color: colorScheme.primary,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Slider(
          value: value,
          min: min,
          max: max,
          divisions: divisions,
          label: '${(value * 100).round()}%',
          onChanged: onChanged,
        ),
      ],
    );
  }

  Widget _buildSwitchSetting(
    BuildContext context, {
    required String title,
    required String subtitle,
    required bool value,
    required Function(bool) onChanged,
  }) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
              Text(
                subtitle,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: colorScheme.onSurface.withValues(alpha: 0.7),
                ),
              ),
            ],
          ),
        ),
        Switch(
          value: value,
          onChanged: onChanged,
        ),
      ],
    );
  }

  Widget _buildExerciseTypeList(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    // Exercise types with recommended rest times
    final exerciseTypes = [
      {'type': 'Strength', 'rest': 60, 'icon': Icons.fitness_center},
      {'type': 'Cardio', 'rest': 30, 'icon': Icons.directions_run},
      {'type': 'HIIT', 'rest': 20, 'icon': Icons.flash_on},
      {'type': 'Flexibility', 'rest': 15, 'icon': Icons.self_improvement},
      {'type': 'Weightlifting', 'rest': 90, 'icon': Icons.sports_gymnastics},
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Recommended Rest Times by Exercise Type',
          style: theme.textTheme.titleSmall?.copyWith(
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 12),
        ...exerciseTypes.map((exercise) => Container(
          margin: const EdgeInsets.only(bottom: 8),
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: colorScheme.surface,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: colorScheme.outline.withValues(alpha: 0.2),
            ),
          ),
          child: Row(
            children: [
              Icon(
                exercise['icon'] as IconData,
                color: colorScheme.primary,
                size: 20,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  exercise['type'] as String,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
              Text(
                '${exercise['rest']}s',
                style: theme.textTheme.bodyMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                  color: colorScheme.primary,
                ),
              ),
            ],
          ),
        )).toList(),
      ],
    );
  }

  Widget _buildQuickDurationsList(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    final quickDurations = [15, 30, 45, 60, 90, 120, 180, 300];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Quick Duration Options',
          style: theme.textTheme.titleSmall?.copyWith(
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 12),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: quickDurations.map((duration) {
            return InkWell(
              onTap: () {
                setState(() {
                  _config = _config.copyWith(defaultDuration: duration);
                  _defaultDurationController.text = duration.toString();
                });
              },
              borderRadius: BorderRadius.circular(20),
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                decoration: BoxDecoration(
                  color: _config.defaultDuration == duration
                      ? colorScheme.primary.withValues(alpha: 0.2)
                      : colorScheme.surface,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(
                    color: _config.defaultDuration == duration
                        ? colorScheme.primary
                        : colorScheme.outline.withValues(alpha: 0.3),
                  ),
                ),
                child: Text(
                  '${duration}s',
                  style: theme.textTheme.bodySmall?.copyWith(
                    fontWeight: FontWeight.w600,
                    color: _config.defaultDuration == duration
                        ? colorScheme.primary
                        : colorScheme.onSurface,
                  ),
                ),
              ),
            );
          }).toList(),
        ),
      ],
    );
  }

  Widget _buildTestTimerSection(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Test your timer settings with a short demo',
          style: theme.textTheme.bodySmall?.copyWith(
            color: colorScheme.onSurface.withValues(alpha: 0.7),
          ),
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: OutlinedButton.icon(
                onPressed: () {
                  // Test with short duration
                  final service = ref.read(restTimerServiceProvider);
                  service.startRestTimer(
                    duration: const Duration(seconds: 5),
                    exerciseId: 'test',
                  );
                  Navigator.pop(context);
                },
                icon: const Icon(Icons.play_arrow),
                label: const Text('Test 5s Timer'),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: FilledButton.icon(
                onPressed: () {
                  // Test sound
                  final service = ref.read(restTimerServiceProvider);
                  service.updateConfig(_config.copyWith(playSounds: !_config.playSounds));
                },
                icon: Icon(_config.playSounds ? Icons.volume_up : Icons.volume_off),
                label: Text(_config.playSounds ? 'Mute' : 'Unmute'),
              ),
            ),
          ],
        ),
      ],
    );
  }
}