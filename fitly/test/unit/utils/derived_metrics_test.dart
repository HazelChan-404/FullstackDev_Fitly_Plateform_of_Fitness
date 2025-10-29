import 'package:flutter_test/flutter_test.dart';
import 'package:fitly/utils/derived_metrics.dart';

/// Unit tests for DerivedMetrics utility class
void main() {
  group('DerivedMetrics', () {
    group('Volume Calculations', () {
      test('calculateVolume returns correct value for valid inputs', () {
        expect(DerivedMetrics.calculateVolume(50.0, 10), equals(500.0));
        expect(DerivedMetrics.calculateVolume(100.0, 5), equals(500.0));
        expect(DerivedMetrics.calculateVolume(25.5, 8), equals(204.0));
      });

      test('calculateVolume returns null when weight is null', () {
        expect(DerivedMetrics.calculateVolume(null, 10), isNull);
      });

      test('calculateVolume returns null when reps is null', () {
        expect(DerivedMetrics.calculateVolume(50.0, null), isNull);
      });

      test('calculateVolume returns null when reps is zero', () {
        expect(DerivedMetrics.calculateVolume(50.0, 0), isNull);
      });

      test('calculateVolume returns null when weight is negative', () {
        expect(DerivedMetrics.calculateVolume(-10.0, 5), isNull);
      });

      test('calculateVolume handles zero weight', () {
        expect(DerivedMetrics.calculateVolume(0.0, 10), equals(0.0));
      });
    });

    group('Speed Calculations', () {
      test('calculateSpeed returns correct km/h for valid inputs', () {
        // 5 km in 1800 seconds (30 minutes) = 10 km/h
        expect(DerivedMetrics.calculateSpeed(5.0, 1800), equals(10.0));
        
        // 10 km in 3600 seconds (1 hour) = 10 km/h
        expect(DerivedMetrics.calculateSpeed(10.0, 3600), equals(10.0));
        
        // 21.1 km in 7200 seconds (2 hours) = 10.55 km/h
        expect(DerivedMetrics.calculateSpeed(21.1, 7200), closeTo(10.55, 0.01));
      });

      test('calculateSpeed returns null when distance is null', () {
        expect(DerivedMetrics.calculateSpeed(null, 1800), isNull);
      });

      test('calculateSpeed returns null when duration is null', () {
        expect(DerivedMetrics.calculateSpeed(5.0, null), isNull);
      });

      test('calculateSpeed returns null when duration is zero', () {
        expect(DerivedMetrics.calculateSpeed(5.0, 0), isNull);
      });

      test('calculateSpeed handles zero distance', () {
        expect(DerivedMetrics.calculateSpeed(0.0, 1800), equals(0.0));
      });
    });

    group('Pace Calculations', () {
      test('calculatePace returns correct min/km for valid inputs', () {
        // 5 km in 1800 seconds (30 minutes) = 6 min/km
        expect(DerivedMetrics.calculatePace(5.0, 1800), equals(6.0));
        
        // 10 km in 3000 seconds (50 minutes) = 5 min/km
        expect(DerivedMetrics.calculatePace(10.0, 3000), equals(5.0));
        
        // 5 km in 1500 seconds (25 minutes) = 5 min/km
        expect(DerivedMetrics.calculatePace(5.0, 1500), equals(5.0));
      });

      test('calculatePace returns null when distance is null', () {
        expect(DerivedMetrics.calculatePace(null, 1800), isNull);
      });

      test('calculatePace returns null when duration is null', () {
        expect(DerivedMetrics.calculatePace(5.0, null), isNull);
      });

      test('calculatePace returns null when duration is zero', () {
        expect(DerivedMetrics.calculatePace(5.0, 0), isNull);
      });

      test('calculatePace returns null when distance is zero', () {
        expect(DerivedMetrics.calculatePace(0.0, 1800), isNull);
      });

      test('calculatePace handles negative distance correctly', () {
        // Uses abs() for distance
        expect(DerivedMetrics.calculatePace(-5.0, 1800), equals(6.0));
      });
    });

    group('HIIT Calculations', () {
      test('calculateTotalWorkSec returns correct value', () {
        // 8 rounds × 20 seconds = 160 seconds
        expect(DerivedMetrics.calculateTotalWorkSec(8, 20), equals(160));
        
        // 10 rounds × 30 seconds = 300 seconds
        expect(DerivedMetrics.calculateTotalWorkSec(10, 30), equals(300));
      });

      test('calculateTotalWorkSec returns null when rounds is null', () {
        expect(DerivedMetrics.calculateTotalWorkSec(null, 20), isNull);
      });

      test('calculateTotalWorkSec returns null when workDurationSec is null', () {
        expect(DerivedMetrics.calculateTotalWorkSec(8, null), isNull);
      });

      test('calculateTotalWorkSec handles zero rounds', () {
        expect(DerivedMetrics.calculateTotalWorkSec(0, 20), equals(0));
      });

      test('calculateTotalDurationSec returns correct value', () {
        // 8 rounds × (20 work + 10 rest) = 240 seconds
        expect(DerivedMetrics.calculateTotalDurationSec(8, 20, 10), equals(240));
        
        // 10 rounds × (30 work + 15 rest) = 450 seconds
        expect(DerivedMetrics.calculateTotalDurationSec(10, 30, 15), equals(450));
      });

      test('calculateTotalDurationSec returns null when any parameter is null', () {
        expect(DerivedMetrics.calculateTotalDurationSec(null, 20, 10), isNull);
        expect(DerivedMetrics.calculateTotalDurationSec(8, null, 10), isNull);
        expect(DerivedMetrics.calculateTotalDurationSec(8, 20, null), isNull);
      });

      test('calculateTotalDurationSec handles zero rest', () {
        // 8 rounds × 20 seconds work (no rest) = 160 seconds
        expect(DerivedMetrics.calculateTotalDurationSec(8, 20, 0), equals(160));
      });
    });

    group('Stretch Calculations', () {
      test('calculateTotalStretchTime returns duration', () {
        expect(DerivedMetrics.calculateTotalStretchTime(60), equals(60));
        expect(DerivedMetrics.calculateTotalStretchTime(120), equals(120));
      });

      test('calculateTotalStretchTime returns null when duration is null', () {
        expect(DerivedMetrics.calculateTotalStretchTime(null), isNull);
      });
    });

    group('Bodyweight Calculations', () {
      test('calculateTotalReps returns reps', () {
        expect(DerivedMetrics.calculateTotalReps(10), equals(10));
        expect(DerivedMetrics.calculateTotalReps(50), equals(50));
      });

      test('calculateTotalReps returns null when reps is null', () {
        expect(DerivedMetrics.calculateTotalReps(null), isNull);
      });
    });

    group('Formatting Functions', () {
      test('formatPace formats correctly', () {
        expect(DerivedMetrics.formatPace(5.0), equals('5:00 /km'));
        expect(DerivedMetrics.formatPace(5.5), equals('5:30 /km'));
        expect(DerivedMetrics.formatPace(4.75), equals('4:45 /km'));
        expect(DerivedMetrics.formatPace(6.25), equals('6:15 /km'));
      });

      test('formatPace handles null', () {
        expect(DerivedMetrics.formatPace(null), equals('N/A'));
      });

      test('formatPace pads seconds with leading zero', () {
        expect(DerivedMetrics.formatPace(5.083333), equals('5:05 /km')); // 5 min 5 sec
        expect(DerivedMetrics.formatPace(4.016667), equals('4:01 /km')); // 4 min 1 sec
      });

      test('formatSpeed formats correctly', () {
        expect(DerivedMetrics.formatSpeed(10.0), equals('10.0 km/h')); // Includes .0
        expect(DerivedMetrics.formatSpeed(12.5), equals('12.5 km/h'));
        expect(DerivedMetrics.formatSpeed(12.55), equals('12.6 km/h')); // Rounds to 1 decimal
        expect(DerivedMetrics.formatSpeed(9.94), equals('9.9 km/h'));
      });

      test('formatSpeed handles null', () {
        expect(DerivedMetrics.formatSpeed(null), equals('N/A'));
      });

      test('formatVolume formats correctly', () {
        expect(DerivedMetrics.formatVolume(500.0), equals('500.0 kg'));
        expect(DerivedMetrics.formatVolume(1234.5), equals('1234.5 kg'));
        expect(DerivedMetrics.formatVolume(0.0), equals('0.0 kg'));
      });

      test('formatVolume handles null', () {
        expect(DerivedMetrics.formatVolume(null), equals('N/A'));
      });

      test('formatDuration formats seconds correctly', () {
        expect(DerivedMetrics.formatDuration(30), equals('0:30'));
        expect(DerivedMetrics.formatDuration(90), equals('1:30'));
        expect(DerivedMetrics.formatDuration(600), equals('10:00'));
      });

      test('formatDuration formats hours correctly', () {
        expect(DerivedMetrics.formatDuration(3661), equals('1:01:01'));
        expect(DerivedMetrics.formatDuration(7200), equals('2:00:00'));
        expect(DerivedMetrics.formatDuration(3723), equals('1:02:03'));
      });

      test('formatDuration pads minutes and seconds with leading zeros', () {
        expect(DerivedMetrics.formatDuration(65), equals('1:05'));
        expect(DerivedMetrics.formatDuration(3605), equals('1:00:05'));
        expect(DerivedMetrics.formatDuration(3665), equals('1:01:05'));
      });

      test('formatDuration handles null', () {
        expect(DerivedMetrics.formatDuration(null), equals('N/A'));
      });

      test('formatDuration handles zero', () {
        expect(DerivedMetrics.formatDuration(0), equals('0:00'));
      });
    });

    group('Edge Cases', () {
      test('calculations handle very small values', () {
        expect(DerivedMetrics.calculateVolume(0.5, 1), equals(0.5));
        expect(DerivedMetrics.calculateSpeed(0.1, 3600), closeTo(0.1, 0.001));
      });

      test('calculations handle very large values', () {
        expect(DerivedMetrics.calculateVolume(500.0, 100), equals(50000.0));
        expect(DerivedMetrics.calculateSpeed(100.0, 3600), closeTo(100.0, 0.001));
      });

      test('formatting handles edge case numbers', () {
        expect(DerivedMetrics.formatPace(0.0), equals('0:00 /km'));
        expect(DerivedMetrics.formatSpeed(0.0), equals('0.0 km/h')); // Includes .0
        expect(DerivedMetrics.formatVolume(0.0), equals('0.0 kg'));
      });
    });

    group('Real-world Scenarios', () {
      test('calculates marathon pace correctly', () {
        // 42.195 km in 10800 seconds (3 hours) = ~4.266 min/km
        final pace = DerivedMetrics.calculatePace(42.195, 10800);
        expect(pace, closeTo(4.266, 0.01)); // Relaxed tolerance
        expect(DerivedMetrics.formatPace(pace), equals('4:16 /km'));
      });

      test('calculates 5K run metrics correctly', () {
        // 5 km in 1500 seconds (25 minutes)
        final distance = 5.0;
        final duration = 1500;

        final pace = DerivedMetrics.calculatePace(distance, duration);
        final speed = DerivedMetrics.calculateSpeed(distance, duration);

        expect(pace, equals(5.0)); // 5 min/km
        expect(speed, equals(12.0)); // 12 km/h
        expect(DerivedMetrics.formatPace(pace), equals('5:00 /km'));
        expect(DerivedMetrics.formatSpeed(speed), equals('12.0 km/h')); // Includes .0
      });

      test('calculates strength training volume correctly', () {
        // Bench press: 3 sets of 100kg × 8 reps
        final totalVolume = DerivedMetrics.calculateVolume(100.0, 8)! * 3;
        expect(totalVolume, equals(2400.0));
        expect(DerivedMetrics.formatVolume(totalVolume), equals('2400.0 kg'));
      });

      test('calculates Tabata workout correctly', () {
        // Tabata: 8 rounds of 20 sec work + 10 sec rest
        final totalWork = DerivedMetrics.calculateTotalWorkSec(8, 20);
        final totalDuration = DerivedMetrics.calculateTotalDurationSec(8, 20, 10);
        
        expect(totalWork, equals(160));
        expect(totalDuration, equals(240));
        expect(DerivedMetrics.formatDuration(totalWork), equals('2:40'));
        expect(DerivedMetrics.formatDuration(totalDuration), equals('4:00'));
      });
    });
  });
}
