import '../payment_gateway_interface.dart';
import '../../network/api_client.dart';

/// PayU payment gateway implementation
class PayuGateway implements PaymentGatewayInterface {
  final ApiClient _apiClient;
  late PaymentGatewayConfig _config;

  PayuGateway({required ApiClient apiClient}) : _apiClient = apiClient;

  @override
  PaymentGatewayType get gatewayType => PaymentGatewayType.payu;

  @override
  PaymentGatewayConfig get config => _config;

  @override
  Future<void> initialize() async {
    _config = const PaymentGatewayConfig(
      gatewayId: 'payu',
      name: 'PayU',
      description: 'PayU Payment Gateway',
      logoUrl: 'https://payu.in/assets/images/payu-logo.svg',
      supportedMethods: [
        PaymentMethodType.upi,
        PaymentMethodType.netbanking,
        PaymentMethodType.card,
        PaymentMethodType.wallet,
        PaymentMethodType.emi,
      ],
      isEnabled: true,
      credentials: {
        'merchant_key': 'your_merchant_key',
        'merchant_salt': 'your_merchant_salt',
        'auth_header': 'your_auth_header',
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
        '/payu/create-order',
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
        '/payu/process-payment',
        body: {
          'order_id': request.orderId,
          'amount': request.amount,
          'currency': request.currency,
          'method': _mapMethodType(request.method),
          'customer': request.customer,
          'upi_id': request.upiId,
          'bank_code': request.bankCode,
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
          redirectUrl: data['redirect_url'] as String?,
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
        '/payu/capture-payment',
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
        '/payu/payment-status/$paymentId',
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
        '/payu/verify-signature',
        headers: {'X-PayU-Signature': signature},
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
    try {
      final response = await _apiClient.post<Map<String, dynamic>>(
        '/payu/upi-collect',
        body: {
          'upi_id': request.upiId,
          'amount': request.amount,
          'currency': request.currency,
          'description': request.description,
          'merchant_id': request.merchantId,
          'merchant_name': request.merchantName,
          'metadata': request.metadata,
        },
        fromJson: (json) => json,
      );

      if (response.isSuccess && response.data != null) {
        final data = response.data!;
        return UpiCollectResponse(
          success: true,
          requestId: data['request_id'] as String?,
          deepLink: data['deep_link'] as String?,
          message: 'UPI collect request created',
          data: data,
        );
      } else {
        return UpiCollectResponse(
          success: false,
          message: response.message ?? 'Failed to create UPI collect request',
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
    try {
      final response = await _apiClient.post<bool>(
        '/payu/verify-upi-id',
        body: {'upi_id': upiId},
        fromJson: (json) => json['valid'] as bool? ?? false,
      );

      return response.data ?? false;
    } catch (e) {
      return false;
    }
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
      'primaryColor': '#00A651',
      'secondaryColor': '#008B45',
      'logoUrl': config.logoUrl,
      'supportedMethods': config.supportedMethods.map((e) => e.name).toList(),
      'features': [
        'UPI Payments',
        'NetBanking',
        'Credit/Debit Cards',
        'Wallets',
        'EMI',
        'UPI Collect',
      ],
    };
  }

  @override
  Future<PaymentResponse> handleCallback(
    Map<String, dynamic> callbackData,
  ) async {
    // Handle PayU specific callback
    final paymentId = callbackData['mihpayid'] as String?;
    final orderId = callbackData['txnid'] as String?;
    final status = callbackData['status'] as String?;

    if (paymentId != null && orderId != null) {
      return PaymentResponse(
        success: status == 'success',
        paymentId: paymentId,
        orderId: orderId,
        status: _mapStatus(status),
        message: status == 'success' ? 'Payment successful' : 'Payment failed',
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
    try {
      final response = await _apiClient.post<Map<String, dynamic>>(
        '/payu/cancel-payment',
        body: {'payment_id': paymentId},
        fromJson: (json) => json,
      );

      if (response.isSuccess && response.data != null) {
        return PaymentResponse(
          success: true,
          paymentId: paymentId,
          status: PaymentStatus.cancelled,
          message: 'Payment cancelled successfully',
          data: response.data,
        );
      } else {
        return PaymentResponse(
          success: false,
          status: PaymentStatus.failed,
          message: response.message ?? 'Failed to cancel payment',
        );
      }
    } catch (e) {
      return PaymentResponse(
        success: false,
        status: PaymentStatus.failed,
        message: 'Error cancelling payment: $e',
      );
    }
  }

  @override
  Future<PaymentResponse> refundPayment({
    required String paymentId,
    required int amount,
    String? reason,
  }) async {
    try {
      final response = await _apiClient.post<Map<String, dynamic>>(
        '/payu/refund-payment',
        body: {'payment_id': paymentId, 'amount': amount, 'reason': reason},
        fromJson: (json) => json,
      );

      if (response.isSuccess && response.data != null) {
        return PaymentResponse(
          success: true,
          paymentId: paymentId,
          status: PaymentStatus.refunded,
          message: 'Refund processed successfully',
          data: response.data,
        );
      } else {
        return PaymentResponse(
          success: false,
          status: PaymentStatus.failed,
          message: response.message ?? 'Failed to process refund',
        );
      }
    } catch (e) {
      return PaymentResponse(
        success: false,
        status: PaymentStatus.failed,
        message: 'Error processing refund: $e',
      );
    }
  }

  /// Map PayU status to our PaymentStatus enum
  PaymentStatus _mapStatus(String? status) {
    switch (status?.toLowerCase()) {
      case 'success':
        return PaymentStatus.captured;
      case 'failure':
        return PaymentStatus.failed;
      case 'cancelled':
        return PaymentStatus.cancelled;
      case 'pending':
        return PaymentStatus.pending;
      case 'refunded':
        return PaymentStatus.refunded;
      default:
        return PaymentStatus.pending;
    }
  }

  /// Map our PaymentMethodType to PayU method string
  String _mapMethodType(PaymentMethodType method) {
    switch (method) {
      case PaymentMethodType.upi:
        return 'UPI';
      case PaymentMethodType.netbanking:
        return 'NB';
      case PaymentMethodType.card:
        return 'CC';
      case PaymentMethodType.wallet:
        return 'WALLET';
      case PaymentMethodType.emi:
        return 'EMI';
      case PaymentMethodType.paylater:
        return 'PAYLATER';
    }
  }
}
