/// Configuration class for exercise type metrics
///
/// Defines which fields are required/optional, their units, validators,
/// and how to calculate derived metrics for each exercise type.
class TypeConfig {
  /// List of field names that must be provided
  final List<String> requiredFields;
  
  /// List of optional field names that can be provided
  final List<String> optionalFields;
  
  /// Mapping of field names to their display units
  final Map<String, String> units;
  
  /// Mapping of field names to validation functions
  final Map<String, bool Function(dynamic)> validators;
  
  /// Mapping of derived metric names to calculation functions
  final Map<String, dynamic Function(Map<String, dynamic>)> derivedMetrics;
  
  /// Human-readable description of this exercise type
  final String description;

  const TypeConfig({
    required this.requiredFields,
    required this.optionalFields,
    required this.units,
    required this.validators,
    required this.derivedMetrics,
    required this.description,
  });

  /// Get all fields (required + optional)
  List<String> get allFields => [...requiredFields, ...optionalFields];

  /// Check if a field is required
  bool isRequiredField(String field) => requiredFields.contains(field);

  /// Check if a field is optional
  bool isOptionalField(String field) => optionalFields.contains(field);

  /// Get unit for a specific field
  String? getUnit(String field) => units[field];

  /// Validate a specific field value
  bool validateField(String field, dynamic value) {
    final validator = validators[field];
    if (validator == null) return true; // No validator means always valid
    return validator(value);
  }

  /// Calculate a derived metric using the provided data
  dynamic calculateDerivedMetric(String metric, Map<String, dynamic> data) {
    final calculator = derivedMetrics[metric];
    if (calculator == null) return null;
    return calculator(data);
  }

  /// Get all available derived metric names
  List<String> get derivedMetricNames => derivedMetrics.keys.toList();

  @override
  String toString() {
    return 'TypeConfig('
        'required: $requiredFields, '
        'optional: $optionalFields, '
        'description: $description)';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is TypeConfig &&
        other.requiredFields.toString() == requiredFields.toString() &&
        other.optionalFields.toString() == optionalFields.toString() &&
        other.units.toString() == units.toString() &&
        other.validators.toString() == validators.toString() &&
        other.derivedMetrics.toString() == derivedMetrics.toString() &&
        other.description == description;
  }

  @override
  int get hashCode {
    return requiredFields.hashCode ^
        optionalFields.hashCode ^
        units.hashCode ^
        validators.hashCode ^
        derivedMetrics.hashCode ^
        description.hashCode;
  }
}
