import 'package:flutter/material.dart';

/// Time range selector for workout metrics
///
/// Easily extensible for future time ranges (Today, Last 30 Days, Year, Custom, etc.)
enum MetricTimeRange {
  /// Last Week (last 7 days from today)
  lastWeek,

  /// Last 2 Weeks (last 14 days from today)
  last2Weeks,

  /// Last 3 Weeks (last 21 days from today)
  last3Weeks,

  /// Last Month (last 30 days from today)
  lastMonth,

  /// Last 3 Months (last 90 days from today)
  last3Months,

  /// Last 6 Months (last 180 days from today)
  last6Months,

  /// All time (all historical data)
  all;

  // Future extensibility:
  // today,       // Today only
  // thisWeek,    // This Week (Monday to Sunday, ISO week)
  // thisMonth,   // This Month (1st to last day of month)
  // year,        // This Year (Jan 1 to Dec 31)
  // custom,      // User-selected date range

  /// Get display name for UI
  String get displayName {
    switch (this) {
      case MetricTimeRange.lastWeek:
        return 'Last Week';
      case MetricTimeRange.last2Weeks:
        return 'Last 2 Weeks';
      case MetricTimeRange.last3Weeks:
        return 'Last 3 Weeks';
      case MetricTimeRange.lastMonth:
        return 'Last Month';
      case MetricTimeRange.last3Months:
        return 'Last 3 Months';
      case MetricTimeRange.last6Months:
        return 'Last 6 Months';
      case MetricTimeRange.all:
        return 'All';
    }
  }

  /// Get DateTimeRange for this time range
  ///
  /// [now] - Optional reference date (defaults to DateTime.now())
  DateTimeRange getDateRange([DateTime? now]) {
    final current = now ?? DateTime.now();

    switch (this) {
      case MetricTimeRange.lastWeek:
        final start = current.subtract(const Duration(days: 7));
        return DateTimeRange(
          start: DateTime(start.year, start.month, start.day),
          end: DateTime(current.year, current.month, current.day, 23, 59, 59),
        );

      case MetricTimeRange.last2Weeks:
        final start = current.subtract(const Duration(days: 14));
        return DateTimeRange(
          start: DateTime(start.year, start.month, start.day),
          end: DateTime(current.year, current.month, current.day, 23, 59, 59),
        );

      case MetricTimeRange.last3Weeks:
        final start = current.subtract(const Duration(days: 21));
        return DateTimeRange(
          start: DateTime(start.year, start.month, start.day),
          end: DateTime(current.year, current.month, current.day, 23, 59, 59),
        );

      case MetricTimeRange.lastMonth:
        final start = current.subtract(const Duration(days: 30));
        return DateTimeRange(
          start: DateTime(start.year, start.month, start.day),
          end: DateTime(current.year, current.month, current.day, 23, 59, 59),
        );

      case MetricTimeRange.last3Months:
        final start = current.subtract(const Duration(days: 90));
        return DateTimeRange(
          start: DateTime(start.year, start.month, start.day),
          end: DateTime(current.year, current.month, current.day, 23, 59, 59),
        );

      case MetricTimeRange.last6Months:
        final start = current.subtract(const Duration(days: 180));
        return DateTimeRange(
          start: DateTime(start.year, start.month, start.day),
          end: DateTime(current.year, current.month, current.day, 23, 59, 59),
        );

      case MetricTimeRange.all:
        // Return a very early date to get all data
        return DateTimeRange(
          start: DateTime(2020, 1, 1), // Start from 2020 as a reasonable early date
          end: DateTime(current.year, current.month, current.day, 23, 59, 59),
        );
    }
  }

  /// Get number of days in this time range
  ///
  /// [now] - Optional reference date (defaults to DateTime.now())
  int getDayCount([DateTime? now]) {
    final range = getDateRange(now);
    return range.end.difference(range.start).inDays + 1;
  }
}
