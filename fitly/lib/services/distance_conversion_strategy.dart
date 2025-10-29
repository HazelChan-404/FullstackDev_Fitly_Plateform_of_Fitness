import 'package:fitly/models/distance_unit.dart';

/// Strategy for handling distance unit conversions and database storage
/// 
/// This addresses the concern about users switching between km/miles and rounding issues
/// by storing in a base unit and converting on display
class DistanceConversionStrategy {
  
  /// Base storage unit: meters (to avoid floating point precision issues)
  /// 
  /// Why meters:
  /// - Integer storage avoids floating point rounding errors
  /// - Precise conversion to both km and miles
  /// - International standard unit
  static const double baseUnit = DistanceUnit.meters; // Hypothetical base unit
  
  /// Convert user input to base unit for database storage
  /// 
  /// This ensures precision regardless of user's preferred display unit
  static double convertToBaseUnit(double value, DistanceUnit inputUnit) {
    switch (inputUnit) {
      case DistanceUnit.km:
        return value * 1000; // 1 km = 1000 meters
      case DistanceUnit.mi:
        return value * 1609.344; // 1 mile = 1609.344 meters
      case DistanceUnit.meters:
        return value;
    }
  }
  
  /// Convert from base unit to user's preferred display unit
  /// 
  /// This handles the display formatting with appropriate precision
  static double convertFromBaseUnit(double meters, DistanceUnit displayUnit) {
    switch (displayUnit) {
      case DistanceUnit.km:
        return meters / 1000; // Convert meters to km
      case DistanceUnit.mi:
        return meters / 1609.344; // Convert meters to miles
      case DistanceUnit.meters:
        return meters;
    }
  }
  
  /// Format distance for user display with proper precision
  /// 
  /// This ensures consistent, user-friendly formatting
  static String formatForDisplay(double meters, DistanceUnit displayUnit) {
    final convertedValue = convertFromBaseUnit(meters, displayUnit);
    
    switch (displayUnit) {
      case DistanceUnit.km:
        // Show 2 decimal places for km (e.g., 5.25 km)
        final rounded = (convertedValue * 100).roundToDouble() / 100;
        return '${rounded.toStringAsFixed(2).replaceAll(RegExp(r'\.?0+$'), '')} km';
      case DistanceUnit.mi:
        // Show 2 decimal places for miles (e.g., 3.26 mi)
        final rounded = (convertedValue * 100).roundToDouble() / 100;
        return '${rounded.toStringAsFixed(2).replaceAll(RegExp(r'\.?0+$'), '')} mi';
      case DistanceUnit.meters:
        // Show 0 decimal places for meters (e.g., 5250 m)
        final rounded = convertedValue.round();
        return '${rounded} m';
    }
  }
  
  /// Parse user input and convert to base unit
  /// 
  /// Handles various input formats: "5.25 km", "3.26 mi", "5250 m", etc.
  static double parseInput(String input, DistanceUnit preferredUnit) {
    final cleanInput = input.trim().toLowerCase();
    
    // Try to extract number and unit
    final kmMatch = RegExp(r'^([\d.]+)\s*km$').firstMatch(cleanInput);
    final miMatch = RegExp(r'^([\d.]+)\s*mi$').firstMatch(cleanInput);
    final mMatch = RegExp(r'^([\d.]+)\s*m?$').firstMatch(cleanInput);
    
    double value;
    DistanceUnit detectedUnit;
    
    if (kmMatch != null) {
      value = double.parse(kmMatch.group(1)!);
      detectedUnit = DistanceUnit.km;
    } else if (miMatch != null) {
      value = double.parse(miMatch.group(1)!);
      detectedUnit = DistanceUnit.mi;
    } else if (mMatch != null) {
      value = double.parse(mMatch.group(1)!);
      detectedUnit = DistanceUnit.meters;
    } else {
      // No unit detected, assume preferred unit
      try {
        value = double.parse(cleanInput);
        detectedUnit = preferredUnit;
      } catch (e) {
        throw FormatException('Invalid distance format: $input');
      }
    }
    
    // Convert to base unit (meters) for storage
    return convertToBaseUnit(value, detectedUnit);
  }
  
  /// Validate distance range for different exercise types
  static bool isValidForExercise(double meters, String exerciseType) {
    switch (exerciseType.toLowerCase()) {
      case 'running':
      case 'cycling':
        return meters >= 100 && meters <= 200000; // 100m to 200km
      case 'swimming':
        return meters >= 50 && meters <= 10000; // 50m to 10km
      case 'walking':
        return meters >= 100 && meters <= 50000; // 100m to 50km
      default:
        return meters > 0 && meters <= 1000000; // Generic: >0 to 1000km
    }
  }
  
  /// Get suggested precision based on distance magnitude
  static String getSuggestedFormat(double meters, DistanceUnit displayUnit) {
    final convertedValue = convertFromBaseUnit(meters, displayUnit);
    
    switch (displayUnit) {
      case DistanceUnit.km:
        if (convertedValue < 1) {
          // For distances < 1km, show 3 decimal places (e.g., 0.542 km)
          final rounded = (convertedValue * 1000).roundToDouble() / 1000;
          return '${rounded.toStringAsFixed(3)} km';
        } else if (convertedValue < 10) {
          // For distances 1-10km, show 2 decimal places (e.g., 5.25 km)
          final rounded = (convertedValue * 100).roundToDouble() / 100;
          return '${rounded.toStringAsFixed(2)} km';
        } else {
          // For distances > 10km, show 1 decimal place (e.g., 21.5 km)
          final rounded = (convertedValue * 10).roundToDouble() / 10;
          return '${rounded.toStringAsFixed(1)} km';
        }
      case DistanceUnit.mi:
        if (convertedValue < 1) {
          // For distances < 1mi, show 3 decimal places (e.g., 0.262 mi)
          final rounded = (convertedValue * 1000).roundToDouble() / 1000;
          return '${rounded.toStringAsFixed(3)} mi';
        } else if (convertedValue < 10) {
          // For distances 1-10mi, show 2 decimal places (e.g., 3.26 mi)
          final rounded = (convertedValue * 100).roundToDouble() / 100;
          return '${rounded.toStringAsFixed(2)} mi';
        } else {
          // For distances > 10mi, show 1 decimal place (e.g., 13.2 mi)
          final rounded = (convertedValue * 10).roundToDouble() / 10;
          return '${rounded.toStringAsFixed(1)} mi';
        }
      case DistanceUnit.meters:
        if (convertedValue < 1000) {
          // For distances < 1000m, show no decimal (e.g., 542 m)
          return '${convertedValue.round()} m';
        } else {
          // For distances >= 1000m, show no decimal (e.g., 5250 m)
          return '${convertedValue.round()} m';
        }
    }
  }
}

/// Extension to add meters to DistanceUnit enum
extension DistanceUnitExtension on DistanceUnit {
  static const DistanceUnit meters = DistanceUnit.meters; // This would need to be added to enum
  
  String get displayName {
    switch (this) {
      case DistanceUnit.km:
        return 'km';
      case DistanceUnit.mi:
        return 'mi';
      case DistanceUnit.meters:
        return 'm';
    }
  }
}
