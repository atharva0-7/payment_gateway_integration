enum LogLevel { none, basic, detailed, verbose }

class LoggingConfig {
  static LogLevel _currentLevel = LogLevel.detailed;
  static bool _enableRequestLogging = true;
  static bool _enableResponseLogging = true;
  static bool _enableErrorLogging = true;
  static bool _enablePerformanceLogging = true;
  static bool _hideSensitiveData = true;

  /// Get current log level
  static LogLevel get currentLevel => _currentLevel;

  /// Set log level
  static void setLogLevel(LogLevel level) {
    _currentLevel = level;
  }

  /// Enable/disable request logging
  static void setRequestLogging(bool enabled) {
    _enableRequestLogging = enabled;
  }

  /// Enable/disable response logging
  static void setResponseLogging(bool enabled) {
    _enableResponseLogging = enabled;
  }

  /// Enable/disable error logging
  static void setErrorLogging(bool enabled) {
    _enableErrorLogging = enabled;
  }

  /// Enable/disable performance logging
  static void setPerformanceLogging(bool enabled) {
    _enablePerformanceLogging = enabled;
  }

  /// Enable/disable sensitive data hiding
  static void setHideSensitiveData(bool enabled) {
    _hideSensitiveData = enabled;
  }

  /// Check if request logging should be enabled
  static bool get shouldLogRequests =>
      _currentLevel != LogLevel.none && _enableRequestLogging;

  /// Check if response logging should be enabled
  static bool get shouldLogResponses =>
      _currentLevel != LogLevel.none && _enableResponseLogging;

  /// Check if error logging should be enabled
  static bool get shouldLogErrors =>
      _currentLevel != LogLevel.none && _enableErrorLogging;

  /// Check if performance logging should be enabled
  static bool get shouldLogPerformance =>
      _currentLevel != LogLevel.none && _enablePerformanceLogging;

  /// Check if sensitive data should be hidden
  static bool get shouldHideSensitiveData => _hideSensitiveData;

  /// Get log level name
  static String get logLevelName {
    switch (_currentLevel) {
      case LogLevel.none:
        return 'NONE';
      case LogLevel.basic:
        return 'BASIC';
      case LogLevel.detailed:
        return 'DETAILED';
      case LogLevel.verbose:
        return 'VERBOSE';
    }
  }

  /// Configure logging for different environments
  static void configureForEnvironment(String environment) {
    switch (environment.toLowerCase()) {
      case 'development':
        setLogLevel(LogLevel.verbose);
        setRequestLogging(true);
        setResponseLogging(true);
        setErrorLogging(true);
        setPerformanceLogging(true);
        setHideSensitiveData(false);
        break;
      case 'staging':
        setLogLevel(LogLevel.detailed);
        setRequestLogging(true);
        setResponseLogging(true);
        setErrorLogging(true);
        setPerformanceLogging(true);
        setHideSensitiveData(true);
        break;
      case 'production':
        setLogLevel(LogLevel.basic);
        setRequestLogging(false);
        setResponseLogging(false);
        setErrorLogging(true);
        setPerformanceLogging(false);
        setHideSensitiveData(true);
        break;
      default:
        setLogLevel(LogLevel.detailed);
        setRequestLogging(true);
        setResponseLogging(true);
        setErrorLogging(true);
        setPerformanceLogging(true);
        setHideSensitiveData(true);
    }
  }
}
