import '../network/api_exception.dart';

class ErrorHandler {
  /// Handle API exceptions and return user-friendly messages
  static String handleApiException(ApiException exception) {
    return exception.userFriendlyMessage;
  }

  /// Handle generic exceptions
  static String handleGenericException(dynamic exception) {
    if (exception is ApiException) {
      return handleApiException(exception);
    }

    return 'An unexpected error occurred. Please try again.';
  }

  /// Check if error is retryable
  static bool isRetryable(dynamic exception) {
    if (exception is ApiException) {
      return exception.isNetworkError || exception.isServerError;
    }
    return false;
  }

  /// Get retry delay based on exception type
  static Duration getRetryDelay(dynamic exception) {
    if (exception is ApiException) {
      switch (exception.type) {
        case ApiExceptionType.noInternet:
          return const Duration(seconds: 2);
        case ApiExceptionType.timeout:
          return const Duration(seconds: 5);
        case ApiExceptionType.serverError:
          return const Duration(seconds: 10);
        default:
          return const Duration(seconds: 1);
      }
    }
    return const Duration(seconds: 1);
  }
}
