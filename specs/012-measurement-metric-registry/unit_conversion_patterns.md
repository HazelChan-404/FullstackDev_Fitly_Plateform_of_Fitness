# Unit Conversion Patterns for Fitness Apps - Comprehensive Research

**Date**: October 28, 2025
**Status**: Research Complete
**Relevance**: Feature roadmap F8 (Settings & Preferences), F0 (Measurement Model Fix)

---

## Executive Summary

This research provides a clean, extensible pattern for storing canonical units (kg/km/sec) in the database and converting them on display based on user preferences. The solution integrates seamlessly with the existing codebase and supports future multi-unit display scenarios.

**Key Decision**: **Service-based conversion layer** with tight integration to settings/preferences, placing conversions closest to the display layer (UI widgets) with optional caching at the service level.

---

## Part 1: Where Should Conversions Happen?

### Analysis of Three Approaches

#### Option A: DAO Layer (Database Conversion)
```dart
// In WorkoutSetDao
Future<WorkoutSet> getWorkoutSetForDisplay(String id, UserPreferences prefs) async {
  final raw = await getWorkoutSet(id);
  return raw.convertToDisplayUnits(prefs);
}
```

**Pros:**
- Centralized - all conversions in one place
- Single query returns display-ready data
- Works well for batch operations

**Cons:**
- Dao becomes unit-aware (violates separation of concerns)
- Different queries needed for different unit systems
- Harder to cache intermediate results
- Tight coupling between storage and display layers
- Complicates DAO testing

**Verdict**: ❌ Not recommended for this codebase

---

#### Option B: Service Layer (Recommended)
```dart
// lib/services/unit_conversion_service.dart
class UnitConversionService {
  final SettingsRepository _settingsRepo;
  
  /// Convert stored weight (kg) to user's preferred unit
  Future<double> convertWeight(double kg) async {
    final prefs = await _settingsRepo.getMeasurementPreferences();
    return _convertKgToUnit(kg, prefs.weightUnit);
  }
  
  /// Format and convert in one step
  Future<String> displayWeight(double kg) async {
    final converted = await convertWeight(kg);
    final prefs = await _settingsRepo.getMeasurementPreferences();
    return _formatNumber(converted, prefs);
  }
}
```

**Pros:**
- Clean separation of concerns
- Reusable across screens and widgets
- Easy to test in isolation
- Supports caching strategies
- Extensible for future requirements
- Fits fitly's service architecture

**Cons:**
- Adds one layer of abstraction
- Async calls (but acceptable - preferences are accessed frequently anyway)

**Verdict**: ✅ Recommended

---

#### Option C: Widget Layer (Also Good)
```dart
// In widgets directly
class WeightDisplay extends ConsumerWidget {
  final double weightKg;
  
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final prefs = ref.watch(measurementPreferencesProvider);
    final displayWeight = _convertKg(weightKg, prefs.weightUnit);
    return Text('$displayWeight ${prefs.weightUnit.displayName}');
  }
}
```

**Pros:**
- Simple for small widgets
- Direct access to Riverpod providers
- Good for one-off conversions

**Cons:**
- Duplicated conversion logic across multiple widgets
- Hard to maintain consistency
- No caching benefits
- Testing is harder

**Verdict**: ⚠️ Acceptable for simple cases, but combine with service layer for complex scenarios

---

### Recommended Architecture

**Hybrid approach**: Service layer + Widget layer
- Service layer: Core conversion logic, caching, validation
- Widget layer: Use service via Riverpod providers, keep UI-specific formatting
- DAO layer: Returns raw data only (no conversion)

This mirrors fitly's current architecture (services + providers + widgets).

---

## Part 2: Handling User Display Unit Preferences

### Current State in fitly

**Good news**: The infrastructure already exists!

```dart
// In MeasurementPreferencesModel (settings_preferences_model.dart)
class MeasurementPreferencesModel {
  final WeightUnit weightUnit;        // kg, lbs, stones
  final DistanceUnit distanceUnit;    // km, miles
  final HeightUnit heightUnit;        // cm, ftIn
  final TemperatureUnit temperatureUnit;  // celsius, fahrenheit
  final TimeFormat timeFormat;        // h12, h24
  final DateFormat dateFormat;        // mmDdYyyy, ddMmYyyy, yyyyMmDd
  final int decimalPlaces;
  final bool useThousandsSeparator;
  // ...
}
```

**Existing enums with display names**:
- WeightUnit: kg, lbs, stones
- DistanceUnit: km, miles
- HeightUnit: cm, ftIn
- TemperatureUnit: celsius, fahrenheit

### Accessing Preferences in Widgets

**Current provider structure**:
```dart
// lib/features/settings/presentation/providers/settings_provider.dart
final settingsPreferencesProvider = StateNotifierProvider<
  SettingsNotifier,
  SettingsState
>(...);

// Then in widgets:
final settingsState = ref.watch(settingsPreferencesProvider);
final prefs = settingsState.settingsPreferences?.measurementPreferences;
```

**New approach**: Create dedicated conversion providers

```dart
// lib/services/providers/unit_conversion_providers.dart
final measurementPreferencesProvider = Provider<MeasurementPreferencesModel?>((ref) {
  final settingsState = ref.watch(settingsPreferencesProvider);
  return settingsState.settingsPreferences?.measurementPreferences;
});

final unitConversionServiceProvider = Provider<UnitConversionService>((ref) {
  return UnitConversionService(
    preferencesProvider: measurementPreferencesProvider,
  );
});
```

---

## Part 3: Drift Type Converter Patterns

### Drift's Approach to Custom Types

Drift does NOT directly support custom type converters in the way you might expect from ORM frameworks. However, there are clean patterns:

#### Pattern 1: RealColumn + Manual Conversion (Recommended)
```dart
// In WorkoutSetsTable
class WorkoutSetsTable extends Table {
  RealColumn get weight => real().nullable()();  // Always kg
  RealColumn get distanceKm => real().nullable()();  // Always km
  IntColumn get durationSeconds => integer().nullable()();  // Always seconds
}

// Never store mixed units in the same column
// Each canonical unit has its own column
```

**Why this is clean:**
- Drift doesn't need custom converters
- Type safety: always know the unit
- Simple SQL schema
- Easy migrations

#### Pattern 2: String Representation (For Complex Types)
If you ever need to store structured data:
```dart
// Rarely needed, but possible
class WorkoutSetsTable extends Table {
  TextColumn get metricsJson => text()();  // {"heartRate": 150, "power": 250}
}

// Then deserialize in DAO:
extension WorkoutSetX on WorkoutSet {
  Map<String, dynamic> get metricsData => jsonDecode(metricsJson);
}
```

**Use only when:** Dealing with optional complex metrics (rarely needed)

#### Pattern 3: Manual TypeConverter (If Drift Requires)
Drift supports ValueSerializer for custom types, but for fitness data, the above patterns are cleaner.

```dart
// Only use if necessary
class UnitsConverter extends TypeConverter<Units, String> {
  const UnitsConverter();

  @override
  Units map(String fromDb) {
    return Units.fromName(fromDb);
  }

  @override
  String map(Units value) {
    return value.name;
  }
}

// Usage in table:
@override
TextColumn get units => text().withConverter(UnitsConverter())();
```

### Recommendation for fitly

**Use Pattern 1**: Separate RealColumns with canonical units in column names.

Example implementation:
```dart
// lib/models/workout_set.dart
class WorkoutSetsTable extends Table {
  // ... existing columns ...
  
  // Weight metrics (always kg)
  RealColumn get weightKg => real().nullable()();
  
  // Distance metrics (always km)
  RealColumn get distanceKm => real().nullable()();
  
  // Cardio metrics
  IntColumn get durationSeconds => integer().nullable()();
  IntColumn get heartRate => integer().nullable()();
  RealColumn get powerWatts => real().nullable()();
  
  // HIIT metrics
  IntColumn get workDurationSeconds => integer().nullable()();
  IntColumn get restDurationSeconds => integer().nullable()();
  IntColumn get rounds => integer().nullable()();
}

// Extension methods for convenience:
extension WorkoutSetConversions on WorkoutSet {
  double get weightInLbs => weightKg! * 2.20462;
  double get distanceInMiles => distanceKm! * 0.621371;
  String formatWeight(WeightUnit unit) {
    final value = unit == WeightUnit.kg ? weightKg : weightInLbs;
    return '${value?.toStringAsFixed(1)} ${unit.displayName}';
  }
}
```

---

## Part 4: Comprehensive Conversion Functions

### Weight Conversions
```dart
// lib/services/unit_conversion_service.dart

class UnitConversionService {
  // Canonical storage: KILOGRAMS
  
  static const double _kgToLbs = 2.20462;
  static const double _kgToStones = 0.157473;
  
  /// Convert kg to user's preferred weight unit
  double convertWeight(double kg, WeightUnit unit) {
    switch (unit) {
      case WeightUnit.kg:
        return kg;
      case WeightUnit.lbs:
        return kg * _kgToLbs;
      case WeightUnit.stones:
        return kg * _kgToStones;
    }
  }
  
  /// Convert from user's unit to kg (for storage)
  double convertWeightToKg(double value, WeightUnit unit) {
    switch (unit) {
      case WeightUnit.kg:
        return value;
      case WeightUnit.lbs:
        return value / _kgToLbs;
      case WeightUnit.stones:
        return value / _kgToStones;
    }
  }
  
  /// Format weight with unit and precision
  String formatWeight(double kg, WeightUnit unit, {int decimals = 1}) {
    final converted = convertWeight(kg, unit);
    return '${converted.toStringAsFixed(decimals)} ${unit.displayName}';
  }
}
```

### Distance Conversions
```dart
class UnitConversionService {
  // Canonical storage: KILOMETERS
  
  static const double _kmToMiles = 0.621371;
  
  /// Convert km to user's preferred distance unit
  double convertDistance(double km, DistanceUnit unit) {
    switch (unit) {
      case DistanceUnit.km:
        return km;
      case DistanceUnit.miles:
        return km * _kmToMiles;
    }
  }
  
  /// Convert from user's unit to km (for storage)
  double convertDistanceToKm(double value, DistanceUnit unit) {
    switch (unit) {
      case DistanceUnit.km:
        return value;
      case DistanceUnit.miles:
        return value / _kmToMiles;
    }
  }
  
  String formatDistance(double km, DistanceUnit unit, {int decimals = 2}) {
    final converted = convertDistance(km, unit);
    return '${converted.toStringAsFixed(decimals)} ${unit.displayName}';
  }
}
```

### Speed Conversions
```dart
class UnitConversionService {
  // Canonical storage: km/h
  
  /// km/h to mph
  double convertSpeed(double kmh, DistanceUnit unit) {
    return unit == DistanceUnit.miles 
      ? kmh * 0.621371  // kmh to mph
      : kmh;            // already kmh
  }
  
  /// Calculate from distance and duration
  double calculateSpeed(double distanceKm, int durationSeconds) {
    final hours = durationSeconds / 3600;
    return hours > 0 ? distanceKm / hours : 0.0;
  }
}
```

### Pace Conversions
```dart
class UnitConversionService {
  // Canonical storage: min/km
  
  /// Calculate pace (minutes per km or mile)
  /// distanceKm: distance traveled in kilometers
  /// durationSeconds: time taken in seconds
  /// Returns: minutes per unit distance
  double calculatePace(double distanceKm, int durationSeconds, DistanceUnit unit) {
    if (distanceKm <= 0 || durationSeconds <= 0) return 0.0;
    
    final distance = unit == DistanceUnit.miles 
      ? distanceKm * 0.621371 
      : distanceKm;
    
    final minutes = durationSeconds / 60;
    return minutes / distance;
  }
  
  /// Format pace nicely
  String formatPace(double distanceKm, int durationSeconds, DistanceUnit unit) {
    final pace = calculatePace(distanceKm, durationSeconds, unit);
    if (pace == 0.0) return 'N/A';
    
    final minutes = pace.toInt();
    final seconds = ((pace - minutes) * 60).toInt();
    final unitLabel = unit == DistanceUnit.miles ? 'mi' : 'km';
    return '$minutes:${seconds.toString().padLeft(2, '0')}/$unitLabel';
  }
}
```

### Time Conversions
```dart
class UnitConversionService {
  // Canonical storage: SECONDS
  
  /// Convert seconds to minutes (common display unit)
  double secondsToMinutes(int seconds) => seconds / 60.0;
  
  /// Format duration nicely
  String formatDuration(int seconds) {
    final hours = seconds ~/ 3600;
    final minutes = (seconds % 3600) ~/ 60;
    final secs = seconds % 60;
    
    if (hours > 0) {
      return '$hours:${minutes.toString().padLeft(2, '0')}:${secs.toString().padLeft(2, '0')}';
    }
    return '$minutes:${secs.toString().padLeft(2, '0')}';
  }
}
```

---

## Part 5: Service Design Pattern

### Complete UnitConversionService

```dart
// lib/services/unit_conversion_service.dart

import 'package:fitly/features/settings/data/models/user_profile_model.dart';

/// Handles all unit conversions between canonical storage units and display units
/// 
/// Canonical Units (Storage):
/// - Weight: kg
/// - Distance: km
/// - Duration: seconds
/// - Speed: km/h
/// 
/// Design principles:
/// 1. No database knowledge (just conversions)
/// 2. Stateless (no caching within service)
/// 3. Pure functions (no side effects)
/// 4. Testable in isolation
class UnitConversionService {
  // Conversion constants
  static const double kgToLbs = 2.20462;
  static const double kgToStones = 0.157473;
  static const double kmToMiles = 0.621371;

  /// Convert weight from kg to target unit
  double convertWeight(double kg, WeightUnit targetUnit) {
    switch (targetUnit) {
      case WeightUnit.kg:
        return kg;
      case WeightUnit.lbs:
        return kg * kgToLbs;
      case WeightUnit.stones:
        return kg * kgToStones;
    }
  }

  /// Convert weight from user's unit to kg (for storage)
  double weightToCanonical(double value, WeightUnit sourceUnit) {
    switch (sourceUnit) {
      case WeightUnit.kg:
        return value;
      case WeightUnit.lbs:
        return value / kgToLbs;
      case WeightUnit.stones:
        return value / kgToStones;
    }
  }

  /// Convert distance from km to target unit
  double convertDistance(double km, DistanceUnit targetUnit) {
    switch (targetUnit) {
      case DistanceUnit.km:
        return km;
      case DistanceUnit.miles:
        return km * kmToMiles;
    }
  }

  /// Convert distance from user's unit to km (for storage)
  double distanceToCanonical(double value, DistanceUnit sourceUnit) {
    switch (sourceUnit) {
      case DistanceUnit.km:
        return value;
      case DistanceUnit.miles:
        return value / kmToMiles;
    }
  }

  /// Calculate speed (km/h or mph)
  double calculateSpeed(double distanceKm, int durationSeconds, DistanceUnit unit) {
    if (distanceKm <= 0 || durationSeconds <= 0) return 0.0;
    
    final distance = convertDistance(distanceKm, unit);
    final hours = durationSeconds / 3600;
    return distance / hours;
  }

  /// Calculate pace (min/km or min/mi)
  double calculatePace(double distanceKm, int durationSeconds) {
    if (distanceKm <= 0 || durationSeconds <= 0) return 0.0;
    
    final minutes = durationSeconds / 60;
    return minutes / distanceKm;
  }

  /// Format duration to HH:MM:SS
  String formatDuration(int seconds) {
    final hours = seconds ~/ 3600;
    final minutes = (seconds % 3600) ~/ 60;
    final secs = seconds % 60;

    if (hours > 0) {
      return '$hours:${minutes.toString().padLeft(2, '0')}:${secs.toString().padLeft(2, '0')}';
    }
    return '${minutes}:${secs.toString().padLeft(2, '0')}';
  }

  /// Format weight with unit and precision
  String formatWeight(
    double kg,
    WeightUnit unit, {
    int decimals = 1,
  }) {
    final converted = convertWeight(kg, unit);
    return '${converted.toStringAsFixed(decimals)} ${unit.displayName}';
  }

  /// Format distance with unit and precision
  String formatDistance(
    double km,
    DistanceUnit unit, {
    int decimals = 2,
  }) {
    final converted = convertDistance(km, unit);
    return '${converted.toStringAsFixed(decimals)} ${unit.displayName}';
  }

  /// Format speed with unit
  String formatSpeed(
    double distanceKm,
    int durationSeconds,
    DistanceUnit unit, {
    int decimals = 2,
  }) {
    final speed = calculateSpeed(distanceKm, durationSeconds, unit);
    final unitLabel = unit == DistanceUnit.miles ? 'mph' : 'km/h';
    return '${speed.toStringAsFixed(decimals)} $unitLabel';
  }

  /// Format pace with unit
  String formatPace(
    double distanceKm,
    int durationSeconds,
    DistanceUnit unit,
  ) {
    if (distanceKm <= 0 || durationSeconds <= 0) return 'N/A';
    
    final pace = calculatePace(distanceKm, durationSeconds);
    final convertedDistance = convertDistance(distanceKm, unit);
    final convertedPace = calculatePace(convertedDistance, durationSeconds);
    
    final minutes = convertedPace.toInt();
    final seconds = ((convertedPace - minutes) * 60).toInt();
    final unitLabel = unit == DistanceUnit.miles ? 'mi' : 'km';
    
    return '$minutes:${seconds.toString().padLeft(2, '0')}/$unitLabel';
  }

  /// Validate reasonable ranges for conversions
  bool isReasonableWeight(double kg) {
    return kg > 0 && kg < 500;  // 0-500 kg range
  }

  bool isReasonableDistance(double km) {
    return km > 0 && km < 500;  // 0-500 km range
  }

  bool isReasonableSpeed(double kmh) {
    return kmh > 0 && kmh < 100;  // 0-100 km/h range
  }
}
```

### Riverpod Provider Integration

```dart
// lib/providers/unit_conversion_providers.dart

import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../services/unit_conversion_service.dart';
import '../features/settings/presentation/providers/settings_provider.dart';

/// Provides the unit conversion service (stateless, cacheable)
final unitConversionServiceProvider = Provider<UnitConversionService>((ref) {
  return UnitConversionService();
});

/// Convenience providers for common conversions

/// Convert weight with user preferences
final displayWeightProvider = Provider.family<String, double>((ref, weightKg) {
  final converter = ref.watch(unitConversionServiceProvider);
  final settingsState = ref.watch(settingsPreferencesProvider);
  final prefs = settingsState.settingsPreferences?.measurementPreferences;
  
  if (prefs == null) {
    return converter.formatWeight(weightKg, WeightUnit.kg);
  }
  
  return converter.formatWeight(weightKg, prefs.weightUnit);
});

/// Convert distance with user preferences
final displayDistanceProvider = Provider.family<String, double>((ref, distanceKm) {
  final converter = ref.watch(unitConversionServiceProvider);
  final settingsState = ref.watch(settingsPreferencesProvider);
  final prefs = settingsState.settingsPreferences?.measurementPreferences;
  
  if (prefs == null) {
    return converter.formatDistance(distanceKm, DistanceUnit.km);
  }
  
  return converter.formatDistance(distanceKm, prefs.distanceUnit);
});

/// Get current user's weight unit preference
final weightUnitProvider = Provider<WeightUnit>((ref) {
  final settingsState = ref.watch(settingsPreferencesProvider);
  return settingsState.settingsPreferences?.measurementPreferences.weightUnit ?? WeightUnit.kg;
});

/// Get current user's distance unit preference
final distanceUnitProvider = Provider<DistanceUnit>((ref) {
  final settingsState = ref.watch(settingsPreferencesProvider);
  return settingsState.settingsPreferences?.measurementPreferences.distanceUnit ?? DistanceUnit.km;
});
```

---

## Part 6: Integration with Widgets

### Basic Usage Pattern

```dart
// OLD: Hardcoded units
class WorkoutStatsWidget extends StatelessWidget {
  final double totalDistanceKm;
  
  @override
  Widget build(BuildContext context) {
    return Text('Distance: ${totalDistanceKm.toStringAsFixed(1)} km');
  }
}

// NEW: Using conversion service
class WorkoutStatsWidget extends ConsumerWidget {
  final double totalDistanceKm;
  
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final converter = ref.watch(unitConversionServiceProvider);
    final unit = ref.watch(distanceUnitProvider);
    
    final displayDistance = converter.formatDistance(totalDistanceKm, unit);
    
    return Text('Distance: $displayDistance');
  }
}
```

### Advanced Pattern: With Debouncing/Caching

```dart
// lib/screens/workout_detail_screen.dart

class WorkoutDetailScreen extends ConsumerWidget {
  final String workoutId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Watch preferences for reactive updates
    final distanceUnit = ref.watch(distanceUnitProvider);
    
    // Watch workout data
    final workoutAsync = ref.watch(workoutProvider(workoutId));
    
    // Watch conversion service (stateless, cheap)
    final converter = ref.watch(unitConversionServiceProvider);
    
    return workoutAsync.when(
      loading: () => const LoadingWidget(),
      error: (err, st) => ErrorWidget(error: err),
      data: (workout) {
        // Conversions happen here, automatically re-run when units change
        final displayDistance = converter.formatDistance(
          workout.totalDistance,
          distanceUnit,
        );
        
        return Column(
          children: [
            Text('Total Distance: $displayDistance'),
            // More UI...
          ],
        );
      },
    );
  }
}
```

### Using with Statistics

```dart
// lib/services/statistics_service.dart

class StatisticsService {
  final AppDatabase _database;
  final UnitConversionService _converter;
  
  Future<WorkoutStatistics> getWorkoutStatistics(
    String userId, {
    MeasurementPreferencesModel? preferences,
  }) async {
    final stats = await _calculateRawStatistics(userId);
    
    // If preferences provided, convert for display
    if (preferences != null) {
      return _convertStatisticsForDisplay(stats, preferences);
    }
    
    return stats;
  }
  
  WorkoutStatistics _convertStatisticsForDisplay(
    WorkoutStatistics raw,
    MeasurementPreferencesModel prefs,
  ) {
    return raw.copyWith(
      totalDistanceKmDisplay: _converter.formatDistance(
        raw.totalDistanceKm,
        prefs.distanceUnit,
      ),
      avgWeightKgDisplay: _converter.formatWeight(
        raw.avgWeightKg,
        prefs.weightUnit,
      ),
    );
  }
}
```

---

## Part 7: Handling Multiple Scenarios

### Scenario 1: User Changes Units Mid-Session
**Decision**: Cached values in `MeasurementPreferencesModel` automatically invalidate via Riverpod watch.

```dart
// When user changes units in settings:
// 1. SettingsProvider notifies all watchers
// 2. distanceUnitProvider updates
// 3. All widgets with displayDistanceProvider re-compute
// 4. UI automatically updates

// Zero code changes needed in UI - it's reactive!
```

### Scenario 2: Displaying Multiple Units Simultaneously
**Decision**: Create specialized providers for this.

```dart
// lib/providers/unit_conversion_providers.dart

/// Show both metric and imperial
final dualUnitDisplayProvider = Provider.family<DualUnitDisplay, double>((ref, distanceKm) {
  final converter = ref.watch(unitConversionServiceProvider);
  
  return DualUnitDisplay(
    metricValue: converter.formatDistance(distanceKm, DistanceUnit.km),
    imperialValue: converter.formatDistance(distanceKm, DistanceUnit.miles),
  );
});

// Usage in widget
class ComparisonWidget extends ConsumerWidget {
  final double distanceKm;
  
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final dualDisplay = ref.watch(dualUnitDisplayProvider(distanceKm));
    
    return Row(
      children: [
        Text(dualDisplay.metricValue),
        Text(' / '),
        Text(dualDisplay.imperialValue),
      ],
    );
  }
}
```

### Scenario 3: Input Form Validation
**Decision**: Accept input in user's preferred unit, convert to canonical before saving.

```dart
// lib/widgets/weight_input_field.dart

class WeightInputField extends ConsumerWidget {
  final void Function(double kg) onSaved;
  
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final unit = ref.watch(weightUnitProvider);
    final converter = ref.watch(unitConversionServiceProvider);
    
    return TextField(
      onSubmitted: (value) {
        final parsed = double.tryParse(value);
        if (parsed != null) {
          // Convert from display unit to kg (canonical)
          final kg = converter.weightToCanonical(parsed, unit);
          onSaved(kg);
        }
      },
      decoration: InputDecoration(
        label: Text('Weight (${unit.displayName})'),
        hintText: 'Enter weight',
      ),
    );
  }
}
```

---

## Part 8: Best Practices for Unit Handling

### 1. Database Schema Best Practices
```dart
// DO: Use clear naming with canonical units
class WorkoutSetsTable extends Table {
  RealColumn get weightKg => real().nullable()();       // Clear
  RealColumn get distanceKm => real().nullable()();     // Clear
  IntColumn get durationSeconds => integer().nullable()(); // Clear
}

// DON'T: Ambiguous column names
class WorkoutSetsTable extends Table {
  RealColumn get weight => real().nullable()();         // Ambiguous
  RealColumn get distance => real().nullable()();       // Ambiguous
}
```

### 2. Conversion Constants
```dart
// DO: Define constants in one place
class UnitConversionService {
  static const double kgToLbs = 2.20462;  // Exact conversion
}

// DON'T: Scatter magic numbers
final lbs = kg * 2.2;  // Wrong precision, inconsistent
final lbs = kg * 2.20462;  // Duplicated
```

### 3. Null Safety
```dart
// DO: Handle nulls explicitly
double convertWeight(double? kg, WeightUnit unit) {
  if (kg == null) return 0.0;
  return kg * kgToLbs;
}

// DON'T: Assume non-null
double convertWeight(double kg, WeightUnit unit) {  // Will crash if null
  return kg * kgToLbs;
}
```

### 4. Rounding and Precision
```dart
// DO: Round at display time, not storage
final stored = 75.4637 kg;  // Full precision in DB
final displayed = stored.toStringAsFixed(1);  // "75.5 kg"

// DON'T: Round during storage
final stored = 75.5;  // Loses precision
```

### 5. Testing Conversions
```dart
// lib/services/tests/unit_conversion_service_test.dart

void main() {
  group('UnitConversionService', () {
    final converter = UnitConversionService();
    
    test('kg to lbs conversion', () {
      expect(converter.convertWeight(1.0, WeightUnit.lbs), 2.20462);
    });
    
    test('round-trip conversion', () {
      const originalKg = 75.0;
      final lbs = converter.convertWeight(originalKg, WeightUnit.lbs);
      final backToKg = converter.weightToCanonical(lbs, WeightUnit.lbs);
      expect(backToKg, closeTo(originalKg, 0.001));
    });
    
    test('pace calculation', () {
      final pace = converter.calculatePace(10.0, 3600);  // 10 km in 1 hour
      expect(pace, closeTo(6.0, 0.01));  // 6 min/km
    });
  });
}
```

---

## Part 9: Migration Strategy for Existing Data

### Current State
- `WorkoutSetsTable` stores `weight` and `distance` (ambiguous units)
- Unknown whether existing data is kg/lbs or km/miles

### Migration Approach

**Step 1**: Add new canonical columns (v6 migration)
```dart
// In app_database.dart
if (from <= 5 && to >= 6) {
  await _addCanonicalUnitColumns(m);
}

Future<void> _addCanonicalUnitColumns(Migrator m) async {
  // New columns with clear naming
  await m.addColumn(workoutSetsTable, workoutSetsTable.weightKg);
  await m.addColumn(workoutSetsTable, workoutSetsTable.distanceKm);
}
```

**Step 2**: Data backfill (with user guidance)
```dart
// Assume all existing data is kg/km (most conservative)
// Notify user they can correct in settings if needed
Future<void> _backfillCanonicalUnits() async {
  await _database.customStatement('''
    UPDATE workout_sets_table
    SET weight_kg = weight, distance_km = distance
    WHERE weight_kg IS NULL AND weight IS NOT NULL;
  ''');
}
```

**Step 3**: Deprecate old columns after safe period
```dart
// Keep old columns for 2-3 versions, then drop
// This allows downgrade if needed
```

---

## Part 10: Future Extensibility (Feature F8)

### For Settings UI (MeasurementPreferencesScreen)
```dart
// lib/features/settings/presentation/screens/measurement_preferences_screen.dart

class MeasurementPreferencesScreen extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final prefs = ref.watch(measurementPreferencesProvider);
    
    return ListView(
      children: [
        SettingsTile(
          title: 'Weight Unit',
          value: prefs?.weightUnit.displayName ?? 'kg',
          onTap: () => _showWeightUnitPicker(context, ref),
        ),
        SettingsTile(
          title: 'Distance Unit',
          value: prefs?.distanceUnit.displayName ?? 'km',
          onTap: () => _showDistanceUnitPicker(context, ref),
        ),
        // ... other units ...
      ],
    );
  }
  
  void _showWeightUnitPicker(BuildContext context, WidgetRef ref) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Select Weight Unit'),
        content: Column(
          children: WeightUnit.values.map((unit) {
            return RadioListTile<WeightUnit>(
              title: Text(unit.displayName),
              value: unit,
              groupValue: ref.watch(weightUnitProvider),
              onChanged: (unit) {
                if (unit != null) {
                  // Update via settings provider
                  ref.read(settingsPreferencesProvider.notifier).updateWeightUnit(unit);
                  Navigator.pop(context);
                }
              },
            );
          }).toList(),
        ),
      ),
    );
  }
}
```

### Caching Strategy for Performance
```dart
// lib/services/unit_conversion_cache.dart

class UnitConversionCache {
  static const _maxCacheSize = 1000;
  final Map<String, double> _cache = {};
  
  /// Format weight with caching
  String formatWeightCached(double kg, WeightUnit unit) {
    final key = '${kg}_${unit.name}';
    
    if (_cache.containsKey(key)) {
      return _cache[key].toString();
    }
    
    final converter = UnitConversionService();
    final result = converter.formatWeight(kg, unit);
    
    if (_cache.length > _maxCacheSize) {
      _cache.remove(_cache.keys.first);  // FIFO eviction
    }
    
    _cache[key] = double.parse(result.split(' ')[0]);
    return result;
  }
}
```

---

## Part 11: Decision Summary

| Question | Decision | Rationale |
|----------|----------|-----------|
| Where conversions happen? | Service layer + Widgets | Clean separation, reusable, testable |
| User preference handling? | MeasurementPreferencesModel (existing) | Already in place, just extend |
| Drift converters needed? | No - use separate columns | Simpler, no custom converters needed |
| Canonical units? | kg, km, seconds, km/h | Standard, matches existing codebase |
| Caching strategy? | Provider-based (Riverpod) | Automatic invalidation on pref changes |
| Input conversion? | Convert to canonical before save | Ensures data consistency |
| Testing? | Unit + widget tests | Conversions are pure functions |
| Future multi-unit display? | Use family providers | Reactive, extensible |

---

## Part 12: Implementation Checklist for Feature F8

### Phase 1: Core Service (1-2 days)
- [ ] Create `UnitConversionService` with all conversion methods
- [ ] Create Riverpod providers in `unit_conversion_providers.dart`
- [ ] Add unit tests for all conversion functions
- [ ] Verify round-trip conversions (no precision loss)

### Phase 2: Database Schema Update (1 day)
- [ ] Add new canonical unit columns to `WorkoutSetsTable`
- [ ] Create v6 migration in `app_database.dart`
- [ ] Backfill existing data with assumptions
- [ ] Test migration with production-like data

### Phase 3: Widget Integration (2-3 days)
- [ ] Update stats display widgets to use conversion providers
- [ ] Create weight/distance input fields with conversion
- [ ] Update personal records display
- [ ] Update charts to show converted values

### Phase 4: Settings UI (1-2 days)
- [ ] Complete `MeasurementPreferencesScreen` implementation
- [ ] Add unit selection dropdowns
- [ ] Test reactive updates (change units, verify UI updates)
- [ ] Add help text explaining conversions

### Phase 5: Testing & Polish (1-2 days)
- [ ] Integration tests for full conversion flow
- [ ] Edge case handling (very heavy/light, very fast/slow)
- [ ] Performance benchmarking
- [ ] Documentation and comments

---

## Code Examples

### Example 1: CardioMetrics with Conversion
```dart
// lib/features/workout/models/metric_registry.dart

class CardioMetrics extends ExerciseMetrics {
  @override
  String get name => 'Cardio';
  
  @override
  List<SetFieldDefinition> get fields => [
    SetFieldDefinition(
      name: 'distance',
      label: 'Distance',
      unit: 'km',  // Always stored in km
      fieldType: FieldType.number,
      isRequired: false,
      helpText: 'Distance covered in kilometers',
    ),
    SetFieldDefinition(
      name: 'duration',
      label: 'Duration',
      unit: 'seconds',  // Always stored in seconds
      fieldType: FieldType.number,
      isRequired: true,
      helpText: 'Duration in seconds',
    ),
    SetFieldDefinition(
      name: 'heartRate',
      label: 'Heart Rate',
      unit: 'bpm',
      fieldType: FieldType.number,
      isRequired: false,
      validators: [RangeValidator(min: 40, max: 220)],
    ),
  ];
  
  @override
  ExerciseSet createDefaultSet() {
    return ExerciseSet(
      type: ExerciseType.cardio,
      distanceKm: 5.0,  // Default 5 km
      duration: 1800,   // Default 30 minutes
    );
  }
}

// In widgets, show with user's preferred units:
final converter = ref.watch(unitConversionServiceProvider);
final unit = ref.watch(distanceUnitProvider);
final displayDistance = converter.formatDistance(distanceKm, unit);
```

### Example 2: Display Widget with Reactive Updates
```dart
// lib/widgets/workout_stats_card.dart

class WorkoutStatsCard extends ConsumerWidget {
  final WorkoutSet set;
  
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // These will automatically re-compute when user changes preferences
    final distanceUnit = ref.watch(distanceUnitProvider);
    final weightUnit = ref.watch(weightUnitProvider);
    final converter = ref.watch(unitConversionServiceProvider);
    
    return Card(
      child: Column(
        children: [
          if (set.distanceKm != null)
            Text('Distance: ${converter.formatDistance(set.distanceKm!, distanceUnit)}'),
          if (set.weightKg != null)
            Text('Weight: ${converter.formatWeight(set.weightKg!, weightUnit)}'),
          if (set.duration != null)
            Text('Duration: ${converter.formatDuration(set.duration!)}'),
        ],
      ),
    );
  }
}
```

---

## References

### Existing Fitly Code
- `/lib/features/settings/data/models/settings_preferences_model.dart` - Preferences model
- `/lib/models/workout_set.dart` - Data model (needs updates)
- `/lib/features/settings/presentation/providers/user_profile_provider.dart` - Provider pattern

### Feature Specifications
- Feature Roadmap F8 (Settings & Preferences)
- Feature Roadmap F0 (Measurement Model Fix)

### Conversion Constants
- 1 kg = 2.20462 lbs (exact)
- 1 km = 0.621371 miles (exact)
- 1 stone = 6.35029 kg

### Related Research
- Drift migration research (existing)
- Metric registry documentation (existing)

