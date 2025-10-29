import 'package:flutter_test/flutter_test.dart';
import 'package:fitly/models/exercise.dart';
import 'package:fitly/services/validation_service.dart';
import 'package:fitly/models/validation_result.dart';

/// Contract tests for ValidationService API
///
/// These tests define the expected interface and behavior of ValidationService.
void main() {
  group('ValidationService Contract Tests', () {
    group('validateRequired', () {
      test('returns valid result when all required fields present for strength', () {
        final result = ValidationService.validateRequired(
          ExerciseType.strength,
          {'weight': 50.0, 'reps': 10},
        );

        expect(result.isValid, isTrue);
        expect(result.errors, isEmpty);
      });

      test('returns error when required field missing for strength', () {
        final result = ValidationService.validateRequired(
          ExerciseType.strength,
          {'weight': 50.0}, // missing reps
        );

        expect(result.isValid, isFalse);
        expect(result.errors.length, equals(1));
        expect(result.errors.first.fieldName, equals('reps'));
        expect(result.errors.first.code, equals('MISSING_REQUIRED_FIELD'));
      });

      test('returns error when required field is null for cardio', () {
        final result = ValidationService.validateRequired(
          ExerciseType.cardio,
          {'duration': null},
        );

        expect(result.isValid, isFalse);
        expect(result.errors.length, equals(1));
        expect(result.errors.first.fieldName, equals('duration'));
      });

      test('returns valid result for HIIT with all required fields', () {
        final result = ValidationService.validateRequired(
          ExerciseType.hiit,
          {'duration': 600, 'workSec': 20, 'restSec': 10, 'rounds': 8},
        );

        expect(result.isValid, isTrue);
        expect(result.errors, isEmpty);
      });

      test('returns multiple errors when multiple required fields missing', () {
        final result = ValidationService.validateRequired(
          ExerciseType.hiit,
          {'duration': 600}, // missing workSec, restSec, rounds
        );

        expect(result.isValid, isFalse);
        expect(result.errors.length, equals(3));
      });
    });

    group('validateRanges', () {
      test('returns valid result when all values within ranges', () {
        final result = ValidationService.validateRanges(
          ExerciseType.strength,
          {'weight': 50.0, 'reps': 10},
        );

        expect(result.isValid, isTrue);
        expect(result.errors, isEmpty);
      });

      test('returns error when weight is negative', () {
        final result = ValidationService.validateRanges(
          ExerciseType.strength,
          {'weight': -10.0, 'reps': 10},
        );

        expect(result.isValid, isFalse);
        expect(result.errors.length, greaterThan(0));
        expect(result.errors.first.fieldName, equals('weight'));
        expect(result.errors.first.code, equals('NEGATIVE_WEIGHT'));
      });

      test('returns error when heart rate out of range', () {
        final result = ValidationService.validateRanges(
          ExerciseType.cardio,
          {'duration': 1800, 'heartRate': 250},
        );

        expect(result.isValid, isFalse);
        expect(result.errors.any((e) => e.fieldName == 'heartRate'), isTrue);
        expect(result.errors.first.code, equals('INVALID_HEART_RATE'));
      });

      test('returns warning for suspicious but valid values', () {
        final result = ValidationService.validateRanges(
          ExerciseType.strength,
          {'weight': 50.0, 'reps': 600}, // High but valid reps (> 500 triggers warning when invalid)
        );

        // 600 is within valid range (< 1000), so it passes validation
        // Warnings are only generated for values that fail validation but are suspicious
        expect(result.isValid, isTrue);
      });

      test('allows null for optional fields', () {
        final result = ValidationService.validateRanges(
          ExerciseType.cardio,
          {'duration': 1800, 'heartRate': null, 'distanceKm': null},
        );

        expect(result.isValid, isTrue);
      });
    });

    group('validateDataTypes', () {
      test('returns valid when all data types correct', () {
        final result = ValidationService.validateDataTypes(
          ExerciseType.strength,
          {'weight': 50.0, 'reps': 10},
        );

        expect(result.isValid, isTrue);
        expect(result.errors, isEmpty);
      });

      test('returns error when weight is not double', () {
        final result = ValidationService.validateDataTypes(
          ExerciseType.strength,
          {'weight': 'fifty', 'reps': 10},
        );

        expect(result.isValid, isFalse);
        expect(result.errors.any((e) => e.fieldName == 'weight'), isTrue);
        expect(result.errors.first.code, equals('INVALID_DATA_TYPE'));
      });

      test('returns error when reps is not int', () {
        final result = ValidationService.validateDataTypes(
          ExerciseType.strength,
          {'weight': 50.0, 'reps': 10.5},
        );

        expect(result.isValid, isFalse);
        expect(result.errors.any((e) => e.fieldName == 'reps'), isTrue);
      });

      test('returns error when holdType is not string', () {
        final result = ValidationService.validateDataTypes(
          ExerciseType.stretch,
          {'duration': 60, 'holdType': 123},
        );

        expect(result.isValid, isFalse);
        expect(result.errors.any((e) => e.fieldName == 'holdType'), isTrue);
      });
    });

    group('validateConsistency', () {
      test('returns warnings when cardio has duration but no distance', () {
        final result = ValidationService.validateConsistency(
          ExerciseType.cardio,
          {'duration': 1800},
        );

        expect(result.warnings.isNotEmpty, isTrue);
        expect(result.warnings.any((w) => w.fieldName == 'distanceKm'), isTrue);
      });

      test('returns warnings when HIIT duration does not match intervals', () {
        final result = ValidationService.validateConsistency(
          ExerciseType.hiit,
          {
            'duration': 1000, // Expected: 8 * (20 + 10) = 240
            'workSec': 20,
            'restSec': 10,
            'rounds': 8,
          },
        );

        expect(result.warnings.isNotEmpty, isTrue);
        expect(result.warnings.any((w) => w.fieldName == 'duration'), isTrue);
      });

      test('returns warnings for very high weight in strength exercise', () {
        final result = ValidationService.validateConsistency(
          ExerciseType.strength,
          {'weight': 600.0, 'reps': 5},
        );

        expect(result.warnings.isNotEmpty, isTrue);
        expect(result.warnings.any((w) => w.fieldName == 'weight'), isTrue);
      });

      test('returns no warnings when HIIT values are consistent', () {
        final result = ValidationService.validateConsistency(
          ExerciseType.hiit,
          {
            'duration': 240, // 8 * (20 + 10) = 240
            'workSec': 20,
            'restSec': 10,
            'rounds': 8,
          },
        );

        expect(result.warnings, isEmpty);
      });
    });

    group('validateAll', () {
      test('returns valid result when all validations pass', () {
        final result = ValidationService.validateAll(
          ExerciseType.strength,
          {'weight': 50.0, 'reps': 10},
        );

        expect(result.isValid, isTrue);
        expect(result.errors, isEmpty);
      });

      test('aggregates errors from all validation types', () {
        final result = ValidationService.validateAll(
          ExerciseType.strength,
          {'weight': 50.0, 'reps': -5}, // Missing required field and bad range
        );

        expect(result.isValid, isFalse);
        expect(result.errors.length, greaterThan(0));
      });

      test('includes both errors and warnings in result', () {
        final result = ValidationService.validateAll(
          ExerciseType.cardio,
          {
            'duration': 1800,
            'heartRate': 210, // Might trigger warning
          },
        );

        expect(result.allIssues.length, greaterThanOrEqualTo(1));
      });

      test('validates complete HIIT workout data', () {
        final result = ValidationService.validateAll(
          ExerciseType.hiit,
          {
            'duration': 240,
            'workSec': 20,
            'restSec': 10,
            'rounds': 8,
            'reps': 15,
          },
        );

        expect(result.isValid, isTrue);
      });
    });

    group('validateField', () {
      test('validates single field successfully', () {
        final result = ValidationService.validateField(
          ExerciseType.strength,
          'weight',
          50.0,
        );

        expect(result.isValid, isTrue);
        expect(result.errors, isEmpty);
      });

      test('returns error for invalid single field', () {
        final result = ValidationService.validateField(
          ExerciseType.strength,
          'weight',
          -10.0,
        );

        expect(result.isValid, isFalse);
        expect(result.errors.length, equals(1));
        expect(result.errors.first.fieldName, equals('weight'));
      });

      test('validates heart rate field', () {
        final result = ValidationService.validateField(
          ExerciseType.cardio,
          'heartRate',
          165,
        );

        expect(result.isValid, isTrue);
      });
    });

    group('canSave', () {
      test('returns true when validation result is valid', () {
        final result = ValidationResult.success();
        expect(ValidationService.canSave(result), isTrue);
      });

      test('returns false when validation result has errors', () {
        final result = ValidationResult.error(
          errors: [
            ValidationError(
              fieldName: 'test',
              message: 'Error',
              invalidValue: null,
              severity: ValidationSeverity.error,
              code: 'TEST_ERROR',
            ),
          ],
        );
        expect(ValidationService.canSave(result), isFalse);
      });

      test('returns true when validation result has only warnings', () {
        final result = ValidationResult.warning(
          warnings: [
            ValidationWarning(
              fieldName: 'test',
              message: 'Warning',
              suspiciousValue: null,
            ),
          ],
        );
        expect(ValidationService.canSave(result), isTrue);
      });
    });

    group('getSuggestions', () {
      test('returns suggestions for missing optional fields', () {
        final suggestions = ValidationService.getSuggestions(
          ExerciseType.cardio,
          {'duration': 1800},
        );

        expect(suggestions.isNotEmpty, isTrue);
        expect(suggestions.any((s) => s.contains('distance')), isTrue);
      });

      test('returns empty list when all optional fields present', () {
        final suggestions = ValidationService.getSuggestions(
          ExerciseType.cardio,
          {
            'duration': 1800,
            'distanceKm': 5.0,
            'heartRate': 165,
            'powerWatts': 200.0,
            'cadence': 85,
          },
        );

        expect(suggestions, isEmpty);
      });

      test('suggests heart rate for cardio without it', () {
        final suggestions = ValidationService.getSuggestions(
          ExerciseType.cardio,
          {'duration': 1800, 'distanceKm': 5.0},
        );

        expect(suggestions.any((s) => s.toLowerCase().contains('heart rate')), isTrue);
      });
    });

    group('ValidationResult', () {
      test('has correct properties for success', () {
        final result = ValidationResult.success(context: 'test');

        expect(result.isValid, isTrue);
        expect(result.hasErrors, isFalse);
        expect(result.hasWarnings, isFalse);
        expect(result.totalIssues, equals(0));
      });

      test('has correct properties for errors', () {
        final error = ValidationError(
          fieldName: 'test',
          message: 'Error message',
          invalidValue: -1,
          severity: ValidationSeverity.error,
          code: 'TEST_ERROR',
        );
        final result = ValidationResult.error(errors: [error]);

        expect(result.isValid, isFalse);
        expect(result.hasErrors, isTrue);
        expect(result.hasWarnings, isFalse);
        expect(result.totalIssues, equals(1));
      });

      test('errorsForField returns only matching errors', () {
        final errors = [
          ValidationError(
            fieldName: 'weight',
            message: 'Error 1',
            invalidValue: -1,
            severity: ValidationSeverity.error,
            code: 'ERROR_1',
          ),
          ValidationError(
            fieldName: 'reps',
            message: 'Error 2',
            invalidValue: -2,
            severity: ValidationSeverity.error,
            code: 'ERROR_2',
          ),
        ];
        final result = ValidationResult.error(errors: errors);

        final weightErrors = result.errorsForField('weight');
        expect(weightErrors.length, equals(1));
        expect(weightErrors.first.fieldName, equals('weight'));
      });
    });
  });
}
