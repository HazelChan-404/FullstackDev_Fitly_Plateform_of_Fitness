# Unit Conversion Research Index

**Research Date**: October 28, 2025
**Status**: Complete
**Feature**: F8 (Settings & Preferences), F0 (Measurement Model Fix)

---

## Documents in This Research Package

### 1. UNIT_CONVERSION_QUICK_REFERENCE.md (3 KB)
**Read this first!** One-page decision summary with:
- TL;DR architecture decision
- Code templates ready to copy
- Integration checklist
- Q&A section
- Key file locations

**Best for**: Quick implementation, code examples, decision reminder

---

### 2. unit_conversion_patterns.md (34 KB)
**Comprehensive research document** with:
- Part 1: Where conversions should happen (DAO vs Service vs Widget)
- Part 2: Handling user display unit preferences
- Part 3: Drift type converter patterns
- Part 4: Comprehensive conversion functions (weight, distance, speed, pace, time)
- Part 5: Complete UnitConversionService design
- Part 6: Integration with widgets and Riverpod
- Part 7: Handling multiple scenarios (mid-session changes, dual units, input validation)
- Part 8: Best practices for unit handling
- Part 9: Migration strategy for existing data
- Part 10: Future extensibility (Feature F8)
- Part 11: Decision summary table
- Part 12: Implementation checklist

**Best for**: Understanding design rationale, detailed implementation, best practices

---

### 3. RESEARCH_SUMMARY.md (Existing)
**Metric registry research** covering:
- Dynamic form patterns
- Metric registry architecture
- Performance strategy
- State management architecture
- Implementation plan with phases
- Code structure overview
- Field mapping by exercise type
- Validation rules
- Testing strategy

**Best for**: Understanding exercise type -> metric mapping, form generation, validation

---

### 4. drift_migration_research.md (Existing)
**Database migration research** covering:
- Drift ALTER TABLE ADD COLUMN support
- Migration patterns
- Nullable column handling
- Safe migration approach
- Backfill strategy

**Best for**: Understanding how to safely add new columns for canonical units

---

### 5. VALIDATION_DOCUMENTATION_INDEX.md (Existing)
**Validation documentation index**

---

## Key Questions Answered

### Q1: Where should conversion happen?
**Answer**: Service layer + Widget layer (hybrid)
- **Service Layer**: Core conversion logic (pure, testable, reusable)
- **Widget Layer**: Riverpod providers handle reactivity
- **DAO Layer**: Returns raw data only (no conversion)

See: `unit_conversion_patterns.md` Part 1

### Q2: How to handle user preferences for display units?
**Answer**: Use existing `MeasurementPreferencesModel` with Riverpod providers
- `WeightUnit` enum already exists (kg, lbs, stones)
- `DistanceUnit` enum already exists (km, miles)
- Create unit-specific Riverpod providers for reactivity
- Unit changes automatically trigger widget rebuilds

See: `unit_conversion_patterns.md` Part 2, `UNIT_CONVERSION_QUICK_REFERENCE.md`

### Q3: Do we need Drift custom type converters?
**Answer**: No. Use separate columns with clear naming.
- Instead of ambiguous `weight` column, use `weightKg`
- Instead of ambiguous `distance` column, use `distanceKm`
- Each column name clearly indicates the canonical unit
- Drift's standard `RealColumn` and `IntColumn` work perfectly

See: `unit_conversion_patterns.md` Part 3

### Q4: What are best practices for unit handling?
**Answer**: 
1. Database schema: Use clear column names with units (e.g., `weightKg`, `distanceKm`)
2. Conversion constants: Define once in `UnitConversionService`
3. Null safety: Always handle null values explicitly
4. Rounding: Round at display time, not storage time
5. Testing: Test conversions with unit tests and round-trip validation

See: `unit_conversion_patterns.md` Part 8

### Q5: What specific conversions are needed?
**Answer**: Implemented in `UnitConversionService`:
- **Weight**: kg ↔ lbs (2.20462), kg ↔ stones (0.157473)
- **Distance**: km ↔ miles (0.621371)
- **Speed**: km/h ↔ mph (0.621371)
- **Pace**: min/km ↔ min/mi (calculated from distance and time)
- **Time**: seconds ↔ minutes, formatted as HH:MM:SS

See: `unit_conversion_patterns.md` Part 4, `UNIT_CONVERSION_QUICK_REFERENCE.md`

---

## Code Location Reference

### Models (Already Exist)
| Item | Location | Status |
|------|----------|--------|
| WeightUnit enum | `/lib/features/settings/data/models/user_profile_model.dart` | ✓ Complete |
| DistanceUnit enum | `/lib/features/settings/data/models/user_profile_model.dart` | ✓ Complete |
| HeightUnit enum | `/lib/features/settings/data/models/user_profile_model.dart` | ✓ Complete |
| MeasurementPreferencesModel | `/lib/features/settings/data/models/settings_preferences_model.dart` | ✓ Complete |

### Services (Need to Create)
| Item | Location | Priority |
|------|----------|----------|
| UnitConversionService | `/lib/services/unit_conversion_service.dart` | P0 |
| UnitConversionProviders | `/lib/providers/unit_conversion_providers.dart` | P0 |

### Database (Need to Update)
| Item | Location | Priority |
|------|----------|----------|
| Add weightKg column | `/lib/models/workout_set.dart` | P0 |
| Add distanceKm column | `/lib/models/workout_set.dart` | P0 |
| Create v6 migration | `/lib/database/app_database.dart` | P0 |

### Screens (Need to Complete)
| Item | Location | Priority |
|------|----------|----------|
| MeasurementPreferencesScreen | `/lib/features/settings/presentation/screens/measurement_preferences_screen.dart` | P1 |

---

## Canonical Units (Canonical Storage)

```
Weight:    kg (kilograms)
Distance:  km (kilometers)
Duration:  seconds
Speed:     km/h
Pace:      minutes per km
```

**Why these?**
- International standard (metric)
- Smallest precision loss in conversions
- Most common in fitness tracking
- Match existing user preference defaults

---

## Conversion Constants (Exact to 5 decimals)

```dart
// Weight
const double kgToLbs = 2.20462;        // 1 kg = 2.20462 lbs
const double kgToStones = 0.157473;    // 1 kg = 0.157473 stones
const double lbsToKg = 0.453592;       // 1 lbs = 0.453592 kg
const double stoneToKg = 6.35029;      // 1 stone = 6.35029 kg

// Distance
const double kmToMiles = 0.621371;     // 1 km = 0.621371 miles
const double milesToKm = 1.60934;      // 1 mile = 1.60934 km
```

---

## Integration Timeline

### Recommended Implementation Order

**Phase 1: Foundation (1 day)**
- Create `UnitConversionService` with all conversion methods
- Create Riverpod providers
- Add unit tests

**Phase 2: Database (1 day)**
- Add new columns to `WorkoutSetsTable`
- Create v6 migration in `app_database.dart`
- Backfill existing data with assumptions

**Phase 3: UI Integration (2-3 days)**
- Update stats display widgets
- Update input fields for conversion
- Update personal records display
- Update charts

**Phase 4: Settings (1-2 days)**
- Complete `MeasurementPreferencesScreen`
- Add unit selection dropdowns
- Test reactive updates

**Phase 5: Testing & Polish (1-2 days)**
- Integration tests
- Edge case handling
- Performance benchmarking

---

## Key Design Decisions (Locked)

| Decision | Choice | Why |
|----------|--------|-----|
| Conversion location | Service + Widget layer | Clean separation, reusable, testable |
| Preference handling | Existing MeasurementPreferencesModel | Already built, comprehensive |
| Drift converters | Not needed - separate columns | Simpler, cleaner schema |
| Canonical units | kg, km, sec, km/h | International standard, minimal loss |
| Caching strategy | Riverpod providers | Automatic invalidation on pref change |
| Data storage | Canonical units only | Prevents inconsistencies |
| User input | Convert to canonical before save | Ensures consistency |
| Mid-session changes | Automatic via Riverpod watch | Zero code needed |

---

## Performance Targets

All targets are achievable with the recommended architecture:

| Operation | Target | Notes |
|-----------|--------|-------|
| Conversion function | <1ms | Pure math, stateless |
| Format string | <5ms | String formatting |
| Provider watch | <1ms | Riverpod cached lookup |
| Widget rebuild | <50ms | Re-render with converted values |
| Full screen render | <200ms | Multiple conversions + layout |

**Validation**: Can be benchmarked with `Stopwatch` in tests

---

## Testing Strategy

### Unit Tests
```dart
// Test conversion accuracy
test('kg to lbs', () {
  expect(converter.convertWeight(1.0, WeightUnit.lbs), 2.20462);
});

// Test round-trip (no precision loss)
test('round-trip weight', () {
  const original = 75.0;
  final converted = converter.convertWeight(original, WeightUnit.lbs);
  final back = converter.weightToCanonical(converted, WeightUnit.lbs);
  expect(back, closeTo(original, 0.001));
});
```

### Widget Tests
- Test that widgets display correct converted value
- Test that unit changes trigger re-render
- Test input validation and conversion

### Integration Tests
- Test full flow: create workout -> select units -> display converted values
- Test settings change -> verify all displays update

---

## Future Extensibility (Feature F8)

The design supports:
1. **Additional units** (e.g., kg -> stone/pound mixed format)
2. **Custom display formats** (e.g., "5'10\"" for height)
3. **Batch conversions** (convert multiple values)
4. **Unit conversion in exports** (export in user's preferred units)
5. **Locale-based defaults** (detect user location for default units)
6. **Dual-unit display** (show "75 kg / 165 lbs" simultaneously)

See: `unit_conversion_patterns.md` Part 10

---

## Related Research Documents

- **Metric Registry**: `RESEARCH_SUMMARY.md` - Exercise type -> field mapping
- **Database Migration**: `drift_migration_research.md` - Safe migration patterns
- **Form Generation**: `flutter_dynamic_forms_research.md` - Form field generation
- **Feature Roadmap**: `Feature-Roadmap.md` - Overall project timeline

---

## Quick Links

- **Existing Enums**: `/lib/features/settings/data/models/user_profile_model.dart` (lines 273-330)
- **Existing Preferences**: `/lib/features/settings/data/models/settings_preferences_model.dart` (lines 120-231)
- **Existing Provider**: `/lib/features/settings/presentation/providers/user_profile_provider.dart`
- **Database Schema**: `/lib/models/workout_set.dart` and `/lib/database/app_database.dart`

---

## Summary

**Key Insight**: The conversion infrastructure is mostly already built! We just need to:
1. Create a reusable conversion service (pure functions)
2. Add Riverpod providers for reactivity
3. Update database columns for clarity
4. Integrate into existing widgets

**No complex patterns needed.** Just clean service layer + widget integration.

**Time to implement**: 5-7 days total (foundation to testing)

**Risk level**: Low (service is pure, testable, isolated)

