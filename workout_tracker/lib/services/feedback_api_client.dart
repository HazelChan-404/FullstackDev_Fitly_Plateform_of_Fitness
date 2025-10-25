import 'dart:convert';
import 'dart:io';
import 'package:workout_tracker/services/api_client_service.dart';
import 'package:workout_tracker/models/feedback.dart';

/// Feedback API Client
///
/// Enhanced API client for feedback submission and management
/// Includes cloud synchronization, file uploads, and authentication
class FeedbackApiClient {
  final ApiClientService _apiClient;
  final String _feedbackEndpoint;

  FeedbackApiClient({
    required ApiClientService apiClient,
    String feedbackEndpoint = '/feedback',
  }) : _apiClient = apiClient,
       _feedbackEndpoint = feedbackEndpoint;

  /// Submit feedback with screenshot and metadata
  Future<FeedbackApiResponse> submitFeedback({
    required String userId,
    required String content,
    required FeedbackType type,
    String? title,
    String? email,
    File? screenshot,
    Map<String, dynamic>? deviceInfo,
    int? rating,
    Map<String, dynamic>? additionalData,
    String? authToken,
  }) async {
    try {
      final data = <String, dynamic>{
        'userId': userId,
        'content': content,
        'type': type.name,
        if (title != null) 'title': title,
        if (email != null) 'email': email,
        if (rating != null) 'rating': rating,
        if (deviceInfo != null) 'deviceInfo': deviceInfo,
        if (additionalData != null) 'additionalData': additionalData,
      };

      // If there's a screenshot, upload it first
      String? screenshotUrl;
      if (screenshot != null) {
        screenshotUrl = await _uploadScreenshot(
          userId: userId,
          screenshot: screenshot,
          authToken: authToken,
        );
        data['screenshotUrl'] = screenshotUrl;
      }

      final response = await _apiClient.makeRequest<Map<String, dynamic>>(
        method: 'POST',
        endpoint: _feedbackEndpoint,
        data: data,
        authToken: authToken,
        responseParser: (data) => data,
      );

      return FeedbackApiResponse(
        success: true,
        feedbackId: response.data?['id'] as String?,
        message: response.message ?? 'Feedback submitted successfully',
        screenshotUrl: screenshotUrl,
        serverTimestamp: response.data?['timestamp'] != null
            ? DateTime.parse(response.data?['timestamp'] as String)
            : null,
        metadata: response.metadata,
      );
    } on ApiException catch (e) {
      return FeedbackApiResponse(
        success: false,
        error: e.message,
        statusCode: e.statusCode,
        isNetworkError: e.isNetworkError,
        errorType: e.errorType,
      );
    } catch (e) {
      return FeedbackApiResponse(
        success: false,
        error: 'Unexpected error: ${e.toString()}',
        statusCode: -1,
        isNetworkError: false,
      );
    }
  }

  /// Upload screenshot to cloud storage
  Future<String> _uploadScreenshot({
    required String userId,
    required File screenshot,
    String? authToken,
  }) async {
    try {
      final response = await _apiClient.uploadFile(
        endpoint: '$_feedbackEndpoint/upload',
        file: screenshot,
        fieldName: 'screenshot',
        fields: {
          'userId': userId,
          'contentType': 'image/jpeg',
        },
        authToken: authToken,
      );

      final url = response.data?['url'] as String?;
      if (url == null) {
        throw Exception('Screenshot upload failed: No URL returned');
      }
      return url;
    } catch (e) {
      throw Exception('Screenshot upload failed: ${e.toString()}');
    }
  }

  /// Get feedback by ID
  Future<FeedbackApiResponse> getFeedback({
    required String feedbackId,
    String? authToken,
  }) async {
    try {
      final response = await _apiClient.makeRequest<Map<String, dynamic>>(
        method: 'GET',
        endpoint: '$_feedbackEndpoint/$feedbackId',
        authToken: authToken,
        responseParser: (data) => data,
      );

      return FeedbackApiResponse(
        success: true,
        feedbackId: feedbackId,
        message: response.message ?? 'Feedback retrieved successfully',
        feedbackData: response.data,
        serverTimestamp: response.data?['createdAt'] != null
            ? DateTime.parse(response.data?['createdAt'] as String)
            : null,
        metadata: response.metadata,
      );
    } on ApiException catch (e) {
      return FeedbackApiResponse(
        success: false,
        error: e.message,
        statusCode: e.statusCode,
        isNetworkError: e.isNetworkError,
        errorType: e.errorType,
      );
    } catch (e) {
      return FeedbackApiResponse(
        success: false,
        error: 'Unexpected error: ${e.toString()}',
        statusCode: -1,
        isNetworkError: false,
      );
    }
  }

  /// Get user's feedback history
  Future<FeedbackListResponse> getUserFeedback({
    required String userId,
    int page = 1,
    int limit = 20,
    String? authToken,
  }) async {
    try {
      final queryParams = <String, String>{
        'page': page.toString(),
        'limit': limit.toString(),
      };

      final endpoint = '$_feedbackEndpoint/user/$userId?${_queryParamsToString(queryParams)}';

      final response = await _apiClient.makeRequest<Map<String, dynamic>>(
        method: 'GET',
        endpoint: endpoint,
        authToken: authToken,
        responseParser: (data) => data,
      );

      final items = (response.data?['items'] as List<dynamic>? ?? [])
          .map((item) => _parseFeedbackItem(item))
          .toList();

      return FeedbackListResponse(
        success: true,
        items: items,
        total: response.data?['total'] as int? ?? 0,
        page: page,
        limit: limit,
        hasMore: items.length >= limit,
        message: response.message ?? 'Feedback retrieved successfully',
        metadata: response.metadata,
      );
    } on ApiException catch (e) {
      return FeedbackListResponse(
        success: false,
        error: e.message,
        statusCode: e.statusCode,
        isNetworkError: e.isNetworkError,
        errorType: e.errorType,
      );
    } catch (e) {
      return FeedbackListResponse(
        success: false,
        error: 'Unexpected error: ${e.toString()}',
        statusCode: -1,
        isNetworkError: false,
      );
    }
  }

  /// Get feedback statistics for user
  Future<FeedbackStatsResponse> getFeedbackStats({
    required String userId,
    String? authToken,
  }) async {
    try {
      final endpoint = '$_feedbackEndpoint/user/$userId/stats';

      final response = await _apiClient.makeRequest<Map<String, dynamic>>(
        method: 'GET',
        endpoint: endpoint,
        authToken: authToken,
        responseParser: (data) => data,
      );

      return FeedbackStatsResponse(
        success: true,
        totalSubmissions: response.data?['totalSubmissions'] as int? ?? 0,
        pendingSubmissions: response.data?['pendingSubmissions'] as int? ?? 0,
        reviewedSubmissions: response.data?['reviewedSubmissions'] as int? ?? 0,
        averageResponseTime: response.data?['averageResponseTime'] != null
            ? Duration(hours: response.data?['averageResponseTime'] as int)
            : null,
        typeDistribution: Map<String, int>.from(
            response.data?['typeDistribution'] as Map? ?? {}),
        monthlyTrend: Map<String, int>.from(
            response.data?['monthlyTrend'] as Map? ?? {}),
        lastSubmissionDate: response.data?['lastSubmissionDate'] != null
            ? DateTime.parse(response.data?['lastSubmissionDate'] as String)
            : null,
        message: response.message ?? 'Statistics retrieved successfully',
        metadata: response.metadata,
      );
    } on ApiException catch (e) {
      return FeedbackStatsResponse(
        success: false,
        error: e.message,
        statusCode: e.statusCode,
        isNetworkError: e.isNetworkError,
        errorType: e.errorType,
      );
    } catch (e) {
      return FeedbackStatsResponse(
        success: false,
        error: 'Unexpected error: ${e.toString()}',
        statusCode: -1,
        isNetworkError: false,
      );
    }
  }

  /// Update feedback (mark as read, add response, etc.)
  Future<FeedbackApiResponse> updateFeedback({
    required String feedbackId,
    String? status,
    String? adminResponse,
    String? authToken,
  }) async {
    try {
      final data = <String, dynamic>{};
      if (status != null) data['status'] = status;
      if (adminResponse != null) data['adminResponse'] = adminResponse;

      final response = await _apiClient.makeRequest<Map<String, dynamic>>(
        method: 'PATCH',
        endpoint: '$_feedbackEndpoint/$feedbackId',
        data: data,
        authToken: authToken,
        responseParser: (data) => data,
      );

      return FeedbackApiResponse(
        success: true,
        feedbackId: feedbackId,
        message: response.message ?? 'Feedback updated successfully',
        serverTimestamp: response.data?['updatedAt'] != null
            ? DateTime.parse(response.data?['updatedAt'] as String)
            : null,
        metadata: response.metadata,
      );
    } on ApiException catch (e) {
      return FeedbackApiResponse(
        success: false,
        error: e.message,
        statusCode: e.statusCode,
        isNetworkError: e.isNetworkError,
        errorType: e.errorType,
      );
    } catch (e) {
      return FeedbackApiResponse(
        success: false,
        error: 'Unexpected error: ${e.toString()}',
        statusCode: -1,
        isNetworkError: false,
      );
    }
  }

  /// Delete feedback
  Future<FeedbackApiResponse> deleteFeedback({
    required String feedbackId,
    String? authToken,
  }) async {
    try {
      final response = await _apiClient.makeRequest<Map<String, dynamic>>(
        method: 'DELETE',
        endpoint: '$_feedbackEndpoint/$feedbackId',
        authToken: authToken,
        responseParser: (data) => data,
      );

      return FeedbackApiResponse(
        success: true,
        feedbackId: feedbackId,
        message: response.message ?? 'Feedback deleted successfully',
        metadata: response.metadata,
      );
    } on ApiException catch (e) {
      return FeedbackApiResponse(
        success: false,
        error: e.message,
        statusCode: e.statusCode,
        isNetworkError: e.isNetworkError,
        errorType: e.errorType,
      );
    } catch (e) {
      return FeedbackApiResponse(
        success: false,
        error: 'Unexpected error: ${e.toString()}',
        statusCode: -1,
        isNetworkError: false,
      );
    }
  }

  /// Parse feedback item from API response
  FeedbackItem _parseFeedbackItem(Map<String, dynamic> item) {
    return FeedbackItem(
      id: item['id'] as String,
      userId: item['userId'] as String,
      content: item['content'] as String,
      type: _parseFeedbackType(item['type'] as String),
      title: item['title'] as String?,
      email: item['email'] as String?,
      rating: item['rating'] as int?,
      screenshotUrl: item['screenshotUrl'] as String?,
      status: item['status'] as String?,
      adminResponse: item['adminResponse'] as String?,
      createdAt: DateTime.parse(item['createdAt'] as String),
      updatedAt: DateTime.parse(item['updatedAt'] as String),
      respondedAt: item['respondedAt'] != null
          ? DateTime.parse(item['respondedAt'] as String)
          : null,
    );
  }

  /// Parse feedback type from string
  FeedbackType _parseFeedbackType(String typeString) {
    switch (typeString.toLowerCase()) {
      case 'bug':
        return FeedbackType.bugReport;
      case 'feature':
        return FeedbackType.featureRequest;
      case 'ui':
      case 'ux':
        return FeedbackType.uiUx;
      case 'general':
      default:
        return FeedbackType.general;
    }
  }

  /// Convert query parameters map to string
  String _queryParamsToString(Map<String, String> params) {
    return params.entries
        .map((e) => '${e.key}=${Uri.encodeComponent(e.value)}')
        .join('&');
  }
}

/// Feedback API response
class FeedbackApiResponse {
  final bool success;
  final String? feedbackId;
  final String? message;
  final String? error;
  final int? statusCode;
  final bool isNetworkError;
  final String? errorType;
  final Map<String, dynamic>? feedbackData;
  final String? screenshotUrl;
  final DateTime? serverTimestamp;
  final Map<String, dynamic>? metadata;

  FeedbackApiResponse({
    required this.success,
    this.feedbackId,
    this.message,
    this.error,
    this.statusCode,
    this.isNetworkError = false,
    this.errorType,
    this.feedbackData,
    this.screenshotUrl,
    this.serverTimestamp,
    this.metadata,
  });
}

/// Feedback list response
class FeedbackListResponse {
  final bool success;
  final List<FeedbackItem> items;
  final int total;
  final int page;
  final int limit;
  final bool hasMore;
  final String? message;
  final String? error;
  final int? statusCode;
  final bool isNetworkError;
  final String? errorType;
  final Map<String, dynamic>? metadata;

  FeedbackListResponse({
    required this.success,
    required this.items,
    required this.total,
    required this.page,
    required this.limit,
    required this.hasMore,
    this.message,
    this.error,
    this.statusCode,
    this.isNetworkError = false,
    this.errorType,
    this.metadata,
  });
}

/// Feedback statistics response
class FeedbackStatsResponse {
  final bool success;
  final int totalSubmissions;
  final int pendingSubmissions;
  final int reviewedSubmissions;
  final Duration? averageResponseTime;
  final Map<String, int> typeDistribution;
  final Map<String, int> monthlyTrend;
  final DateTime? lastSubmissionDate;
  final String? message;
  final String? error;
  final int? statusCode;
  final bool isNetworkError;
  final String? errorType;
  final Map<String, dynamic>? metadata;

  FeedbackStatsResponse({
    required this.success,
    required this.totalSubmissions,
    required this.pendingSubmissions,
    required this.reviewedSubmissions,
    this.averageResponseTime,
    required this.typeDistribution,
    required this.monthlyTrend,
    this.lastSubmissionDate,
    this.message,
    this.error,
    this.statusCode,
    this.isNetworkError = false,
    this.errorType,
    this.metadata,
  });
}

/// Feedback item from API
class FeedbackItem {
  final String id;
  final String userId;
  final String content;
  final FeedbackType type;
  final String? title;
  final String? email;
  final int? rating;
  final String? screenshotUrl;
  final String? status;
  final String? adminResponse;
  final DateTime createdAt;
  final DateTime updatedAt;
  final DateTime? respondedAt;

  FeedbackItem({
    required this.id,
    required this.userId,
    required this.content,
    required this.type,
    this.title,
    this.email,
    this.rating,
    this.screenshotUrl,
    this.status,
    this.adminResponse,
    required this.createdAt,
    required this.updatedAt,
    this.respondedAt,
  });
}