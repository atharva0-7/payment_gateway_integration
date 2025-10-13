import '../../core/payment_gateway/payment_gateway_interface.dart';
import '../../core/payment_gateway/payment_gateway_manager.dart'
    as gateway_manager;
import '../entities/payment_entity.dart';

/// Payment Service for handling payment business logic
class PaymentService {
  final gateway_manager.PaymentGatewayManager _gatewayManager;

  PaymentService(this._gatewayManager);

  /// Process payment with selected gateway
  Future<PaymentResult> processPayment({
    required PaymentGatewayType gatewayType,
    required int amount,
    required String currency,
    required String description,
    required PaymentMethodType method,
    Map<String, dynamic>? customer,
    String? upiId,
    String? bankCode,
    Map<String, dynamic>? metadata,
  }) async {
    try {
      // Get the selected gateway
      final gateway = _gatewayManager.getGateway(gatewayType);

      // Create order
      final orderResponse = await gateway.createOrder(
        amount: amount,
        currency: currency,
        description: description,
        metadata: metadata,
      );

      if (!orderResponse.success || orderResponse.orderId == null) {
        return PaymentResult.failure(
          error: orderResponse.message ?? 'Failed to create order',
        );
      }

      // Process payment
      final paymentRequest = PaymentRequest(
        orderId: orderResponse.orderId!,
        amount: amount,
        currency: currency,
        description: description,
        method: method,
        customer: customer,
        upiId: upiId,
        bankCode: bankCode,
      );

      final paymentResponse = await gateway.processPayment(paymentRequest);

      if (paymentResponse.success) {
        return PaymentResult.success(
          paymentId: paymentResponse.paymentId ?? '',
          orderId: paymentResponse.orderId ?? '',
          amount: amount,
          currency: currency,
          status: paymentResponse.status.name,
          method: method.name,
          message: paymentResponse.message ?? 'Payment successful',
          gateway: gatewayType.name,
        );
      } else {
        return PaymentResult.failure(
          error: paymentResponse.message ?? 'Payment failed',
        );
      }
    } catch (e) {
      return PaymentResult.failure(error: 'Error processing payment: $e');
    }
  }

  /// Create UPI collect request
  Future<UpiCollectResult> createUpiCollectRequest({
    required PaymentGatewayType gatewayType,
    required String upiId,
    required int amount,
    required String currency,
    required String description,
    String? merchantId,
    String? merchantName,
    Map<String, dynamic>? metadata,
  }) async {
    try {
      final gateway = _gatewayManager.getGateway(gatewayType);

      final request = UpiCollectRequest(
        upiId: upiId,
        amount: amount,
        currency: currency,
        description: description,
        merchantId: merchantId,
        merchantName: merchantName,
        metadata: metadata,
      );

      final response = await gateway.createUpiCollectRequest(request);

      if (response.success) {
        return UpiCollectResult.success(
          requestId: response.requestId ?? '',
          deepLink: response.deepLink,
          message: response.message ?? 'UPI collect request created',
        );
      } else {
        return UpiCollectResult.failure(
          error: response.message ?? 'Failed to create UPI collect request',
        );
      }
    } catch (e) {
      return UpiCollectResult.failure(
        error: 'Error creating UPI collect request: $e',
      );
    }
  }

  /// Verify UPI ID
  Future<bool> verifyUpiId({
    required PaymentGatewayType gatewayType,
    required String upiId,
  }) async {
    try {
      final gateway = _gatewayManager.getGateway(gatewayType);
      return await gateway.verifyUpiId(upiId);
    } catch (e) {
      return false;
    }
  }

  /// Get payment status
  Future<PaymentResult> getPaymentStatus({
    required PaymentGatewayType gatewayType,
    required String paymentId,
  }) async {
    try {
      final gateway = _gatewayManager.getGateway(gatewayType);
      final response = await gateway.getPaymentStatus(paymentId);

      if (response.success) {
        return PaymentResult.success(
          paymentId: response.paymentId ?? '',
          orderId: response.orderId ?? '',
          amount: 0, // Amount not available in status response
          currency: 'INR',
          status: response.status.name,
          method: 'unknown',
          message: response.message ?? 'Payment status retrieved',
          gateway: gatewayType.name,
        );
      } else {
        return PaymentResult.failure(
          error: response.message ?? 'Failed to get payment status',
        );
      }
    } catch (e) {
      return PaymentResult.failure(error: 'Error getting payment status: $e');
    }
  }

  /// Handle payment callback
  Future<PaymentResult> handleCallback({
    required PaymentGatewayType gatewayType,
    required Map<String, dynamic> callbackData,
  }) async {
    try {
      final gateway = _gatewayManager.getGateway(gatewayType);
      final response = await gateway.handleCallback(callbackData);

      if (response.success) {
        return PaymentResult.success(
          paymentId: response.paymentId ?? '',
          orderId: response.orderId ?? '',
          amount: 0, // Amount not available in callback
          currency: 'INR',
          status: response.status.name,
          method: 'unknown',
          message: response.message ?? 'Payment callback handled',
          gateway: gatewayType.name,
        );
      } else {
        return PaymentResult.failure(
          error: response.message ?? 'Payment callback failed',
        );
      }
    } catch (e) {
      return PaymentResult.failure(error: 'Error handling callback: $e');
    }
  }
}

/// Payment Result class
class PaymentResult {
  final bool success;
  final String? paymentId;
  final String? orderId;
  final int amount;
  final String currency;
  final String status;
  final String method;
  final String message;
  final String? gateway;
  final String? error;

  PaymentResult._({
    required this.success,
    this.paymentId,
    this.orderId,
    this.amount = 0,
    this.currency = 'INR',
    this.status = 'pending',
    this.method = 'unknown',
    this.message = '',
    this.gateway,
    this.error,
  });

  factory PaymentResult.success({
    required String paymentId,
    required String orderId,
    required int amount,
    required String currency,
    required String status,
    required String method,
    required String message,
    String? gateway,
  }) {
    return PaymentResult._(
      success: true,
      paymentId: paymentId,
      orderId: orderId,
      amount: amount,
      currency: currency,
      status: status,
      method: method,
      message: message,
      gateway: gateway,
    );
  }

  factory PaymentResult.failure({required String error}) {
    return PaymentResult._(success: false, error: error);
  }

  /// Convert to PaymentEntity
  PaymentEntity toPaymentEntity() {
    return PaymentEntity(
      id: paymentId ?? '',
      orderId: orderId ?? '',
      amount: amount,
      currency: currency,
      status: status,
      method: method,
      createdAt: DateTime.now(),
      capturedAt: status == 'captured' ? DateTime.now() : null,
      metadata: {'message': message, 'gateway': gateway, 'success': success},
    );
  }
}

/// UPI Collect Result class
class UpiCollectResult {
  final bool success;
  final String? requestId;
  final String? deepLink;
  final String message;
  final String? error;

  UpiCollectResult._({
    required this.success,
    this.requestId,
    this.deepLink,
    required this.message,
    this.error,
  });

  factory UpiCollectResult.success({
    required String requestId,
    String? deepLink,
    required String message,
  }) {
    return UpiCollectResult._(
      success: true,
      requestId: requestId,
      deepLink: deepLink,
      message: message,
    );
  }

  factory UpiCollectResult.failure({required String error}) {
    return UpiCollectResult._(success: false, message: error, error: error);
  }
}
