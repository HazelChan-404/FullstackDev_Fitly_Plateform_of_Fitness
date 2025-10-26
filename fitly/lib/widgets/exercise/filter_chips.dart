import 'package:flutter/material.dart';

/// Filter chips widget for exercise filtering
class FilterChipsWidget extends StatelessWidget {
  final Set<String> selectedMuscleGroups;
  final Set<String> selectedEquipment;
  final Function(String) onMuscleGroupChanged;
  final Function(String) onEquipmentChanged;

  const FilterChipsWidget({
    super.key,
    required this.selectedMuscleGroups,
    required this.selectedEquipment,
    required this.onMuscleGroupChanged,
    required this.onEquipmentChanged,
  });

  static const List<String> muscleGroups = [
    'Chest',
    'Back',
    'Shoulders',
    'Biceps',
    'Triceps',
    'Legs',
    'Core',
    'Glutes',
  ];

  static const List<String> equipment = [
    'Bodyweight',
    'Dumbbells',
    'Barbell',
    'Machine',
    'Cable',
    'Kettlebell',
    'Resistance Bands',
    'Medicine Ball',
  ];

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Muscle Groups Filter
        Text(
          'Muscle Groups',
          style: Theme.of(context).textTheme.titleSmall?.copyWith(
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          runSpacing: 4,
          children: muscleGroups.map((muscle) {
            final isSelected = selectedMuscleGroups.contains(muscle);
            return FilterChip(
              label: Text(muscle),
              selected: isSelected,
              onSelected: (_) => onMuscleGroupChanged(muscle),
              backgroundColor: Colors.grey.withValues(alpha: 0.1),
              selectedColor: Colors.blue.withValues(alpha: 0.2),
              checkmarkColor: Colors.blue,
            );
          }).toList(),
        ),

        const SizedBox(height: 16),

        // Equipment Filter
        Text(
          'Equipment',
          style: Theme.of(context).textTheme.titleSmall?.copyWith(
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          runSpacing: 4,
          children: equipment.map((item) {
            final isSelected = selectedEquipment.contains(item);
            return FilterChip(
              label: Text(item),
              selected: isSelected,
              onSelected: (_) => onEquipmentChanged(item),
              backgroundColor: Colors.grey.withValues(alpha: 0.1),
              selectedColor: Colors.green.withValues(alpha: 0.2),
              checkmarkColor: Colors.green,
            );
          }).toList(),
        ),
      ],
    );
  }
}