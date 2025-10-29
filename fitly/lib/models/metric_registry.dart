import 'exercise.dart';
import 'type_config.dart';

/// Centralized registry for exercise type configurations
///
/// Provides type-safe field definitions, validators, and derived metric
/// calculations for all supported exercise types.
class MetricRegistry {
  static final Map<ExerciseType, TypeConfig> _registry = {
    ExerciseType.strength: TypeConfig(
      requiredFields: ['weight', 'reps'],
      optionalFields: [],
      units: {'weight': 'kg'},
      validators: {
        'weight': (value) => value != null && value > 0,
        'reps': (value) => value != null && value > 0 && value < 1000,
      },
      derivedMetrics: {
        'volume': (data) {
          final weight = data['weight'] as double?;
          final reps = data['reps'] as int?;
          if (weight == null || reps == null || reps <= 0) return null;
          return weight * reps;
        },
      },
      description: 'Track sets, reps, and weight for resistance exercises',
    ),

    ExerciseType.bodyweight: TypeConfig(
      requiredFields: ['reps'],
      optionalFields: [],
      units: {},
      validators: {
        'reps': (value) => value != null && value > 0 && value < 1000,
      },
      derivedMetrics: {
        'totalReps': (data) => data['reps'] as int?,
      },
      description: 'Track reps and sets for bodyweight movements',
    ),

    ExerciseType.cardio: TypeConfig(
      requiredFields: ['duration'],
      optionalFields: ['distanceKm', 'heartRate', 'powerWatts', 'cadence'],
      units: {
        'duration': 'sec',
        'distanceKm': 'km',
        'heartRate': 'bpm',
        'powerWatts': 'watts',
        'cadence': 'rpm',
      },
      validators: {
        'duration': (value) => value != null && value > 0,
        'distanceKm': (value) => value == null || value > 0,
        'heartRate': (value) => value == null || (value >= 40 && value <= 220),
        'powerWatts': (value) => value == null || value >= 0,
        'cadence': (value) => value == null || value >= 0,
      },
      derivedMetrics: {
        'speedKmh': (data) {
          final distanceKm = data['distanceKm'] as double?;
          final duration = data['duration'] as int?;
          if (distanceKm == null || duration == null || duration <= 0) return null;
          return distanceKm / (duration / 3600);
        },
        'paceMinPerKm': (data) {
          final distanceKm = data['distanceKm'] as double?;
          final duration = data['duration'] as int?;
          if (distanceKm == null || distanceKm <= 0 || duration == null) return null;
          return (duration / 60) / distanceKm;
        },
      },
      description: 'Track duration, distance, heart rate, power, and cadence',
    ),

    ExerciseType.hiit: TypeConfig(
      requiredFields: ['duration', 'workSec', 'restSec', 'rounds'],
      optionalFields: ['reps'], // Average reps per round
      units: {
        'duration': 'sec',
        'workSec': 'sec',
        'restSec': 'sec',
        'rounds': 'count',
        'reps': 'count',
      },
      validators: {
        'duration': (value) => value != null && value > 0,
        'workSec': (value) => value != null && value > 0,
        'restSec': (value) => value != null && value >= 0,
        'rounds': (value) => value != null && value > 0 && value < 100,
        'reps': (value) => value == null || value >= 0,
      },
      derivedMetrics: {
        'totalWorkSec': (data) {
          final rounds = data['rounds'] as int?;
          final workSec = data['workSec'] as int?;
          if (rounds == null || workSec == null) return null;
          return rounds * workSec;
        },
        'totalDurationSec': (data) {
          final rounds = data['rounds'] as int?;
          final workSec = data['workSec'] as int?;
          final restSec = data['restSec'] as int?;
          if (rounds == null || workSec == null || restSec == null) return null;
          return rounds * (workSec + restSec);
        },
      },
      description: 'Track intervals, work/rest periods, and rounds',
    ),

    ExerciseType.stretch: TypeConfig(
      requiredFields: ['duration'],
      optionalFields: ['holdType'],
      units: {
        'duration': 'sec',
        'holdType': 'type',
      },
      validators: {
        'duration': (value) => value != null && value > 0,
        'holdType': (value) => value == null || ['static', 'dynamic'].contains(value),
      },
      derivedMetrics: {
        'totalStretchTime': (data) => data['duration'] as int?,
      },
      description: 'Track duration and hold type (static/dynamic)',
    ),

    ExerciseType.timeOnly: TypeConfig(
      requiredFields: ['duration'],
      optionalFields: [],
      units: {
        'duration': 'sec',
      },
      validators: {
        'duration': (value) => value != null && value > 0,
      },
      derivedMetrics: {
        'totalTime': (data) => data['duration'] as int?,
      },
      description: 'Track duration only',
    ),
  };

  /// Get configuration for a specific exercise type
  static TypeConfig getConfig(ExerciseType type) => _registry[type]!;

  /// Get required fields for an exercise type
  static List<String> getRequiredFields(ExerciseType type) => _registry[type]!.requiredFields;

  /// Get optional fields for an exercise type
  static List<String> getOptionalFields(ExerciseType type) => _registry[type]!.optionalFields;

  /// Validate a field value for a specific exercise type
  static bool validateField(ExerciseType type, String field, dynamic value) {
    return _registry[type]!.validateField(field, value);
  }

  /// Get unit for a specific field of an exercise type
  static String? getUnit(ExerciseType type, String field) => _registry[type]!.getUnit(field);

  /// Calculate a derived metric using exercise type and provided data
  static dynamic computeDerivedMetric(ExerciseType type, String metric, Map<String, dynamic> data) {
    return _registry[type]!.calculateDerivedMetric(metric, data);
  }

  /// Check if a field is required for an exercise type
  static bool isRequiredField(ExerciseType type, String field) => _registry[type]!.isRequiredField(field);

  /// Check if a field is optional for an exercise type
  static bool isOptionalField(ExerciseType type, String field) => _registry[type]!.isOptionalField(field);

  /// Get all fields (required + optional) for an exercise type
  static List<String> getAllFields(ExerciseType type) => _registry[type]!.allFields;

  /// Get available derived metric names for an exercise type
  static List<String> getDerivedMetrics(ExerciseType type) => _registry[type]!.derivedMetricNames;

  /// Get description for an exercise type
  static String getTypeDescription(ExerciseType type) => _registry[type]!.description;

  /// Validate that all required fields are present in the data
  static bool hasRequiredFields(ExerciseType type, Map<String, dynamic> data) {
    final requiredFields = getRequiredFields(type);
    return requiredFields.every((field) => data.containsKey(field) && data[field] != null);
  }

  /// Get all available exercise types
  static List<ExerciseType> getAllExerciseTypes() => ExerciseType.values;

  /// Check if an exercise type is supported
  static bool isSupported(ExerciseType type) => _registry.containsKey(type);
}
