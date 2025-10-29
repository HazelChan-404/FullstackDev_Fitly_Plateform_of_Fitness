import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../models/exercise.dart' as exercise_model;
import '../../../models/metric_registry.dart';
import '../../../services/validation_service.dart';
import '../../../utils/derived_metrics.dart';

/// Dynamic form widget that renders fields based on ExerciseType using MetricRegistry
class SetFormWidget extends ConsumerStatefulWidget {
  final exercise_model.ExerciseType exerciseType;
  final Map<String, dynamic> initialData;
  final Function(String field, dynamic value) onChanged;
  final bool isEnabled;
  final bool showDerivedMetrics;

  const SetFormWidget({
    Key? key,
    required this.exerciseType,
    required this.initialData,
    required this.onChanged,
    this.isEnabled = true,
    this.showDerivedMetrics = true,
  }) : super(key: key);

  @override
  ConsumerState<SetFormWidget> createState() => _SetFormWidgetState();
}

class _SetFormWidgetState extends ConsumerState<SetFormWidget> {
  late Map<String, dynamic> _formData;
  Map<String, String?> _errors = {};
  Map<String, String?> _warnings = {};

  @override
  void initState() {
    super.initState();
    _formData = Map<String, dynamic>.from(widget.initialData);
    _validateForm();
  }

  @override
  void didUpdateWidget(SetFormWidget oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.initialData != widget.initialData) {
      _formData = Map<String, dynamic>.from(widget.initialData);
      _validateForm();
    }
  }

  void _validateForm() {
    if (!widget.isEnabled) return;

    final result = ValidationService.validateAll(widget.exerciseType, _formData);
    
    setState(() {
      _errors = {
        for (var error in result.errors) error.fieldName: error.message
      };
      _warnings = {
        for (var warning in result.warnings) warning.fieldName: warning.message
      };
    });
  }

  void _onFieldChanged(String field, dynamic value) {
    if (!widget.isEnabled) return;

    setState(() {
      _formData[field] = value;
    });
    
    widget.onChanged(field, value);
    _validateForm();
  }

  @override
  Widget build(BuildContext context) {
    final config = MetricRegistry.getConfig(widget.exerciseType);
    
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Required fields
        ...config.requiredFields.map((field) => _buildFieldInput(field, required: true)),
        
        // Optional fields
        if (config.optionalFields.isNotEmpty) ...[
          const SizedBox(height: 16),
          Text(
            'Optional Fields',
            style: Theme.of(context).textTheme.titleSmall?.copyWith(
              fontWeight: FontWeight.bold,
              color: Colors.grey.shade700,
            ),
          ),
          const SizedBox(height: 8),
          ...config.optionalFields.map((field) => _buildFieldInput(field, required: false)),
        ],
        
        // Derived metrics
        if (widget.showDerivedMetrics) ...[
          const SizedBox(height: 16),
          _buildDerivedMetrics(),
        ],
      ],
    );
  }

  Widget _buildFieldInput(String fieldName, {required bool required}) {
    final errorText = _errors[fieldName];
    final warningText = _warnings[fieldName];
    
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildInputField(fieldName, required: required),
          if (errorText != null) ...[
            const SizedBox(height: 4),
            Text(
              errorText,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: Colors.red.shade600,
              ),
            ),
          ],
          if (warningText != null) ...[
            const SizedBox(height: 4),
            Text(
              warningText,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: Colors.orange.shade600,
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildInputField(String fieldName, {required bool required}) {
    final unit = MetricRegistry.getUnit(widget.exerciseType, fieldName);
    final value = _formData[fieldName];
    
    switch (fieldName) {
      case 'weight':
        return _WeightInput(
          value: value as double?,
          unit: unit,
          onChanged: (value) => _onFieldChanged(fieldName, value),
          enabled: widget.isEnabled,
          required: required,
        );
      
      case 'reps':
        return _RepsInput(
          value: value as int?,
          onChanged: (value) => _onFieldChanged(fieldName, value),
          enabled: widget.isEnabled,
          required: required,
        );
      
      case 'duration':
        return _DurationInput(
          value: value as int?,
          unit: unit,
          onChanged: (value) => _onFieldChanged(fieldName, value),
          enabled: widget.isEnabled,
          required: required,
        );
      
      case 'distanceKm':
        return _DistanceInput(
          value: value as double?,
          unit: unit,
          onChanged: (value) => _onFieldChanged(fieldName, value),
          enabled: widget.isEnabled,
          required: required,
        );
      
      case 'heartRate':
        return _HeartRateInput(
          value: value as int?,
          onChanged: (value) => _onFieldChanged(fieldName, value),
          enabled: widget.isEnabled,
          required: required,
        );
      
      case 'powerWatts':
        return _PowerInput(
          value: value as double?,
          unit: unit,
          onChanged: (value) => _onFieldChanged(fieldName, value),
          enabled: widget.isEnabled,
          required: required,
        );
      
      case 'cadence':
        return _CadenceInput(
          value: value as int?,
          unit: unit,
          onChanged: (value) => _onFieldChanged(fieldName, value),
          enabled: widget.isEnabled,
          required: required,
        );
      
      case 'workSec':
        return _WorkSecInput(
          value: value as int?,
          onChanged: (value) => _onFieldChanged(fieldName, value),
          enabled: widget.isEnabled,
          required: required,
        );
      
      case 'restSec':
        return _RestSecInput(
          value: value as int?,
          onChanged: (value) => _onFieldChanged(fieldName, value),
          enabled: widget.isEnabled,
          required: required,
        );
      
      case 'rounds':
        return _RoundsInput(
          value: value as int?,
          onChanged: (value) => _onFieldChanged(fieldName, value),
          enabled: widget.isEnabled,
          required: required,
        );
      
      case 'holdType':
        return _HoldTypeSelector(
          value: value as String?,
          onChanged: (value) => _onFieldChanged(fieldName, value),
          enabled: widget.isEnabled,
          required: required,
        );
      
      default:
        return Text(
          'Unknown field: $fieldName',
          style: Theme.of(context).textTheme.bodySmall?.copyWith(
            color: Colors.red,
          ),
        );
    }
  }

  Widget _buildDerivedMetrics() {
    final derivedMetrics = MetricRegistry.getDerivedMetrics(widget.exerciseType);
    
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Derived Metrics',
          style: Theme.of(context).textTheme.titleSmall?.copyWith(
            fontWeight: FontWeight.bold,
            color: Colors.grey.shade700,
          ),
        ),
        const SizedBox(height: 8),
        ...derivedMetrics.map((metric) => _buildDerivedMetricDisplay(metric)),
      ],
    );
  }

  Widget _buildDerivedMetricDisplay(String metric) {
    dynamic value;
    
    switch (metric) {
      case 'volume':
        value = DerivedMetrics.calculateVolume(_formData['weight'] as double?, _formData['reps'] as int?);
        return _DerivedMetricDisplay(
          label: 'Volume',
          value: value,
          formatter: (v) => DerivedMetrics.formatVolume(v as double?),
        );
      
      case 'speedKmh':
        value = DerivedMetrics.calculateSpeed(_formData['distanceKm'] as double?, _formData['duration'] as int?);
        return _DerivedMetricDisplay(
          label: 'Speed',
          value: value,
          formatter: (v) => DerivedMetrics.formatSpeed(v as double?),
        );
      
      case 'paceMinPerKm':
        value = DerivedMetrics.calculatePace(_formData['distanceKm'] as double?, _formData['duration'] as int?);
        return _DerivedMetricDisplay(
          label: 'Pace',
          value: value,
          formatter: (v) => DerivedMetrics.formatPace(v as double?),
        );
      
      case 'totalWorkSec':
        value = DerivedMetrics.calculateTotalWorkSec(_formData['rounds'] as int?, _formData['workSec'] as int?);
        return _DerivedMetricDisplay(
          label: 'Total Work Time',
          value: value,
          formatter: (v) => v != null ? '${v}s' : 'N/A',
        );
      
      case 'totalDurationSec':
        value = DerivedMetrics.calculateTotalDurationSec(
          _formData['rounds'] as int?, 
          _formData['workSec'] as int?, 
          _formData['restSec'] as int?
        );
        return _DerivedMetricDisplay(
          label: 'Total Duration',
          value: value,
          formatter: (v) => v != null ? DerivedMetrics.formatDuration(v) : 'N/A',
        );
      
      case 'totalStretchTime':
        value = DerivedMetrics.calculateTotalStretchTime(_formData['duration'] as int?);
        return _DerivedMetricDisplay(
          label: 'Total Stretch Time',
          value: value,
          formatter: (v) => v != null ? DerivedMetrics.formatDuration(v) : 'N/A',
        );
      
      case 'totalReps':
        value = DerivedMetrics.calculateTotalReps(_formData['reps'] as int?);
        return _DerivedMetricDisplay(
          label: 'Total Reps',
          value: value,
          formatter: (v) => v?.toString() ?? 'N/A',
        );
      
      default:
        return Text(
          'Unknown metric: $metric',
          style: Theme.of(context).textTheme.bodySmall?.copyWith(
            color: Colors.red,
          ),
        );
    }
  }
}

/// Read-only display widget for derived metrics
class _DerivedMetricDisplay extends StatelessWidget {
  final String label;
  final dynamic value;
  final String Function(dynamic)? formatter;

  const _DerivedMetricDisplay({
    required this.label,
    required this.value,
    this.formatter,
  });

  @override
  Widget build(BuildContext context) {
    final displayValue = formatter?.call(value) ?? (value?.toString() ?? 'N/A');
    
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      margin: const EdgeInsets.only(bottom: 8),
      decoration: BoxDecoration(
        color: Colors.grey.shade50,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: Colors.grey.shade300),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
              fontWeight: FontWeight.w600,
              color: Colors.grey.shade700,
            ),
          ),
          Text(
            displayValue,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
              fontWeight: FontWeight.bold,
              color: Colors.blue.shade700,
            ),
          ),
        ],
      ),
    );
  }
}

/// Input widgets for different field types
class _WeightInput extends StatelessWidget {
  final double? value;
  final String? unit;
  final Function(double?) onChanged;
  final bool enabled;
  final bool required;

  const _WeightInput({
    required this.value,
    this.unit,
    required this.onChanged,
    required this.enabled,
    required this.required,
  });

  @override
  Widget build(BuildContext context) {
    final controller = TextEditingController(
      text: value != null ? value.toString() : '',
    );
    
    return TextField(
      controller: controller,
      enabled: enabled,
      keyboardType: const TextInputType.numberWithOptions(decimal: true),
      decoration: InputDecoration(
        labelText: required ? 'Weight *' : 'Weight',
        hintText: 'Enter weight',
        suffixText: unit ?? 'kg',
        border: const OutlineInputBorder(),
        enabledBorder: OutlineInputBorder(
          borderSide: BorderSide(color: enabled ? Colors.grey : Colors.grey.shade300),
        ),
      ),
      onChanged: (text) {
        final newValue = double.tryParse(text);
        onChanged(newValue);
      },
    );
  }
}

class _RepsInput extends StatelessWidget {
  final int? value;
  final Function(int?) onChanged;
  final bool enabled;
  final bool required;

  const _RepsInput({
    required this.value,
    required this.onChanged,
    required this.enabled,
    required this.required,
  });

  @override
  Widget build(BuildContext context) {
    final controller = TextEditingController(
      text: value != null ? value.toString() : '',
    );
    
    return TextField(
      controller: controller,
      enabled: enabled,
      keyboardType: TextInputType.number,
      decoration: InputDecoration(
        labelText: required ? 'Reps *' : 'Reps',
        hintText: 'Enter repetitions',
        border: const OutlineInputBorder(),
        enabledBorder: OutlineInputBorder(
          borderSide: BorderSide(color: enabled ? Colors.grey : Colors.grey.shade300),
        ),
      ),
      onChanged: (text) {
        final newValue = int.tryParse(text);
        onChanged(newValue);
      },
    );
  }
}

class _DurationInput extends StatelessWidget {
  final int? value;
  final String? unit;
  final Function(int?) onChanged;
  final bool enabled;
  final bool required;

  const _DurationInput({
    required this.value,
    this.unit,
    required this.onChanged,
    required this.enabled,
    required this.required,
  });

  @override
  Widget build(BuildContext context) {
    final controller = TextEditingController(
      text: value != null ? value.toString() : '',
    );
    
    return TextField(
      controller: controller,
      enabled: enabled,
      keyboardType: TextInputType.number,
      decoration: InputDecoration(
        labelText: required ? 'Duration *' : 'Duration',
        hintText: 'Enter duration',
        suffixText: unit ?? 'seconds',
        border: const OutlineInputBorder(),
        enabledBorder: OutlineInputBorder(
          borderSide: BorderSide(color: enabled ? Colors.grey : Colors.grey.shade300),
        ),
      ),
      onChanged: (text) {
        final newValue = int.tryParse(text);
        onChanged(newValue);
      },
    );
  }
}

class _DistanceInput extends StatelessWidget {
  final double? value;
  final String? unit;
  final Function(double?) onChanged;
  final bool enabled;
  final bool required;

  const _DistanceInput({
    required this.value,
    this.unit,
    required this.onChanged,
    required this.enabled,
    required this.required,
  });

  @override
  Widget build(BuildContext context) {
    final controller = TextEditingController(
      text: value != null ? value.toString() : '',
    );
    
    return TextField(
      controller: controller,
      enabled: enabled,
      keyboardType: const TextInputType.numberWithOptions(decimal: true),
      decoration: InputDecoration(
        labelText: required ? 'Distance *' : 'Distance',
        hintText: 'Enter distance',
        suffixText: unit ?? 'km',
        border: const OutlineInputBorder(),
        enabledBorder: OutlineInputBorder(
          borderSide: BorderSide(color: enabled ? Colors.grey : Colors.grey.shade300),
        ),
      ),
      onChanged: (text) {
        final newValue = double.tryParse(text);
        onChanged(newValue);
      },
    );
  }
}

class _HeartRateInput extends StatelessWidget {
  final int? value;
  final Function(int?) onChanged;
  final bool enabled;
  final bool required;

  const _HeartRateInput({
    required this.value,
    required this.onChanged,
    required this.enabled,
    required this.required,
  });

  @override
  Widget build(BuildContext context) {
    final controller = TextEditingController(
      text: value != null ? value.toString() : '',
    );
    
    return TextField(
      controller: controller,
      enabled: enabled,
      keyboardType: TextInputType.number,
      decoration: InputDecoration(
        labelText: required ? 'Heart Rate *' : 'Heart Rate',
        hintText: 'Enter heart rate',
        suffixText: 'bpm',
        border: const OutlineInputBorder(),
        enabledBorder: OutlineInputBorder(
          borderSide: BorderSide(color: enabled ? Colors.grey : Colors.grey.shade300),
        ),
      ),
      onChanged: (text) {
        final newValue = int.tryParse(text);
        onChanged(newValue);
      },
    );
  }
}

class _PowerInput extends StatelessWidget {
  final double? value;
  final String? unit;
  final Function(double?) onChanged;
  final bool enabled;
  final bool required;

  const _PowerInput({
    required this.value,
    this.unit,
    required this.onChanged,
    required this.enabled,
    required this.required,
  });

  @override
  Widget build(BuildContext context) {
    final controller = TextEditingController(
      text: value != null ? value.toString() : '',
    );
    
    return TextField(
      controller: controller,
      enabled: enabled,
      keyboardType: const TextInputType.numberWithOptions(decimal: true),
      decoration: InputDecoration(
        labelText: required ? 'Power *' : 'Power',
        hintText: 'Enter power',
        suffixText: unit ?? 'watts',
        border: const OutlineInputBorder(),
        enabledBorder: OutlineInputBorder(
          borderSide: BorderSide(color: enabled ? Colors.grey : Colors.grey.shade300),
        ),
      ),
      onChanged: (text) {
        final newValue = double.tryParse(text);
        onChanged(newValue);
      },
    );
  }
}

class _CadenceInput extends StatelessWidget {
  final int? value;
  final String? unit;
  final Function(int?) onChanged;
  final bool enabled;
  final bool required;

  const _CadenceInput({
    required this.value,
    this.unit,
    required this.onChanged,
    required this.enabled,
    required this.required,
  });

  @override
  Widget build(BuildContext context) {
    final controller = TextEditingController(
      text: value != null ? value.toString() : '',
    );
    
    return TextField(
      controller: controller,
      enabled: enabled,
      keyboardType: TextInputType.number,
      decoration: InputDecoration(
        labelText: required ? 'Cadence *' : 'Cadence',
        hintText: 'Enter cadence',
        suffixText: unit ?? 'rpm',
        border: const OutlineInputBorder(),
        enabledBorder: OutlineInputBorder(
          borderSide: BorderSide(color: enabled ? Colors.grey : Colors.grey.shade300),
        ),
      ),
      onChanged: (text) {
        final newValue = int.tryParse(text);
        onChanged(newValue);
      },
    );
  }
}

class _WorkSecInput extends StatelessWidget {
  final int? value;
  final Function(int?) onChanged;
  final bool enabled;
  final bool required;

  const _WorkSecInput({
    required this.value,
    required this.onChanged,
    required this.enabled,
    required this.required,
  });

  @override
  Widget build(BuildContext context) {
    final controller = TextEditingController(
      text: value != null ? value.toString() : '',
    );
    
    return TextField(
      controller: controller,
      enabled: enabled,
      keyboardType: TextInputType.number,
      decoration: InputDecoration(
        labelText: required ? 'Work Duration *' : 'Work Duration',
        hintText: 'Enter work duration',
        suffixText: 'seconds',
        border: const OutlineInputBorder(),
        enabledBorder: OutlineInputBorder(
          borderSide: BorderSide(color: enabled ? Colors.grey : Colors.grey.shade300),
        ),
      ),
      onChanged: (text) {
        final newValue = int.tryParse(text);
        onChanged(newValue);
      },
    );
  }
}

class _RestSecInput extends StatelessWidget {
  final int? value;
  final Function(int?) onChanged;
  final bool enabled;
  final bool required;

  const _RestSecInput({
    required this.value,
    required this.onChanged,
    required this.enabled,
    required this.required,
  });

  @override
  Widget build(BuildContext context) {
    final controller = TextEditingController(
      text: value != null ? value.toString() : '',
    );
    
    return TextField(
      controller: controller,
      enabled: enabled,
      keyboardType: TextInputType.number,
      decoration: InputDecoration(
        labelText: required ? 'Rest Duration *' : 'Rest Duration',
        hintText: 'Enter rest duration',
        suffixText: 'seconds',
        border: const OutlineInputBorder(),
        enabledBorder: OutlineInputBorder(
          borderSide: BorderSide(color: enabled ? Colors.grey : Colors.grey.shade300),
        ),
      ),
      onChanged: (text) {
        final newValue = int.tryParse(text);
        onChanged(newValue);
      },
    );
  }
}

class _RoundsInput extends StatelessWidget {
  final int? value;
  final Function(int?) onChanged;
  final bool enabled;
  final bool required;

  const _RoundsInput({
    required this.value,
    required this.onChanged,
    required this.enabled,
    required this.required,
  });

  @override
  Widget build(BuildContext context) {
    final controller = TextEditingController(
      text: value != null ? value.toString() : '',
    );
    
    return TextField(
      controller: controller,
      enabled: enabled,
      keyboardType: TextInputType.number,
      decoration: InputDecoration(
        labelText: required ? 'Rounds *' : 'Rounds',
        hintText: 'Enter number of rounds',
        border: const OutlineInputBorder(),
        enabledBorder: OutlineInputBorder(
          borderSide: BorderSide(color: enabled ? Colors.grey : Colors.grey.shade300),
        ),
      ),
      onChanged: (text) {
        final newValue = int.tryParse(text);
        onChanged(newValue);
      },
    );
  }
}

class _HoldTypeSelector extends StatelessWidget {
  final String? value;
  final Function(String?) onChanged;
  final bool enabled;
  final bool required;

  const _HoldTypeSelector({
    required this.value,
    required this.onChanged,
    required this.enabled,
    required this.required,
  });

  @override
  Widget build(BuildContext context) {
    return DropdownButtonFormField<String>(
      value: value,
      onChanged: enabled ? onChanged : null,
      decoration: InputDecoration(
        labelText: required ? 'Hold Type *' : 'Hold Type',
        hintText: 'Select hold type',
        border: const OutlineInputBorder(),
        enabledBorder: OutlineInputBorder(
          borderSide: BorderSide(color: enabled ? Colors.grey : Colors.grey.shade300),
        ),
      ),
      items: const [
        DropdownMenuItem(value: 'static', child: Text('Static')),
        DropdownMenuItem(value: 'dynamic', child: Text('Dynamic')),
      ],
    );
  }
}
