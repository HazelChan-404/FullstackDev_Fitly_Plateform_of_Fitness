import 'package:flutter/material.dart';
import '../../../services/unit_converter.dart';
import '../../../models/weight_unit.dart';
import '../../../models/distance_unit.dart';

/// Distance input widget with unit support
class DistanceInput extends StatefulWidget {
  final double? value;
  final DistanceUnit unit;
  final Function(double?) onChanged;
  final bool enabled;
  final String? label;
  final bool required;

  const DistanceInput({
    Key? key,
    required this.value,
    required this.unit,
    required this.onChanged,
    this.enabled = true,
    this.label,
    this.required = false,
  }) : super(key: key);

  @override
  State<DistanceInput> createState() => _DistanceInputState();
}

class _DistanceInputState extends State<DistanceInput> {
  late TextEditingController _controller;
  late DistanceUnit _currentUnit;

  @override
  void initState() {
    super.initState();
    _currentUnit = widget.unit;
    _controller = TextEditingController(
      text: widget.value != null ? widget.value.toString() : '',
    );
  }

  @override
  void didUpdateWidget(DistanceInput oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.value != widget.value || oldWidget.unit != widget.unit) {
      _currentUnit = widget.unit;
      _controller.text = widget.value?.toString() ?? '';
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: TextField(
            controller: _controller,
            enabled: widget.enabled,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            decoration: InputDecoration(
              labelText: widget.label ?? (widget.required ? 'Distance *' : 'Distance'),
              hintText: 'Enter distance',
              border: const OutlineInputBorder(),
              enabledBorder: OutlineInputBorder(
                borderSide: BorderSide(color: widget.enabled ? Colors.grey : Colors.grey.shade300),
              ),
            ),
            onChanged: (text) {
              final newValue = double.tryParse(text);
              widget.onChanged(newValue);
            },
          ),
        ),
        const SizedBox(width: 8),
        Container(
          decoration: BoxDecoration(
            color: Colors.grey.shade100,
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: Colors.grey.shade300),
          ),
          child: DropdownButton<DistanceUnit>(
            value: _currentUnit,
            onChanged: widget.enabled ? (unit) {
              setState(() {
                _currentUnit = unit;
              });
              // Convert value to new unit
              if (widget.value != null) {
                final convertedValue = _convertDistance(widget.value!, widget.unit, unit);
                widget.onChanged(convertedValue);
                _controller.text = convertedValue.toString();
              }
            } : null,
            items: DistanceUnit.values.map((unit) {
              return DropdownMenuItem(
                value: unit,
                child: Text(unit.displayName),
              );
            }).toList(),
          ),
        ),
      ],
    );
  }

  double _convertDistance(double value, DistanceUnit from, DistanceUnit to) {
    if (from == to) return value;
    
    // Convert to km first, then to target unit
    final kmValue = from == DistanceUnit.km ? value : UnitConverter.miToKm(value);
    return to == DistanceUnit.km ? kmValue : UnitConverter.kmToMi(kmValue);
  }
}

/// Heart rate input widget
class HeartRateInput extends StatelessWidget {
  final int? value;
  final Function(int?) onChanged;
  final bool enabled;
  final String? label;
  final bool required;

  const HeartRateInput({
    Key? key,
    required this.value,
    required this.onChanged,
    this.enabled = true,
    this.label,
    this.required = false,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final controller = TextEditingController(
      text: value != null ? value.toString() : '',
    );
    
    return TextField(
      controller: controller,
      enabled: widget.enabled,
      keyboardType: TextInputType.number,
      decoration: InputDecoration(
        labelText: widget.label ?? (widget.required ? 'Heart Rate *' : 'Heart Rate'),
        hintText: 'Enter heart rate',
        suffixText: 'bpm',
        border: const OutlineInputBorder(),
        enabledBorder: OutlineInputBorder(
          borderSide: BorderSide(color: widget.enabled ? Colors.grey : Colors.grey.shade300),
        ),
      ),
      onChanged: (text) {
        final newValue = int.tryParse(text);
        widget.onChanged(newValue);
      },
    );
  }
}

/// Power input widget
class PowerInput extends StatelessWidget {
  final double? value;
  final Function(double?) onChanged;
  final bool enabled;
  final String? label;
  final bool required;

  const PowerInput({
    Key? key,
    required this.value,
    required this.onChanged,
    this.enabled = true,
    this.label,
    this.required = false,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final controller = TextEditingController(
      text: value != null ? value.toString() : '',
    );
    
    return TextField(
      controller: controller,
      enabled: widget.enabled,
      keyboardType: const TextInputType.numberWithOptions(decimal: true),
      decoration: InputDecoration(
        labelText: widget.label ?? (widget.required ? 'Power *' : 'Power'),
        hintText: 'Enter power',
        suffixText: 'watts',
        border: const OutlineInputBorder(),
        enabledBorder: OutlineInputBorder(
          borderSide: BorderSide(color: widget.enabled ? Colors.grey : Colors.grey.shade300),
        ),
      ),
      onChanged: (text) {
        final newValue = double.tryParse(text);
        widget.onChanged(newValue);
      },
    );
  }
}

/// Cadence input widget
class CadenceInput extends StatelessWidget {
  final int? value;
  final Function(int?) onChanged;
  final bool enabled;
  final String? label;
  final bool required;

  const CadenceInput({
    Key? key,
    required this.value,
    required this.onChanged,
    this.enabled = true,
    this.label,
    this.required = false,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final controller = TextEditingController(
      text: value != null ? value.toString() : '',
    );
    
    return TextField(
      controller: controller,
      enabled: widget.enabled,
      keyboardType: TextInputType.number,
      decoration: InputDecoration(
        labelText: widget.label ?? (widget.required ? 'Cadence *' : 'Cadence'),
        hintText: 'Enter cadence',
        suffixText: 'rpm',
        border: const OutlineInputBorder(),
        enabledBorder: OutlineInputBorder(
          borderSide: BorderSide(color: widget.enabled ? Colors.grey : Colors.grey.shade300),
        ),
      ),
      onChanged: (text) {
        final newValue = int.tryParse(text);
        widget.onChanged(newValue);
      },
    );
  }
}

/// Work duration input widget for HIIT intervals
class WorkSecInput extends StatelessWidget {
  final int? value;
  final Function(int?) onChanged;
  final bool enabled;
  final String? label;
  final bool required;

  const WorkSecInput({
    Key? key,
    required this.value,
    required this.onChanged,
    this.enabled = true,
    this.label,
    this.required = false,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final controller = TextEditingController(
      text: value != null ? value.toString() : '',
    );
    
    return TextField(
      controller: controller,
      enabled: widget.enabled,
      keyboardType: TextInputType.number,
      decoration: InputDecoration(
        labelText: widget.label ?? (widget.required ? 'Work Duration *' : 'Work Duration'),
        hintText: 'Enter work duration',
        suffixText: 'seconds',
        border: const OutlineInputBorder(),
        enabledBorder: OutlineInputBorder(
          borderSide: BorderSide(color: widget.enabled ? Colors.grey : Colors.grey.shade300),
        ),
      ),
      onChanged: (text) {
        final newValue = int.tryParse(text);
        widget.onChanged(newValue);
      },
    );
  }
}

/// Rest duration input widget for HIIT intervals
class RestSecInput extends StatelessWidget {
  final int? value;
  final Function(int?) onChanged;
  final bool enabled;
  final String? label;
  final bool required;

  const RestSecInput({
    Key? key,
    required this.value,
    required this.onChanged,
    this.enabled = true,
    this.label,
    this.required = false,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final controller = TextEditingController(
      text: value != null ? value.toString() : '',
    );
    
    return TextField(
      controller: controller,
      enabled: widget.enabled,
      keyboardType: TextInputType.number,
      decoration: InputDecoration(
        labelText: widget.label ?? (widget.required ? 'Rest Duration *' : 'Rest Duration'),
        hintText: 'Enter rest duration',
        suffixText: 'seconds',
        border: const OutlineInputBorder(),
        enabledBorder: OutlineInputBorder(
          borderSide: BorderSide(color: widget.enabled ? Colors.grey : Colors.grey.shade300),
        ),
      ),
      onChanged: (text) {
        final newValue = int.tryParse(text);
        widget.onChanged(newValue);
      },
    );
  }
}

/// Rounds input widget for HIIT intervals
class RoundsInput extends StatelessWidget {
  final int? value;
  final Function(int?) onChanged;
  final bool enabled;
  final String? label;
  final bool required;

  const RoundsInput({
    Key? key,
    required this.value,
    required this.onChanged,
    this.enabled = true,
    this.label,
    this.required = false,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final controller = TextEditingController(
      text: value != null ? value.toString() : '',
    );
    
    return TextField(
      controller: controller,
      enabled: widget.enabled,
      keyboardType: TextInputType.number,
      decoration: InputDecoration(
        labelText: widget.label ?? (widget.required ? 'Rounds *' : 'Rounds'),
        hintText: 'Enter number of rounds',
        border: const OutlineInputBorder(),
        enabledBorder: OutlineInputBorder(
          borderSide: BorderSide(color: widget.enabled ? Colors.grey : Colors.grey.shade300),
        ),
      ),
      onChanged: (text) {
        final newValue = int.tryParse(text);
        widget.onChanged(newValue);
      },
    );
  }
}

/// Hold type selector widget for stretch exercises
class HoldTypeSelector extends StatelessWidget {
  final String? value;
  final Function(String?) onChanged;
  final bool enabled;
  final String? label;
  final bool required;

  const HoldTypeSelector({
    Key? key,
    required this.value,
    required this.onChanged,
    this.enabled = true,
    this.label,
    this.required = false,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return DropdownButtonFormField<String>(
      value: value,
      onChanged: widget.enabled ? onChanged : null,
      decoration: InputDecoration(
        labelText: widget.label ?? (widget.required ? 'Hold Type *' : 'Hold Type'),
        hintText: 'Select hold type',
        border: const OutlineInputBorder(),
        enabledBorder: OutlineInputBorder(
          borderSide: BorderSide(color: widget.enabled ? Colors.grey : Colors.grey.shade300),
        ),
      ),
      items: const [
        DropdownMenuItem(value: 'static', child: Text('Static')),
        DropdownMenuItem(value: 'dynamic', child: Text('Dynamic')),
      ],
    );
  }
}
