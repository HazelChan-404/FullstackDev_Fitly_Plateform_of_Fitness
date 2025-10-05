import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:workout_tracker/core/naming/workout_naming_service.dart';
import 'package:workout_tracker/models/exercise_entry.dart';
import 'package:workout_tracker/models/workout.dart';
import 'package:workout_tracker/models/exercise.dart';

/// Workout naming widget for auto-generating and customizing workout names
class WorkoutNamingWidget extends ConsumerStatefulWidget {
  /// Current workout
  final Workout workout;

  /// Exercise entries in the workout
  final List<ExerciseEntry> exerciseEntries;

  /// Available exercises (for analysis)
  final List<Exercise>? exercises;

  /// Initial workout name
  final String? initialName;

  /// Callback when name is selected
  final Function(String) onNameSelected;

  /// Whether to show advanced options
  final bool showAdvancedOptions;

  const WorkoutNamingWidget({
    super.key,
    required this.workout,
    required this.exerciseEntries,
    this.exercises,
    this.initialName,
    required this.onNameSelected,
    this.showAdvancedOptions = false,
  });

  @override
  ConsumerState<WorkoutNamingWidget> createState() => _WorkoutNamingWidgetState();
}

class _WorkoutNamingWidgetState extends ConsumerState<WorkoutNamingWidget> {
  late TextEditingController _nameController;
  late WorkoutNamingConfig _config;
  List<WorkoutNameSuggestion> _suggestions = [];
  bool _isLoading = false;
  bool _showSuggestions = true;
  String? _selectedName;

  @override
  void initState() {
    super.initState();
    _initializeNaming();
  }

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  void _initializeNaming() {
    final namingService = WorkoutNamingService.instance;
    _config = namingService.config;

    _nameController = TextEditingController(text: widget.initialName ?? '');
    _selectedName = widget.initialName;

    // Generate initial suggestions
    _generateSuggestions();
  }

  void _generateSuggestions() {
    setState(() {
      _isLoading = true;
    });

    try {
      final namingService = WorkoutNamingService.instance;
      _suggestions = namingService.generateNameSuggestions(
        widget.workout,
        widget.exerciseEntries,
        widget.exercises,
      );
    } catch (e) {
      debugPrint('❌ Error generating suggestions: $e');
      _suggestions = [];
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  void _selectSuggestion(WorkoutNameSuggestion suggestion) {
    setState(() {
      _nameController.text = suggestion.name;
      _selectedName = suggestion.name;
    });
    widget.onNameSelected(suggestion.name);
  }

  void _onManualNameChanged(String name) {
    _selectedName = name.isEmpty ? null : name;
    widget.onNameSelected(name);
  }

  void _updateConfig(WorkoutNamingConfig newConfig) {
    setState(() {
      _config = newConfig;
    });

    final namingService = WorkoutNamingService.instance;
    namingService.updateConfig(newConfig);

    // Regenerate suggestions with new config
    _generateSuggestions();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Container(
      padding: const EdgeInsets.all(16),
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
          // Header
          Row(
            children: [
              Icon(
                Icons.edit,
                color: colorScheme.primary,
                size: 24,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  'Workout Name',
                  style: theme.textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.bold,
                    color: colorScheme.primary,
                  ),
                ),
              ),
              if (widget.showAdvancedOptions)
                TextButton.icon(
                  onPressed: () => _showNamingSettings(context),
                  icon: const Icon(Icons.settings, size: 18),
                  label: const Text('Settings'),
                ),
            ],
          ),

          const SizedBox(height: 16),

          // Name input field
          TextField(
            controller: _nameController,
            decoration: InputDecoration(
              labelText: 'Workout Name',
              hintText: 'Enter workout name...',
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide(color: colorScheme.primary),
              ),
              suffixIcon: _nameController.text.isNotEmpty
                  ? IconButton(
                      onPressed: () {
                        _nameController.clear();
                        _onManualNameChanged('');
                      },
                      icon: const Icon(Icons.clear),
                    )
                  : null,
            ),
            onChanged: _onManualNameChanged,
            style: theme.textTheme.bodyLarge,
          ),

          const SizedBox(height: 16),

          // AI-powered suggestions toggle
          Row(
            children: [
              Icon(
                Icons.lightbulb,
                color: Colors.amber,
                size: 20,
              ),
              const SizedBox(width: 8),
              Text(
                'AI-Powered Suggestions',
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
              const Spacer(),
              Switch(
                value: _showSuggestions,
                onChanged: (value) {
                  setState(() {
                    _showSuggestions = value;
                  });
                },
              ),
            ],
          ),

          if (_showSuggestions) ...[
            const SizedBox(height: 12),

            // Suggestions loading indicator
            if (_isLoading)
              const Center(
                child: Padding(
                  padding: EdgeInsets.all(16),
                  child: CircularProgressIndicator(),
                ),
              ),

            // Suggestions list
            if (!_isLoading && _suggestions.isNotEmpty)
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Suggested Names',
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: colorScheme.onSurface.withValues(alpha: 0.7),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: _suggestions.map((suggestion) {
                      return _buildSuggestionChip(context, suggestion);
                    }).toList(),
                  ),
                ],
              ),

            if (!_isLoading && _suggestions.isEmpty)
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: colorScheme.surfaceVariant,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(
                  children: [
                    Icon(
                      Icons.info_outline,
                      color: colorScheme.onSurfaceVariant,
                      size: 20,
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        'Add exercises to generate personalized name suggestions',
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
          ],

          if (widget.showAdvancedOptions) ...[
            const SizedBox(height: 16),
            _buildAdvancedOptions(context),
          ],
        ],
      ),
    );
  }

  Widget _buildSuggestionChip(BuildContext context, WorkoutNameSuggestion suggestion) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final isSelected = _selectedName == suggestion.name;

    return InkWell(
      onTap: () => _selectSuggestion(suggestion),
      borderRadius: BorderRadius.circular(20),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        decoration: BoxDecoration(
          color: isSelected
              ? colorScheme.primary.withValues(alpha: 0.15)
              : colorScheme.surface,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: isSelected
                ? colorScheme.primary
                : colorScheme.outline.withValues(alpha: 0.3),
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              suggestion.name,
              style: theme.textTheme.bodyMedium?.copyWith(
                fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
                color: isSelected ? colorScheme.primary : null,
              ),
            ),
            if (suggestion.confidence > 0.8) ...[
              const SizedBox(width: 4),
              Icon(
                Icons.star,
                size: 14,
                color: isSelected ? colorScheme.primary : Colors.amber,
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildAdvancedOptions(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: colorScheme.surfaceVariant,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Naming Strategy',
            style: theme.textTheme.titleSmall?.copyWith(
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            children: WorkoutNamingStrategy.values.map((strategy) {
              final isSelected = _config.strategy == strategy;
              return FilterChip(
                label: Text(_getStrategyDisplayName(strategy)),
                selected: isSelected,
                onSelected: (selected) {
                  if (selected) {
                    _updateConfig(_config.copyWith(strategy: strategy));
                  }
                },
              );
            }).toList(),
          ),
        ],
      ),
    );
  }

  String _getStrategyDisplayName(WorkoutNamingStrategy strategy) {
    switch (strategy) {
      case WorkoutNamingStrategy.muscleGroups:
        return 'Muscle Groups';
      case WorkoutNamingStrategy.exerciseTypes:
        return 'Exercise Types';
      case WorkoutNamingStrategy.durationBased:
        return 'Duration';
      case WorkoutNamingStrategy.thematic:
        return 'Creative';
      case WorkoutNamingStrategy.descriptive:
        return 'Descriptive';
      case WorkoutNamingStrategy.smart:
        return 'Smart';
    }
  }

  void _showNamingSettings(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => WorkoutNamingSettingsDialog(
        config: _config,
        onConfigChanged: _updateConfig,
      ),
    );
  }
}

/// Workout naming settings dialog
class WorkoutNamingSettingsDialog extends StatefulWidget {
  final WorkoutNamingConfig config;
  final Function(WorkoutNamingConfig) onConfigChanged;

  const WorkoutNamingSettingsDialog({
    super.key,
    required this.config,
    required this.onConfigChanged,
  });

  @override
  State<WorkoutNamingSettingsDialog> createState() => _WorkoutNamingSettingsDialogState();
}

class _WorkoutNamingSettingsDialogState extends State<WorkoutNamingSettingsDialog> {
  late WorkoutNamingConfig _config;

  @override
  void initState() {
    super.initState();
    _config = widget.config;
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return AlertDialog(
      title: const Text('Naming Settings'),
      content: SizedBox(
        width: 400,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Strategy selection
            Text(
              'Naming Strategy',
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 8),
            ...WorkoutNamingStrategy.values.map((strategy) {
              return RadioListTile<WorkoutNamingStrategy>(
                title: Text(_getStrategyDisplayName(strategy)),
                subtitle: Text(_getStrategyDescription(strategy)),
                value: strategy,
                groupValue: _config.strategy,
                onChanged: (value) {
                  if (value != null) {
                    setState(() {
                      _config = _config.copyWith(strategy: value);
                    });
                    widget.onConfigChanged(_config);
                  }
                },
                dense: true,
              );
            }).toList(),

            const SizedBox(height: 16),

            // Options
            Text(
              'Options',
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 8),
            SwitchListTile(
              title: const Text('Include Duration'),
              subtitle: const Text('Add workout duration to generated names'),
              value: _config.includeDuration,
              onChanged: (value) {
                setState(() {
                  _config = _config.copyWith(includeDuration: value);
                });
                widget.onConfigChanged(_config);
              },
              dense: true,
            ),
            SwitchListTile(
              title: const Text('Include Exercise Count'),
              subtitle: const Text('Add number of exercises to names'),
              value: _config.includeExerciseCount,
              onChanged: (value) {
                setState(() {
                  _config = _config.copyWith(includeExerciseCount: value);
                });
                widget.onConfigChanged(_config);
              },
              dense: true,
            ),
            SwitchListTile(
              title: const Text('Use Creative Names'),
              subtitle: const Text('Generate creative and themed names'),
              value: _config.useCreativeNames,
              onChanged: (value) {
                setState(() {
                  _config = _config.copyWith(useCreativeNames: value);
                });
                widget.onConfigChanged(_config);
              },
              dense: true,
            ),

            const SizedBox(height: 16),

            // Max name length
            Text(
              'Maximum Name Length: ${_config.maxNameLength}',
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
            Slider(
              value: _config.maxNameLength.toDouble(),
              min: 20,
              max: 100,
              divisions: 8,
              label: '${_config.maxNameLength}',
              onChanged: (value) {
                setState(() {
                  _config = _config.copyWith(maxNameLength: value.round());
                });
                widget.onConfigChanged(_config);
              },
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Close'),
        ),
      ],
    );
  }

  String _getStrategyDisplayName(WorkoutNamingStrategy strategy) {
    switch (strategy) {
      case WorkoutNamingStrategy.muscleGroups:
        return 'Muscle Groups';
      case WorkoutNamingStrategy.exerciseTypes:
        return 'Exercise Types';
      case WorkoutNamingStrategy.durationBased:
        return 'Duration Based';
      case WorkoutNamingStrategy.thematic:
        return 'Creative & Thematic';
      case WorkoutNamingStrategy.descriptive:
        return 'Simple & Descriptive';
      case WorkoutNamingStrategy.smart:
        return 'Smart Combination';
    }
  }

  String _getStrategyDescription(WorkoutNamingStrategy strategy) {
    switch (strategy) {
      case WorkoutNamingStrategy.muscleGroups:
        return 'Name based on primary muscle groups worked';
      case WorkoutNamingStrategy.exerciseTypes:
        return 'Name based on types of exercises performed';
      case WorkoutNamingStrategy.durationBased:
        return 'Name based on workout length and intensity';
      case WorkoutNamingStrategy.thematic:
        return 'Generate creative and motivational names';
      case WorkoutNamingStrategy.descriptive:
        return 'Simple, factual descriptions of the workout';
      case WorkoutNamingStrategy.smart:
        return 'Intelligent combination of multiple factors';
    }
  }
}