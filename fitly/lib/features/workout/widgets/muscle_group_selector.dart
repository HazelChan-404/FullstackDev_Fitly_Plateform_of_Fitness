import 'package:flutter/material.dart';

/// Widget for selecting muscle groups
/// 
/// Allows users to select from pre-defined muscle groups or add custom ones.
/// Supports multiple selection with a maximum limit.
class MuscleGroupSelector extends StatefulWidget {
  final List<String> selectedGroups;
  final Function(List<String>) onChanged;

  const MuscleGroupSelector({
    super.key,
    required this.selectedGroups,
    required this.onChanged,
  });

  @override
  State<MuscleGroupSelector> createState() => _MuscleGroupSelectorState();
}

class _MuscleGroupSelectorState extends State<MuscleGroupSelector> {
  final TextEditingController _customController = TextEditingController();
  final List<String> _availableGroups = [
    'chest',
    'shoulders', 
    'triceps',
    'biceps',
    'back',
    'quadriceps',
    'hamstrings',
    'glutes',
    'calves',
    'abs',
    'core',
    'cardio',
    'full_body',
  ];

  @override
  void dispose() {
    _customController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'Muscle Groups',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
            ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(
                color: Colors.blue.shade50,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text(
                '${widget.selectedGroups.length}/5 selected',
                style: TextStyle(
                  color: Colors.blue.shade700,
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        Text(
          'Select the primary muscle groups targeted by this exercise',
          style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: Colors.grey.shade600,
              ),
        ),
        const SizedBox(height: 12),
        Wrap(
          spacing: 8,
          runSpacing: 4,
          children: _availableGroups.map((group) {
            final isSelected = widget.selectedGroups.contains(group);
            return FilterChip(
              label: Text(_formatGroupName(group)),
              selected: isSelected,
              onSelected: (selected) {
                final newGroups = List<String>.from(widget.selectedGroups);
                if (selected && newGroups.length < 5) {
                  newGroups.add(group);
                } else if (!selected) {
                  newGroups.remove(group);
                }
                widget.onChanged(newGroups);
              },
              backgroundColor: Colors.grey.shade100,
              selectedColor: Colors.blue.shade100,
              checkmarkColor: Colors.blue.shade700,
              labelStyle: TextStyle(
                color: isSelected ? Colors.blue.shade700 : Colors.grey.shade700,
                fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal,
              ),
              side: BorderSide(
                color: isSelected ? Colors.blue.shade300 : Colors.grey.shade300,
                width: isSelected ? 1.5 : 1,
              ),
            );
          }).toList(),
        ),
        const SizedBox(height: 16),
        _buildCustomInput(),
      ],
    );
  }

  Widget _buildCustomInput() {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.grey.shade50,
        border: Border.all(color: Colors.grey.shade200),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Custom Muscle Group',
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  fontWeight: FontWeight.w600,
                  color: Colors.grey.shade700,
                ),
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _customController,
                  decoration: InputDecoration(
                    hintText: 'Enter custom muscle group',
                    border: const OutlineInputBorder(),
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 8,
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderSide: BorderSide(color: Colors.grey.shade300),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderSide: BorderSide(color: Colors.blue.shade400),
                    ),
                  ),
                  onSubmitted: (value) {
                    _addCustomGroup(value);
                  },
                  textCapitalization: TextCapitalization.words,
                ),
              ),
              const SizedBox(width: 8),
              IconButton.filled(
                onPressed: () => _addCustomGroup(_customController.text),
                icon: const Icon(Icons.add),
                style: IconButton.styleFrom(
                  backgroundColor: Colors.blue.shade600,
                  foregroundColor: Colors.white,
                ),
              ),
            ],
          ),
          if (widget.selectedGroups.length >= 5)
            Padding(
              padding: const EdgeInsets.only(top: 8),
              child: Row(
                children: [
                  Icon(
                    Icons.info_outline,
                    size: 16,
                    color: Colors.orange.shade600,
                  ),
                  const SizedBox(width: 4),
                  Text(
                    'Maximum 5 muscle groups allowed',
                    style: TextStyle(
                      color: Colors.orange.shade600,
                      fontSize: 12,
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }

  void _addCustomGroup(String value) {
    final trimmedValue = value.trim();
    if (trimmedValue.isNotEmpty && 
        widget.selectedGroups.length < 5 &&
        !widget.selectedGroups.contains(trimmedValue) &&
        !_availableGroups.contains(trimmedValue)) {
      final newGroups = List<String>.from(widget.selectedGroups);
      newGroups.add(trimmedValue);
      widget.onChanged(newGroups);
      _customController.clear();
    }
  }

  String _formatGroupName(String group) {
    return group
        .split('_')
        .map((word) => word[0].toUpperCase() + word.substring(1))
        .join(' ');
  }
}
