import 'package:flutter/material.dart';
import 'package:workout_tracker/models/exercise.dart';

/// Widget for displaying and selecting exercise types
/// 
/// Shows the current exercise type with its measurement indicators
/// and allows changing the type if needed.
class ExerciseTypeSelector extends StatelessWidget {
  final ExerciseType selectedType;
  final Function(ExerciseType) onTypeChanged;

  const ExerciseTypeSelector({
    super.key,
    required this.selectedType,
    required this.onTypeChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'Exercise Type',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
            ),
            if (selectedType != ExerciseType.strength)
              TextButton(
                onPressed: () => _showTypeSelector(context),
                child: const Text('Change'),
              ),
          ],
        ),
        const SizedBox(height: 8),
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: selectedType.color.withOpacity(0.1),
            border: Border.all(color: selectedType.color.withOpacity(0.3)),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: selectedType.color.withOpacity(0.2),
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  selectedType.icon,
                  color: selectedType.color,
                  size: 28,
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      selectedType.displayName,
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        color: selectedType.color,
                        fontSize: 16,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      selectedType.description,
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                            color: Colors.grey.shade700,
                          ),
                    ),
                  ],
                ),
              ),
              PopupMenuButton<ExerciseType>(
                icon: Icon(Icons.more_vert, color: selectedType.color),
                onSelected: onTypeChanged,
                tooltip: 'Change exercise type',
                itemBuilder: (context) {
                  return ExerciseType.values.map((type) {
                    final isSelected = type == selectedType;
                    return PopupMenuItem<ExerciseType>(
                      value: type,
                      child: Row(
                        children: [
                          Icon(
                            type.icon,
                            color: isSelected ? type.color : Colors.grey.shade600,
                            size: 20,
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Text(
                              type.displayName,
                              style: TextStyle(
                                color: isSelected ? type.color : null,
                                fontWeight: isSelected ? FontWeight.bold : null,
                              ),
                            ),
                          ),
                          if (isSelected)
                            Icon(
                              Icons.check,
                              color: type.color,
                              size: 20,
                            ),
                        ],
                      ),
                    );
                  }).toList();
                },
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        _buildMeasurementIndicators(),
      ],
    );
  }

  Widget _buildMeasurementIndicators() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Tracked Measurements',
          style: Theme.of(context).textTheme.bodySmall?.copyWith(
                fontWeight: FontWeight.w600,
                color: Colors.grey.shade700,
              ),
        ),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          runSpacing: 4,
          children: [
            if (selectedType.usesWeight)
              _MeasurementChip(
                label: 'Weight',
                icon: Icons.fitness_center,
                color: Colors.blue,
              ),
            if (selectedType.usesReps)
              _MeasurementChip(
                label: 'Reps',
                icon: Icons.repeat,
                color: Colors.green,
              ),
            if (selectedType.usesDuration)
              _MeasurementChip(
                label: 'Duration',
                icon: Icons.timer,
                color: Colors.orange,
              ),
            if (selectedType.usesCalories)
              _MeasurementChip(
                label: 'Calories',
                icon: Icons.local_fire_department,
                color: Colors.red,
              ),
            if (selectedType.usesRounds)
              _MeasurementChip(
                label: 'Rounds',
                icon: Icons.loop,
                color: Colors.purple,
              ),
            if (selectedType.usesWorkRest)
              _MeasurementChip(
                label: 'Work/Rest',
                icon: Icons.av_timer,
                color: Colors.teal,
              ),
          ],
        ),
      ],
    );
  }

  void _showTypeSelector(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Select Exercise Type'),
        content: SizedBox(
          width: double.maxFinite,
          child: ListView.builder(
            shrinkWrap: true,
            itemCount: ExerciseType.values.length,
            itemBuilder: (context, index) {
              final type = ExerciseType.values[index];
              final isSelected = type == selectedType;
              
              return ListTile(
                leading: Icon(
                  type.icon,
                  color: isSelected ? type.color : Colors.grey.shade600,
                ),
                title: Text(
                  type.displayName,
                  style: TextStyle(
                    color: isSelected ? type.color : null,
                    fontWeight: isSelected ? FontWeight.bold : null,
                  ),
                ),
                subtitle: Text(type.description),
                trailing: isSelected
                    ? Icon(Icons.check, color: type.color)
                    : null,
                onTap: () {
                  onTypeChanged(type);
                  Navigator.of(context).pop();
                },
              );
            },
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Cancel'),
          ),
        ],
      ),
    );
  }
}

class _MeasurementChip extends StatelessWidget {
  final String label;
  final IconData icon;
  final Color color;

  const _MeasurementChip({
    required this.label,
    required this.icon,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        border: Border.all(color: color.withOpacity(0.3)),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            icon,
            size: 16,
            color: color.withOpacity(0.8),
          ),
          const SizedBox(width: 4),
          Text(
            label,
            style: TextStyle(
              color: color.withOpacity(0.8),
              fontSize: 12,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}
