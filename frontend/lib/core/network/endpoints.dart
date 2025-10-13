class ApiEndpoints {
  // Base URL
  static const String baseUrl = 'http://10.0.2.2:5001/api';

  // Payment endpoints
  static const String createOrder = '/create-order';
  static const String createPayment = '/create-payment';
  static const String capturePayment = '/capture-payment';
  static const String paymentStatus = '/payment-status';
  static const String webhook = '/webhook';
  static const String health = '/health';

  // UPI Collect endpoints (for future implementation)
  static const String verifyUpiId = '/verify-upi-id';
  static const String createCollectRequest = '/create-collect-request';
  static const String collectStatus = '/collect-status';

  // Helper methods
  static String getPaymentStatusUrl(String paymentId) =>
      '$paymentStatus/$paymentId';
  static String getCollectStatusUrl(String requestId) =>
      '$collectStatus/$requestId';
}
