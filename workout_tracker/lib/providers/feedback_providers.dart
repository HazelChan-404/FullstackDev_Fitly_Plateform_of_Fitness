import 'dart:io';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:workout_tracker/services/feedback_service.dart';
import 'package:workout_tracker/database/app_database.dart';
import 'package:workout_tracker/models/feedback.dart';
import 'package:workout_tracker/providers/database_providers.dart';
import 'package:workout_tracker/providers/workout_providers.dart';

/// Provider for FeedbackService
final feedbackServiceProvider = Provider<FeedbackService>((ref) {
  final database = ref.watch(databaseProvider);
  return FeedbackService(database: database);
});

/// Provider for user feedback history
final userFeedbackHistoryProvider = FutureProvider<List<Feedback>>((ref) async {
  final feedbackService = ref.watch(feedbackServiceProvider);
  final currentUserId = ref.watch(currentUserIdProvider);

  if (currentUserId == null) return [];

  return await feedbackService.getUserFeedbackHistory(currentUserId);
});

/// Provider for feedback by ID
final feedbackByIdProvider = FutureProvider.family<Feedback?, String>((ref, feedbackId) async {
  final feedbackService = ref.watch(feedbackServiceProvider);
  return await feedbackService.getFeedbackById(feedbackId);
});

/// Provider for feedback statistics
final feedbackStatisticsProvider = FutureProvider<FeedbackStatistics>((ref) async {
  final feedbackService = ref.watch(feedbackServiceProvider);
  final currentUserId = ref.watch(currentUserIdProvider);

  if (currentUserId == null) {
    return FeedbackStatistics(
      totalSubmissions: 0,
      pendingSubmissions: 0,
      submittedSubmissions: 0,
      reviewedSubmissions: 0,
      typeCounts: {},
    );
  }

  return await feedbackService.getFeedbackStatistics(currentUserId);
});

/// Provider for rate limit status
final rateLimitStatusProvider = FutureProvider<RateLimitCheck>((ref) async {
  final feedbackService = ref.watch(feedbackServiceProvider);
  final currentUserId = ref.watch(currentUserIdProvider);

  if (currentUserId == null) {
    return RateLimitCheck(
      allowed: false,
      remainingSubmissions: 0,
      maxCount: 10,
      currentCount: 0,
      resetTime: DateTime.now().add(const Duration(days: 1)),
      message: 'User not authenticated',
    );
  }

  return await feedbackService.getRateLimitStatus(currentUserId);
});

/// Provider for unsynced feedback count
final unsyncedFeedbackCountProvider = FutureProvider<int>((ref) async {
  final feedbackService = ref.watch(feedbackServiceProvider);
  final pendingFeedback = await feedbackService.syncPendingFeedback();
  return pendingFeedback.remaining;
});

/// Feedback submission notifier
class FeedbackSubmissionNotifier extends StateNotifier<FeedbackSubmissionState> {
  final FeedbackService _feedbackService;

  FeedbackSubmissionNotifier(this._feedbackService) : super(const FeedbackSubmissionState.initial());

  /// Submit feedback
  Future<void> submitFeedback({
    required String type,
    required String title,
    required String content,
    required int rating,
    String? email,
    File? screenshot,
    bool includeDeviceInfo = false,
    bool includeLogs = false,
  }) async {
    state = const FeedbackSubmissionState.loading();

    try {
      // Build additional info string from extra parameters
      final additionalInfoBuffer = StringBuffer();
      additionalInfoBuffer.writeln('Title: $title');
      additionalInfoBuffer.writeln('Rating: $rating/5');
      if (email != null) additionalInfoBuffer.writeln('Email: $email');
      if (includeDeviceInfo) additionalInfoBuffer.writeln('Device Info: Included');
      if (includeLogs) additionalInfoBuffer.writeln('App Logs: Included');

      final feedbackType = _stringToFeedbackType(type);

      final result = await _feedbackService.submitFeedback(
        userId: 'temp_user_id', // TODO: Get actual user ID
        content: content,
        type: feedbackType,
        screenshot: screenshot,
        additionalInfo: additionalInfoBuffer.toString(),
      );

      if (result.success) {
        state = FeedbackSubmissionState.success(
          feedbackId: result.feedbackId,
          message: result.message,
        );
      } else {
        state = FeedbackSubmissionState.error(
          message: result.message,
          error: result.error,
        );
      }
    } catch (e) {
      state = FeedbackSubmissionState.error(
        message: 'Failed to submit feedback',
        error: e.toString(),
      );
    }
  }

  /// Check rate limit before submission
  Future<bool> checkRateLimit() async {
    try {
      final rateLimit = await _feedbackService.getRateLimitStatus('temp_user_id'); // TODO: Get actual user ID
      return rateLimit.allowed;
    } catch (e) {
      return false;
    }
  }

  /// Get rate limit status
  Future<RateLimitCheck> getRateLimitStatus() async {
    try {
      return await _feedbackService.getRateLimitStatus('temp_user_id'); // TODO: Get actual user ID
    } catch (e) {
      return RateLimitCheck(
        allowed: false,
        remainingSubmissions: 0,
        maxCount: 10,
        currentCount: 0,
        resetTime: DateTime.now().add(const Duration(days: 1)),
        message: 'Failed to check rate limit',
      );
    }
  }

  /// Reset state
  void reset() {
    state = const FeedbackSubmissionState.initial();
  }

  /// Clear error
  void clearError() {
    state.maybeWhen(
      error: (_, __) => state = const FeedbackSubmissionState.initial(),
      orElse: () {},
    );
  }

  /// Convert string feedback type to FeedbackType enum
  FeedbackType _stringToFeedbackType(String typeString) {
    switch (typeString.toLowerCase()) {
      case 'bug':
        return FeedbackType.bugReport;
      case 'feature':
        return FeedbackType.featureRequest;
      case 'improvement':
        return FeedbackType.uiUx;
      case 'general':
        return FeedbackType.general;
      default:
        return FeedbackType.general;
    }
  }
}

/// Provider for FeedbackSubmissionNotifier
final feedbackSubmissionNotifierProvider = StateNotifierProvider<FeedbackSubmissionNotifier, FeedbackSubmissionState>((ref) {
  final feedbackService = ref.watch(feedbackServiceProvider);
  return FeedbackSubmissionNotifier(feedbackService);
});

/// Feedback sync notifier for managing offline feedback synchronization
class FeedbackSyncNotifier extends StateNotifier<FeedbackSyncState> {
  final FeedbackService _feedbackService;

  FeedbackSyncNotifier(this._feedbackService) : super(const FeedbackSyncState.initial());

  /// Sync pending feedback
  Future<void> syncPendingFeedback() async {
    state = const FeedbackSyncState.syncing();

    try {
      final result = await _feedbackService.syncPendingFeedback();

      state = FeedbackSyncState.synced(
        synced: result.synced,
        failed: result.failed,
        remaining: result.remaining,
        error: result.error,
      );
    } catch (e) {
      state = FeedbackSyncState.error(
        message: 'Failed to sync feedback: ${e.toString()}',
      );
    }
  }

  /// Get unsynced feedback count
  Future<int> getUnsyncedCount() async {
    try {
      final result = await _feedbackService.syncPendingFeedback();
      return result.remaining;
    } catch (e) {
      return 0;
    }
  }

  /// Check if there are pending feedback items
  Future<bool> hasPendingFeedback() async {
    final count = await getUnsyncedCount();
    return count > 0;
  }

  /// Reset state
  void reset() {
    state = const FeedbackSyncState.initial();
  }
}

/// Provider for FeedbackSyncNotifier
final feedbackSyncNotifierProvider = StateNotifierProvider<FeedbackSyncNotifier, FeedbackSyncState>((ref) {
  final feedbackService = ref.watch(feedbackServiceProvider);
  return FeedbackSyncNotifier(feedbackService);
});

/// Feedback submission state class
class FeedbackSubmissionState {
  final FeedbackSubmissionStatus status;
  final String? feedbackId;
  final String? message;
  final String? error;

  const FeedbackSubmissionState._({
    required this.status,
    this.feedbackId,
    this.message,
    this.error,
  });

  const FeedbackSubmissionState.initial() : status = FeedbackSubmissionStatus.initial, feedbackId = null, message = null, error = null;

  const FeedbackSubmissionState.loading() : status = FeedbackSubmissionStatus.loading, feedbackId = null, message = null, error = null;

  const FeedbackSubmissionState.success({
    required this.feedbackId,
    required this.message,
  }) : status = FeedbackSubmissionStatus.success, error = null;

  const FeedbackSubmissionState.error({
    required this.message,
    this.error,
  }) : status = FeedbackSubmissionStatus.error, feedbackId = null;

  bool get isInitial => status == FeedbackSubmissionStatus.initial;
  bool get isLoading => status == FeedbackSubmissionStatus.loading;
  bool get isSuccess => status == FeedbackSubmissionStatus.success;
  bool get isError => status == FeedbackSubmissionStatus.error;

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is FeedbackSubmissionState &&
        other.status == status &&
        other.feedbackId == feedbackId &&
        other.message == message &&
        other.error == error;
  }

  @override
  int get hashCode {
    return status.hashCode ^
        feedbackId.hashCode ^
        message.hashCode ^
        error.hashCode;
  }

  @override
  String toString() {
    return 'FeedbackSubmissionState(status: $status, feedbackId: $feedbackId, message: $message, error: $error)';
  }

  T? when<T>({
    T Function()? initial,
    T Function()? loading,
    T Function(String feedbackId, String message)? success,
    T Function(String message, String? error)? error,
  }) {
    switch (status) {
      case FeedbackSubmissionStatus.initial:
        return initial?.call();
      case FeedbackSubmissionStatus.loading:
        return loading?.call();
      case FeedbackSubmissionStatus.success:
        return success?.call(feedbackId!, message!);
      case FeedbackSubmissionStatus.error:
        return error?.call(message!, error);
    }
  }

  T? maybeWhen<T>({
    T Function()? initial,
    T Function()? loading,
    T Function(String feedbackId, String message)? success,
    T Function(String message, String? error)? error,
    T Function()? orElse,
  }) {
    return when(
      initial: initial,
      loading: loading,
      success: success,
      error: error,
    ) ?? orElse?.call();
  }
}

/// Feedback submission status enum
enum FeedbackSubmissionStatus {
  initial,
  loading,
  success,
  error,
}

/// Feedback sync state class
class FeedbackSyncState {
  final FeedbackSyncStatus status;
  final int synced;
  final int failed;
  final int remaining;
  final String? error;

  const FeedbackSyncState._({
    required this.status,
    this.synced = 0,
    this.failed = 0,
    this.remaining = 0,
    this.error,
  });

  const FeedbackSyncState.initial() : status = FeedbackSyncStatus.initial, synced = 0, failed = 0, remaining = 0, error = null;

  const FeedbackSyncState.syncing() : status = FeedbackSyncStatus.syncing, synced = 0, failed = 0, remaining = 0, error = null;

  const FeedbackSyncState.synced({
    required this.synced,
    required this.failed,
    required this.remaining,
    this.error,
  }) : status = FeedbackSyncStatus.synced;

  const FeedbackSyncState.error({
    required this.message,
  }) : status = FeedbackSyncStatus.error, synced = 0, failed = 0, remaining = 0, error = message;

  bool get isInitial => status == FeedbackSyncStatus.initial;
  bool get isSyncing => status == FeedbackSyncStatus.syncing;
  bool get isSynced => status == FeedbackSyncStatus.synced;
  bool get hasError => status == FeedbackSyncStatus.error;
  bool get hasPendingItems => remaining > 0;

  String get message => error ?? '';

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is FeedbackSyncState &&
        other.status == status &&
        other.synced == synced &&
        other.failed == failed &&
        other.remaining == remaining &&
        other.error == error;
  }

  @override
  int get hashCode {
    return status.hashCode ^
        synced.hashCode ^
        failed.hashCode ^
        remaining.hashCode ^
        error.hashCode;
  }

  @override
  String toString() {
    return 'FeedbackSyncState(status: $status, synced: $synced, failed: $failed, remaining: $remaining, error: $error)';
  }

  T? when<T>({
    T Function()? initial,
    T Function()? syncing,
    T Function(int synced, int failed, int remaining, String? error)? synced,
    T Function(String message)? error,
  }) {
    switch (status) {
      case FeedbackSyncStatus.initial:
        return initial?.call();
      case FeedbackSyncStatus.syncing:
        return syncing?.call();
      case FeedbackSyncStatus.synced:
        return synced?.call(synced, failed, remaining, error);
      case FeedbackSyncStatus.error:
        return error?.call(message);
    }
  }

  T? maybeWhen<T>({
    T Function()? initial,
    T Function()? syncing,
    T Function(int synced, int failed, int remaining, String? error)? synced,
    T Function(String message)? error,
    T Function()? orElse,
  }) {
    return when(
      initial: initial,
      syncing: syncing,
      synced: synced,
      error: error,
    ) ?? orElse?.call();
  }
}

/// Feedback sync status enum
enum FeedbackSyncStatus {
  initial,
  syncing,
  synced,
  error,
}

/// Feedback type provider for selection UI
final feedbackTypesProvider = Provider<List<FeedbackTypeItem>>((ref) {
  return [
    const FeedbackTypeItem(
      type: 'bug',
      displayName: 'Bug Report',
      description: 'Report a problem or bug',
      icon: '🐛',
      color: '#F44336',
    ),
    const FeedbackTypeItem(
      type: 'feature',
      displayName: 'Feature Request',
      description: 'Suggest a new feature',
      icon: '💡',
      color: '#2196F3',
    ),
    const FeedbackTypeItem(
      type: 'improvement',
      displayName: 'Improvement',
      description: 'Suggest an improvement',
      icon: '⬆️',
      color: '#4CAF50',
    ),
    const FeedbackTypeItem(
      type: 'general',
      displayName: 'General Feedback',
      description: 'Share your thoughts',
      icon: '💬',
      color: '#9C27B0',
    ),
    const FeedbackTypeItem(
      type: 'other',
      displayName: 'Other',
      description: 'Other feedback',
      icon: '📝',
      color: '#FF9800',
    ),
  ];
});

/// Feedback type item for UI
class FeedbackTypeItem {
  final String type;
  final String displayName;
  final String description;
  final String icon;
  final String color;

  const FeedbackTypeItem({
    required this.type,
    required this.displayName,
    required this.description,
    required this.icon,
    required this.color,
  });
}

/// Feedback priority provider for selection UI
final feedbackPrioritiesProvider = Provider<List<FeedbackPriorityItem>>((ref) {
  return [
    const FeedbackPriorityItem(
      priority: 'low',
      displayName: 'Low',
      description: 'Minor issue or suggestion',
      color: '#4CAF50',
    ),
    const FeedbackPriorityItem(
      priority: 'medium',
      displayName: 'Medium',
      description: 'Moderate issue or important suggestion',
      color: '#FF9800',
    ),
    const FeedbackPriorityItem(
      priority: 'high',
      displayName: 'High',
      description: 'Major issue or critical feature request',
      color: '#F44336',
    ),
  ];
});

/// Feedback priority item for UI
class FeedbackPriorityItem {
  final String priority;
  final String displayName;
  final String description;
  final String color;

  const FeedbackPriorityItem({
    required this.priority,
    required this.displayName,
    required this.description,
    required this.color,
  });
}

/// Feedback status provider for display
final feedbackStatusProvider = Provider<Map<String, FeedbackStatusItem>>((ref) {
  return {
    'pending': const FeedbackStatusItem(
      status: 'pending',
      displayName: 'Pending',
      description: 'Waiting to be submitted',
      icon: '⏳',
      color: '#9E9E9E',
    ),
    'submitted': const FeedbackStatusItem(
      status: 'submitted',
      displayName: 'Submitted',
      description: 'Sent to development team',
      icon: '📤',
      color: '#2196F3',
    ),
    'reviewed': const FeedbackStatusItem(
      status: 'reviewed',
      displayName: 'Reviewed',
      description: 'Reviewed by development team',
      icon: '✅',
      color: '#4CAF50',
    ),
    'discarded': const FeedbackStatusItem(
      status: 'discarded',
      displayName: 'Discarded',
      description: 'Feedback was discarded',
      icon: '🗑️',
      color: '#F44336',
    ),
  };
});

/// Feedback status item for UI
class FeedbackStatusItem {
  final String status;
  final String displayName;
  final String description;
  final String icon;
  final String color;

  const FeedbackStatusItem({
    required this.status,
    required this.displayName,
    required this.description,
    required this.icon,
    required this.color,
  });
}
