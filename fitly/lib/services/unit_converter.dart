import 'package:fitly/models/weight_unit.dart';
import 'package:fitly/models/distance_unit.dart';

/// Utility class for converting between different measurement units
class UnitConverter {
  // Conversion constants
  static const double _kgToLbMultiplier = 2.20462;
  static const double _kmToMiMultiplier = 0.621371;
  
  // Weight conversions
  static double kgToLb(double kg) {
    return kg * _kgToLbMultiplier;
  }

  static double lbToKg(double lb) {
    return lb / _kgToLbMultiplier;
  }

  // Distance conversions
  static double kmToMi(double km) {
    return km * _kmToMiMultiplier;
  }

  static double miToKm(double mi) {
    return mi / _kmToMiMultiplier;
  }

  // Speed conversions
  static double kmhToMph(double kmh) {
    return kmh * _kmToMiMultiplier;
  }

  static double mphToKmh(double mph) {
    return mph / _kmToMiMultiplier;
  }

  // Pace conversions (time per distance)
  static double paceKmToMi(double paceKm) {
    // pace is time per unit distance, so we multiply by the distance conversion ratio
    return paceKm / _kmToMiMultiplier;
  }

  static double paceMiToKm(double paceMi) {
    return paceMi * _kmToMiMultiplier;
  }

  // Formatting functions
  static String formatWeight(double weight, WeightUnit unit) {
    final roundedWeight = (weight * 10).roundToDouble() / 10; // Round to 1 decimal place
    return '${roundedWeight.toStringAsFixed(1).replaceAll(RegExp(r'\.0$'), '')} ${unit.displayName}';
  }

  static String formatDistance(double distance, DistanceUnit unit) {
    final roundedDistance = (distance * 100).roundToDouble() / 100; // Round to 2 decimal places
    return '${roundedDistance.toStringAsFixed(2).replaceAll(RegExp(r'\.?0+$'), '')} ${unit.displayName}';
  }

  static String formatPace(double pace, DistanceUnit unit) {
    final totalMinutes = pace;
    final minutes = totalMinutes.floor();
    final seconds = ((totalMinutes - minutes) * 60).round();
    
    final minutesStr = minutes.toString();
    final secondsStr = seconds.toString().padLeft(2, '0');
    
    return '$minutesStr:$secondsStr /${unit.displayName}';
  }

  static String formatSpeed(double speed, DistanceUnit unit) {
    final roundedSpeed = (speed * 10).roundToDouble() / 10; // Round to 1 decimal place
    final unitStr = unit == DistanceUnit.km ? 'km/h' : 'mph';
    return '${roundedSpeed.toStringAsFixed(1).replaceAll(RegExp(r'\.0$'), '')} $unitStr';
  }

  // Parsing functions
  static double parseWeight(String input, WeightUnit expectedUnit) {
    final cleanInput = input.trim();
    
    // Try to extract number and unit
    final match = RegExp(r'^([\d.]+)\s*(kg|lb)?$').firstMatch(cleanInput.toLowerCase());
    
    if (match == null) {
      throw FormatException('Invalid weight format: $input');
    }
    
    final value = double.parse(match.group(1)!);
    final unitStr = match.group(2);
    
    if (unitStr == null) {
      // No unit specified, assume expected unit
      return value;
    }
    
    final unit = unitStr == 'kg' ? WeightUnit.kg : WeightUnit.lb;
    
    if (unit != expectedUnit) {
      // Convert to expected unit
      return unit == WeightUnit.kg ? kgToLb(value) : lbToKg(value);
    }
    
    return value;
  }

  static double parseDistance(String input, DistanceUnit expectedUnit) {
    final cleanInput = input.trim();
    
    // Try to extract number and unit
    final match = RegExp(r'^([\d.]+)\s*(km|mi)?$').firstMatch(cleanInput.toLowerCase());
    
    if (match == null) {
      throw FormatException('Invalid distance format: $input');
    }
    
    final value = double.parse(match.group(1)!);
    final unitStr = match.group(2);
    
    if (unitStr == null) {
      // No unit specified, assume expected unit
      return value;
    }
    
    final unit = unitStr == 'km' ? DistanceUnit.km : DistanceUnit.mi;
    
    if (unit != expectedUnit) {
      // Convert to expected unit
      return unit == DistanceUnit.km ? kmToMi(value) : miToKm(value);
    }
    
    return value;
  }
}
