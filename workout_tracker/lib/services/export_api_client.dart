import 'dart:convert';
import 'dart:io';
import 'package:workout_tracker/services/api_client_service.dart';
import 'package:workout_tracker/services/export_service.dart';

/// Export API Client
///
/// Enhanced API client for data export operations
/// Handles cloud-based export generation and file management
class ExportApiClient {
  final ApiClientService _apiClient;
  final String _exportEndpoint;

  ExportApiClient({
    required ApiClientService apiClient,
    String exportEndpoint = '/export',
  }) : _apiClient = apiClient,
       _exportEndpoint = exportEndpoint;

  /// Generate export request and return export job ID
  Future<ExportApiResponse> createExport({
    required String userId,
    required ExportFormat format,
    required DateTimeRange dateRange,
    bool includeNotes = true,
    bool includeStats = true,
    bool includeSets = true,
    Map<String, dynamic>? filters,
    String? authToken,
  }) async {
    try {
      final data = <String, dynamic>{
        'userId': userId,
        'format': format.name,
        'dateRange': {
          'start': dateRange.start.toIso8601String(),
          'end': dateRange.end.toIso8601String(),
        },
        'includeNotes': includeNotes,
        'includeStats': includeStats,
        'includeSets': includeSets,
        if (filters != null) 'filters': filters,
      };

      final response = await _apiClient.makeRequest<Map<String, dynamic>>(
        method: 'POST',
        endpoint: _exportEndpoint,
        data: data,
        authToken: authToken,
        responseParser: (data) => data,
      );

      return ExportApiResponse(
        success: true,
        exportId: response.data?['exportId'] as String?,
        jobId: response.data?['jobId'] as String?,
        status: _parseExportStatus(response.data?['status'] as String?),
        message: response.message ?? 'Export job created successfully',
        estimatedDuration: Duration(
          seconds: response.data?['estimatedDuration'] as int? ?? 60,
        ),
        metadata: response.metadata,
      );
    } on ApiException catch (e) {
      return ExportApiResponse(
        success: false,
        error: e.message,
        statusCode: e.statusCode,
        isNetworkError: e.isNetworkError,
        errorType: e.errorType,
      );
    } catch (e) {
      return ExportApiResponse(
        success: false,
        error: 'Unexpected error: ${e.toString()}',
        statusCode: -1,
        isNetworkError: false,
      );
    }
  }

  /// Get export job status
  Future<ExportApiResponse> getExportStatus({
    required String exportId,
    String? authToken,
  }) async {
    try {
      final response = await _apiClient.makeRequest<Map<String, dynamic>>(
        method: 'GET',
        endpoint: '$_exportEndpoint/$exportId',
        authToken: authToken,
        responseParser: (data) => data,
      );

      return ExportApiResponse(
        success: true,
        exportId: exportId,
        status: _parseExportStatus(response.data?['status'] as String?),
        message: response.message ?? 'Export status retrieved',
        downloadUrl: response.data?['downloadUrl'] as String?,
        fileSize: response.data?['fileSize'] as int?,
        progress: response.data?['progress'] as double? ?? 0.0,
        estimatedDuration: response.data?['estimatedDuration'] != null
            ? Duration(seconds: response.data?['estimatedDuration'] as int)
            : null,
        createdAt: response.data?['createdAt'] != null
            ? DateTime.parse(response.data?['createdAt'] as String)
            : null,
        completedAt: response.data?['completedAt'] != null
            ? DateTime.parse(response.data?['completedAt'] as String)
            : null,
        expiresAt: response.data?['expiresAt'] != null
            ? DateTime.parse(response.data?['expiresAt'] as String)
            : null,
        metadata: response.metadata,
      );
    } on ApiException catch (e) {
      return ExportApiResponse(
        success: false,
        error: e.message,
        statusCode: e.statusCode,
        isNetworkError: e.isNetworkError,
        errorType: e.errorType,
      );
    } catch (e) {
      return ExportApiResponse(
        success: false,
        error: 'Unexpected error: ${e.toString()}',
        statusCode: -1,
        isNetworkError: false,
      );
    }
  }

  /// Download exported file
  Future<ExportDownloadResponse> downloadExport({
    required String exportId,
    required String savePath,
    String? authToken,
    Function(int bytesTransferred, int totalBytes)? onProgress,
  }) async {
    try {
      final endpoint = '$_exportEndpoint/$exportId/download';

      final file = await _apiClient.downloadFile(
        endpoint: endpoint,
        savePath: savePath,
        authToken: authToken,
        onProgress: onProgress,
      );

      final fileSize = await file.length();

      return ExportDownloadResponse(
        success: true,
        filePath: file.path,
        fileSize: fileSize,
        message: 'Export downloaded successfully',
      );
    } on ApiException catch (e) {
      return ExportDownloadResponse(
        success: false,
        error: e.message,
        statusCode: e.statusCode,
        isNetworkError: e.isNetworkError,
        errorType: e.errorType,
      );
    } catch (e) {
      return ExportDownloadResponse(
        success: false,
        error: 'Download failed: ${e.toString()}',
        statusCode: -1,
        isNetworkError: false,
      );
    }
  }

  /// Get user's export history
  Future<ExportListResponse> getUserExports({
    required String userId,
    ExportStatus? statusFilter,
    ExportFormat? formatFilter,
    int page = 1,
    int limit = 20,
    String? authToken,
  }) async {
    try {
      final queryParams = <String, String>{
        'page': page.toString(),
        'limit': limit.toString(),
        if (statusFilter != null) 'status': statusFilter.name,
        if (formatFilter != null) 'format': formatFilter.name,
      };

      final endpoint = '$_exportEndpoint/user/$userId?${_queryParamsToString(queryParams)}';

      final response = await _apiClient.makeRequest<Map<String, dynamic>>(
        method: 'GET',
        endpoint: endpoint,
        authToken: authToken,
        responseParser: (data) => data,
      );

      final items = (response.data?['items'] as List<dynamic>? ?? [])
          .map((item) => _parseExportItem(item))
          .toList();

      return ExportListResponse(
        success: true,
        items: items,
        total: response.data?['total'] as int? ?? 0,
        page: page,
        limit: limit,
        hasMore: items.length >= limit,
        message: response.message ?? 'Exports retrieved successfully',
        metadata: response.metadata,
      );
    } on ApiException catch (e) {
      return ExportListResponse(
        success: false,
        error: e.message,
        statusCode: e.statusCode,
        isNetworkError: e.isNetworkError,
        errorType: e.errorType,
      );
    } catch (e) {
      return ExportListResponse(
        success: false,
        error: 'Unexpected error: ${e.toString()}',
        statusCode: -1,
        isNetworkError: false,
      );
    }
  }

  /// Delete export (cleanup)
  Future<ExportApiResponse> deleteExport({
    required String exportId,
    String? authToken,
  }) async {
    try {
      final response = await _apiClient.makeRequest<Map<String, dynamic>>(
        method: 'DELETE',
        endpoint: '$_exportEndpoint/$exportId',
        authToken: authToken,
        responseParser: (data) => data,
      );

      return ExportApiResponse(
        success: true,
        exportId: exportId,
        message: response.message ?? 'Export deleted successfully',
        metadata: response.metadata,
      );
    } on ApiException catch (e) {
      return ExportApiResponse(
        success: false,
        error: e.message,
        statusCode: e.statusCode,
        isNetworkError: e.isNetworkError,
        errorType: e.errorType,
      );
    } catch (e) {
      return ExportApiResponse(
        success: false,
        error: 'Unexpected error: ${e.toString()}',
        statusCode: -1,
        isNetworkError: false,
      );
    }
  }

  /// Get available export formats and options
  Future<ExportCapabilitiesResponse> getExportCapabilities({
    String? authToken,
  }) async {
    try {
      final response = await _apiClient.makeRequest<Map<String, dynamic>>(
        method: 'GET',
        endpoint: '$_exportEndpoint/capabilities',
        authToken: authToken,
        responseParser: (data) => data,
      );

      final supportedFormats = (response.data?['supportedFormats'] as List<dynamic>? ?? [])
          .map((format) => _parseExportFormat(format as String))
          .toList();

      final defaultFilters = Map<String, dynamic>.from(
          response.data?['defaultFilters'] as Map? ?? {});

      final limits = Map<String, dynamic>.from(
          response.data?['limits'] as Map? ?? {});

      return ExportCapabilitiesResponse(
        success: true,
        supportedFormats: supportedFormats,
        defaultFilters: defaultFilters,
        maxDateRange: Duration(days: limits['maxDateRangeDays'] as int? ?? 365),
        maxFileSize: limits['maxFileSizeBytes'] as int? ?? 50 * 1024 * 1024, // 50MB
        maxConcurrentJobs: limits['maxConcurrentJobs'] as int? ?? 3,
        retentionPeriod: Duration(days: limits['retentionDays'] as int? ?? 7),
        message: response.message ?? 'Capabilities retrieved successfully',
        metadata: response.metadata,
      );
    } on ApiException catch (e) {
      return ExportCapabilitiesResponse(
        success: false,
        error: e.message,
        statusCode: e.statusCode,
        isNetworkError: e.isNetworkError,
        errorType: e.errorType,
      );
    } catch (e) {
      return ExportCapabilitiesResponse(
        success: false,
        error: 'Unexpected error: ${e.toString()}',
        statusCode: -1,
        isNetworkError: false,
      );
    }
  }

  /// Validate export parameters before creating job
  Future<ExportValidationResponse> validateExportParameters({
    required String userId,
    required ExportFormat format,
    required DateTimeRange dateRange,
    Map<String, dynamic>? filters,
    String? authToken,
  }) async {
    try {
      final data = <String, dynamic>{
        'userId': userId,
        'format': format.name,
        'dateRange': {
          'start': dateRange.start.toIso8601String(),
          'end': dateRange.end.toIso8601String(),
        },
        if (filters != null) 'filters': filters,
      };

      final response = await _apiClient.makeRequest<Map<String, dynamic>>(
        method: 'POST',
        endpoint: '$_exportEndpoint/validate',
        data: data,
        authToken: authToken,
        responseParser: (data) => data,
      );

      final validation = response.data?['validation'] as Map<String, dynamic>? ?? {};
      final warnings = (validation['warnings'] as List<dynamic>? ?? [])
          .map((warning) => warning as String)
          .toList();

      return ExportValidationResponse(
        success: true,
        isValid: validation['isValid'] as bool? ?? true,
        estimatedDuration: Duration(
          seconds: validation['estimatedDuration'] as int? ?? 60,
        ),
        estimatedFileSize: validation['estimatedFileSize'] as int?,
        warnings: warnings,
        message: response.message ?? 'Parameters validated successfully',
        metadata: response.metadata,
      );
    } on ApiException catch (e) {
      return ExportValidationResponse(
        success: false,
        isValid: false,
        error: e.message,
        statusCode: e.statusCode,
        isNetworkError: e.isNetworkError,
        errorType: e.errorType,
      );
    } catch (e) {
      return ExportValidationResponse(
        success: false,
        isValid: false,
        error: 'Validation failed: ${e.toString()}',
        statusCode: -1,
        isNetworkError: false,
      );
    }
  }

  /// Parse export item from API response
  ExportItem _parseExportItem(Map<String, dynamic> item) {
    return ExportItem(
      id: item['id'] as String,
      userId: item['userId'] as String,
      format: _parseExportFormat(item['format'] as String),
      status: _parseExportStatus(item['status'] as String),
      dateRange: DateTimeRange(
        start: DateTime.parse(item['dateRange']['start'] as String),
        end: DateTime.parse(item['dateRange']['end'] as String),
      ),
      fileSize: item['fileSize'] as int?,
      downloadUrl: item['downloadUrl'] as String?,
      progress: item['progress'] as double? ?? 0.0,
      createdAt: DateTime.parse(item['createdAt'] as String),
      completedAt: item['completedAt'] != null
          ? DateTime.parse(item['completedAt'] as String)
          : null,
      expiresAt: item['expiresAt'] != null
          ? DateTime.parse(item['expiresAt'] as String)
          : null,
    );
  }

  /// Parse export format from string
  ExportFormat _parseExportFormat(String formatString) {
    switch (formatString.toLowerCase()) {
      case 'json':
        return ExportFormat.json;
      case 'csv':
        return ExportFormat.csv;
      case 'pdf':
        return ExportFormat.pdf;
      case 'xml':
        return ExportFormat.xml;
      default:
        return ExportFormat.json;
    }
  }

  /// Parse export status from string
  ExportStatus _parseExportStatus(String? statusString) {
    switch (statusString?.toLowerCase()) {
      case 'pending':
        return ExportStatus.pending;
      case 'processing':
        return ExportStatus.processing;
      case 'completed':
        return ExportStatus.completed;
      case 'failed':
        return ExportStatus.failed;
      case 'expired':
        return ExportStatus.expired;
      default:
        return ExportStatus.pending;
    }
  }

  /// Convert query parameters map to string
  String _queryParamsToString(Map<String, String> params) {
    return params.entries
        .map((e) => '${e.key}=${Uri.encodeComponent(e.value)}')
        .join('&');
  }
}

/// Export API response
class ExportApiResponse {
  final bool success;
  final String? exportId;
  final String? jobId;
  final ExportStatus? status;
  final String? message;
  final String? error;
  final int? statusCode;
  final bool isNetworkError;
  final String? errorType;
  final String? downloadUrl;
  final int? fileSize;
  final double? progress;
  final Duration? estimatedDuration;
  final DateTime? createdAt;
  final DateTime? completedAt;
  final DateTime? expiresAt;
  final Map<String, dynamic>? metadata;

  ExportApiResponse({
    required this.success,
    this.exportId,
    this.jobId,
    this.status,
    this.message,
    this.error,
    this.statusCode,
    this.isNetworkError = false,
    this.errorType,
    this.downloadUrl,
    this.fileSize,
    this.progress,
    this.estimatedDuration,
    this.createdAt,
    this.completedAt,
    this.expiresAt,
    this.metadata,
  });
}

/// Export download response
class ExportDownloadResponse {
  final bool success;
  final String? filePath;
  final int? fileSize;
  final String? message;
  final String? error;
  final int? statusCode;
  final bool isNetworkError;
  final String? errorType;

  ExportDownloadResponse({
    required this.success,
    this.filePath,
    this.fileSize,
    this.message,
    this.error,
    this.statusCode,
    this.isNetworkError = false,
    this.errorType,
  });
}

/// Export list response
class ExportListResponse {
  final bool success;
  final List<ExportItem> items;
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

  ExportListResponse({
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

/// Export capabilities response
class ExportCapabilitiesResponse {
  final bool success;
  final List<ExportFormat> supportedFormats;
  final Map<String, dynamic> defaultFilters;
  final Duration maxDateRange;
  final int maxFileSize;
  final int maxConcurrentJobs;
  final Duration retentionPeriod;
  final String? message;
  final String? error;
  final int? statusCode;
  final bool isNetworkError;
  final String? errorType;
  final Map<String, dynamic>? metadata;

  ExportCapabilitiesResponse({
    required this.success,
    required this.supportedFormats,
    required this.defaultFilters,
    required this.maxDateRange,
    required this.maxFileSize,
    required this.maxConcurrentJobs,
    required this.retentionPeriod,
    this.message,
    this.error,
    this.statusCode,
    this.isNetworkError = false,
    this.errorType,
    this.metadata,
  });
}

/// Export validation response
class ExportValidationResponse {
  final bool success;
  final bool isValid;
  final Duration? estimatedDuration;
  final int? estimatedFileSize;
  final List<String> warnings;
  final String? message;
  final String? error;
  final int? statusCode;
  final bool isNetworkError;
  final String? errorType;
  final Map<String, dynamic>? metadata;

  ExportValidationResponse({
    required this.success,
    required this.isValid,
    this.estimatedDuration,
    this.estimatedFileSize,
    required this.warnings,
    this.message,
    this.error,
    this.statusCode,
    this.isNetworkError = false,
    this.errorType,
    this.metadata,
  });
}

/// Export item from API
class ExportItem {
  final String id;
  final String userId;
  final ExportFormat format;
  final ExportStatus status;
  final DateTimeRange dateRange;
  final int? fileSize;
  final String? downloadUrl;
  final double progress;
  final DateTime createdAt;
  final DateTime? completedAt;
  final DateTime? expiresAt;

  ExportItem({
    required this.id,
    required this.userId,
    required this.format,
    required this.status,
    required this.dateRange,
    this.fileSize,
    this.downloadUrl,
    required this.progress,
    required this.createdAt,
    this.completedAt,
    this.expiresAt,
  });
}

/// Export format enum (matching export_service.dart)
enum ExportFormat {
  json,
  csv,
  pdf,
  xml,
}

/// Export status enum
enum ExportStatus {
  pending,
  processing,
  completed,
  failed,
  expired,
}