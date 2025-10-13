enum ApiExceptionType {
  noInternet,
  httpError,
  badRequest,
  unauthorized,
  forbidden,
  notFound,
  validationError,
  serverError,
  invalidFormat,
  timeout,
  unknown,
}

class ApiException implements Exception {
  final String message;
  final ApiExceptionType type;
  final int? statusCode;
  final dynamic data;

  const ApiException({
    required this.message,
    required this.type,
    this.statusCode,
    this.data,
  });

  @override
  String toString() {
    return 'ApiException: $message (Type: ${type.name}${statusCode != null ? ', Status: $statusCode' : ''})';
  }

  /// Check if the exception is due to network issues
  bool get isNetworkError {
    return type == ApiExceptionType.noInternet ||
        type == ApiExceptionType.timeout;
  }

  /// Check if the exception is due to client error (4xx)
  bool get isClientError {
    return statusCode != null && statusCode! >= 400 && statusCode! < 500;
  }

  /// Check if the exception is due to server error (5xx)
  bool get isServerError {
    return statusCode != null && statusCode! >= 500;
  }

  /// Get user-friendly error message
  String get userFriendlyMessage {
    switch (type) {
      case ApiExceptionType.noInternet:
        return 'No internet connection. Please check your network and try again.';
      case ApiExceptionType.timeout:
        return 'Request timed out. Please try again.';
      case ApiExceptionType.badRequest:
        return 'Invalid request. Please check your input and try again.';
      case ApiExceptionType.unauthorized:
        return 'You are not authorized to perform this action.';
      case ApiExceptionType.forbidden:
        return 'Access denied. You don\'t have permission to perform this action.';
      case ApiExceptionType.notFound:
        return 'The requested resource was not found.';
      case ApiExceptionType.validationError:
        return 'Please check your input and try again.';
      case ApiExceptionType.serverError:
        return 'Server error occurred. Please try again later.';
      case ApiExceptionType.invalidFormat:
        return 'Invalid response format. Please try again.';
      case ApiExceptionType.httpError:
        return 'Network error occurred. Please try again.';
      case ApiExceptionType.unknown:
        return message.isNotEmpty
            ? message
            : 'An unexpected error occurred. Please try again.';
    }
  }
}
