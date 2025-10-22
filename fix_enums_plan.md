# Fix Freezed Enums Plan

## Current Issue
The freezed enums in `performance_trends_data.dart` are using incorrect syntax, causing compilation errors.

## Root Cause
- Using private constructor factory redirects (`= _MetricTimeRange`)
- Incorrect enum value definitions
- Wrong freezed enum pattern

## Solution Steps

### 1. Fix MetricTimeRange Enum
```dart
@freezed
class MetricTimeRange with _$MetricTimeRange {
  const factory MetricTimeRange.week() = MetricTimeRangeWeek;
  const factory MetricTimeRange.month() = MetricTimeRangeMonth;
  
  factory MetricTimeRange.fromJson(String json) =>
      _$MetricTimeRangeFromJson(json);
}
```

### 2. Fix ProgressTrend Enum
```dart
@freezed
class ProgressTrend with _$ProgressTrend {
  const factory ProgressTrend.up() = ProgressTrendUp;
  const factory ProgressTrend.down() = ProgressTrendDown;
  const factory ProgressTrend.stable() = ProgressTrendStable;
  
  factory ProgressTrend.fromJson(String json) =>
      _$ProgressTrendFromJson(json);
}
```

### 3. Update Usage
- Update any imports/references that use the old enum syntax
- Ensure JSON serialization works correctly

### 4. Regenerate Files
- Run `dart run build_runner build` to regenerate .g.dart files

## Implementation
1. Replace the current enum definitions with correct freezed syntax
2. Update any dependent code that might be using the old enum values
3. Test compilation and functionality
