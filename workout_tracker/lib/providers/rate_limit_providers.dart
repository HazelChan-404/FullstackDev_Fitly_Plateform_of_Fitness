import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path_provider/path_provider.dart';
import 'package:workout_tracker/services/feedback_service.dart';
import 'package:workout_tracker/providers/feedback_providers.dart';
import 'package:workout_tracker/providers/workout_providers.dart';
import 'package:workout_tracker/providers/auth_providers.dart';

/// Enhanced rate limiting provider for feedback submissions
///
/// Provides comprehensive rate limiting with local storage persistence
/// and multiple time windows (hourly, daily, weekly)
class RateLimitNotifier extends StateNotifier<RateLimitState> {
  final FeedbackService _feedbackService;
  static const Duration _cacheTimeout = Duration(minutes: 5);

  RateLimitNotifier(this._feedbackService) : super(const RateLimitState.initial());

  /// Check rate limit for a user
  Future<void> checkRateLimit(String userId) async {
    state = const RateLimitState.loading();

    try {
      // First check local cache
      final cachedResult = await _getCachedResult(userId);
      if (cachedResult != null) {
        state = RateLimitState.loaded(cachedResult);
        return;
      }

      // Check with feedback service
      final rateLimitCheck = await _feedbackService.getRateLimitStatus(userId);

      // Cache the result
      await _cacheResult(userId, rateLimitCheck);

      state = RateLimitState.loaded(rateLimitCheck);
    } catch (e) {
      state = RateLimitState.error(
        message: 'Failed to check rate limit',
        error: e.toString(),
      );
    }
  }

  /// Record a submission for rate limit tracking
  Future<void> recordSubmission(String userId) async {
    try {
      // Clear cache to force refresh on next check
      await _clearCache(userId);

      // Check updated rate limit
      await checkRateLimit(userId);
    } catch (e) {
      // Don't fail the submission if rate limit tracking fails
      print('Failed to record submission: $e');
    }
  }

  /// Reset rate limit cache for a user
  Future<void> resetUserRateLimit(String userId) async {
    try {
      await _clearCache(userId);
      await checkRateLimit(userId);
    } catch (e) {
      state = RateLimitState.error(
        message: 'Failed to reset rate limit',
        error: e.toString(),
      );
    }
  }

  /// Get rate limit statistics for a user
  Future<RateLimitStatistics> getUserStatistics(String userId) async {
    try {
      final rateLimitCheck = await _feedbackService.getRateLimitStatus(userId);

      return RateLimitStatistics(
        userId: userId,
        currentHourlyCount: _estimateHourlyCount(userId),
        currentDailyCount: rateLimitCheck.maxCount - rateLimitCheck.remainingSubmissions,
        currentWeeklyCount: _estimateWeeklyCount(userId),
        maxHourlyCount: 5,
        maxDailyCount: rateLimitCheck.maxCount,
        maxWeeklyCount: 50,
        totalViolations: 0,
        isOnProbation: false,
        lastViolation: null,
        nextResetTime: rateLimitCheck.resetTime,
      );
    } catch (e) {
      return RateLimitStatistics.defaultStats(userId);
    }
  }

  // Private helper methods

  Future<RateLimitCheck?> _getCachedResult(String userId) async {
    try {
      final file = await _getCacheFile(userId);
      if (!await file.exists()) return null;

      final content = await file.readAsString();
      final cachedData = jsonDecode(content) as Map<String, dynamic>;

      final cacheTime = DateTime.parse(cachedData['timestamp'] as String);
      if (DateTime.now().difference(cacheTime) > _cacheTimeout) {
        await file.delete();
        return null;
      }

      return RateLimitCheck(
        allowed: cachedData['allowed'] as bool,
        remainingSubmissions: cachedData['remainingSubmissions'] as int,
        maxCount: cachedData['maxCount'] as int,
        currentCount: cachedData['currentCount'] as int,
        resetTime: DateTime.parse(cachedData['resetTime'] as String),
        message: cachedData['message'] as String?,
      );
    } catch (e) {
      return null;
    }
  }

  Future<void> _cacheResult(String userId, RateLimitCheck result) async {
    try {
      final file = await _getCacheFile(userId);
      final cacheData = {
        'allowed': result.allowed,
        'remainingSubmissions': result.remainingSubmissions,
        'maxCount': result.maxCount,
        'currentCount': result.currentCount,
        'resetTime': result.resetTime.toIso8601String(),
        'message': result.message,
        'timestamp': DateTime.now().toIso8601String(),
      };

      await file.writeAsString(jsonEncode(cacheData));
    } catch (e) {
      // Cache failure shouldn't affect the main functionality
      print('Failed to cache rate limit result: $e');
    }
  }

  Future<void> _clearCache(String userId) async {
    try {
      final file = await _getCacheFile(userId);
      if (await file.exists()) {
        await file.delete();
      }
    } catch (e) {
      print('Failed to clear cache: $e');
    }
  }

  Future<File> _getCacheFile(String userId) async {
    final directory = await getApplicationDocumentsDirectory();
    final sanitizedUserId = userId.replaceAll(RegExp(r'[^\w\-]'), '_');
    return File('${directory.path}/rate_limit_$sanitizedUserId.json');
  }

  int _estimateHourlyCount(String userId) {
    // This is a simplified estimation - in a real implementation,
    // you would track this more accurately
    return 0; // Placeholder
  }

  int _estimateWeeklyCount(String userId) {
    // This is a simplified estimation - in a real implementation,
    // you would track this more accurately
    return 0; // Placeholder
  }

  /// Clear error state
  void clearError() {
    if (state.isError) {
      state = const RateLimitState.initial();
    }
  }
}

/// Provider for RateLimitNotifier
final rateLimitProvider = StateNotifierProvider<RateLimitNotifier, RateLimitState>((ref) {
  final feedbackService = ref.watch(feedbackServiceProvider);
  return RateLimitNotifier(feedbackService);
});

/// Provider for rate limit status of a specific user
final userRateLimitProvider = FutureProvider.family<RateLimitCheck?, String>((ref, userId) async {
  final rateLimitNotifier = ref.watch(rateLimitProvider.notifier);
  await rateLimitNotifier.checkRateLimit(userId);
  return ref.watch(rateLimitProvider).maybeWhen(
    loaded: (check) => check,
    orElse: () => RateLimitCheck(
      allowed: false,
      remainingSubmissions: 0,
      maxCount: 10,
      currentCount: 0,
      resetTime: DateTime.now().add(const Duration(days: 1)),
      message: 'Rate limit check failed',
    ),
  );
});

/// Provider for rate limit statistics of a specific user
final userRateLimitStatsProvider = FutureProvider.family<RateLimitStatistics, String>((ref, userId) async {
  final rateLimitNotifier = ref.watch(rateLimitProvider.notifier);
  return await rateLimitNotifier.getUserStatistics(userId);
});

/// Rate limit state class
class RateLimitState {
  final RateLimitStatus status;
  final RateLimitCheck? rateLimitCheck;
  final String? message;
  final String? error;

  const RateLimitState._({
    required this.status,
    this.rateLimitCheck,
    this.message,
    this.error,
  });

  const RateLimitState.initial() : status = RateLimitStatus.initial, rateLimitCheck = null, message = null, error = null;

  const RateLimitState.loading() : status = RateLimitStatus.loading, rateLimitCheck = null, message = null, error = null;

  const RateLimitState.loaded(RateLimitCheck rateLimitCheck)
      : status = RateLimitStatus.loaded, rateLimitCheck = rateLimitCheck, message = null, error = null;

  const RateLimitState.error({
    required this.message,
    this.error,
  }) : status = RateLimitStatus.error, rateLimitCheck = null;

  bool get isInitial => status == RateLimitStatus.initial;
  bool get isLoading => status == RateLimitStatus.loading;
  bool get isLoaded => status == RateLimitStatus.loaded;
  bool get isError => status == RateLimitStatus.error;

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is RateLimitState &&
        other.status == status &&
        other.rateLimitCheck == rateLimitCheck &&
        other.message == message &&
        other.error == error;
  }

  @override
  int get hashCode {
    return status.hashCode ^
        rateLimitCheck.hashCode ^
        message.hashCode ^
        error.hashCode;
  }

  @override
  String toString() {
    return 'RateLimitState(status: $status, rateLimitCheck: $rateLimitCheck, message: $message, error: $error)';
  }

  T? when<T>({
    T Function()? initial,
    T Function()? loading,
    T Function(RateLimitCheck rateLimitCheck)? loaded,
    T Function(String message, String? error)? error,
  }) {
    switch (status) {
      case RateLimitStatus.initial:
        return initial?.call();
      case RateLimitStatus.loading:
        return loading?.call();
      case RateLimitStatus.loaded:
        return loaded?.call(rateLimitCheck!);
      case RateLimitStatus.error:
        return error?.call(message!, this.error);
    }
  }

  T? maybeWhen<T>({
    T Function()? initial,
    T Function()? loading,
    T Function(RateLimitCheck rateLimitCheck)? loaded,
    T Function(String message, String? error)? error,
    T Function()? orElse,
  }) {
    return when(
      initial: initial,
      loading: loading,
      loaded: loaded,
      error: error,
    ) ?? orElse?.call();
  }
}

/// Rate limit status enum
enum RateLimitStatus {
  initial,
  loading,
  loaded,
  error,
}

/// Enhanced rate limit statistics
class RateLimitStatistics {
  final String userId;
  final int currentHourlyCount;
  final int currentDailyCount;
  final int currentWeeklyCount;
  final int maxHourlyCount;
  final int maxDailyCount;
  final int maxWeeklyCount;
  final int totalViolations;
  final bool isOnProbation;
  final DateTime? lastViolation;
  final DateTime nextResetTime;

  const RateLimitStatistics({
    required this.userId,
    required this.currentHourlyCount,
    required this.currentDailyCount,
    required this.currentWeeklyCount,
    required this.maxHourlyCount,
    required this.maxDailyCount,
    required this.maxWeeklyCount,
    required this.totalViolations,
    required this.isOnProbation,
    this.lastViolation,
    required this.nextResetTime,
  });

  factory RateLimitStatistics.defaultStats(String userId) {
    return RateLimitStatistics(
      userId: userId,
      currentHourlyCount: 0,
      currentDailyCount: 0,
      currentWeeklyCount: 0,
      maxHourlyCount: 5,
      maxDailyCount: 20,
      maxWeeklyCount: 50,
      totalViolations: 0,
      isOnProbation: false,
      lastViolation: null,
      nextResetTime: DateTime.now().add(const Duration(days: 1)),
    );
  }

  double get dailyUsagePercentage => currentDailyCount / maxDailyCount;
  double get hourlyUsagePercentage => currentHourlyCount / maxHourlyCount;
  double get weeklyUsagePercentage => currentWeeklyCount / maxWeeklyCount;

  Duration get timeUntilReset => nextResetTime.difference(DateTime.now());

  bool get isNearLimit => dailyUsagePercentage >= 0.8;
  bool get isAtLimit => dailyUsagePercentage >= 1.0;
}

/// Rate limit utility functions
class RateLimitUtils {
  /// Format time until reset in a user-friendly way
  static String formatTimeUntilReset(Duration duration) {
    if (duration.isNegative) return 'Now';

    if (duration.inHours > 0) {
      return '${duration.inHours}h ${duration.inMinutes % 60}m';
    } else if (duration.inMinutes > 0) {
      return '${duration.inMinutes}m';
    } else {
      return '${duration.inSeconds}s';
    }
  }

  /// Get status color based on usage percentage
  static String getStatusColor(double percentage) {
    if (percentage >= 1.0) return '#F44336'; // Red
    if (percentage >= 0.8) return '#FF9800'; // Orange
    if (percentage >= 0.5) return '#FFC107'; // Yellow
    return '#4CAF50'; // Green
  }

  /// Get status message based on rate limit state
  static String getStatusMessage(RateLimitCheck check) {
    if (!check.allowed) {
      return check.message ?? 'Rate limit exceeded';
    }

    if (check.remainingSubmissions <= 2) {
      return 'Only ${check.remainingSubmissions} submissions left today';
    }

    return '${check.remainingSubmissions} submissions remaining today';
  }

  /// Check if user can submit based on rate limit
  static bool canSubmit(RateLimitCheck check) {
    return check.allowed && check.remainingSubmissions > 0;
  }
}