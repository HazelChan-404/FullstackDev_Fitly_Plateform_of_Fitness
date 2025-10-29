import 'package:flutter_test/flutter_test.dart';
import 'package:fitly/models/exercise.dart';
import 'package:fitly/models/metric_registry.dart';

/// Contract tests for MetricRegistry API
///
/// These tests define the expected interface and behavior of MetricRegistry.
/// They MUST FAIL initially until MetricRegistry is implemented.
void main() {
  group('MetricRegistry Contract Tests', () {
    test('getConfig returns TypeConfig for all ExerciseType values', () {
      // Test that every ExerciseType has a configuration
      for (final type in ExerciseType.values) {
        expect(
          () => MetricRegistry.getConfig(type),
          returnsNormally,
          reason: 'getConfig should return TypeConfig for $type',
        );

        final config = MetricRegistry.getConfig(type);
        expect(config, isNotNull, reason: 'TypeConfig for $type should not be null');
        expect(config.requiredFields, isA<List<String>>());
        expect(config.optionalFields, isA<List<String>>());
        expect(config.units, isA<Map<String, String>>());
        expect(config.validators, isA<Map<String, Function>>());
        expect(config.derivedMetrics, isA<Map<String, Function>>());
      }
    });

    test('getRequiredFields returns correct fields for strength', () {
      final fields = MetricRegistry.getRequiredFields(ExerciseType.strength);

      expect(fields, contains('weight'));
      expect(fields, contains('reps'));
      expect(fields.length, equals(2));
    });

    test('getRequiredFields returns correct fields for cardio', () {
      final fields = MetricRegistry.getRequiredFields(ExerciseType.cardio);

      expect(fields, contains('duration'));
      expect(fields.length, equals(1), reason: 'Cardio requires only duration');
    });

    test('getRequiredFields returns correct fields for hiit', () {
      final fields = MetricRegistry.getRequiredFields(ExerciseType.hiit);

      expect(fields, contains('duration'));
      expect(fields, contains('workSec'));
      expect(fields, contains('restSec'));
      expect(fields, contains('rounds'));
      expect(fields.length, equals(4));
    });

    test('getRequiredFields returns correct fields for stretch', () {
      final fields = MetricRegistry.getRequiredFields(ExerciseType.stretch);

      expect(fields, contains('duration'));
      expect(fields.length, equals(1));
    });

    test('getOptionalFields returns correct fields for cardio', () {
      final fields = MetricRegistry.getOptionalFields(ExerciseType.cardio);

      expect(fields, contains('distanceKm'));
      expect(fields, contains('heartRate'));
      expect(fields, contains('powerWatts'));
      expect(fields, contains('cadence'));
      expect(fields.length, equals(4));
    });

    test('getOptionalFields returns correct fields for hiit', () {
      final fields = MetricRegistry.getOptionalFields(ExerciseType.hiit);

      expect(fields, contains('reps'), reason: 'HIIT can optionally track average reps per round');
      expect(fields.length, equals(1));
    });

    test('validateField rejects negative weight', () {
      final isValid = MetricRegistry.validateField(ExerciseType.strength, 'weight', -10.0);

      expect(isValid, isFalse, reason: 'Weight cannot be negative');
    });

    test('validateField accepts valid weight', () {
      final isValid = MetricRegistry.validateField(ExerciseType.strength, 'weight', 50.0);

      expect(isValid, isTrue, reason: 'Valid weight should pass validation');
    });

    test('validateField rejects excessive reps', () {
      final isValid = MetricRegistry.validateField(ExerciseType.strength, 'reps', 1001);

      expect(isValid, isFalse, reason: 'Reps > 1000 are unrealistic');
    });

    test('validateField accepts valid reps', () {
      final isValid = MetricRegistry.validateField(ExerciseType.strength, 'reps', 10);

      expect(isValid, isTrue);
    });

    test('validateField rejects heart rate > 220', () {
      final isValid = MetricRegistry.validateField(ExerciseType.cardio, 'heartRate', 230);

      expect(isValid, isFalse, reason: 'Heart rate > 220 bpm is outside valid range');
    });

    test('validateField rejects heart rate < 40', () {
      final isValid = MetricRegistry.validateField(ExerciseType.cardio, 'heartRate', 30);

      expect(isValid, isFalse, reason: 'Heart rate < 40 bpm is outside valid range');
    });

    test('validateField accepts valid heart rate', () {
      final isValid = MetricRegistry.validateField(ExerciseType.cardio, 'heartRate', 165);

      expect(isValid, isTrue);
    });

    test('validateField accepts null for optional fields', () {
      final isValid = MetricRegistry.validateField(ExerciseType.cardio, 'heartRate', null);

      expect(isValid, isTrue, reason: 'Optional fields can be null');
    });

    test('validateField rejects excessive rounds', () {
      final isValid = MetricRegistry.validateField(ExerciseType.hiit, 'rounds', 101);

      expect(isValid, isFalse, reason: 'Rounds > 100 are unrealistic');
    });

    test('validateField validates holdType values', () {
      expect(
        MetricRegistry.validateField(ExerciseType.stretch, 'holdType', 'static'),
        isTrue,
      );
      expect(
        MetricRegistry.validateField(ExerciseType.stretch, 'holdType', 'dynamic'),
        isTrue,
      );
      expect(
        MetricRegistry.validateField(ExerciseType.stretch, 'holdType', 'invalid'),
        isFalse,
        reason: 'Only static and dynamic are valid hold types',
      );
    });

    test('computeDerivedMetric calculates volume for strength', () {
      final volume = MetricRegistry.computeDerivedMetric(
        ExerciseType.strength,
        'volume',
        {'weight': 50.0, 'reps': 10},
      );

      expect(volume, equals(500.0));
    });

    test('computeDerivedMetric calculates speedKmh for cardio', () {
      final speed = MetricRegistry.computeDerivedMetric(
        ExerciseType.cardio,
        'speedKmh',
        {'distanceKm': 5.0, 'duration': 1800}, // 5km in 30 minutes
      );

      expect(speed, equals(10.0), reason: '5km in 1800 seconds = 10 km/h');
    });

    test('computeDerivedMetric calculates paceMinPerKm for cardio', () {
      final pace = MetricRegistry.computeDerivedMetric(
        ExerciseType.cardio,
        'paceMinPerKm',
        {'distanceKm': 5.0, 'duration': 1800}, // 5km in 30 minutes
      );

      expect(pace, equals(6.0), reason: '1800 seconds / 60 / 5km = 6 min/km');
    });

    test('computeDerivedMetric calculates totalWorkSec for hiit', () {
      final totalWork = MetricRegistry.computeDerivedMetric(
        ExerciseType.hiit,
        'totalWorkSec',
        {'rounds': 8, 'workSec': 20},
      );

      expect(totalWork, equals(160), reason: '8 rounds × 20 seconds = 160 seconds');
    });

    test('computeDerivedMetric returns null when required data is missing', () {
      final volume = MetricRegistry.computeDerivedMetric(
        ExerciseType.strength,
        'volume',
        {'weight': 50.0}, // missing reps
      );

      expect(volume, isNull, reason: 'Should return null when data is incomplete');
    });

    test('computeDerivedMetric returns null when distance is zero', () {
      final pace = MetricRegistry.computeDerivedMetric(
        ExerciseType.cardio,
        'paceMinPerKm',
        {'distanceKm': 0.0, 'duration': 1800},
      );

      expect(pace, isNull, reason: 'Division by zero should return null');
    });

    test('getUnit returns correct unit for weight', () {
      final unit = MetricRegistry.getUnit(ExerciseType.strength, 'weight');

      expect(unit, equals('kg'));
    });

    test('getUnit returns correct unit for distanceKm', () {
      final unit = MetricRegistry.getUnit(ExerciseType.cardio, 'distanceKm');

      expect(unit, equals('km'));
    });

    test('getUnit returns correct unit for duration', () {
      final unit = MetricRegistry.getUnit(ExerciseType.cardio, 'duration');

      expect(unit, equals('sec'));
    });

    test('isRequiredField correctly identifies required fields', () {
      expect(
        MetricRegistry.isRequiredField(ExerciseType.strength, 'weight'),
        isTrue,
      );
      expect(
        MetricRegistry.isRequiredField(ExerciseType.cardio, 'duration'),
        isTrue,
      );
      expect(
        MetricRegistry.isRequiredField(ExerciseType.cardio, 'heartRate'),
        isFalse,
        reason: 'heartRate is optional for cardio',
      );
    });

    test('validateRequiredFields validates data completeness', () {
      expect(
        MetricRegistry.hasRequiredFields(
          ExerciseType.strength,
          {'weight': 50.0, 'reps': 10},
        ),
        isTrue,
      );
      expect(
        MetricRegistry.hasRequiredFields(
          ExerciseType.strength,
          {'weight': 50.0}, // missing reps
        ),
        isFalse,
      );
    });
  });
}
