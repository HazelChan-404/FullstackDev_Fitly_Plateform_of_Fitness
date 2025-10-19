import 'package:flutter/material.dart';

/// Available measurement types for exercises
enum MeasurementType {
  duration('Duration', Icons.timer, Colors.orange),
  reps('Reps', Icons.repeat, Colors.green),
  weight('Weight', Icons.fitness_center, Colors.blue),
  distance('Distance', Icons.straighten, Colors.purple),
  calories('Calories', Icons.local_fire_department, Colors.red),
  rounds('Rounds', Icons.loop, Colors.indigo),
  none('None', Icons.block, Colors.grey);

  const MeasurementType(
    this.displayName,
    this.icon,
    this.color,
  );

  final String displayName;
  final IconData icon;
  final Color color;
}

/// Widget for selecting what measurements to track for an exercise
///
/// Allows users to choose from Duration, Reps, Weight, Distance, Calories, Rounds, or None.
/// Supports multiple selections for combination tracking.
/// Shows a preview card that matches how the exercise will appear in workout sessions.
class MeasurementSelector extends StatefulWidget {
  final List<MeasurementType> selectedMeasurements;
  final Function(List<MeasurementType>) onChanged;
  final String? exerciseName;
  final String? category;
  final String? equipment;

  const MeasurementSelector({
    super.key,
    required this.selectedMeasurements,
    required this.onChanged,
    this.exerciseName,
    this.category,
    this.equipment,
  });

  @override
  State<MeasurementSelector> createState() => _MeasurementSelectorState();
}

class _MeasurementSelectorState extends State<MeasurementSelector> {
  
  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(color: Colors.grey.shade300),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Measurement',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
            ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: MeasurementType.values.map((measurement) {
                final isSelected = widget.selectedMeasurements.contains(measurement);
                return _MeasurementChip(
                  measurement: measurement,
                  isSelected: isSelected,
                  onTap: () => _toggleMeasurement(measurement),
                );
              }).toList(),
            ),
            const SizedBox(height: 12),
            _buildSelectedMeasurementsDisplay(),
          ],
        ),
      ),
    );
  }

  Widget _buildSelectedMeasurementsDisplay() {
    if (widget.selectedMeasurements.isEmpty) {
      return Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: Colors.grey.shade100,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: Colors.grey.shade300),
        ),
        child: Row(
          children: [
            Icon(
              Icons.info_outline,
              color: Colors.grey.shade600,
              size: 20,
            ),
            const SizedBox(width: 8),
            Text(
              'Select at least one measurement to track',
              style: TextStyle(
                color: Colors.grey.shade600,
                fontSize: 14,
              ),
            ),
          ],
        ),
      );
    }

    // Build a preview that matches _ExerciseCard from workout_session_screen
    final exerciseName = widget.exerciseName?.isNotEmpty == true
        ? widget.exerciseName!
        : 'Exercise Name';
    final category = widget.category?.isNotEmpty == true
        ? widget.category!
        : 'Category';
    final equipment = widget.equipment?.isNotEmpty == true
        ? widget.equipment!
        : 'None';

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(bottom: 8),
          child: Text(
            'Sample Exercise Card',
            style: TextStyle(
              color: Colors.blue.shade700,
              fontWeight: FontWeight.w600,
              fontSize: 12,
            ),
          ),
        ),
        Card(
          margin: EdgeInsets.zero,
          elevation: 2,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Exercise header matching _ExerciseCard
                Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            exerciseName,
                            style: const TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Row(
                            children: [
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 8,
                                  vertical: 2,
                                ),
                                decoration: BoxDecoration(
                                  color: Colors.blue.withOpacity(0.1),
                                  borderRadius: BorderRadius.circular(4),
                                ),
                                child: Text(
                                  category,
                                  style: TextStyle(
                                    fontSize: 12,
                                    color: Colors.blue.shade700,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 8),
                              Flexible(
                                child: Text(
                                  equipment,
                                  style: TextStyle(
                                    fontSize: 12,
                                    color: Colors.grey.shade600,
                                  ),
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    Icon(Icons.delete_outline, color: Colors.grey.shade400, size: 20),
                  ],
                ),
                const SizedBox(height: 12),
                // Set preview with disabled inputs based on measurements
                _buildSetPreview(),
                const SizedBox(height: 8),
                // Add Set button (disabled)
                OutlinedButton.icon(
                  onPressed: null,
                  icon: const Icon(Icons.add),
                  label: const Text('Add Set'),
                  style: OutlinedButton.styleFrom(
                    minimumSize: const Size(double.infinity, 40),
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildSetPreview() {
    // Determine which type of set to show based on measurements
    final hasReps = widget.selectedMeasurements.contains(MeasurementType.reps);
    final hasWeight = widget.selectedMeasurements.contains(MeasurementType.weight);
    final hasDuration = widget.selectedMeasurements.contains(MeasurementType.duration);
    final hasCalories = widget.selectedMeasurements.contains(MeasurementType.calories);
    final hasDistance = widget.selectedMeasurements.contains(MeasurementType.distance);
    final hasRounds = widget.selectedMeasurements.contains(MeasurementType.rounds);

    // HIIT/Interval style (Rounds + Duration)
    if (hasRounds || (hasDuration && hasReps)) {
      return _buildIntervalSetPreview();
    }
    // Cardio style (Duration + Calories/Distance)
    else if (hasDuration && (hasCalories || hasDistance)) {
      return _buildCardioSetPreview(hasDistance);
    }
    // Strength style (Reps + Weight)
    else if (hasReps && hasWeight) {
      return Column(
        children: [
          // Header row
          Row(
            children: [
              const SizedBox(width: 48),
              Expanded(
                child: Text(
                  'Reps',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                    color: Colors.grey.shade600,
                  ),
                  textAlign: TextAlign.center,
                ),
              ),
              Expanded(
                child: Text(
                  'Weight (kg)',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                    color: Colors.grey.shade600,
                  ),
                  textAlign: TextAlign.center,
                ),
              ),
              SizedBox(
                width: 70,
                child: Text(
                  'Subtotal',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                    color: Colors.grey.shade600,
                  ),
                  textAlign: TextAlign.center,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          _buildStrengthSetRow(),
        ],
      );
    }
    // Bodyweight style (Reps only)
    else if (hasReps) {
      return _buildBodyweightSetPreview();
    }
    // Default: show all selected measurements in a simple row
    else {
      return _buildGenericSetPreview();
    }
  }

  Widget _buildStrengthSetRow() {
    return Padding(
      padding: const EdgeInsets.only(bottom: 4),
      child: Row(
        children: [
          // Checkbox
          SizedBox(
            width: 48,
            child: Checkbox(
              value: false,
              onChanged: null,
              materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
            ),
          ),
          // Reps input
          Expanded(
            flex: 2,
            child: Container(
              height: 40,
              decoration: BoxDecoration(
                color: Colors.grey.shade100,
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: Colors.grey.shade300),
              ),
              child: TextField(
                enabled: false,
                controller: TextEditingController(text: '10'),
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  color: Colors.black54,
                ),
                decoration: const InputDecoration(
                  border: InputBorder.none,
                  contentPadding: EdgeInsets.symmetric(horizontal: 8, vertical: 8),
                  hintText: 'Reps',
                ),
              ),
            ),
          ),
          const SizedBox(width: 8),
          // Weight input
          Expanded(
            flex: 2,
            child: Container(
              height: 40,
              decoration: BoxDecoration(
                color: Colors.grey.shade100,
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: Colors.grey.shade300),
              ),
              child: TextField(
                enabled: false,
                controller: TextEditingController(text: '50'),
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  color: Colors.black54,
                ),
                decoration: const InputDecoration(
                  border: InputBorder.none,
                  contentPadding: EdgeInsets.symmetric(horizontal: 8, vertical: 8),
                  hintText: 'Weight',
                  suffixText: 'kg',
                  suffixStyle: TextStyle(color: Colors.grey, fontSize: 12),
                ),
              ),
            ),
          ),
          const SizedBox(width: 8),
          // Subtotal
          SizedBox(
            width: 60,
            child: Text(
              '500',
              style: TextStyle(
                fontWeight: FontWeight.bold,
                color: Colors.blue.shade400,
              ),
              textAlign: TextAlign.center,
            ),
          ),
          // Remove button
          SizedBox(
            width: 32,
            child: Icon(Icons.close, size: 16, color: Colors.grey.shade400),
          ),
        ],
      ),
    );
  }

  Widget _buildBodyweightSetPreview() {
    return Padding(
      padding: const EdgeInsets.only(bottom: 4),
      child: Row(
        children: [
          SizedBox(
            width: 48,
            child: Checkbox(
              value: false,
              onChanged: null,
              materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
            ),
          ),
          Expanded(
            child: Container(
              height: 40,
              decoration: BoxDecoration(
                color: Colors.grey.shade100,
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: Colors.grey.shade300),
              ),
              child: TextField(
                enabled: false,
                controller: TextEditingController(text: '15'),
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  color: Colors.black54,
                ),
                decoration: const InputDecoration(
                  border: InputBorder.none,
                  contentPadding: EdgeInsets.symmetric(horizontal: 8, vertical: 8),
                  hintText: 'Reps',
                ),
              ),
            ),
          ),
          const SizedBox(width: 8),
          SizedBox(
            width: 32,
            child: Icon(Icons.close, size: 16, color: Colors.grey.shade400),
          ),
        ],
      ),
    );
  }

  Widget _buildCardioSetPreview(bool hasDistance) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              SizedBox(
                width: 48,
                child: Checkbox(
                  value: false,
                  onChanged: null,
                  materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                ),
              ),
              Expanded(
                child: Row(
                  children: [
                    Icon(Icons.timer, color: Colors.grey.shade400, size: 20),
                    const SizedBox(width: 8),
                    Text(
                      'Duration',
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: Colors.grey.shade600,
                      ),
                    ),
                  ],
                ),
              ),
              SizedBox(
                width: 32,
                child: Icon(Icons.close, size: 16, color: Colors.grey.shade400),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Padding(
            padding: const EdgeInsets.only(left: 48),
            child: Row(
              children: [
                Expanded(
                  child: Container(
                    height: 40,
                    decoration: BoxDecoration(
                      color: Colors.grey.shade100,
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: Colors.grey.shade300),
                    ),
                    child: TextField(
                      enabled: false,
                      controller: TextEditingController(text: '30'),
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        color: Colors.black54,
                      ),
                      decoration: const InputDecoration(
                        border: InputBorder.none,
                        contentPadding: EdgeInsets.symmetric(horizontal: 8, vertical: 8),
                        hintText: 'Minutes',
                        suffixText: 'min',
                        suffixStyle: TextStyle(color: Colors.grey, fontSize: 12),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Container(
                    height: 40,
                    decoration: BoxDecoration(
                      color: Colors.grey.shade100,
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: Colors.grey.shade300),
                    ),
                    child: TextField(
                      enabled: false,
                      controller: TextEditingController(text: hasDistance ? '5' : '200'),
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        color: Colors.black54,
                      ),
                      decoration: InputDecoration(
                        border: InputBorder.none,
                        contentPadding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
                        hintText: hasDistance ? 'Distance' : 'Calories',
                        suffixText: hasDistance ? 'km' : 'cal',
                        suffixStyle: const TextStyle(color: Colors.grey, fontSize: 12),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildIntervalSetPreview() {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              SizedBox(
                width: 48,
                child: Checkbox(
                  value: false,
                  onChanged: null,
                  materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                ),
              ),
              Expanded(
                child: Row(
                  children: [
                    Icon(Icons.loop, color: Colors.grey.shade400, size: 20),
                    const SizedBox(width: 8),
                    Text(
                      'HIIT Intervals',
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: Colors.grey.shade600,
                      ),
                    ),
                  ],
                ),
              ),
              SizedBox(
                width: 32,
                child: Icon(Icons.close, size: 16, color: Colors.grey.shade400),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Padding(
            padding: const EdgeInsets.only(left: 48),
            child: Column(
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Container(
                        height: 40,
                        decoration: BoxDecoration(
                          color: Colors.grey.shade100,
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(color: Colors.grey.shade300),
                        ),
                        child: TextField(
                          enabled: false,
                          controller: TextEditingController(text: '3'),
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            color: Colors.black54,
                          ),
                          decoration: const InputDecoration(
                            border: InputBorder.none,
                            contentPadding: EdgeInsets.symmetric(horizontal: 8, vertical: 8),
                            hintText: 'Rounds',
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Container(
                        height: 40,
                        decoration: BoxDecoration(
                          color: Colors.grey.shade100,
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(color: Colors.grey.shade300),
                        ),
                        child: TextField(
                          enabled: false,
                          controller: TextEditingController(text: '30'),
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            color: Colors.black54,
                          ),
                          decoration: const InputDecoration(
                            border: InputBorder.none,
                            contentPadding: EdgeInsets.symmetric(horizontal: 8, vertical: 8),
                            hintText: 'Work',
                            suffixText: 's',
                            suffixStyle: TextStyle(color: Colors.grey, fontSize: 12),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Container(
                        height: 40,
                        decoration: BoxDecoration(
                          color: Colors.grey.shade100,
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(color: Colors.grey.shade300),
                        ),
                        child: TextField(
                          enabled: false,
                          controller: TextEditingController(text: '15'),
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            color: Colors.black54,
                          ),
                          decoration: const InputDecoration(
                            border: InputBorder.none,
                            contentPadding: EdgeInsets.symmetric(horizontal: 8, vertical: 8),
                            hintText: 'Rest',
                            suffixText: 's',
                            suffixStyle: TextStyle(color: Colors.grey, fontSize: 12),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildGenericSetPreview() {
    return Padding(
      padding: const EdgeInsets.only(bottom: 4),
      child: Row(
        children: [
          SizedBox(
            width: 48,
            child: Checkbox(
              value: false,
              onChanged: null,
              materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
            ),
          ),
          Expanded(
            child: Wrap(
              spacing: 4,
              runSpacing: 4,
              children: widget.selectedMeasurements.map((m) {
                return Chip(
                  label: Text(m.displayName, style: const TextStyle(fontSize: 11)),
                  avatar: Icon(m.icon, size: 14),
                  labelPadding: const EdgeInsets.symmetric(horizontal: 4),
                  visualDensity: VisualDensity.compact,
                );
              }).toList(),
            ),
          ),
          SizedBox(
            width: 32,
            child: Icon(Icons.close, size: 16, color: Colors.grey.shade400),
          ),
        ],
      ),
    );
  }

  void _toggleMeasurement(MeasurementType measurement) {
    final newMeasurements = List<MeasurementType>.from(widget.selectedMeasurements);
    
    if (measurement == MeasurementType.none) {
      // If "None" is selected, clear all other selections
      if (newMeasurements.contains(MeasurementType.none)) {
        // Remove "None" - allow other selections
        newMeasurements.remove(MeasurementType.none);
      } else {
        // Select "None" and clear all others
        newMeasurements.clear();
        newMeasurements.add(MeasurementType.none);
      }
    } else {
      // For any other measurement, remove "None" if it exists
      newMeasurements.remove(MeasurementType.none);
      
      if (newMeasurements.contains(measurement)) {
        newMeasurements.remove(measurement);
      } else {
        newMeasurements.add(measurement);
      }
    }
    
    widget.onChanged(newMeasurements);
  }
}

class _MeasurementChip extends StatelessWidget {
  final MeasurementType measurement;
  final bool isSelected;
  final VoidCallback onTap;

  const _MeasurementChip({
    required this.measurement,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(20),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(
          color: isSelected 
              ? measurement.color.withOpacity(0.15)
              : Colors.grey.shade100,
          border: Border.all(
            color: isSelected ? measurement.color : Colors.grey.shade300,
            width: isSelected ? 2 : 1,
          ),
          borderRadius: BorderRadius.circular(20),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              measurement.icon,
              size: 18,
              color: isSelected ? measurement.color : Colors.grey.shade600,
            ),
            const SizedBox(width: 6),
            Text(
              measurement.displayName,
              style: TextStyle(
                color: isSelected ? measurement.color : Colors.grey.shade700,
                fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal,
                fontSize: 14,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
