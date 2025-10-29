import 'package:flutter_test/flutter_test.dart';
import 'package:fitly/services/unit_converter.dart';
import 'package:fitly/models/weight_unit.dart';
import 'package:fitly/models/distance_unit.dart';

/// Unit tests for UnitConverter utility class
void main() {
  group('UnitConverter', () {
    group('Weight Conversions', () {
      test('kgToLb converts correctly', () {
        expect(UnitConverter.kgToLb(0), equals(0));
        expect(UnitConverter.kgToLb(1), closeTo(2.20462, 0.00001));
        expect(UnitConverter.kgToLb(100), closeTo(220.462, 0.001));
        expect(UnitConverter.kgToLb(50.5), closeTo(111.333, 0.001));
      });

      test('lbToKg converts correctly', () {
        expect(UnitConverter.lbToKg(0), equals(0));
        expect(UnitConverter.lbToKg(220.462), closeTo(100, 0.001));
        expect(UnitConverter.lbToKg(100), closeTo(45.359, 0.001));
      });

      test('kg <-> lb round-trip conversions are accurate', () {
        final testValues = [0.0, 1.0, 50.0, 100.0, 225.5];
        for (final kg in testValues) {
          final lb = UnitConverter.kgToLb(kg);
          final backToKg = UnitConverter.lbToKg(lb);
          expect(backToKg, closeTo(kg, 0.0001));
        }
      });
    });

    group('Distance Conversions', () {
      test('kmToMi converts correctly', () {
        expect(UnitConverter.kmToMi(0), equals(0));
        expect(UnitConverter.kmToMi(1), closeTo(0.621371, 0.000001));
        expect(UnitConverter.kmToMi(5), closeTo(3.106855, 0.00001));
        expect(UnitConverter.kmToMi(10), closeTo(6.21371, 0.0001));
      });

      test('miToKm converts correctly', () {
        expect(UnitConverter.miToKm(0), equals(0));
        expect(UnitConverter.miToKm(1), closeTo(1.60934, 0.00001));
        expect(UnitConverter.miToKm(5), closeTo(8.0467, 0.001));
      });

      test('km <-> mi round-trip conversions are accurate', () {
        final testValues = [0.0, 1.0, 5.0, 10.0, 42.195];
        for (final km in testValues) {
          final mi = UnitConverter.kmToMi(km);
          final backToKm = UnitConverter.miToKm(mi);
          expect(backToKm, closeTo(km, 0.0001));
        }
      });
    });

    group('Speed Conversions', () {
      test('kmhToMph converts correctly', () {
        expect(UnitConverter.kmhToMph(0), equals(0));
        expect(UnitConverter.kmhToMph(10), closeTo(6.21371, 0.0001));
        expect(UnitConverter.kmhToMph(100), closeTo(62.1371, 0.001));
      });

      test('mphToKmh converts correctly', () {
        expect(UnitConverter.mphToKmh(0), equals(0));
        expect(UnitConverter.mphToKmh(10), closeTo(16.0934, 0.001));
        expect(UnitConverter.mphToKmh(60), closeTo(96.5606, 0.001));
      });
    });

    group('Pace Conversions', () {
      test('paceKmToMi converts correctly', () {
        // 5 min/km should be ~8.05 min/mi
        expect(UnitConverter.paceKmToMi(5), closeTo(8.047, 0.01));
        expect(UnitConverter.paceKmToMi(6), closeTo(9.656, 0.01));
      });

      test('paceMiToKm converts correctly', () {
        // 8 min/mi should be ~4.97 min/km
        expect(UnitConverter.paceMiToKm(8), closeTo(4.971, 0.01));
        expect(UnitConverter.paceMiToKm(10), closeTo(6.214, 0.01));
      });

      test('pace km <-> mi round-trip conversions are accurate', () {
        final testPaces = [4.0, 5.0, 6.0, 7.5];
        for (final paceKm in testPaces) {
          final paceMi = UnitConverter.paceKmToMi(paceKm);
          final backToPaceKm = UnitConverter.paceMiToKm(paceMi);
          expect(backToPaceKm, closeTo(paceKm, 0.001));
        }
      });
    });

    group('Formatting Functions', () {
      test('formatWeight formats correctly for kg', () {
        expect(UnitConverter.formatWeight(50.0, WeightUnit.kg), equals('50 kg'));
        expect(UnitConverter.formatWeight(50.5, WeightUnit.kg), equals('50.5 kg'));
        expect(UnitConverter.formatWeight(50.55, WeightUnit.kg), equals('50.6 kg')); // Rounds to 1 decimal
      });

      test('formatWeight formats correctly for lb', () {
        expect(UnitConverter.formatWeight(110.0, WeightUnit.lb), equals('110 lb'));
        expect(UnitConverter.formatWeight(110.25, WeightUnit.lb), equals('110.3 lb')); // Rounds to 1 decimal
      });

      test('formatDistance formats correctly for km', () {
        expect(UnitConverter.formatDistance(5.0, DistanceUnit.km), equals('5 km'));
        expect(UnitConverter.formatDistance(5.12, DistanceUnit.km), equals('5.12 km'));
        expect(UnitConverter.formatDistance(5.127, DistanceUnit.km), equals('5.13 km')); // Rounds to 2 decimals
      });

      test('formatDistance formats correctly for mi', () {
        expect(UnitConverter.formatDistance(3.1, DistanceUnit.mi), equals('3.1 mi'));
        expect(UnitConverter.formatDistance(3.107, DistanceUnit.mi), equals('3.11 mi'));
      });

      test('formatPace formats correctly for km', () {
        expect(UnitConverter.formatPace(5.0, DistanceUnit.km), equals('5:00 /km'));
        expect(UnitConverter.formatPace(5.5, DistanceUnit.km), equals('5:30 /km'));
        expect(UnitConverter.formatPace(4.75, DistanceUnit.km), equals('4:45 /km'));
      });

      test('formatPace formats correctly for mi', () {
        expect(UnitConverter.formatPace(8.0, DistanceUnit.mi), equals('8:00 /mi'));
        expect(UnitConverter.formatPace(7.5, DistanceUnit.mi), equals('7:30 /mi'));
      });

      test('formatSpeed formats correctly for km/h', () {
        expect(UnitConverter.formatSpeed(10.0, DistanceUnit.km), equals('10 km/h'));
        expect(UnitConverter.formatSpeed(12.5, DistanceUnit.km), equals('12.5 km/h'));
        expect(UnitConverter.formatSpeed(12.55, DistanceUnit.km), equals('12.6 km/h')); // Rounds to 1 decimal
      });

      test('formatSpeed formats correctly for mph', () {
        expect(UnitConverter.formatSpeed(6.0, DistanceUnit.mi), equals('6 mph'));
        expect(UnitConverter.formatSpeed(6.25, DistanceUnit.mi), equals('6.3 mph'));
      });
    });

    group('Parsing Functions', () {
      test('parseWeight parses plain numbers correctly', () {
        expect(UnitConverter.parseWeight('50', WeightUnit.kg), equals(50.0));
        expect(UnitConverter.parseWeight('50.5', WeightUnit.kg), equals(50.5));
        expect(UnitConverter.parseWeight('  75  ', WeightUnit.kg), equals(75.0)); // Handles whitespace
      });

      test('parseWeight parses with kg unit correctly', () {
        expect(UnitConverter.parseWeight('50 kg', WeightUnit.kg), equals(50.0));
        expect(UnitConverter.parseWeight('50kg', WeightUnit.kg), equals(50.0));
        expect(UnitConverter.parseWeight('50.5 kg', WeightUnit.kg), equals(50.5));
      });

      test('parseWeight parses with lb unit correctly', () {
        expect(UnitConverter.parseWeight('110 lb', WeightUnit.lb), equals(110.0));
        expect(UnitConverter.parseWeight('110lb', WeightUnit.lb), equals(110.0));
      });

      test('parseWeight converts between units when parsing', () {
        // Input is in kg but expected unit is lb
        final result = UnitConverter.parseWeight('50 kg', WeightUnit.lb);
        expect(result, closeTo(110.231, 0.001));
      });

      test('parseWeight throws FormatException for invalid input', () {
        expect(
          () => UnitConverter.parseWeight('abc', WeightUnit.kg),
          throwsA(isA<FormatException>()),
        );
        expect(
          () => UnitConverter.parseWeight('50 xyz', WeightUnit.kg),
          throwsA(isA<FormatException>()),
        );
      });

      test('parseDistance parses plain numbers correctly', () {
        expect(UnitConverter.parseDistance('5', DistanceUnit.km), equals(5.0));
        expect(UnitConverter.parseDistance('5.5', DistanceUnit.km), equals(5.5));
        expect(UnitConverter.parseDistance('  10  ', DistanceUnit.km), equals(10.0));
      });

      test('parseDistance parses with km unit correctly', () {
        expect(UnitConverter.parseDistance('5 km', DistanceUnit.km), equals(5.0));
        expect(UnitConverter.parseDistance('5km', DistanceUnit.km), equals(5.0));
        expect(UnitConverter.parseDistance('5.5 km', DistanceUnit.km), equals(5.5));
      });

      test('parseDistance parses with mi unit correctly', () {
        expect(UnitConverter.parseDistance('3.1 mi', DistanceUnit.mi), equals(3.1));
        expect(UnitConverter.parseDistance('3.1mi', DistanceUnit.mi), equals(3.1));
      });

      test('parseDistance converts between units when parsing', () {
        // Input is in km but expected unit is mi
        final result = UnitConverter.parseDistance('5 km', DistanceUnit.mi);
        expect(result, closeTo(3.107, 0.001));
      });

      test('parseDistance throws FormatException for invalid input', () {
        expect(
          () => UnitConverter.parseDistance('abc', DistanceUnit.km),
          throwsA(isA<FormatException>()),
        );
        expect(
          () => UnitConverter.parseDistance('5 xyz', DistanceUnit.km),
          throwsA(isA<FormatException>()),
        );
      });
    });

    group('Edge Cases', () {
      test('handles zero values correctly', () {
        expect(UnitConverter.kgToLb(0), equals(0));
        expect(UnitConverter.lbToKg(0), equals(0));
        expect(UnitConverter.kmToMi(0), equals(0));
        expect(UnitConverter.miToKm(0), equals(0));
      });

      test('handles negative values correctly', () {
        // Negative values might not make physical sense but should not crash
        expect(UnitConverter.kgToLb(-5), closeTo(-11.023, 0.001));
        expect(UnitConverter.kmToMi(-10), closeTo(-6.214, 0.001));
      });

      test('handles very large values correctly', () {
        expect(UnitConverter.kgToLb(1000), closeTo(2204.62, 0.01));
        expect(UnitConverter.kmToMi(1000), closeTo(621.371, 0.001));
      });
    });
  });
}
