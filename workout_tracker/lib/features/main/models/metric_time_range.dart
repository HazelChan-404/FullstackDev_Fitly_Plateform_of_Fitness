import 'package:flutter/material.dart';

/// Time range selector for workout metrics
///
/// Easily extensible for future time ranges (Today, Last 30 Days, Year, Custom, etc.)
enum MetricTimeRange {
  /// This Week (Monday to Sunday, ISO week)
  week,

  /// This Month (1st to last day of month)
  month;

  // Future extensibility:
  // today,       // Today only
  // last7Days,   // Rolling 7 days (not calendar week)
  // last30Days,  // Rolling 30 days
  // year,        // This Year (Jan 1 to Dec 31)
  // allTime,     // All historical data
  // custom,      // User-selected date range

  /// Get display name for UI
  String get displayName {
    switch (this) {
      case MetricTimeRange.week:
        return 'This Week';
      case MetricTimeRange.month:
        return 'This Month';
    }
  }

  /// Get DateTimeRange for this time range
  ///
  /// [now] - Optional reference date (defaults to DateTime.now())
  DateTimeRange getDateRange([DateTime? now]) {
    final current = now ?? DateTime.now();

    switch (this) {
      case MetricTimeRange.week:
        // ISO week: Monday = 1, Sunday = 7
        final weekday = current.weekday;
        final mondayOffset = weekday - 1;
        final monday = current.subtract(Duration(days: mondayOffset));
        final sunday = monday.add(const Duration(days: 6));
        return DateTimeRange(
          start: DateTime(monday.year, monday.month, monday.day),
          end: DateTime(sunday.year, sunday.month, sunday.day, 23, 59, 59),
        );

      case MetricTimeRange.month:
        final firstDay = DateTime(current.year, current.month, 1);
        final lastDay = DateTime(current.year, current.month + 1, 0, 23, 59, 59);
        return DateTimeRange(start: firstDay, end: lastDay);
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
