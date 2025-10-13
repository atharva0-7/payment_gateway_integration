import 'dart:async';
import 'dart:math';
import '../error/error_handler.dart';

class RetryHelper {
  /// Retry a function with exponential backoff
  static Future<T> retry<T>(
    Future<T> Function() operation, {
    int maxRetries = 3,
    Duration initialDelay = const Duration(seconds: 1),
    double backoffMultiplier = 2.0,
    Duration maxDelay = const Duration(seconds: 30),
  }) async {
    int attempt = 0;
    Duration delay = initialDelay;

    while (attempt < maxRetries) {
      try {
        return await operation();
      } catch (e) {
        attempt++;

        // Don't retry if it's not a retryable error
        if (!ErrorHandler.isRetryable(e)) {
          rethrow;
        }

        // Don't retry if we've reached max attempts
        if (attempt >= maxRetries) {
          rethrow;
        }

        // Wait before retrying
        await Future.delayed(delay);

        // Calculate next delay with exponential backoff
        delay = Duration(
          milliseconds: min(
            (delay.inMilliseconds * backoffMultiplier).round(),
            maxDelay.inMilliseconds,
          ),
        );
      }
    }

    throw Exception('Max retries exceeded');
  }

  /// Retry with custom retry condition
  static Future<T> retryWithCondition<T>(
    Future<T> Function() operation,
    bool Function(dynamic error) shouldRetry, {
    int maxRetries = 3,
    Duration initialDelay = const Duration(seconds: 1),
  }) async {
    int attempt = 0;
    Duration delay = initialDelay;

    while (attempt < maxRetries) {
      try {
        return await operation();
      } catch (e) {
        attempt++;

        // Check if we should retry this error
        if (!shouldRetry(e)) {
          rethrow;
        }

        // Don't retry if we've reached max attempts
        if (attempt >= maxRetries) {
          rethrow;
        }

        // Wait before retrying
        await Future.delayed(delay);
        delay = Duration(milliseconds: delay.inMilliseconds * 2);
      }
    }

    throw Exception('Max retries exceeded');
  }
}
