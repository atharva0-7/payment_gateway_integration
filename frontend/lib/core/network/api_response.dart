class ApiResponse<T> {
  final T? data;
  final String? message;
  final bool isSuccess;
  final int statusCode;
  final Map<String, dynamic>? rawData;

  const ApiResponse._({
    this.data,
    this.message,
    required this.isSuccess,
    required this.statusCode,
    this.rawData,
  });

  /// Create success response
  factory ApiResponse.success({
    required T data,
    String? message,
    required int statusCode,
    Map<String, dynamic>? rawData,
  }) {
    return ApiResponse._(
      data: data,
      message: message,
      isSuccess: true,
      statusCode: statusCode,
      rawData: rawData,
    );
  }

  /// Create error response
  factory ApiResponse.error({
    String? message,
    required int statusCode,
    Map<String, dynamic>? rawData,
  }) {
    return ApiResponse._(
      message: message,
      isSuccess: false,
      statusCode: statusCode,
      rawData: rawData,
    );
  }

  /// Check if response is successful
  bool get isError => !isSuccess;

  /// Get data or throw exception if error
  T get requireData {
    if (isSuccess && data != null) {
      return data!;
    }
    throw Exception('No data available: $message');
  }

  /// Get data with fallback
  T getDataOr(T fallback) {
    return isSuccess && data != null ? data! : fallback;
  }

  /// Get message with fallback
  String getMessageOr(String fallback) {
    return message ?? fallback;
  }

  @override
  String toString() {
    return 'ApiResponse{isSuccess: $isSuccess, statusCode: $statusCode, message: $message, data: $data}';
  }
}
