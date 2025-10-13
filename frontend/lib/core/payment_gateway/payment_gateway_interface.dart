/// Payment gateway types
enum PaymentGatewayType { razorpay, phonepe, payu, paytm, stripe }

/// Payment method types supported by gateways
enum PaymentMethodType { upi, netbanking, card, wallet, emi, paylater }

/// Payment status
enum PaymentStatus {
  created,
  authorized,
  captured,
  refunded,
  failed,
  cancelled,
  pending,
}

/// Payment gateway configuration
class PaymentGatewayConfig {
  final String gatewayId;
  final String name;
  final String description;
  final String logoUrl;
  final List<PaymentMethodType> supportedMethods;
  final bool isEnabled;
  final Map<String, dynamic> credentials;

  const PaymentGatewayConfig({
    required this.gatewayId,
    required this.name,
    required this.description,
    required this.logoUrl,
    required this.supportedMethods,
    this.isEnabled = true,
    this.credentials = const {},
  });
}

/// Payment request data
class PaymentRequest {
  final String orderId;
  final int amount;
  final String currency;
  final String description;
  final PaymentMethodType method;
  final Map<String, dynamic>? customer;
  final Map<String, dynamic>? metadata;
  final String? upiId;
  final String? bankCode;
  final Map<String, dynamic>? cardDetails;

  const PaymentRequest({
    required this.orderId,
    required this.amount,
    required this.currency,
    required this.description,
    required this.method,
    this.customer,
    this.metadata,
    this.upiId,
    this.bankCode,
    this.cardDetails,
  });
}

/// Payment response data
class PaymentResponse {
  final bool success;
  final String? paymentId;
  final String? orderId;
  final PaymentStatus status;
  final String? message;
  final Map<String, dynamic>? data;
  final String? redirectUrl;
  final String? deepLink;

  const PaymentResponse({
    required this.success,
    this.paymentId,
    this.orderId,
    required this.status,
    this.message,
    this.data,
    this.redirectUrl,
    this.deepLink,
  });
}

/// UPI Collect request data
class UpiCollectRequest {
  final String upiId;
  final int amount;
  final String currency;
  final String description;
  final String? merchantId;
  final String? merchantName;
  final Map<String, dynamic>? metadata;

  const UpiCollectRequest({
    required this.upiId,
    required this.amount,
    required this.currency,
    required this.description,
    this.merchantId,
    this.merchantName,
    this.metadata,
  });
}

/// UPI Collect response data
class UpiCollectResponse {
  final bool success;
  final String? requestId;
  final String? deepLink;
  final String? message;
  final Map<String, dynamic>? data;

  const UpiCollectResponse({
    required this.success,
    this.requestId,
    this.deepLink,
    this.message,
    this.data,
  });
}

/// Main payment gateway interface
abstract class PaymentGatewayInterface {
  /// Get gateway type
  PaymentGatewayType get gatewayType;

  /// Get gateway configuration
  PaymentGatewayConfig get config;

  /// Initialize the payment gateway
  Future<void> initialize();

  /// Create payment order
  Future<PaymentResponse> createOrder({
    required int amount,
    required String currency,
    required String description,
    Map<String, dynamic>? metadata,
  });

  /// Process payment
  Future<PaymentResponse> processPayment(PaymentRequest request);

  /// Capture payment
  Future<PaymentResponse> capturePayment({
    required String paymentId,
    required int amount,
  });

  /// Get payment status
  Future<PaymentResponse> getPaymentStatus(String paymentId);

  /// Verify payment signature
  Future<bool> verifySignature({
    required String payload,
    required String signature,
  });

  /// Create UPI collect request
  Future<UpiCollectResponse> createUpiCollectRequest(UpiCollectRequest request);

  /// Verify UPI ID
  Future<bool> verifyUpiId(String upiId);

  /// Get supported payment methods
  List<PaymentMethodType> getSupportedMethods();

  /// Check if payment method is supported
  bool isMethodSupported(PaymentMethodType method);

  /// Get payment gateway specific UI components
  Map<String, dynamic> getUISpecifications();

  /// Handle payment callback
  Future<PaymentResponse> handleCallback(Map<String, dynamic> callbackData);

  /// Cancel payment
  Future<PaymentResponse> cancelPayment(String paymentId);

  /// Refund payment
  Future<PaymentResponse> refundPayment({
    required String paymentId,
    required int amount,
    String? reason,
  });
}
