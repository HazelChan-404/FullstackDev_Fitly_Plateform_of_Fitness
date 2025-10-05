import 'dart:convert';
import 'dart:io';
import 'package:http/http.dart' as http;
import 'package:uuid/uuid.dart';
import 'package:device_info_plus/device_info_plus.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:workout_tracker/database/app_database.dart';
import 'package:workout_tracker/models/feedback.dart';

/// Feedback Service
///
/// Handles feedback submission, screenshot capture, and offline queuing
/// Manages rate limiting and sync with backend API
class FeedbackService {
  final AppDatabase _database;
  final Uuid _uuid;
  final String _baseUrl;
  final DeviceInfoPlugin _deviceInfo;
  final PackageInfo _packageInfo;

  // Rate limiting: 10 feedback submissions per day per user
  static const int _maxDailySubmissions = 10;

  FeedbackService({
    required AppDatabase database,
    String baseUrl = 'https://api.workouttracker.com/v1',
    DeviceInfoPlugin? deviceInfo,
    PackageInfo? packageInfo,
  })  : _database = database,
        _uuid = const Uuid(),
        _baseUrl = baseUrl,
        _deviceInfo = deviceInfo ?? DeviceInfoPlugin(),
        _packageInfo = packageInfo ?? PackageInfo();

  /// Submit feedback with optional screenshot
  Future<FeedbackResult> submitFeedback({
    required String userId,
    required String content,
    required FeedbackType type,
    File? screenshot,
    String? additionalInfo,
  }) async {
    try {
      // Validate content length
      if (content.length > 1000) {
        return FeedbackResult.failure(
          error: 'Content too long',
          message: 'Feedback content exceeds 1000 characters',
        );
      }

      // Check rate limit
      final rateLimitCheck = await _checkRateLimit(userId);
      if (!rateLimitCheck.allowed) {
        return FeedbackResult.failure(
          error: 'Rate limit exceeded',
          message: rateLimitCheck.message ?? 'Rate limit exceeded',
        );
      }

      // Collect device information
      final deviceInfo = await _collectDeviceInfo();

      // Prepare feedback data
      final feedbackId = _uuid.v4();
      String? screenshotBase64;

      if (screenshot != null) {
        screenshotBase64 = await _convertImageToBase64(screenshot);
      }

      final feedbackCompanion = FeedbackTableCompanion.insert(
        id: feedbackId,
        userId: userId,
        content: content,
        type: type.name,
        screenshot: screenshotBase64 != null ? Value(screenshotBase64) : const Value.absent(),
        status: FeedbackStatus.pending.name,
        deviceInfo: jsonEncode(deviceInfo),
        appVersion: _packageInfo.version,
        submittedAt: DateTime.now(),
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
      );

      // Save to local database first
      await _database.feedbackDao.createFeedback(feedbackCompanion);

      // Try to submit to API (will be queued if fails)
      final submitResult = await _submitToCloud(feedbackId);

      return submitResult;
    } catch (e) {
      return FeedbackResult.failure(
        error: e.toString(),
        message: 'Failed to submit feedback',
      );
    }
  }

  /// Check if user is within rate limits
  Future<RateLimitCheck> _checkRateLimit(String userId) async {
    try {
      // Count submissions in last 24 hours
      final now = DateTime.now();
      final yesterday = now.subtract(const Duration(days: 1));

      final userFeedback = await _database.feedbackDao.getUserFeedback(userId);
      final recentSubmissions = userFeedback.where((feedback) =>
          feedback.submittedAt.isAfter(yesterday) &&
          feedback.status != FeedbackStatus.discarded.name).length;

      if (recentSubmissions >= _maxDailySubmissions) {
        return RateLimitCheck(
          allowed: false,
          remainingSubmissions: 0,
          maxCount: _maxDailySubmissions,
          currentCount: recentSubmissions,
          resetTime: now.add(Duration(
            hours: 24 - now.hour,
            minutes: 60 - now.minute,
          )),
          message: 'You can only submit $_maxDailySubmissions feedback messages per day',
        );
      }

      return RateLimitCheck(
        allowed: true,
        remainingSubmissions: _maxDailySubmissions - recentSubmissions,
        maxCount: _maxDailySubmissions,
        currentCount: recentSubmissions,
        resetTime: now.add(const Duration(days: 1)),
      );
    } catch (e) {
      // If rate limit check fails, allow submission
      return RateLimitCheck(
        allowed: true,
        remainingSubmissions: 1,
        maxCount: _maxDailySubmissions,
        currentCount: 0,
        resetTime: DateTime.now().add(const Duration(days: 1)),
      );
    }
  }

  /// Collect device information for feedback
  Future<Map<String, dynamic>> _collectDeviceInfo() async {
    try {
      final deviceInfo = <String, dynamic>{};

      if (Platform.isIOS) {
        final iosInfo = await _deviceInfo.iosInfo();
        deviceInfo.addAll({
          'deviceModel': iosInfo.model,
          'operatingSystem': 'iOS',
          'osVersion': iosInfo.systemVersion,
          'manufacturer': 'Apple',
          'deviceType': iosInfo.name,
        });
      } else if (Platform.isAndroid) {
        final androidInfo = await _deviceInfo.androidInfo();
        deviceInfo.addAll({
          'deviceModel': androidInfo.model,
          'operatingSystem': 'Android',
          'osVersion': androidInfo.version.release,
          'manufacturer': androidInfo.manufacturer,
          'deviceType': androidInfo.device,
        });
      } else {
        deviceInfo.addAll({
          'deviceModel': 'Unknown',
          'operatingSystem': Platform.operatingSystem,
          'osVersion': 'Unknown',
          'manufacturer': 'Unknown',
          'deviceType': 'Unknown',
        });
      }

      deviceInfo.addAll({
        'appVersion': _packageInfo.version,
        'buildNumber': _packageInfo.buildNumber,
        'timestamp': DateTime.now().toIso8601String(),
        'platform': Platform.operatingSystem,
      });

      return deviceInfo;
    } catch (e) {
      // Fallback device info
      return {
        'deviceModel': 'Unknown',
        'operatingSystem': Platform.operatingSystem,
        'osVersion': 'Unknown',
        'manufacturer': 'Unknown',
        'appVersion': _packageInfo.version,
        'timestamp': DateTime.now().toIso8601String(),
      };
    }
  }

  /// Convert image file to base64
  Future<String?> _convertImageToBase64(File imageFile) async {
    try {
      final bytes = await imageFile.readAsBytes();
      return base64Encode(bytes);
    } catch (e) {
      print('Error converting image to base64: $e');
      return null;
    }
  }

  /// Submit feedback to cloud API
  Future<FeedbackResult> _submitToCloud(String feedbackId) async {
    try {
      final feedback = await _database.feedbackDao.getUserFeedback(feedbackId);
      if (feedback == null) {
        return FeedbackResult.failure(
          error: 'Feedback not found',
          message: 'Could not find feedback to submit',
        );
      }

      final feedbackData = {
        'userId': feedback.userId,
        'content': feedback.content,
        'type': feedback.type,
        'deviceInfo': jsonDecode(feedback.deviceInfo),
        'appVersion': feedback.appVersion,
      };

      if (feedback.screenshot != null) {
        feedbackData['screenshotUrl'] = await _uploadScreenshot(
          feedbackId,
          feedback.screenshot!,
        );
      }

      final response = await http.post(
        Uri.parse('$_baseUrl/feedback'),
        headers: {
          'Content-Type': 'application/json',
          // Note: In real implementation, add Firebase Auth token
        },
        body: jsonEncode(feedbackData),
      );

      if (response.statusCode == 201) {
        final responseData = jsonDecode(response.body);
        await _database.feedbackDao.markFeedbackSubmitted(
          feedbackId,
          DateTime.now(),
        );

        // Update with remote ID
        if (responseData['id'] != null) {
          await _database.feedbackDao.updateFeedback(
            feedbackId,
            FeedbackTableCompanion(
              remoteId: Value(responseData['id']),
              status: Value('submitted'),
            ),
          );
        }

        return FeedbackResult.success(
          feedbackId: feedbackId,
          message: 'Feedback submitted successfully',
        );
      } else {
        // API error - keep for retry
        await _database.feedbackDao.updateFeedback(
          feedbackId,
          FeedbackTableCompanion(
            status: Value('pending'),
          ),
        );

        return FeedbackResult.failure(
          error: 'API error: ${response.statusCode}',
          message: 'Feedback queued for later submission',
        );
      }
    } catch (e) {
      // Network or other error - keep for retry
      return FeedbackResult.failure(
        error: e.toString(),
        message: 'Feedback queued for later submission',
      );
    }
  }

  /// Upload screenshot to S3 or similar service
  Future<String?> _uploadScreenshot(String feedbackId, String base64Image) async {
    try {
      // TODO: Implement actual image upload to S3 or similar
      // For now, return placeholder URL
      return 'https://s3.amazonaws.com/feedback/screenshots/$feedbackId.jpg';
    } catch (e) {
      print('Error uploading screenshot: $e');
      return null;
    }
  }

  /// Sync pending feedback to cloud
  Future<SyncResult> syncPendingFeedback() async {
    try {
      final pendingFeedback = await _database.feedbackDao.getUnsyncedFeedback();

      if (pendingFeedback.isEmpty) {
        return const SyncResult(
          synced: 0,
          failed: 0,
          remaining: 0,
        );
      }

      int syncedCount = 0;
      int failedCount = 0;

      for (final feedback in pendingFeedback) {
        try {
          final result = await _submitToCloud(feedback.id);
          if (result.success) {
            syncedCount++;
          } else {
            failedCount++;
            await _database.feedbackDao.incrementRetryCount(feedback.id);
          }
        } catch (e) {
          failedCount++;
          await _database.feedbackDao.incrementRetryCount(feedback.id);
        }
      }

      final remaining = await _database.feedbackDao.getUnsyncedFeedback();

      return SyncResult(
        synced: syncedCount,
        failed: failedCount,
        remaining: remaining.length,
      );
    } catch (e) {
      return SyncResult(
        synced: 0,
        failed: 0,
        remaining: 0,
        error: e.toString(),
      );
    }
  }

  /// Get user feedback history
  Future<List<Feedback>> getUserFeedbackHistory(String userId) async {
    return await _database.feedbackDao.getUserFeedback(userId);
  }

  /// Get feedback by ID
  Future<Feedback?> getFeedbackById(String feedbackId) async {
    final feedbackList = await _database.feedbackDao.getUserFeedback(feedbackId);
    return feedbackList.isNotEmpty ? feedbackList.first : null;
  }

  /// Update admin response to feedback
  Future<void> updateAdminResponse(
    String feedbackId,
    String response,
  ) async {
    await _database.feedbackDao.updateAdminResponse(
      feedbackId,
      response,
      DateTime.now(),
    );
  }

  /// Get feedback statistics
  Future<FeedbackStatistics> getFeedbackStatistics(String userId) async {
    final userFeedback = await _database.feedbackDao.getUserFeedback(userId);

    int total = userFeedback.length;
    int pending = 0;
    int submitted = 0;
    int reviewed = 0;

    final typeCounts = <String, int>{};

    for (final feedback in userFeedback) {
      // Count by status
      switch (feedback.status) {
        case 'pending':
          pending++;
          break;
        case 'submitted':
          submitted++;
          break;
        case 'reviewed':
          reviewed++;
          break;
      }

      // Count by type
      typeCounts[feedback.type] = (typeCounts[feedback.type] ?? 0) + 1;
    }

    return FeedbackStatistics(
      totalSubmissions: total,
      pendingSubmissions: pending,
      submittedSubmissions: submitted,
      reviewedSubmissions: reviewed,
      typeCounts: typeCounts,
    );
  }

  /// Delete feedback
  Future<void> deleteFeedback(String feedbackId) async {
    await _database.feedbackDao.deleteFeedback(feedbackId);
  }

  /// Get rate limit status for user
  Future<RateLimitCheck> getRateLimitStatus(String userId) async {
    return await _checkRateLimit(userId);
  }
}

/// Feedback submission result
class FeedbackResult {
  final bool success;
  final String? feedbackId;
  final String message;
  final String? error;

  FeedbackResult._({
    required this.success,
    this.feedbackId,
    required this.message,
    this.error,
  });

  factory FeedbackResult.success({
    required String feedbackId,
    required String message,
  }) {
    return FeedbackResult._(
      success: true,
      feedbackId: feedbackId,
      message: message,
    );
  }

  factory FeedbackResult.failure({
    required String error,
    required String message,
  }) {
    return FeedbackResult._(
      success: false,
      message: message,
      error: error,
    );
  }
}

/// Rate limit check result
class RateLimitCheck {
  final bool allowed;
  final int remainingSubmissions;
  final int maxCount;
  final int currentCount;
  final DateTime resetTime;
  final String? message;

  RateLimitCheck({
    required this.allowed,
    required this.remainingSubmissions,
    required this.maxCount,
    required this.currentCount,
    required this.resetTime,
    this.message,
  });
}

/// Sync result for pending feedback
class SyncResult {
  final int synced;
  final int failed;
  final int remaining;
  final String? error;

  const SyncResult({
    required this.synced,
    required this.failed,
    required this.remaining,
    this.error,
  });
}

/// Feedback statistics
class FeedbackStatistics {
  final int totalSubmissions;
  final int pendingSubmissions;
  final int submittedSubmissions;
  final int reviewedSubmissions;
  final Map<String, int> typeCounts;

  FeedbackStatistics({
    required this.totalSubmissions,
    required this.pendingSubmissions,
    required this.submittedSubmissions,
    required this.reviewedSubmissions,
    required this.typeCounts,
  });

  int getCountByType(FeedbackType type) => typeCounts[type.name] ?? 0;
}