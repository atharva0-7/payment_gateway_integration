import '../payment_gateway_interface.dart';
import '../../network/api_client.dart';
import '../../network/endpoints.dart';

/// Razorpay payment gateway implementation
class RazorpayGateway implements PaymentGatewayInterface {
  final ApiClient _apiClient;
  late PaymentGatewayConfig _config;

  RazorpayGateway({required ApiClient apiClient}) : _apiClient = apiClient;

  @override
  PaymentGatewayType get gatewayType => PaymentGatewayType.razorpay;

  @override
  PaymentGatewayConfig get config => _config;

  @override
  Future<void> initialize() async {
    _config = const PaymentGatewayConfig(
      gatewayId: 'razorpay',
      name: 'Razorpay',
      description: 'Razorpay Payment Gateway',
      logoUrl: 'https://razorpay.com/assets/razorpay-logo.svg',
      supportedMethods: [
        PaymentMethodType.upi,
        PaymentMethodType.netbanking,
        PaymentMethodType.card,
        PaymentMethodType.wallet,
        PaymentMethodType.emi,
        PaymentMethodType.paylater,
      ],
      isEnabled: true,
      credentials: {
        'key_id': 'rzp_test_RKwdA9DaWfsEjQ',
        'key_secret': 'your_secret_key',
      },
    );
  }

  @override
  Future<PaymentResponse> createOrder({
    required int amount,
    required String currency,
    required String description,
    Map<String, dynamic>? metadata,
  }) async {
    try {
      final response = await _apiClient.post<Map<String, dynamic>>(
        ApiEndpoints.createOrder,
        body: {
          'amount': amount,
          'currency': currency,
          'description': description,
          'metadata': metadata,
        },
        fromJson: (json) => json,
      );

      if (response.isSuccess && response.data != null) {
        final data = response.data!;
        return PaymentResponse(
          success: true,
          orderId: data['order_id'] as String?,
          status: _mapStatus(data['status'] as String?),
          message: 'Order created successfully',
          data: data,
        );
      } else {
        return PaymentResponse(
          success: false,
          status: PaymentStatus.failed,
          message: response.message ?? 'Failed to create order',
        );
      }
    } catch (e) {
      return PaymentResponse(
        success: false,
        status: PaymentStatus.failed,
        message: 'Error creating order: $e',
      );
    }
  }

  @override
  Future<PaymentResponse> processPayment(PaymentRequest request) async {
    try {
      final response = await _apiClient.post<Map<String, dynamic>>(
        ApiEndpoints.createPayment,
        body: {
          'order_id': request.orderId,
          'amount': request.amount,
          'currency': request.currency,
          'method': _mapMethodType(request.method),
          'customer_name': request.customer?['name'],
          'customer_email': request.customer?['email'],
          'customer_phone': request.customer?['phone'],
          if (request.upiId != null) 'upi_id': request.upiId,
          if (request.bankCode != null) 'bank_code': request.bankCode,
          if (request.cardDetails != null) ...request.cardDetails!,
        },
        fromJson: (json) => json,
      );

      if (response.isSuccess && response.data != null) {
        final data = response.data!;
        return PaymentResponse(
          success: true,
          paymentId: data['payment_id'] as String?,
          orderId: data['order_id'] as String?,
          status: _mapStatus(data['status'] as String?),
          message: 'Payment processed successfully',
          data: data,
        );
      } else {
        return PaymentResponse(
          success: false,
          status: PaymentStatus.failed,
          message: response.message ?? 'Failed to process payment',
        );
      }
    } catch (e) {
      return PaymentResponse(
        success: false,
        status: PaymentStatus.failed,
        message: 'Error processing payment: $e',
      );
    }
  }

  @override
  Future<PaymentResponse> capturePayment({
    required String paymentId,
    required int amount,
  }) async {
    try {
      final response = await _apiClient.post<Map<String, dynamic>>(
        ApiEndpoints.capturePayment,
        body: {'payment_id': paymentId, 'amount': amount},
        fromJson: (json) => json,
      );

      if (response.isSuccess && response.data != null) {
        final data = response.data!;
        return PaymentResponse(
          success: true,
          paymentId: data['payment_id'] as String?,
          orderId: data['order_id'] as String?,
          status: _mapStatus(data['status'] as String?),
          message: 'Payment captured successfully',
          data: data,
        );
      } else {
        return PaymentResponse(
          success: false,
          status: PaymentStatus.failed,
          message: response.message ?? 'Failed to capture payment',
        );
      }
    } catch (e) {
      return PaymentResponse(
        success: false,
        status: PaymentStatus.failed,
        message: 'Error capturing payment: $e',
      );
    }
  }

  @override
  Future<PaymentResponse> getPaymentStatus(String paymentId) async {
    try {
      final response = await _apiClient.get<Map<String, dynamic>>(
        ApiEndpoints.getPaymentStatusUrl(paymentId),
        fromJson: (json) => json,
      );

      if (response.isSuccess && response.data != null) {
        final data = response.data!;
        return PaymentResponse(
          success: true,
          paymentId: data['payment_id'] as String?,
          orderId: data['order_id'] as String?,
          status: _mapStatus(data['status'] as String?),
          message: 'Payment status retrieved successfully',
          data: data,
        );
      } else {
        return PaymentResponse(
          success: false,
          status: PaymentStatus.failed,
          message: response.message ?? 'Failed to get payment status',
        );
      }
    } catch (e) {
      return PaymentResponse(
        success: false,
        status: PaymentStatus.failed,
        message: 'Error getting payment status: $e',
      );
    }
  }

  @override
  Future<bool> verifySignature({
    required String payload,
    required String signature,
  }) async {
    try {
      final response = await _apiClient.post<bool>(
        ApiEndpoints.webhook,
        headers: {'X-Razorpay-Signature': signature},
        body: {'payload': payload},
        fromJson: (json) => json['verified'] as bool? ?? false,
      );

      return response.data ?? false;
    } catch (e) {
      return false;
    }
  }

  @override
  Future<UpiCollectResponse> createUpiCollectRequest(
    UpiCollectRequest request,
  ) async {
    // Razorpay doesn't have direct UPI collect, but we can create a payment order
    try {
      final orderResponse = await createOrder(
        amount: request.amount,
        currency: request.currency,
        description: request.description,
        metadata: request.metadata,
      );

      if (orderResponse.success) {
        return UpiCollectResponse(
          success: true,
          requestId: orderResponse.orderId,
          message: 'UPI collect request created',
          data: orderResponse.data,
        );
      } else {
        return UpiCollectResponse(
          success: false,
          message: orderResponse.message,
        );
      }
    } catch (e) {
      return UpiCollectResponse(
        success: false,
        message: 'Error creating UPI collect request: $e',
      );
    }
  }

  @override
  Future<bool> verifyUpiId(String upiId) async {
    // Razorpay doesn't have direct UPI ID verification
    // This would need to be implemented based on Razorpay's API
    return true; // Placeholder
  }

  @override
  List<PaymentMethodType> getSupportedMethods() {
    return config.supportedMethods;
  }

  @override
  bool isMethodSupported(PaymentMethodType method) {
    return config.supportedMethods.contains(method);
  }

  @override
  Map<String, dynamic> getUISpecifications() {
    return {
      'primaryColor': '#0F62FE',
      'secondaryColor': '#0043CE',
      'logoUrl': config.logoUrl,
      'supportedMethods': config.supportedMethods.map((e) => e.name).toList(),
      'features': [
        'UPI Payments',
        'NetBanking',
        'Credit/Debit Cards',
        'Wallets',
        'EMI',
        'Pay Later',
      ],
    };
  }

  @override
  Future<PaymentResponse> handleCallback(
    Map<String, dynamic> callbackData,
  ) async {
    // Handle Razorpay specific callback
    final paymentId = callbackData['razorpay_payment_id'] as String?;
    final orderId = callbackData['razorpay_order_id'] as String?;
    // final signature = callbackData['razorpay_signature'] as String?; // For future signature verification

    if (paymentId != null && orderId != null) {
      return PaymentResponse(
        success: true,
        paymentId: paymentId,
        orderId: orderId,
        status: PaymentStatus.captured,
        message: 'Payment successful',
        data: callbackData,
      );
    } else {
      return PaymentResponse(
        success: false,
        status: PaymentStatus.failed,
        message: 'Invalid callback data',
      );
    }
  }

  @override
  Future<PaymentResponse> cancelPayment(String paymentId) async {
    // Razorpay doesn't have direct cancel API for payments
    return PaymentResponse(
      success: false,
      status: PaymentStatus.cancelled,
      message: 'Payment cancellation not supported',
    );
  }

  @override
  Future<PaymentResponse> refundPayment({
    required String paymentId,
    required int amount,
    String? reason,
  }) async {
    // This would need to be implemented based on Razorpay's refund API
    return PaymentResponse(
      success: false,
      status: PaymentStatus.refunded,
      message: 'Refund functionality not implemented',
    );
  }

  /// Map Razorpay status to our PaymentStatus enum
  PaymentStatus _mapStatus(String? status) {
    switch (status?.toLowerCase()) {
      case 'created':
        return PaymentStatus.created;
      case 'authorized':
        return PaymentStatus.authorized;
      case 'captured':
        return PaymentStatus.captured;
      case 'refunded':
        return PaymentStatus.refunded;
      case 'failed':
        return PaymentStatus.failed;
      case 'cancelled':
        return PaymentStatus.cancelled;
      case 'pending':
        return PaymentStatus.pending;
      default:
        return PaymentStatus.pending;
    }
  }

  /// Map our PaymentMethodType to Razorpay method string
  String _mapMethodType(PaymentMethodType method) {
    switch (method) {
      case PaymentMethodType.upi:
        return 'upi';
      case PaymentMethodType.netbanking:
        return 'netbanking';
      case PaymentMethodType.card:
        return 'card';
      case PaymentMethodType.wallet:
        return 'wallet';
      case PaymentMethodType.emi:
        return 'emi';
      case PaymentMethodType.paylater:
        return 'paylater';
    }
  }
}
