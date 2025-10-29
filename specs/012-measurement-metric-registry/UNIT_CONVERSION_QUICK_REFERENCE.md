# Unit Conversion Quick Reference

**Date**: October 28, 2025
**For**: Feature F8 (Settings & Preferences), Feature F0 (Measurement Model Fix)

---

## TL;DR - One-Page Decision Summary

### Where Conversions Happen
**Service Layer + Widget Layer (Hybrid)**
- Core logic in `UnitConversionService` (reusable, testable)
- Display formatting in widgets via Riverpod providers (reactive)
- DAO layer returns raw data only (no conversion)

### Canonical Storage Units
- **Weight**: kg (kilograms)
- **Distance**: km (kilometers)
- **Duration**: seconds
- **Speed**: km/h

### Key Design Points
1. Store data in canonical units, convert on display
2. No Drift custom converters needed - use separate columns with clear names
3. Preferences already exist in `MeasurementPreferencesModel` - just integrate
4. Riverpod providers automatically handle reactive updates when user changes units

---

## Architecture Diagram

```
Database (Canonical Units)
    ↓
    └─→ DAO (returns raw data)
        ↓
        └─→ UnitConversionService (pure conversions)
            ↓
            └─→ Riverpod Providers (caching + reactivity)
                ↓
                └─→ Widgets (display layer)
```

---

## Code Templates

### 1. UnitConversionService
```dart
// lib/services/unit_conversion_service.dart
class UnitConversionService {
  static const double kgToLbs = 2.20462;
  static const double kmToMiles = 0.621371;

  // Conversions
  double convertWeight(double kg, WeightUnit unit) => 
    unit == WeightUnit.lbs ? kg * kgToLbs : kg;
  
  double convertDistance(double km, DistanceUnit unit) => 
    unit == DistanceUnit.miles ? km * kmToMiles : km;

  // Formatting
  String formatWeight(double kg, WeightUnit unit, {int decimals = 1}) =>
    '${convertWeight(kg, unit).toStringAsFixed(decimals)} ${unit.displayName}';
    
  String formatDistance(double km, DistanceUnit unit, {int decimals = 2}) =>
    '${convertDistance(km, unit).toStringAsFixed(decimals)} ${unit.displayName}';

  // Calculations
  double calculateSpeed(double distanceKm, int durationSeconds, DistanceUnit unit) {
    final distance = convertDistance(distanceKm, unit);
    final hours = durationSeconds / 3600;
    return distance / hours;
  }

  double calculatePace(double distanceKm, int durationSeconds) {
    final minutes = durationSeconds / 60;
    return distanceKm > 0 ? minutes / distanceKm : 0.0;
  }
}
```

### 2. Riverpod Providers
```dart
// lib/providers/unit_conversion_providers.dart
final unitConversionServiceProvider = Provider<UnitConversionService>((ref) {
  return UnitConversionService();
});

final weightUnitProvider = Provider<WeightUnit>((ref) {
  final settingsState = ref.watch(settingsPreferencesProvider);
  return settingsState.settingsPreferences?.measurementPreferences.weightUnit 
    ?? WeightUnit.kg;
});

final displayWeightProvider = Provider.family<String, double>((ref, weightKg) {
  final converter = ref.watch(unitConversionServiceProvider);
  final unit = ref.watch(weightUnitProvider);
  return converter.formatWeight(weightKg, unit);
});
```

### 3. Widget Usage
```dart
// In widgets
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

### 4. Input Field Pattern
```dart
// Convert user input to canonical unit for storage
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
          final kg = converter.weightToCanonical(parsed, unit);
          onSaved(kg);
        }
      },
      decoration: InputDecoration(label: Text('Weight (${unit.displayName})')),
    );
  }
}
```

---

## Database Schema

### DO: Clear Column Names with Units
```dart
class WorkoutSetsTable extends Table {
  RealColumn get weightKg => real().nullable()();        // Always kg
  RealColumn get distanceKm => real().nullable()();      // Always km
  IntColumn get durationSeconds => integer().nullable()(); // Always seconds
  IntColumn get heartRate => integer().nullable()();     // Always bpm
  RealColumn get powerWatts => real().nullable()();      // Always watts
}
```

### DON'T: Ambiguous Column Names
```dart
class WorkoutSetsTable extends Table {
  RealColumn get weight => real().nullable()();          // Ambiguous!
  RealColumn get distance => real().nullable()();        // Ambiguous!
  IntColumn get duration => integer().nullable()();      // Ambiguous!
}
```

---

## Conversion Constants

```dart
// Weight conversions (canonical: kg)
1 kg = 2.20462 lbs
1 kg = 0.157473 stones
1 lbs = 0.453592 kg
1 stone = 6.35029 kg

// Distance conversions (canonical: km)
1 km = 0.621371 miles
1 mile = 1.60934 km

// All conversions are exact to 5 decimal places
```

---

## Integration Checklist

### Phase 1: Service Creation (1 day)
- [x] Create `UnitConversionService` with all methods
- [x] Create Riverpod providers
- [x] Write unit tests for conversions
- [x] Verify round-trip conversions

### Phase 2: Database Updates (1 day)
- [ ] Add new columns to `WorkoutSetsTable`
- [ ] Create v6 migration
- [ ] Backfill existing data
- [ ] Test migration

### Phase 3: Widget Integration (2 days)
- [ ] Update stats widgets to use conversion providers
- [ ] Update input fields to convert to canonical
- [ ] Update personal records display
- [ ] Update charts

### Phase 4: Settings UI (1 day)
- [ ] Complete `MeasurementPreferencesScreen`
- [ ] Add unit selection UI
- [ ] Test reactive updates

### Phase 5: Testing (1 day)
- [ ] Integration tests
- [ ] Edge case tests
- [ ] Performance benchmarks

---

## Reactive Updates (No Manual Refresh Needed!)

When user changes units in settings:
1. Settings provider notifies all listeners
2. Unit preference providers automatically update
3. All widgets watching those providers re-build
4. Conversions run with new unit preference
5. UI updates automatically

**Zero code needed to handle unit changes!** Riverpod's reactive system handles everything.

---

## Common Patterns

### Display Any Metric Converted to User's Unit
```dart
final displayValue = converter.formatDistance(canonicalKm, userDistanceUnit);
```

### Calculate Speed from Distance and Duration
```dart
final speedKmh = converter.calculateSpeed(distanceKm, durationSeconds, DistanceUnit.km);
final speedMph = converter.calculateSpeed(distanceKm, durationSeconds, DistanceUnit.miles);
```

### Calculate Pace
```dart
final paceLowerMin = converter.calculatePace(distanceKm, durationSeconds); // min/km
final formattedPace = converter.formatPace(distanceKm, durationSeconds, userUnit);
```

### Format Duration
```dart
final formatted = converter.formatDuration(durationSeconds); // "30:45" or "1:30:45"
```

### Validate Input Range
```dart
if (converter.isReasonableWeight(kg)) {
  // Save weight
}
```

---

## Questions & Answers

**Q: What if user changes units mid-session?**
A: Automatically handled by Riverpod. No code needed. All widgets watching unit preferences will re-render.

**Q: Should we store both units in database?**
A: No. Store canonical unit only. Convert on display. This prevents inconsistencies and rounding errors from accumulating.

**Q: Do we need Drift custom converters?**
A: No. Use separate columns with clear names (e.g., `weightKg`, `distanceKm`).

**Q: How to test conversions?**
A: UnitConversionService is stateless. Test with unit tests. Test round-trip conversions to verify no precision loss.

**Q: What about caching?**
A: Riverpod providers handle caching automatically. Service is stateless (pure functions).

---

## File Locations

- Service: `/lib/services/unit_conversion_service.dart`
- Providers: `/lib/providers/unit_conversion_providers.dart`
- Settings Model: `/lib/features/settings/data/models/settings_preferences_model.dart`
- User Profile Model: `/lib/features/settings/data/models/user_profile_model.dart` (has unit enums)
- Tests: `/test/services/unit_conversion_service_test.dart`

---

## Related Specifications

- **Full Research**: `unit_conversion_patterns.md` (34 KB)
- **Metric Registry**: `RESEARCH_SUMMARY.md` (metric field definitions)
- **Database Migration**: `drift_migration_research.md` (adding columns safely)
- **Feature Roadmap**: Feature F8 (Settings), Feature F0 (Measurement Model)

---

## Key References in Codebase

### Existing Models
- `WeightUnit` enum: kg, lbs, stones
- `DistanceUnit` enum: km, miles
- `HeightUnit` enum: cm, ftIn
- `TemperatureUnit` enum: celsius, fahrenheit
- `MeasurementPreferencesModel`: Already has all unit preferences

### Existing Services
- `StatisticsService`: Uses calculations, needs conversion for display
- `ExerciseLibrary`: May need unit conversions for display
- Settings/Preferences providers: Already watch settings

### Existing Tables
- `WorkoutSetsTable`: Currently has `weight`, `distance`, `duration` (ambiguous)
- `ExercisesTable`: Has exercise type information
- `UserPreferencesTable`: Stores user preferences including units

---

## Performance Targets

- Metric lookup: <1ms
- Conversion function: <1ms
- Format string: <5ms
- Widget rebuild (with conversion): <50ms
- Full screen render: <200ms

**All achievable with stateless service + Riverpod caching**

