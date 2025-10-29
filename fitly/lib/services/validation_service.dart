import 'package:fitly/models/exercise.dart';
import 'package:fitly/models/metric_registry.dart';
import 'package:fitly/models/validation_result.dart';

/// Service for validating workout data
///
/// Provides comprehensive validation for exercise data including required fields,
/// value ranges, data types, and cross-field consistency checks.
class ValidationService {
  /// Validate that all required fields are present for an exercise type
  static ValidationResult validateRequired(ExerciseType type, Map<String, dynamic> data) {
    final requiredFields = MetricRegistry.getRequiredFields(type);
    final errors = <ValidationError>[];
    
    for (final field in requiredFields) {
      if (!data.containsKey(field) || data[field] == null) {
        errors.add(ValidationError(
          fieldName: field,
          message: 'Required field is missing',
          invalidValue: data[field],
          severity: ValidationSeverity.error,
          code: 'MISSING_REQUIRED_FIELD',
        ));
      }
    }
    
    return ValidationResult(
      isValid: errors.isEmpty,
      errors: errors,
      warnings: [],
      context: 'required_fields',
    );
  }

  /// Validate field values against defined ranges and constraints
  static ValidationResult validateRanges(ExerciseType type, Map<String, dynamic> data) {
    final errors = <ValidationError>[];
    final warnings = <ValidationWarning>[];
    
    for (final entry in data.entries) {
      final field = entry.key;
      final value = entry.value;
      
      // Skip validation if value is null and field is optional
      if (value == null && MetricRegistry.isOptionalField(type, field)) {
        continue;
      }
      
      final isValid = MetricRegistry.validateField(type, field, value);
      
      if (!isValid) {
        // Determine if this should be error or warning based on field and value
        if (_shouldBeWarning(type, field, value)) {
          warnings.add(ValidationWarning(
            fieldName: field,
            message: _getWarningMessage(type, field, value),
            suspiciousValue: value,
            suggestion: _getSuggestion(type, field, value),
          ));
        } else {
          errors.add(ValidationError(
            fieldName: field,
            message: _getErrorMessage(type, field, value),
            invalidValue: value,
            severity: ValidationSeverity.error,
            code: _getErrorCode(type, field, value),
          ));
        }
      }
    }
    
    return ValidationResult(
      isValid: errors.isEmpty,
      errors: errors,
      warnings: warnings,
      context: 'range_validation',
    );
  }

  /// Validate data types for all fields
  static ValidationResult validateDataTypes(ExerciseType type, Map<String, dynamic> data) {
    final errors = <ValidationError>[];
    
    for (final entry in data.entries) {
      final field = entry.key;
      final value = entry.value;
      
      if (value != null && !_isValidDataType(field, value)) {
        errors.add(ValidationError(
          fieldName: field,
          message: 'Invalid data type for $field',
          invalidValue: value,
          severity: ValidationSeverity.error,
          code: 'INVALID_DATA_TYPE',
        ));
      }
    }
    
    return ValidationResult(
      isValid: errors.isEmpty,
      errors: errors,
      warnings: [],
      context: 'data_type_validation',
    );
  }

  /// Validate cross-field consistency and logical relationships
  static ValidationResult validateConsistency(ExerciseType type, Map<String, dynamic> data) {
    final warnings = <ValidationWarning>[];
    final errors = <ValidationError>[];
    
    switch (type) {
      case ExerciseType.cardio:
        _validateCardioConsistency(data, warnings);
        break;
      case ExerciseType.hiit:
        _validateHiitConsistency(data, warnings);
        break;
      case ExerciseType.strength:
        _validateStrengthConsistency(data, warnings);
        break;
      default:
        // No special consistency checks for other types
        break;
    }
    
    return ValidationResult(
      isValid: errors.isEmpty,
      errors: errors,
      warnings: warnings,
      context: 'consistency_validation',
    );
  }

  /// Perform comprehensive validation of all types
  static ValidationResult validateAll(ExerciseType type, Map<String, dynamic> data) {
    final results = [
      validateRequired(type, data),
      validateDataTypes(type, data),
      validateRanges(type, data),
      validateConsistency(type, data),
    ];
    
    final allErrors = <ValidationError>[];
    final allWarnings = <ValidationWarning>[];
    
    for (final result in results) {
      allErrors.addAll(result.errors);
      allWarnings.addAll(result.warnings);
    }
    
    return ValidationResult.mixed(
      errors: allErrors,
      warnings: allWarnings,
      context: 'comprehensive_validation',
    );
  }

  /// Validate a single field
  static ValidationResult validateField(ExerciseType type, String field, dynamic value) {
    final errors = <ValidationError>[];
    final warnings = <ValidationWarning>[];
    
    final isValid = MetricRegistry.validateField(type, field, value);
    
    if (!isValid) {
      if (_shouldBeWarning(type, field, value)) {
        warnings.add(ValidationWarning(
          fieldName: field,
          message: _getWarningMessage(type, field, value),
          suspiciousValue: value,
          suggestion: _getSuggestion(type, field, value),
        ));
      } else {
        errors.add(ValidationError(
          fieldName: field,
          message: _getErrorMessage(type, field, value),
          invalidValue: value,
          severity: ValidationSeverity.error,
          code: _getErrorCode(type, field, value),
        ));
      }
    }
    
    return ValidationResult(
      isValid: errors.isEmpty,
      errors: errors,
      warnings: warnings,
      context: 'field_validation',
    );
  }

  /// Determine if data can be saved (errors block, warnings allow)
  static bool canSave(ValidationResult result) {
    return result.isValid;
  }

  /// Get improvement suggestions based on missing optional fields
  static List<String> getSuggestions(ExerciseType type, Map<String, dynamic> data) {
    final suggestions = <String>[];
    final optionalFields = MetricRegistry.getOptionalFields(type);
    
    for (final field in optionalFields) {
      if (!data.containsKey(field) || data[field] == null) {
        suggestions.add(_getFieldSuggestion(type, field));
      }
    }
    
    return suggestions;
  }

  /// Check if value should be a warning instead of error
  static bool _shouldBeWarning(ExerciseType type, String field, dynamic value) {
    switch (field) {
      case 'heartRate':
        final hr = value as int?;
        return hr != null && (hr > 200 && hr <= 220);
      case 'reps':
        final reps = value as int?;
        return reps != null && reps > 500;
      default:
        return false;
    }
  }

  /// Get appropriate error message for field and value
  static String _getErrorMessage(ExerciseType type, String field, dynamic value) {
    switch (field) {
      case 'weight':
        return 'Weight must be greater than 0';
      case 'reps':
        return 'Reps must be between 1 and 1000';
      case 'duration':
        return 'Duration must be greater than 0';
      case 'distanceKm':
        return 'Distance must be greater than 0';
      case 'heartRate':
        return 'Heart rate must be between 40 and 220 bpm';
      case 'workSec':
        return 'Work time must be greater than 0';
      case 'restSec':
        return 'Rest time cannot be negative';
      case 'rounds':
        return 'Rounds must be between 1 and 100';
      case 'holdType':
        return 'Hold type must be "static" or "dynamic"';
      default:
        return 'Invalid value for $field';
    }
  }

  /// Get appropriate warning message for field and value
  static String _getWarningMessage(ExerciseType type, String field, dynamic value) {
    switch (field) {
      case 'heartRate':
        return 'High heart rate detected';
      case 'reps':
        return 'High rep count detected';
      default:
        return 'Suspicious value for $field';
    }
  }

  /// Get suggestion for improving the value
  static String? _getSuggestion(ExerciseType type, String field, dynamic value) {
    switch (field) {
      case 'heartRate':
        return 'Verify heart rate reading';
      case 'reps':
        return 'Consider splitting into multiple sets';
      default:
        return null;
    }
  }

  /// Get error code for field and value
  static String _getErrorCode(ExerciseType type, String field, dynamic value) {
    switch (field) {
      case 'weight':
        return 'NEGATIVE_WEIGHT';
      case 'reps':
        return 'INVALID_REPS';
      case 'duration':
        return 'INVALID_DURATION';
      case 'distanceKm':
        return 'INVALID_DISTANCE';
      case 'heartRate':
        return 'INVALID_HEART_RATE';
      case 'workSec':
        return 'INVALID_WORK_TIME';
      case 'restSec':
        return 'INVALID_REST_TIME';
      case 'rounds':
        return 'INVALID_ROUNDS';
      case 'holdType':
        return 'INVALID_HOLD_TYPE';
      default:
        return 'INVALID_VALUE';
    }
  }

  /// Check if data type is appropriate for field
  static bool _isValidDataType(String field, dynamic value) {
    switch (field) {
      case 'weight':
      case 'distanceKm':
      case 'powerWatts':
        return value is double;
      case 'reps':
      case 'duration':
      case 'heartRate':
      case 'cadence':
      case 'workSec':
      case 'restSec':
      case 'rounds':
        return value is int;
      case 'holdType':
        return value is String;
      default:
        return true; // Allow any type for unknown fields
    }
  }

  /// Validate cardio-specific consistency
  static void _validateCardioConsistency(Map<String, dynamic> data, List<ValidationWarning> warnings) {
    final hasDistance = data.containsKey('distanceKm') && data['distanceKm'] != null;
    final hasDuration = data.containsKey('duration') && data['duration'] != null;
    
    if (hasDuration && !hasDistance) {
      warnings.add(ValidationWarning(
        fieldName: 'distanceKm',
        message: 'Distance not provided for cardio activity',
        suspiciousValue: null,
        suggestion: 'Add distance to calculate pace and speed',
      ));
    }
    
    if (hasDistance && !hasDuration) {
      warnings.add(ValidationWarning(
        fieldName: 'duration',
        message: 'Duration not provided with distance',
        suspiciousValue: null,
        suggestion: 'Add duration to calculate pace and speed',
      ));
    }
  }

  /// Validate HIIT-specific consistency
  static void _validateHiitConsistency(Map<String, dynamic> data, List<ValidationWarning> warnings) {
    final rounds = data['rounds'] as int?;
    final workSec = data['workSec'] as int?;
    final duration = data['duration'] as int?;
    
    if (rounds != null && workSec != null && duration != null) {
      final expectedDuration = rounds * (workSec + (data['restSec'] as int? ?? 0));
      if ((duration - expectedDuration).abs() > 30) { // Allow 30 second tolerance
        warnings.add(ValidationWarning(
          fieldName: 'duration',
          message: 'Duration may not match rounds and intervals',
          suspiciousValue: duration,
          suggestion: 'Expected duration: ${expectedDuration}s',
        ));
      }
    }
  }

  /// Validate strength-specific consistency
  static void _validateStrengthConsistency(Map<String, dynamic> data, List<ValidationWarning> warnings) {
    final weight = data['weight'] as double?;
    final reps = data['reps'] as int?;
    
    if (weight != null && reps != null) {
      if (weight > 500) {
        warnings.add(ValidationWarning(
          fieldName: 'weight',
          message: 'Very high weight detected',
          suspiciousValue: weight,
          suggestion: 'Verify weight unit and value',
        ));
      }
      
      if (reps > 50) {
        warnings.add(ValidationWarning(
          fieldName: 'reps',
          message: 'High rep count for strength exercise',
          suspiciousValue: reps,
          suggestion: 'Consider splitting into multiple sets',
        ));
      }
    }
  }

  /// Get suggestion for adding optional field
  static String _getFieldSuggestion(ExerciseType type, String field) {
    switch (field) {
      case 'distanceKm':
        return 'Add distance to track pace and speed';
      case 'heartRate':
        return 'Add heart rate for intensity tracking';
      case 'powerWatts':
        return 'Add power for performance tracking';
      case 'cadence':
        return 'Add cadence for technique analysis';
      case 'reps':
        return 'Add reps to track work volume';
      case 'holdType':
        return 'Specify stretch type (static/dynamic)';
      default:
        return 'Add $field for better tracking';
    }
  }
}
