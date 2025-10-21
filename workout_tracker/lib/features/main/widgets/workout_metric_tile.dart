import 'package:flutter/material.dart';

/// A tile widget for displaying a single workout metric
/// 
/// Shows an icon, value, and optional unit with a label.
/// Can display a loading state with a shimmer effect.
class WorkoutMetricTile extends StatelessWidget {
  const WorkoutMetricTile({
    super.key,
    required this.icon,
    required this.value,
    required this.label,
    required this.color,
    this.unit,
    this.isLoading = false,
  });

  /// Icon to display for the metric
  final IconData icon;

  /// Formatted value to display
  final String value;

  /// Label describing the metric
  final String label;

  /// Color theme for the metric
  final Color color;

  /// Optional unit to display after the value
  final String? unit;

  /// Whether to show loading state
  final bool isLoading;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      child: Card(
        elevation: 0,
        shape: RoundedRectangleBorder(
          side: BorderSide(color: Colors.grey.shade300),
          borderRadius: const BorderRadius.all(Radius.circular(8)),
        ),
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icon(
                    icon,
                    color: isLoading ? Colors.grey.shade400 : color,
                    size: 24,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: isLoading
                        ? const SizedBox(
                            width: 16,
                            height: 16,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : Text(
                            _getDisplayValue(),
                            style: const TextStyle(
                              fontSize: 24,
                              fontWeight: FontWeight.bold,
                            ),
                            overflow: TextOverflow.ellipsis,
                          ),
                  ),
                ],
              ),
              const SizedBox(height: 4),
              Text(
                label,
                style: TextStyle(
                  fontSize: 12,
                  color: Colors.grey.shade600,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  /// Returns the display value with optional unit
  String _getDisplayValue() {
    if (isLoading) {
      return '';
    }
    
    if (unit != null) {
      return '$value $unit';
    }
    
    return value;
  }
}
