import 'package:flutter_test/flutter_test.dart';
import 'package:fitly/models/exercise.dart';
import 'package:fitly/models/metric_registry.dart';
import 'package:fitly/services/validation_service.dart';
import 'package:fitly/utils/derived_metrics.dart';

/// End-to-end integration test for HIIT workout tracking
///
/// Tests the complete flow for High-Intensity Interval Training workouts
void main() {
  group('HIIT Workout E2E', () {
    test('complete HIIT workout flow with all fields', () {
      // GIVEN: A HIIT exercise type
      const exerciseType = ExerciseType.hiit;
      
      // WHEN: User enters complete HIIT workout data
      final workoutData = {
        'duration': 240, // 4 minutes total
        'workSec': 20,
        'restSec': 10,
        'rounds': 8,
        'reps': 15, // Average reps per round
      };
      
      // THEN: Validation should pass
      final validationResult = ValidationService.validateAll(exerciseType, workoutData);
      expect(validationResult.isValid, isTrue);
      expect(validationResult.errors, isEmpty);
      
      // AND: Required fields should be satisfied
      expect(MetricRegistry.hasRequiredFields(exerciseType, workoutData), isTrue);
      
      // AND: Derived metrics should calculate correctly
      final totalWork = MetricRegistry.computeDerivedMetric(exerciseType, 'totalWorkSec', workoutData);
      final totalDuration = MetricRegistry.computeDerivedMetric(exerciseType, 'totalDurationSec', workoutData);
      
      expect(totalWork, equals(160)); // 8 rounds × 20 sec = 160 sec
      expect(totalDuration, equals(240)); // 8 rounds × (20 + 10) = 240 sec
      
      // AND: Metrics should format correctly
      expect(DerivedMetrics.formatDuration(totalWork), equals('2:40'));
      expect(DerivedMetrics.formatDuration(totalDuration), equals('4:00'));
    });

    test('HIIT workout with only required fields', () {
      // GIVEN: A HIIT exercise type
      const exerciseType = ExerciseType.hiit;
      
      // WHEN: User enters only required fields
      final workoutData = {
        'duration': 480,
        'workSec': 30,
        'restSec': 15,
        'rounds': 10,
      };
      
      // THEN: Validation should pass
      final validationResult = ValidationService.validateAll(exerciseType, workoutData);
      expect(validationResult.isValid, isTrue);
      
      // AND: Should suggest adding optional reps field
      final suggestions = ValidationService.getSuggestions(exerciseType, workoutData);
      expect(suggestions.any((s) => s.toLowerCase().contains('reps')), isTrue);
    });

    test('classic Tabata workout (20/10 intervals)', () {
      // GIVEN: A Tabata protocol HIIT workout
      const exerciseType = ExerciseType.hiit;
      final workoutData = {
        'duration': 240, // 4 minutes
        'workSec': 20,
        'restSec': 10,
        'rounds': 8,
      };
      
      // WHEN: Processing the workout
      final validationResult = ValidationService.validateAll(exerciseType, workoutData);
      final totalWork = MetricRegistry.computeDerivedMetric(exerciseType, 'totalWorkSec', workoutData);
      final totalDuration = MetricRegistry.computeDerivedMetric(exerciseType, 'totalDurationSec', workoutData);
      
      // THEN: Should be valid
      expect(validationResult.isValid, isTrue);
      
      // AND: Should calculate correct totals
      expect(totalWork, equals(160)); // 8 × 20 = 160 sec work
      expect(totalDuration, equals(240)); // 8 × 30 = 240 sec total
      expect(DerivedMetrics.formatDuration(totalDuration), equals('4:00'));
    });

    test('HIIT workout with missing required field fails validation', () {
      // GIVEN: HIIT workout missing workSec
      const exerciseType = ExerciseType.hiit;
      final workoutData = {
        'duration': 240,
        'restSec': 10,
        'rounds': 8,
      };
      
      // WHEN: Validation runs
      final validationResult = ValidationService.validateAll(exerciseType, workoutData);
      
      // THEN: Should fail validation
      expect(validationResult.isValid, isFalse);
      expect(validationResult.errors.any((e) => e.fieldName == 'workSec'), isTrue);
    });

    test('HIIT workout with excessive rounds fails validation', () {
      // GIVEN: HIIT workout with too many rounds
      const exerciseType = ExerciseType.hiit;
      final workoutData = {
        'duration': 6000,
        'workSec': 20,
        'restSec': 10,
        'rounds': 150, // > 100 limit
      };
      
      // WHEN: Validation runs
      final validationResult = ValidationService.validateAll(exerciseType, workoutData);
      
      // THEN: Should fail validation
      expect(validationResult.isValid, isFalse);
      expect(validationResult.errors.any((e) => e.fieldName == 'rounds'), isTrue);
      expect(validationResult.errors.first.code, equals('INVALID_ROUNDS'));
    });

    test('HIIT workout with mismatched duration triggers warning', () {
      // GIVEN: HIIT workout where duration doesn't match intervals
      const exerciseType = ExerciseType.hiit;
      final workoutData = {
        'duration': 500, // Expected: 8 × 30 = 240
        'workSec': 20,
        'restSec': 10,
        'rounds': 8,
      };
      
      // WHEN: Consistency validation runs
      final result = ValidationService.validateConsistency(exerciseType, workoutData);
      
      // THEN: Should have warning about duration mismatch
      expect(result.warnings.isNotEmpty, isTrue);
      expect(result.warnings.any((w) => w.fieldName == 'duration'), isTrue);
    });

    test('HIIT workout with matching duration passes consistency check', () {
      // GIVEN: HIIT workout where duration matches intervals exactly
      const exerciseType = ExerciseType.hiit;
      final workoutData = {
        'duration': 240, // Exactly 8 × (20 + 10)
        'workSec': 20,
        'restSec': 10,
        'rounds': 8,
      };
      
      // WHEN: Consistency validation runs
      final result = ValidationService.validateConsistency(exerciseType, workoutData);
      
      // THEN: Should have no warnings
      expect(result.warnings, isEmpty);
    });

    test('HIIT workout with zero rest (no recovery)', () {
      // GIVEN: HIIT workout with no rest between rounds
      const exerciseType = ExerciseType.hiit;
      final workoutData = {
        'duration': 160,
        'workSec': 20,
        'restSec': 0, // No rest
        'rounds': 8,
      };
      
      // WHEN: Processing the workout
      final validationResult = ValidationService.validateAll(exerciseType, workoutData);
      final totalWork = MetricRegistry.computeDerivedMetric(exerciseType, 'totalWorkSec', workoutData);
      final totalDuration = MetricRegistry.computeDerivedMetric(exerciseType, 'totalDurationSec', workoutData);
      
      // THEN: Should be valid
      expect(validationResult.isValid, isTrue);
      
      // AND: Total work equals total duration
      expect(totalWork, equals(160));
      expect(totalDuration, equals(160)); // No rest, so work = total
    });

    test('HIIT workout validates all field types correctly', () {
      // GIVEN: HIIT workout with correct data types
      const exerciseType = ExerciseType.hiit;
      final workoutData = {
        'duration': 240, // int
        'workSec': 20, // int
        'restSec': 10, // int
        'rounds': 8, // int
        'reps': 15, // int (optional)
      };
      
      // WHEN: Data type validation runs
      final result = ValidationService.validateDataTypes(exerciseType, workoutData);
      
      // THEN: All types should be valid
      expect(result.isValid, isTrue);
      expect(result.errors, isEmpty);
    });

    test('real-world scenario: EMOM workout (every minute on the minute)', () {
      // GIVEN: An EMOM style HIIT workout (50 sec work, 10 sec rest)
      const exerciseType = ExerciseType.hiit;
      final workoutData = {
        'duration': 600, // 10 minutes
        'workSec': 50,
        'restSec': 10,
        'rounds': 10,
        'reps': 20,
      };
      
      // WHEN: Processing the workout
      final validationResult = ValidationService.validateAll(exerciseType, workoutData);
      final totalWork = MetricRegistry.computeDerivedMetric(exerciseType, 'totalWorkSec', workoutData);
      
      // THEN: Should be valid
      expect(validationResult.isValid, isTrue);
      
      // AND: Should calculate correct work time
      expect(totalWork, equals(500)); // 10 × 50 = 500 sec
      expect(DerivedMetrics.formatDuration(totalWork), equals('8:20'));
    });

    test('real-world scenario: 30/30 intervals for beginners', () {
      // GIVEN: A beginner-friendly HIIT workout
      const exerciseType = ExerciseType.hiit;
      final workoutData = {
        'duration': 480, // 8 minutes
        'workSec': 30,
        'restSec': 30,
        'rounds': 8,
        'reps': 12,
      };
      
      // WHEN: Processing the workout
      final validationResult = ValidationService.validateAll(exerciseType, workoutData);
      final totalWork = MetricRegistry.computeDerivedMetric(exerciseType, 'totalWorkSec', workoutData);
      final totalDuration = MetricRegistry.computeDerivedMetric(exerciseType, 'totalDurationSec', workoutData);
      
      // THEN: Should be valid
      expect(validationResult.isValid, isTrue);
      expect(validationResult.warnings, isEmpty);
      
      // AND: Work/rest ratio should be 1:1
      expect(totalWork, equals(240)); // 8 × 30 = 240 sec work
      expect(totalDuration, equals(480)); // 8 × 60 = 480 sec total
    });

    test('real-world scenario: advanced sprint intervals', () {
      // GIVEN: An advanced HIIT workout with short intense bursts
      const exerciseType = ExerciseType.hiit;
      final workoutData = {
        'duration': 600, // 10 minutes
        'workSec': 15, // Short intense bursts
        'restSec': 45, // Long recovery
        'rounds': 10,
        'reps': 30, // High intensity
      };
      
      // WHEN: Processing the workout
      final validationResult = ValidationService.validateAll(exerciseType, workoutData);
      final totalWork = MetricRegistry.computeDerivedMetric(exerciseType, 'totalWorkSec', workoutData);
      
      // THEN: Should be valid
      expect(validationResult.isValid, isTrue);
      
      // AND: Should calculate correct metrics
      expect(totalWork, equals(150)); // 10 × 15 = 150 sec of intense work
      expect(DerivedMetrics.formatDuration(totalWork), equals('2:30'));
    });

    test('HIIT workout with all required fields checks', () {
      // GIVEN: HIIT exercise type config
      const exerciseType = ExerciseType.hiit;
      
      // WHEN: Getting required fields
      final requiredFields = MetricRegistry.getRequiredFields(exerciseType);
      
      // THEN: Should have all 4 required fields
      expect(requiredFields.length, equals(4));
      expect(requiredFields, contains('duration'));
      expect(requiredFields, contains('workSec'));
      expect(requiredFields, contains('restSec'));
      expect(requiredFields, contains('rounds'));
    });

    test('HIIT workout with optional reps field', () {
      // GIVEN: HIIT exercise type
      const exerciseType = ExerciseType.hiit;
      
      // WHEN: Getting optional fields
      final optionalFields = MetricRegistry.getOptionalFields(exerciseType);
      
      // THEN: Should have reps as optional
      expect(optionalFields, contains('reps'));
      expect(optionalFields.length, equals(1));
    });
  });
}
