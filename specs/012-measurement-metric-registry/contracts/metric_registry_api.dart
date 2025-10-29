/// Metric Registry API Contract
/// 
/// Defines the interface for the centralized metric registry system
/// that provides type-specific field configurations, validation rules,
/// and derived metric calculations for all exercise types.
/// 
/// This contract serves as the single source of truth for exercise
/// type behavior and ensures consistency across the application.

// TODO: Update import to correct path when implementing
// import 'package:fitly/models/exercise.dart';

// Temporary enum definition for contract
enum ExerciseType {
  strength,
  bodyweight,
  cardio,
  hiit,
  stretch;
  
  String get displayName {
    switch (this) {
      case ExerciseType.strength:
        return 'Strength / Resistance';
      case ExerciseType.bodyweight:
        return 'Bodyweight';
      case ExerciseType.cardio:
        return 'Cardio';
      case ExerciseType.hiit:
        return 'HIIT';
      case ExerciseType.stretch:
        return 'Stretch';
    }
  }
}

/// Metric Registry API
/// 
/// Central configuration system that maps exercise types to their
/// allowed fields, validation rules, units, and derived metrics.
abstract class IMetricRegistry {
  /// Get the complete configuration for a given exercise type
  /// 
  /// [type] The exercise type to get configuration for
  /// Returns [TypeConfig] containing all type-specific settings
  /// 
  /// Throws [ArgumentError] if exercise type is not supported
  TypeConfig getConfig(ExerciseType type);

  /// Get list of required field names for the given exercise type
  /// 
  /// [type] The exercise type to get required fields for
  /// Returns list of field names that must be present for valid data
  /// 
  /// Example: ['weight', 'reps'] for strength exercises
  List<String> getRequiredFields(ExerciseType type);

  /// Get list of optional field names for the given exercise type
  /// 
  /// [type] The exercise type to get optional fields for
  /// Returns list of field names that may be present but are not required
  /// 
  /// Example: ['distanceKm', 'heartRate'] for cardio exercises
  List<String> getOptionalFields(ExerciseType type);

  /// Validate a single field value for the given exercise type
  /// 
  /// [type] The exercise type context
  /// [fieldName] The name of the field to validate
  /// [value] The value to validate
  /// 
  /// Returns true if the value is valid for the field and type
  /// Returns false if the value is invalid or field is not supported
  /// 
  /// Examples:
  /// - validateField(ExerciseType.cardio, 'heartRate', 165) → true
  /// - validateField(ExerciseType.cardio, 'heartRate', 300) → false
  /// - validateField(ExerciseType.strength, 'weight', -5) → false
  bool validateField(ExerciseType type, String fieldName, dynamic value);

  /// Get the canonical unit for a field of the given exercise type
  /// 
  /// [type] The exercise type context
  /// [fieldName] The name of the field to get unit for
  /// 
  /// Returns unit string (e.g., 'kg', 'km', 'sec', 'bpm')
  /// Returns null if field is not supported or has no unit
  /// 
  /// Examples:
  /// - getUnit(ExerciseType.cardio, 'distanceKm') → 'km'
  /// - getUnit(ExerciseType.strength, 'weight') → 'kg'
  /// - getUnit(ExerciseType.hiit, 'workSec') → 'sec'
  String? getUnit(ExerciseType type, String fieldName);

  /// Calculate a derived metric for the given exercise type and data
  /// 
  /// [type] The exercise type context
  /// [metricName] The name of the derived metric to calculate
  /// [data] Map containing field data for the calculation
  /// 
  /// Returns the calculated metric value or null if calculation is not possible
  /// 
  /// Common derived metrics:
  /// - 'volume': weight × reps (strength)
  /// - 'paceKmh': distance / time (cardio)
  /// - 'totalWorkSec': rounds × workSec (HIIT)
  /// 
  /// Example:
  /// ```dart
  /// final data = {'weight': 50.0, 'reps': 10};
  /// final volume = computeDerivedMetric(ExerciseType.strength, 'volume', data);
  /// // Returns: 500.0
  /// ```
  dynamic computeDerivedMetric(
    ExerciseType type,
    String metricName,
    Map<String, dynamic> data,
  );

  /// Check if a field is required for the given exercise type
  /// 
  /// [type] The exercise type context
  /// [fieldName] The name of the field to check
  /// 
  /// Returns true if the field is required for the exercise type
  /// Returns false if the field is optional or not supported
  bool isRequiredField(ExerciseType type, String fieldName);

  /// Check if a field is optional for the given exercise type
  /// 
  /// [type] The exercise type context
  /// [fieldName] The name of the field to check
  /// 
  /// Returns true if the field is optional for the exercise type
  /// Returns false if the field is required or not supported
  bool isOptionalField(ExerciseType type, String fieldName);

  /// Get all available field names for the given exercise type
  /// 
  /// [type] The exercise type to get all fields for
  /// 
  /// Returns combined list of required and optional fields
  /// 
  /// Example for cardio: ['duration', 'distanceKm', 'heartRate', 'powerWatts', 'cadence']
  List<String> getAllFields(ExerciseType type);

  /// Get all available derived metric names for the given exercise type
  /// 
  /// [type] The exercise type to get derived metrics for
  /// 
  /// Returns list of metric names that can be calculated
  /// 
  /// Example for strength: ['volume']
  /// Example for cardio: ['paceKmh', 'avgHeartRate']
  /// Example for HIIT: ['totalWorkSec', 'totalDurationSec']
  List<String> getDerivedMetrics(ExerciseType type);

  /// Validate that all required fields are present in the data
  /// 
  /// [type] The exercise type context
  /// [data] Map containing field data to validate
  /// 
  /// Returns true if all required fields are present and non-null
  /// Returns false if any required field is missing or null
  /// 
  /// This is a convenience method that checks presence only,
  /// not validity of individual values. Use [validateField] for
  /// value validation.
  bool hasRequiredFields(ExerciseType type, Map<String, dynamic> data);

  /// Get a description of the exercise type for UI display
  /// 
  /// [type] The exercise type to get description for
  /// 
  /// Returns human-readable description of what the exercise type tracks
  /// 
  /// Examples:
  /// - strength: "Track sets, reps, and weight for resistance exercises"
  /// - cardio: "Track duration, distance, and heart rate"
  /// - hiit: "Track intervals, work/rest periods, and rounds"
  String getTypeDescription(ExerciseType type);
}

/// Configuration for a specific exercise type
/// 
/// Contains all the information needed to handle data entry,
/// validation, and display for a particular exercise type.
class TypeConfig {
  /// List of field names that must be present for valid data
  final List<String> requiredFields;
  
  /// List of field names that may be present but are not required
  final List<String> optionalFields;
  
  /// Mapping of field names to their canonical units
  final Map<String, String> units;
  
  /// Mapping of field names to validation functions
  /// Each function takes a value and returns true if valid
  final Map<String, bool Function(dynamic)> validators;
  
  /// Mapping of derived metric names to calculation functions
  /// Each function takes a data map and returns the calculated value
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

  /// Get all field names (required + optional)
  List<String> get allFields => [...requiredFields, ...optionalFields];

  /// Check if a field is required
  bool isRequiredField(String field) => requiredFields.contains(field);

  /// Check if a field is optional
  bool isOptionalField(String field) => optionalFields.contains(field);

  /// Check if a field is supported (required or optional)
  bool isSupportedField(String field) => allFields.contains(field);

  /// Get the unit for a field
  String? getUnit(String field) => units[field];

  /// Get the validator for a field
  bool Function(dynamic)? getValidator(String field) => validators[field];

  /// Get the derived metric calculator for a metric
  dynamic Function(Map<String, dynamic>)? getDerivedMetric(String metric) => 
    derivedMetrics[metric];

  @override
  String toString() {
    return 'TypeConfig('
        'requiredFields: $requiredFields, '
        'optionalFields: $optionalFields, '
        'units: $units, '
        'derivedMetrics: ${derivedMetrics.keys.toList()})';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is TypeConfig &&
        requiredFields.listEquals(other.requiredFields) &&
        optionalFields.listEquals(other.optionalFields) &&
        units.mapEquals(other.units) &&
        derivedMetrics.keys.toSet().toList().listEquals(other.derivedMetrics.keys.toList());
  }

  @override
  int get hashCode {
    return Object.hash(
      requiredFields,
      optionalFields,
      units,
      derivedMetrics.keys,
    );
  }
}

/// Extension to add list comparison support
extension ListEquality<T> on List<T> {
  bool listEquals(List<T> other) {
    if (length != other.length) return false;
    for (int i = 0; i < length; i++) {
      if (this[i] != other[i]) return false;
    }
    return true;
  }
}

/// Extension to add map comparison support  
extension MapEquality<K, V> on Map<K, V> {
  bool mapEquals(Map<K, V> other) {
    if (length != other.length) return false;
    for (final entry in entries) {
      if (other[entry.key] != entry.value) return false;
    }
    return true;
  }
}
