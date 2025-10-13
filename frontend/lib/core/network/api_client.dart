import 'dart:convert';
import 'dart:io';
import 'package:http/http.dart' as http;
import 'api_exception.dart';
import 'api_response.dart';
import 'logging_config.dart';

class ApiClient {
  final http.Client _client;
  final String _baseUrl;
  final Map<String, String> _defaultHeaders;
  final bool _enableLogging;

  ApiClient({
    required http.Client client,
    required String baseUrl,
    Map<String, String>? defaultHeaders,
    bool enableLogging = true,
  }) : _client = client,
       _baseUrl = baseUrl,
       _enableLogging = enableLogging,
       _defaultHeaders = {
         'Content-Type': 'application/json',
         'Accept': 'application/json',
         ...?defaultHeaders,
       };

  /// Generic GET request
  Future<ApiResponse<T>> get<T>(
    String endpoint, {
    Map<String, String>? headers,
    Map<String, dynamic>? queryParameters,
    required T Function(Map<String, dynamic>) fromJson,
  }) async {
    return _makeRequest<T>(
      () => _client.get(
        _buildUri(endpoint, queryParameters),
        headers: _mergeHeaders(headers),
      ),
      fromJson: fromJson,
      method: 'GET',
      endpoint: endpoint,
      headers: headers,
      queryParameters: queryParameters,
    );
  }

  /// Generic POST request
  Future<ApiResponse<T>> post<T>(
    String endpoint, {
    Map<String, String>? headers,
    Map<String, dynamic>? body,
    required T Function(Map<String, dynamic>) fromJson,
  }) async {
    return _makeRequest<T>(
      () => _client.post(
        _buildUri(endpoint),
        headers: _mergeHeaders(headers),
        body: body != null ? jsonEncode(body) : null,
      ),
      fromJson: fromJson,
      method: 'POST',
      endpoint: endpoint,
      headers: headers,
      body: body,
    );
  }

  /// Generic PUT request
  Future<ApiResponse<T>> put<T>(
    String endpoint, {
    Map<String, String>? headers,
    Map<String, dynamic>? body,
    required T Function(Map<String, dynamic>) fromJson,
  }) async {
    return _makeRequest<T>(
      () => _client.put(
        _buildUri(endpoint),
        headers: _mergeHeaders(headers),
        body: body != null ? jsonEncode(body) : null,
      ),
      fromJson: fromJson,
      method: 'PUT',
      endpoint: endpoint,
      headers: headers,
      body: body,
    );
  }

  /// Generic DELETE request
  Future<ApiResponse<T>> delete<T>(
    String endpoint, {
    Map<String, String>? headers,
    required T Function(Map<String, dynamic>) fromJson,
  }) async {
    return _makeRequest<T>(
      () =>
          _client.delete(_buildUri(endpoint), headers: _mergeHeaders(headers)),
      fromJson: fromJson,
      method: 'DELETE',
      endpoint: endpoint,
      headers: headers,
    );
  }

  /// Generic PATCH request
  Future<ApiResponse<T>> patch<T>(
    String endpoint, {
    Map<String, String>? headers,
    Map<String, dynamic>? body,
    required T Function(Map<String, dynamic>) fromJson,
  }) async {
    return _makeRequest<T>(
      () => _client.patch(
        _buildUri(endpoint),
        headers: _mergeHeaders(headers),
        body: body != null ? jsonEncode(body) : null,
      ),
      fromJson: fromJson,
      method: 'PATCH',
      endpoint: endpoint,
      headers: headers,
      body: body,
    );
  }

  /// Make HTTP request with proper error handling
  Future<ApiResponse<T>> _makeRequest<T>(
    Future<http.Response> Function() request, {
    required T Function(Map<String, dynamic>) fromJson,
    required String method,
    required String endpoint,
    Map<String, String>? headers,
    Map<String, dynamic>? body,
    Map<String, dynamic>? queryParameters,
  }) async {
    final startTime = DateTime.now();
    final requestId = _generateRequestId();

    try {
      // Log request details
      if (_enableLogging && LoggingConfig.shouldLogRequests) {
        _logRequest(
          requestId: requestId,
          method: method,
          endpoint: endpoint,
          headers: headers,
          body: body,
          queryParameters: queryParameters,
        );
      }

      final response = await request();
      final duration = DateTime.now().difference(startTime);

      // Log response details
      if (_enableLogging && LoggingConfig.shouldLogResponses) {
        _logResponse(
          requestId: requestId,
          response: response,
          duration: duration,
        );
      }

      return _handleResponse<T>(response, fromJson);
    } on SocketException {
      if (_enableLogging && LoggingConfig.shouldLogErrors) {
        _logError(requestId, 'SocketException', 'No internet connection');
      }
      throw const ApiException(
        message: 'No internet connection',
        type: ApiExceptionType.noInternet,
      );
    } on HttpException catch (e) {
      if (_enableLogging && LoggingConfig.shouldLogErrors) {
        _logError(requestId, 'HttpException', 'HTTP error: ${e.message}');
      }
      throw ApiException(
        message: 'HTTP error: ${e.message}',
        type: ApiExceptionType.httpError,
      );
    } on FormatException {
      if (_enableLogging && LoggingConfig.shouldLogErrors) {
        _logError(requestId, 'FormatException', 'Invalid response format');
      }
      throw const ApiException(
        message: 'Invalid response format',
        type: ApiExceptionType.invalidFormat,
      );
    } catch (e) {
      if (_enableLogging && LoggingConfig.shouldLogErrors) {
        _logError(requestId, 'UnknownException', 'Unexpected error: $e');
      }
      throw ApiException(
        message: 'Unexpected error: $e',
        type: ApiExceptionType.unknown,
      );
    }
  }

  /// Handle HTTP response and convert to ApiResponse
  ApiResponse<T> _handleResponse<T>(
    http.Response response,
    T Function(Map<String, dynamic>) fromJson,
  ) {
    final statusCode = response.statusCode;

    try {
      final Map<String, dynamic> data = jsonDecode(response.body);

      if (statusCode >= 200 && statusCode < 300) {
        return ApiResponse<T>.success(
          data: fromJson(data),
          message: data['message'] as String?,
          statusCode: statusCode,
        );
      } else {
        throw ApiException(
          message: data['message'] as String? ?? 'Request failed',
          type: _getExceptionType(statusCode),
          statusCode: statusCode,
        );
      }
    } on FormatException {
      throw const ApiException(
        message: 'Invalid JSON response',
        type: ApiExceptionType.invalidFormat,
      );
    }
  }

  /// Get exception type based on status code
  ApiExceptionType _getExceptionType(int statusCode) {
    switch (statusCode) {
      case 400:
        return ApiExceptionType.badRequest;
      case 401:
        return ApiExceptionType.unauthorized;
      case 403:
        return ApiExceptionType.forbidden;
      case 404:
        return ApiExceptionType.notFound;
      case 422:
        return ApiExceptionType.validationError;
      case 500:
        return ApiExceptionType.serverError;
      default:
        return ApiExceptionType.httpError;
    }
  }

  /// Build URI with query parameters
  Uri _buildUri(String endpoint, [Map<String, dynamic>? queryParameters]) {
    final uri = Uri.parse('$_baseUrl$endpoint');

    if (queryParameters != null && queryParameters.isNotEmpty) {
      return uri.replace(
        queryParameters: queryParameters.map(
          (key, value) => MapEntry(key, value.toString()),
        ),
      );
    }

    return uri;
  }

  /// Merge headers with default headers
  Map<String, String> _mergeHeaders(Map<String, String>? headers) {
    return {..._defaultHeaders, ...?headers};
  }

  /// Close the HTTP client
  void close() {
    _client.close();
  }

  /// Generate unique request ID for logging
  String _generateRequestId() {
    return DateTime.now().millisecondsSinceEpoch.toString();
  }

  /// Log request details
  void _logRequest({
    required String requestId,
    required String method,
    required String endpoint,
    Map<String, String>? headers,
    Map<String, dynamic>? body,
    Map<String, dynamic>? queryParameters,
  }) {
    print('🌐 [REQUEST $requestId] $method ${_baseUrl}$endpoint');

    if (queryParameters != null && queryParameters.isNotEmpty) {
      print('📋 Query Parameters: $queryParameters');
    }

    if (headers != null && headers.isNotEmpty) {
      print('📤 Headers:');
      headers.forEach((key, value) {
        // Hide sensitive headers if configured
        if (LoggingConfig.shouldHideSensitiveData &&
            (key.toLowerCase().contains('authorization') ||
                key.toLowerCase().contains('token') ||
                key.toLowerCase().contains('key'))) {
          print('   $key: ${value.substring(0, 10)}...');
        } else {
          print('   $key: $value');
        }
      });
    }

    if (body != null) {
      print('📦 Request Body:');
      try {
        final prettyJson = const JsonEncoder.withIndent('  ').convert(body);
        print(prettyJson);
      } catch (e) {
        print('   $body');
      }
    }

    print('⏰ Request Time: ${DateTime.now().toIso8601String()}');
    print('─' * 80);
  }

  /// Log response details
  void _logResponse({
    required String requestId,
    required http.Response response,
    required Duration duration,
  }) {
    final statusCode = response.statusCode;
    final statusEmoji = _getStatusEmoji(statusCode);

    print('🌐 [RESPONSE $requestId] $statusEmoji $statusCode');

    if (LoggingConfig.shouldLogPerformance) {
      print('⏱️  Duration: ${duration.inMilliseconds}ms');
      print('📏 Response Size: ${response.body.length} bytes');
    }

    // Log response headers
    if (response.headers.isNotEmpty) {
      print('📥 Response Headers:');
      response.headers.forEach((key, value) {
        print('   $key: $value');
      });
    }

    // Log response body
    print('📦 Response Body:');
    try {
      final responseData = jsonDecode(response.body);
      final prettyJson = const JsonEncoder.withIndent(
        '  ',
      ).convert(responseData);
      print(prettyJson);
    } catch (e) {
      // If not JSON, print as text (truncated if too long)
      final body = response.body;
      if (body.length > 1000) {
        print('${body.substring(0, 1000)}... (truncated)');
      } else {
        print(body);
      }
    }

    print('⏰ Response Time: ${DateTime.now().toIso8601String()}');
    print('─' * 80);
  }

  /// Log error details
  void _logError(String requestId, String errorType, String message) {
    print('❌ [ERROR $requestId] $errorType');
    print('💬 Message: $message');
    print('⏰ Error Time: ${DateTime.now().toIso8601String()}');
    print('─' * 80);
  }

  /// Get emoji for HTTP status code
  String _getStatusEmoji(int statusCode) {
    if (statusCode >= 200 && statusCode < 300) {
      return '✅';
    } else if (statusCode >= 300 && statusCode < 400) {
      return '🔄';
    } else if (statusCode >= 400 && statusCode < 500) {
      return '⚠️';
    } else if (statusCode >= 500) {
      return '❌';
    } else {
      return '❓';
    }
  }
}
