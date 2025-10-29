/// Validation Service Contract
/// 
/// Defines the interface for comprehensive validation of workout set data.
/// Provides cross-field validation, consistency checks, and detailed
/// validation results with errors and warnings.
/// 
/// This service complements the field-level validation in MetricRegistry
/// by providing more sophisticated validation rules and user-friendly feedback.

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

/// Validation Service API
/// 
/// Provides comprehensive validation for workout set data including
/// required field presence, value ranges, and cross-field consistency.
abstract class IValidationService {
  /// Validate that all required fields are present for the given exercise type
  /// 
  /// [type] The exercise type context
  /// [data] Map containing field data to validate
  /// 
  /// Returns [ValidationResult] with missing field errors if any required fields are absent
  /// Returns success if all required fields are present
  /// 
  /// Examples:
  /// - validateRequired(ExerciseType.strength, {'reps': 10}) → error (weight missing)
  /// - validateRequired(ExerciseType.cardio, {'duration': 1800}) → success
  ValidationResult validateRequired(ExerciseType type, Map<String, dynamic> data);

  /// Validate that field values are within acceptable ranges
  /// 
  /// [type] The exercise type context
  /// [data] Map containing field data to validate
  /// 
  /// Returns [ValidationResult] with range validation errors
  /// Checks include:
  /// - Positive values for weight, distance, duration
  /// - Reasonable ranges for heart rate, power, cadence
  /// - Valid ranges for HIIT intervals and rounds
  /// 
  /// Examples:
  /// - validateRanges(ExerciseType.cardio, {'heartRate': 300}) → error (HR too high)
  /// - validateRanges(ExerciseType.strength, {'weight': -5}) → error (negative weight)
  /// - validateRanges(ExerciseType.hiit, {'rounds': 150}) → error (too many rounds)
  ValidationResult validateRanges(ExerciseType type, Map<String, dynamic> data);

  /// Validate data consistency across related fields
  /// 
  /// [type] The exercise type context
  /// [data] Map containing field data to validate
  /// 
  /// Returns [ValidationResult] with consistency warnings/errors
  /// Checks include:
  /// - Pace consistency (distance vs duration for cardio)
  /// - Work:rest ratio reasonableness for HIIT
  /// - Missing optional fields that would enable derived metrics
  /// - Unusual value combinations
  /// 
  /// Examples:
  /// - validateConsistency(ExerciseType.cardio, {'distance': 1.0, 'duration': 60}) → warning (very fast pace)
  /// - validateConsistency(ExerciseType.hiit, {'workSec': 30, 'restSec': 300}) → warning (long rest)
  ValidationResult validateConsistency(ExerciseType type, Map<String, dynamic> data);

  /// Perform comprehensive validation combining all checks
  /// 
  /// [type] The exercise type context
  /// [data] Map containing field data to validate
  /// 
  /// Returns [ValidationResult] combining:
  /// - Required field validation
  /// - Range validation  
  /// - Consistency validation
  /// 
  /// This is the primary validation method that should be called
  /// before saving workout set data.
  /// 
  /// Returns success only if all critical validations pass
  /// Warnings are allowed for success (user can proceed)
  ValidationResult validateAll(ExerciseType type, Map<String, dynamic> data);

  /// Validate a single field value with type-specific rules
  /// 
  /// [type] The exercise type context
  /// [fieldName] The name of the field to validate
  /// [value] The value to validate
  /// 
  /// Returns [ValidationResult] for the single field
  /// Equivalent to MetricRegistry.validateField but with detailed error messages
  /// 
  /// Examples:
  /// - validateField(ExerciseType.cardio, 'heartRate', 165) → success
  /// - validateField(ExerciseType.cardio, 'heartRate', 300) → error with message
  ValidationResult validateField(ExerciseType type, String fieldName, dynamic value);

  /// Validate data format and types
  /// 
  /// [data] Map containing field data to validate
  /// 
  /// Returns [ValidationResult] with type/format errors
  /// Checks include:
  /// - Numeric fields contain valid numbers
  /// - Text fields contain valid strings
  /// - Boolean fields contain valid boolean values
  /// 
  /// This is a low-level validation that ensures data types are correct
  /// before applying business logic validation.
  ValidationResult validateDataTypes(Map<String, dynamic> data);

  /// Get suggested corrections for validation errors
  /// 
  /// [type] The exercise type context
  /// [validationResult] The validation result to get suggestions for
  /// 
  /// Returns map of field names to suggested values
  /// Provides helpful suggestions for common user errors:
  /// - Suggest valid heart rate range
  /// - Suggest reasonable work:rest ratios
  /// - Suggest typical weight ranges
  /// 
  /// Example:
  /// ```dart
  /// final result = validateAll(ExerciseType.cardio, {'heartRate': 300});
  /// final suggestions = getSuggestions(ExerciseType.cardio, result);
  /// // Returns: {'heartRate': 'Try a value between 40-220 BPM'}
  /// ```
  Map<String, String> getSuggestions(ExerciseType type, ValidationResult validationResult);

  /// Check if validation result allows saving
  /// 
  /// [validationResult] The validation result to check
  /// 
  /// Returns true if the data can be saved despite warnings
  /// Returns false if critical errors prevent saving
  /// 
  /// Rules:
  /// - Errors (critical issues) prevent saving
  /// - Warnings (non-critical issues) allow saving
  /// - Success allows saving
  /// 
  /// Example use:
  /// ```dart
  /// final result = validateAll(type, data);
  /// if (canSave(result)) {
  ///   await saveWorkoutSet(data);
  /// } else {
  ///   showValidationErrors(result.errors);
  /// }
  /// ```
  bool canSave(ValidationResult validationResult);
}

/// Comprehensive validation result
/// 
/// Contains the outcome of validation operations with detailed
/// error and warning information for user feedback.
class ValidationResult {
  /// Overall validation status
  final bool isValid;
  
  /// List of critical validation errors that prevent saving
  final List<ValidationError> errors;
  
  /// List of non-critical warnings that allow saving
  final List<ValidationWarning> warnings;
  
  /// Optional context information for debugging
  final Map<String, dynamic>? context;

  const ValidationResult({
    required this.isValid,
    required this.errors,
    required this.warnings,
    this.context,
  });

  /// Check if there are any errors
  bool get hasErrors => errors.isNotEmpty;

  /// Check if there are any warnings
  bool get hasWarnings => warnings.isNotEmpty;

  /// Check if validation is completely clean
  bool get isClean => !hasErrors && !hasWarnings;

  /// Get all validation messages (errors + warnings)
  List<String> get allMessages => [
    ...errors.map((e) => e.message),
    ...warnings.map((w) => w.message),
  ];

  /// Get summary of validation issues
  String get summary {
    if (isClean) return 'Validation passed';
    if (hasErrors && hasWarnings) {
      return '${errors.length} error(s), ${warnings.length} warning(s)';
    }
    if (hasErrors) return '${errors.length} error(s)';
    return '${warnings.length} warning(s)';
  }

  /// Create successful validation result
  factory ValidationResult.success() => 
    const ValidationResult(isValid: true, errors: [], warnings: []);

  /// Create error validation result
  factory ValidationResult.error(
    List<ValidationError> errors, [
    List<ValidationWarning>? warnings
  ]) => ValidationResult(
    isValid: false,
    errors: errors,
    warnings: warnings ?? [],
  );

  /// Create warning validation result
  factory ValidationResult.warning(
    List<ValidationWarning> warnings
  ) => ValidationResult(
    isValid: true, // Warnings allow saving
    errors: [],
    warnings: warnings,
  );

  /// Create mixed result with both errors and warnings
  factory ValidationResult.mixed(
    List<ValidationError> errors,
    List<ValidationWarning> warnings
  ) => ValidationResult(
    isValid: false, // Errors prevent saving
    errors: errors,
    warnings: warnings,
  );

  @override
  String toString() {
    return 'ValidationResult('
        'isValid: $isValid, '
        'errors: ${errors.length}, '
        'warnings: ${warnings.length}, '
        'summary: $summary)';
  }
}

/// Critical validation error that prevents saving
/// 
/// Represents a validation issue that must be resolved before
/// the data can be saved to the database.
class ValidationError {
  /// Name of the field with the error
  final String fieldName;
  
  /// Human-readable error message
  final String message;
  
  /// The invalid value that caused the error
  final dynamic invalidValue;
  
  /// Severity level of the error
  final ValidationSeverity severity;
  
  /// Optional error code for programmatic handling
  final String? code;

  const ValidationError({
    required this.fieldName,
    required this.message,
    this.invalidValue,
    this.severity = ValidationSeverity.error,
    this.code,
  });

  @override
  String toString() {
    return 'ValidationError('
        'field: $fieldName, '
        'message: $message, '
        'value: $invalidValue, '
        'severity: $severity)';
  }
}

/// Non-critical validation warning
/// 
/// Represents a validation issue that doesn't prevent saving
/// but should be brought to the user's attention.
class ValidationWarning {
  /// Name of the field with the warning
  final String fieldName;
  
  /// Human-readable warning message
  final String message;
  
  /// The suspicious value that triggered the warning
  final dynamic suspiciousValue;
  
  /// Optional suggestion for resolving the warning
  final String? suggestion;

  const ValidationWarning({
    required this.fieldName,
    required this.message,
    this.suspiciousValue,
    this.suggestion,
  });

  @override
  String toString() {
    return 'ValidationWarning('
        'field: $fieldName, '
        'message: $message, '
        'value: $suspiciousValue, '
        'suggestion: $suggestion)';
  }
}

/// Validation severity levels
enum ValidationSeverity {
  /// Critical error that prevents saving
  error,
  
  /// Important issue that should be addressed
  warning,
  
  /// Informational message
  info;

  /// Get display color for UI
  String get color {
    switch (this) {
      case ValidationSeverity.error:
        return 'red';
      case ValidationSeverity.warning:
        return 'orange';
      case ValidationSeverity.info:
        return 'blue';
    }
  }

  /// Get icon for UI
  String get icon {
    switch (this) {
      case ValidationSeverity.error:
        return '❌';
      case ValidationSeverity.warning:
        return '⚠️';
      case ValidationSeverity.info:
        return 'ℹ️';
    }
  }
}

/// Common validation error codes
class ValidationCodes {
  static const String requiredFieldMissing = 'REQUIRED_FIELD_MISSING';
  static const String invalidRange = 'INVALID_RANGE';
  static const String invalidType = 'INVALID_TYPE';
  static const String inconsistentData = 'INCONSISTENT_DATA';
  static const String unusualValue = 'UNUSUAL_VALUE';
  static const String invalidFormat = 'INVALID_FORMAT';
}

/// Common validation warning codes
class WarningCodes {
  static const String missingOptionalField = 'MISSING_OPTIONAL_FIELD';
  static const String unusualPace = 'UNUSUAL_PACE';
  static const String unusualHeartRate = 'UNUSUAL_HEART_RATE';
  static const String longRestPeriod = 'LONG_REST_PERIOD';
  static const String shortWorkPeriod = 'SHORT_WORK_PERIOD';
  static const String highWorkRatio = 'HIGH_WORK_RATIO';
}
