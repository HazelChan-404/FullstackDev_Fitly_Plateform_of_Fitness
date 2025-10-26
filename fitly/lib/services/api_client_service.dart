import 'dart:convert';
import 'dart:io';
import 'dart:async';
import 'package:http/http.dart' as http;
import 'package:flutter/foundation.dart';

/// API Client Service
///
/// Base HTTP client with authentication, retry logic, and error handling
/// Provides foundation for all API communications
class ApiClientService {
  final String _baseUrl;
  final Duration _timeout;
  final int _maxRetries;
  final Map<String, String> _defaultHeaders;

  ApiClientService({
    required String baseUrl,
    Duration timeout = const Duration(seconds: 30),
    int maxRetries = 3,
    Map<String, String>? defaultHeaders,
  }) : _baseUrl = baseUrl,
       _timeout = timeout,
       _maxRetries = maxRetries,
       _defaultHeaders = defaultHeaders ?? {
         'Content-Type': 'application/json',
         'Accept': 'application/json',
         'User-Agent': 'WorkoutTracker/1.0.0',
       };

  /// Make authenticated HTTP request with retry logic
  Future<ApiResponse<T>> makeRequest<T>({
    required String method,
    required String endpoint,
    Map<String, dynamic>? data,
    Map<String, String>? headers,
    String? authToken,
    T Function(dynamic)? responseParser,
  }) async {
    final uri = Uri.parse('$_baseUrl$endpoint');
    final requestHeaders = <String, String>{
      ..._defaultHeaders,
      ...?headers,
    };

    // Add authentication token if provided
    if (authToken != null) {
      requestHeaders['Authorization'] = 'Bearer $authToken';
    }

    String? body;
    if (data != null && ['POST', 'PUT', 'PATCH'].contains(method)) {
      body = jsonEncode(data);
    }

    int attempt = 0;
    ApiException? lastException;

    while (attempt < _maxRetries) {
      attempt++;

      try {
        final response = await _makeHttpRequest(
          method: method,
          uri: uri,
          headers: requestHeaders,
          body: body,
        );

        return await _handleResponse<T>(
          response,
          responseParser: responseParser,
        );
      } on ApiException catch (e) {
        lastException = e;

        // Don't retry on client errors (4xx)
        if (e.statusCode >= 400 && e.statusCode < 500) {
          rethrow;
        }

        // Retry on server errors (5xx) or network issues
        if (attempt < _maxRetries) {
          await _delayForRetry(attempt);
          continue;
        }

        rethrow;
      } catch (e) {
        // Network or other errors
        lastException = ApiException(
          message: 'Network error: ${e.toString()}',
          statusCode: -1,
          isNetworkError: true,
        );

        if (attempt < _maxRetries) {
          await _delayForRetry(attempt);
          continue;
        }

        rethrow;
      }
    }

    throw lastException!;
  }

  /// Make HTTP request with timeout
  Future<http.Response> _makeHttpRequest({
    required String method,
    required Uri uri,
    required Map<String, String> headers,
    String? body,
  }) async {
    late http.Response response;

    try {
      switch (method.toUpperCase()) {
        case 'GET':
          response = await http.get(uri, headers: headers).timeout(_timeout);
          break;
        case 'POST':
          response = await http.post(uri, headers: headers, body: body).timeout(_timeout);
          break;
        case 'PUT':
          response = await http.put(uri, headers: headers, body: body).timeout(_timeout);
          break;
        case 'PATCH':
          response = await http.patch(uri, headers: headers, body: body).timeout(_timeout);
          break;
        case 'DELETE':
          response = await http.delete(uri, headers: headers).timeout(_timeout);
          break;
        default:
          throw ApiException(
            message: 'Unsupported HTTP method: $method',
            statusCode: -1,
          );
      }
    } on SocketException catch (e) {
      throw ApiException(
        message: 'Network connection failed: ${e.message}',
        statusCode: -1,
        isNetworkError: true,
      );
    } on TimeoutException catch (e) {
      throw ApiException(
        message: 'Request timeout: ${e.message}',
        statusCode: -1,
        isNetworkError: true,
      );
    } on HttpException catch (e) {
      throw ApiException(
        message: 'HTTP error: ${e.message}',
        statusCode: -1,
      );
    }

    return response;
  }

  /// Handle HTTP response and parse results
  Future<ApiResponse<T>> _handleResponse<T>(
    http.Response response, {
    T Function(dynamic)? responseParser,
  }) async {
    final statusCode = response.statusCode;

    try {
      final responseData = response.body.isNotEmpty
          ? jsonDecode(response.body) as Map<String, dynamic>
          : <String, dynamic>{};

      if (statusCode >= 200 && statusCode < 300) {
        // Success response
        final data = responseParser != null
            ? responseParser(responseData['data'] ?? responseData)
            : responseData as T;

        return ApiResponse<T>(
          success: true,
          data: data,
          message: responseData['message'] as String?,
          statusCode: statusCode,
        );
      } else {
        // Error response
        final errorData = responseData['error'] as Map<String, dynamic>?;
        throw ApiException(
          message: errorData?['message'] as String? ??
              'HTTP Error $statusCode: ${response.reasonPhrase}',
          statusCode: statusCode,
          errorType: errorData?['type'] as String?,
          details: errorData,
        );
      }
    } on FormatException catch (e) {
      throw ApiException(
        message: 'Invalid JSON response: ${e.message}',
        statusCode: statusCode,
        originalResponse: response.body,
      );
    }
  }

  /// Delay before retry with exponential backoff
  Future<void> _delayForRetry(int attempt) async {
    final delay = Duration(milliseconds: 1000 * (1 << attempt));
    if (kDebugMode) {
      print('API retry attempt $attempt in ${delay.inMilliseconds}ms');
    }
    await Future.delayed(delay);
  }

  /// Upload file with progress callback
  Future<ApiResponse<Map<String, dynamic>>> uploadFile({
    required String endpoint,
    required File file,
    required String fieldName,
    Map<String, String>? fields,
    Map<String, String>? headers,
    String? authToken,
    ProgressCallback? onProgress,
  }) async {
    final uri = Uri.parse('$_baseUrl$endpoint');
    final requestHeaders = <String, String>{
      ..._defaultHeaders,
      ...?headers,
    };

    if (authToken != null) {
      requestHeaders['Authorization'] = 'Bearer $authToken';
    }

    try {
      final request = http.MultipartRequest('POST', uri);
      request.headers.addAll(requestHeaders);

      // Add form fields
      if (fields != null) {
        request.fields.addAll(fields);
      }

      // Add file
      final fileSize = await file.length();
      final stream = file.openRead();
      final multipartFile = http.MultipartFile(
        fieldName,
        stream,
        fileSize,
        filename: file.path.split('/').last,
      );
      request.files.add(multipartFile);

      // Send request with progress tracking
      final streamedResponse = await request.send().timeout(_timeout);
      final response = await http.Response.fromStream(streamedResponse);

      return await _handleResponse<Map<String, dynamic>>(response);
    } catch (e) {
      throw ApiException(
        message: 'File upload failed: ${e.toString()}',
        statusCode: -1,
        isNetworkError: e is SocketException || e is TimeoutException,
      );
    }
  }

  /// Download file with progress callback
  Future<File> downloadFile({
    required String endpoint,
    required String savePath,
    Map<String, String>? headers,
    String? authToken,
    ProgressCallback? onProgress,
  }) async {
    final uri = Uri.parse('$_baseUrl$endpoint');
    final requestHeaders = <String, String>{
      ..._defaultHeaders,
      ...?headers,
    };

    if (authToken != null) {
      requestHeaders['Authorization'] = 'Bearer $authToken';
    }

    try {
      final request = http.Request('GET', uri);
      request.headers.addAll(requestHeaders);

      final streamedResponse = await request.send().timeout(_timeout);

      if (streamedResponse.statusCode != 200) {
        throw ApiException(
          message: 'Download failed with status ${streamedResponse.statusCode}',
          statusCode: streamedResponse.statusCode,
        );
      }

      final contentLength = streamedResponse.contentLength ?? 0;
      final file = File(savePath);
      final sink = file.openWrite();

      int downloadedBytes = 0;

      await for (final chunk in streamedResponse.stream) {
        sink.add(chunk);
        downloadedBytes += chunk.length;

        if (onProgress != null && contentLength > 0) {
          onProgress(downloadedBytes, contentLength);
        }
      }

      await sink.close();
      return file;
    } catch (e) {
      throw ApiException(
        message: 'File download failed: ${e.toString()}',
        statusCode: -1,
        isNetworkError: e is SocketException || e is TimeoutException,
      );
    }
  }

  /// Test API connectivity
  Future<bool> testConnectivity() async {
    try {
      final response = await makeRequest<Map<String, dynamic>>(
        method: 'GET',
        endpoint: '/health',
        responseParser: (data) => data,
      );
      return response.success;
    } catch (e) {
      if (kDebugMode) {
        print('API connectivity test failed: $e');
      }
      return false;
    }
  }
}

/// API response wrapper
class ApiResponse<T> {
  final bool success;
  final T? data;
  final String? message;
  final int statusCode;
  final Map<String, dynamic>? metadata;

  ApiResponse({
    required this.success,
    this.data,
    this.message,
    required this.statusCode,
    this.metadata,
  });
}

/// API exception with detailed error information
class ApiException implements Exception {
  final String message;
  final int statusCode;
  final String? errorType;
  final Map<String, dynamic>? details;
  final String? originalResponse;
  final bool isNetworkError;

  ApiException({
    required this.message,
    required this.statusCode,
    this.errorType,
    this.details,
    this.originalResponse,
    this.isNetworkError = false,
  });

  @override
  String toString() {
    return 'ApiException: $message (Status: $statusCode, Network: $isNetworkError)';
  }
}

/// Progress callback for file operations
typedef ProgressCallback = void Function(int bytesTransferred, int totalBytes);