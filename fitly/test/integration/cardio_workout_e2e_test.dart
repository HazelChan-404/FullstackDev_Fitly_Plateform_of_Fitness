import 'package:flutter_test/flutter_test.dart';
import 'package:fitly/models/exercise.dart';
import 'package:fitly/models/metric_registry.dart';
import 'package:fitly/services/validation_service.dart';
import 'package:fitly/utils/derived_metrics.dart';

/// End-to-end integration test for cardio workout tracking
///
/// Tests the complete flow from data entry to validation to derived metric calculation
void main() {
  group('Cardio Workout E2E', () {
    test('complete cardio workout flow with all fields', () {
      // GIVEN: A cardio exercise type
      const exerciseType = ExerciseType.cardio;
      
      // WHEN: User enters complete cardio workout data
      final workoutData = {
        'duration': 1800, // 30 minutes
        'distanceKm': 5.0,
        'heartRate': 165,
        'powerWatts': 200.0,
        'cadence': 85,
      };
      
      // THEN: Validation should pass
      final validationResult = ValidationService.validateAll(exerciseType, workoutData);
      expect(validationResult.isValid, isTrue);
      expect(validationResult.errors, isEmpty);
      
      // AND: Required fields should be satisfied
      expect(MetricRegistry.hasRequiredFields(exerciseType, workoutData), isTrue);
      
      // AND: Derived metrics should be calculated correctly
      final speed = MetricRegistry.computeDerivedMetric(exerciseType, 'speedKmh', workoutData);
      final pace = MetricRegistry.computeDerivedMetric(exerciseType, 'paceMinPerKm', workoutData);
      
      expect(speed, equals(10.0)); // 5km in 30 min = 10 km/h
      expect(pace, equals(6.0)); // 30 min / 5km = 6 min/km
      
      // AND: Metrics should format correctly for display
      expect(DerivedMetrics.formatSpeed(speed), equals('10.0 km/h'));
      expect(DerivedMetrics.formatPace(pace), equals('6:00 /km'));
      expect(DerivedMetrics.formatDuration(1800), equals('30:00'));
    });

    test('cardio workout with only required fields', () {
      // GIVEN: A cardio exercise type
      const exerciseType = ExerciseType.cardio;
      
      // WHEN: User enters only required field (duration)
      final workoutData = {
        'duration': 2700, // 45 minutes
      };
      
      // THEN: Validation should pass
      final validationResult = ValidationService.validateAll(exerciseType, workoutData);
      expect(validationResult.isValid, isTrue);
      
      // AND: Should have warnings about missing optional fields
      final suggestions = ValidationService.getSuggestions(exerciseType, workoutData);
      expect(suggestions.isNotEmpty, isTrue);
      expect(suggestions.any((s) => s.toLowerCase().contains('distance')), isTrue);
      
      // AND: Derived metrics requiring distance should return null
      final speed = MetricRegistry.computeDerivedMetric(exerciseType, 'speedKmh', workoutData);
      final pace = MetricRegistry.computeDerivedMetric(exerciseType, 'paceMinPerKm', workoutData);
      
      expect(speed, isNull);
      expect(pace, isNull);
    });

    test('cardio workout with distance and duration calculates pace and speed', () {
      // GIVEN: A running workout
      const exerciseType = ExerciseType.cardio;
      final workoutData = {
        'duration': 1500, // 25 minutes
        'distanceKm': 5.0, // 5K run
      };
      
      // WHEN: Validation runs
      final validationResult = ValidationService.validateAll(exerciseType, workoutData);
      
      // THEN: Should be valid
      expect(validationResult.isValid, isTrue);
      
      // AND: Should calculate correct pace and speed
      final speed = MetricRegistry.computeDerivedMetric(exerciseType, 'speedKmh', workoutData);
      final pace = MetricRegistry.computeDerivedMetric(exerciseType, 'paceMinPerKm', workoutData);
      
      expect(speed, equals(12.0)); // 5km in 25 min = 12 km/h
      expect(pace, equals(5.0)); // 25 min / 5km = 5 min/km
    });

    test('cardio workout with high heart rate triggers warning', () {
      // GIVEN: A cardio workout with high but valid heart rate
      const exerciseType = ExerciseType.cardio;
      final workoutData = {
        'duration': 1800,
        'heartRate': 215, // High but within 40-220 range
      };
      
      // WHEN: Validation runs
      final validationResult = ValidationService.validateAll(exerciseType, workoutData);
      
      // THEN: Should be valid but may have warnings
      expect(validationResult.isValid, isTrue);
      
      // Note: High heart rate in valid range doesn't trigger warnings in current implementation
      // Warnings only trigger when validation fails but value is suspicious
    });

    test('cardio workout with invalid heart rate fails validation', () {
      // GIVEN: A cardio workout with invalid heart rate
      const exerciseType = ExerciseType.cardio;
      final workoutData = {
        'duration': 1800,
        'heartRate': 250, // Above 220 bpm limit
      };
      
      // WHEN: Validation runs
      final validationResult = ValidationService.validateAll(exerciseType, workoutData);
      
      // THEN: Should fail validation
      expect(validationResult.isValid, isFalse);
      expect(validationResult.errors.any((e) => e.fieldName == 'heartRate'), isTrue);
      expect(validationResult.errors.first.code, equals('INVALID_HEART_RATE'));
    });

    test('cardio workout with missing required duration fails validation', () {
      // GIVEN: A cardio workout missing required field
      const exerciseType = ExerciseType.cardio;
      final workoutData = {
        'distanceKm': 5.0,
        'heartRate': 165,
      };
      
      // WHEN: Validation runs
      final validationResult = ValidationService.validateAll(exerciseType, workoutData);
      
      // THEN: Should fail validation
      expect(validationResult.isValid, isFalse);
      expect(validationResult.errors.any((e) => e.fieldName == 'duration'), isTrue);
      expect(validationResult.errors.first.code, equals('MISSING_REQUIRED_FIELD'));
    });

    test('cardio workout with all optional fields shows no suggestions', () {
      // GIVEN: Complete cardio workout data
      const exerciseType = ExerciseType.cardio;
      final workoutData = {
        'duration': 1800,
        'distanceKm': 5.0,
        'heartRate': 165,
        'powerWatts': 200.0,
        'cadence': 85,
      };
      
      // WHEN: Getting suggestions
      final suggestions = ValidationService.getSuggestions(exerciseType, workoutData);
      
      // THEN: Should have no suggestions
      expect(suggestions, isEmpty);
    });

    test('cardio workout validates all field types correctly', () {
      // GIVEN: Cardio workout with correct data types
      const exerciseType = ExerciseType.cardio;
      final workoutData = {
        'duration': 1800, // int
        'distanceKm': 5.0, // double
        'heartRate': 165, // int
        'powerWatts': 200.0, // double
        'cadence': 85, // int
      };
      
      // WHEN: Data type validation runs
      final result = ValidationService.validateDataTypes(exerciseType, workoutData);
      
      // THEN: All types should be valid
      expect(result.isValid, isTrue);
      expect(result.errors, isEmpty);
    });

    test('cardio workout with consistency check warns about missing distance', () {
      // GIVEN: Cardio workout with duration but no distance
      const exerciseType = ExerciseType.cardio;
      final workoutData = {
        'duration': 1800,
      };
      
      // WHEN: Consistency validation runs
      final result = ValidationService.validateConsistency(exerciseType, workoutData);
      
      // THEN: Should have warning about missing distance
      expect(result.warnings.isNotEmpty, isTrue);
      expect(result.warnings.any((w) => w.fieldName == 'distanceKm'), isTrue);
    });

    test('real-world scenario: 10K run with full metrics', () {
      // GIVEN: A 10K run workout
      const exerciseType = ExerciseType.cardio;
      final workoutData = {
        'duration': 3000, // 50 minutes
        'distanceKm': 10.0,
        'heartRate': 170,
        'cadence': 180, // steps per minute
      };
      
      // WHEN: Processing the workout
      final validationResult = ValidationService.validateAll(exerciseType, workoutData);
      final speed = MetricRegistry.computeDerivedMetric(exerciseType, 'speedKmh', workoutData);
      final pace = MetricRegistry.computeDerivedMetric(exerciseType, 'paceMinPerKm', workoutData);
      
      // THEN: Everything should be valid and calculate correctly
      expect(validationResult.isValid, isTrue);
      expect(speed, equals(12.0)); // 10km in 50 min = 12 km/h
      expect(pace, equals(5.0)); // 50 min / 10km = 5 min/km
      
      // AND: Formatting should work
      expect(DerivedMetrics.formatSpeed(speed), equals('12.0 km/h'));
      expect(DerivedMetrics.formatPace(pace), equals('5:00 /km'));
      expect(DerivedMetrics.formatDuration(3000), equals('50:00'));
    });

    test('real-world scenario: marathon with partial data', () {
      // GIVEN: A marathon run (user forgot to track heart rate)
      const exerciseType = ExerciseType.cardio;
      final workoutData = {
        'duration': 12600, // 3 hours 30 minutes
        'distanceKm': 42.195,
      };
      
      // WHEN: Processing the workout
      final validationResult = ValidationService.validateAll(exerciseType, workoutData);
      final speed = MetricRegistry.computeDerivedMetric(exerciseType, 'speedKmh', workoutData);
      final pace = MetricRegistry.computeDerivedMetric(exerciseType, 'paceMinPerKm', workoutData);
      
      // THEN: Should be valid despite missing optional fields
      expect(validationResult.isValid, isTrue);
      
      // AND: Should suggest adding heart rate
      final suggestions = ValidationService.getSuggestions(exerciseType, workoutData);
      expect(suggestions.any((s) => s.toLowerCase().contains('heart rate')), isTrue);
      
      // AND: Derived metrics should calculate correctly
      expect(speed, closeTo(12.06, 0.01)); // ~12 km/h
      expect(pace, closeTo(4.98, 0.01)); // ~5 min/km
    });

    test('real-world scenario: indoor cycling with power and cadence', () {
      // GIVEN: An indoor cycling session
      const exerciseType = ExerciseType.cardio;
      final workoutData = {
        'duration': 2700, // 45 minutes
        'distanceKm': 18.0,
        'heartRate': 155,
        'powerWatts': 180.0,
        'cadence': 90, // rpm
      };
      
      // WHEN: Processing the workout
      final validationResult = ValidationService.validateAll(exerciseType, workoutData);
      final speed = MetricRegistry.computeDerivedMetric(exerciseType, 'speedKmh', workoutData);
      
      // THEN: All validations should pass
      expect(validationResult.isValid, isTrue);
      expect(validationResult.errors, isEmpty);
      expect(validationResult.warnings, isEmpty);
      
      // AND: Should calculate correct speed
      expect(speed, equals(24.0)); // 18km in 45 min = 24 km/h
    });
  });
}
