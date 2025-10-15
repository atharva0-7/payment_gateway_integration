import '../payment_gateway_interface.dart';
import '../../network/api_client.dart';

/// PhonePe payment gateway implementation
class PhonepeGateway implements PaymentGatewayInterface {
  final ApiClient _apiClient;
  late PaymentGatewayConfig _config;

  PhonepeGateway({required ApiClient apiClient}) : _apiClient = apiClient;

  @override
  Future<void> initialize() async {
    // Initialize with default config
    _config = PaymentGatewayConfig(
      gatewayId: 'phonepe',
      gatewayType: PaymentGatewayType.phonepe,
      name: 'PhonePe',
      description: 'PhonePe Payment Gateway',
      logoUrl: 'https://phonepe.com/logo.png',
      primaryColor: '#5F259F',
      supportedMethods: [
        PaymentMethodType.upi,
        PaymentMethodType.netbanking,
        PaymentMethodType.wallet,
      ],
    );
  }

  @override
  PaymentGatewayConfig get config => _config;

  @override
  Future<PaymentResponse> createOrder({
    required int amount,
    required String currency,
    required String description,
    Map<String, dynamic>? metadata,
  }) async {
    try {
      final response = await _apiClient.post<Map<String, dynamic>>(
        '/phonepe/create-order',
        body: {
          'amount': amount,
          'currency': currency,
          'description': description,
          'metadata': metadata ?? {},
        },
        fromJson: (json) => json,
      );

      if (response.isSuccess) {
        return PaymentResponse(
          success: true,
          orderId: response.data!['order_id'],
          status: PaymentStatus.created,
          data: response.data,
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
      // PhonePe specific payment processing
      final response = await _apiClient.post<Map<String, dynamic>>(
        '/phonepe/process-payment',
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

      if (response.isSuccess) {
        return PaymentResponse(
          success: true,
          paymentId: response.data!['payment_id'],
          status: _mapPaymentStatus(response.data!['status']),
          data: response.data,
        );
      } else {
        return PaymentResponse(
          status: PaymentStatus.failed,
          success: false,
          message: response.message ?? 'Payment failed',
        );
      }
    } catch (e) {
      return PaymentResponse(
        status: PaymentStatus.failed,
        success: false,
        message: 'Error processing payment: $e',
      );
    }
  }

  Future<PaymentResponse> verifyPayment(String paymentId) async {
    try {
      final response = await _apiClient.get<Map<String, dynamic>>(
        '/phonepe/verify-payment/$paymentId',
        fromJson: (json) => json,
      );

      if (response.isSuccess) {
        return PaymentResponse(
          success: true,
          paymentId: paymentId,
          status: _mapPaymentStatus(response.data!['status']),
          data: response.data,
        );
      } else {
        return PaymentResponse(
          status: PaymentStatus.failed,
          success: false,
          message: response.message ?? 'Payment verification failed',
        );
      }
    } catch (e) {
      return PaymentResponse(
        status: PaymentStatus.failed,
        success: false,
        message: 'Error verifying payment: $e',
      );
    }
  }

  @override
  Future<bool> verifySignature({
    required String payload,
    required String signature,
  }) async {
    try {
      final response = await _apiClient.post<Map<String, dynamic>>(
        '/phonepe/verify-signature',
        body: {'payload': payload, 'signature': signature},
        fromJson: (json) => json,
      );

      return response.isSuccess && (response.data?['verified'] == true);
    } catch (e) {
      return false;
    }
  }

  @override
  Future<bool> verifyUpiId(String upiId) async {
    // PhonePe doesn't have direct UPI ID verification
    // This would need to be implemented based on PhonePe's API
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
      'name': 'PhonePe',
      'description': 'PhonePe Payment Gateway',
      'logo_url': 'https://phonepe.com/logo.png',
      'primary_color': '#5F259F',
      'supported_methods': config.supportedMethods.map((e) => e.name).toList(),
      'features': ['upi', 'netbanking', 'wallet'],
    };
  }

  @override
  Future<PaymentResponse> handleCallback(
    Map<String, dynamic> callbackData,
  ) async {
    try {
      final paymentId = callbackData['payment_id'] as String?;
      if (paymentId == null) {
        return PaymentResponse(
          status: PaymentStatus.failed,
          success: false,
          message: 'Payment ID not found in callback',
        );
      }

      return await verifyPayment(paymentId);
    } catch (e) {
      return PaymentResponse(
        status: PaymentStatus.failed,
        success: false,
        message: 'Error handling callback: $e',
      );
    }
  }

  @override
  Future<PaymentResponse> cancelPayment(String paymentId) async {
    try {
      final response = await _apiClient.post<Map<String, dynamic>>(
        '/phonepe/cancel-payment',
        body: {'payment_id': paymentId},
        fromJson: (json) => json,
      );

      if (response.isSuccess) {
        return PaymentResponse(
          success: true,
          paymentId: paymentId,
          status: PaymentStatus.cancelled,
          data: response.data,
        );
      } else {
        return PaymentResponse(
          status: PaymentStatus.failed,
          success: false,
          message: response.message ?? 'Failed to cancel payment',
        );
      }
    } catch (e) {
      return PaymentResponse(
        status: PaymentStatus.failed,
        success: false,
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
        '/phonepe/refund-payment',
        body: {
          'payment_id': paymentId,
          'amount': amount,
          'reason': reason ?? 'Refund requested',
        },
        fromJson: (json) => json,
      );

      if (response.isSuccess) {
        return PaymentResponse(
          success: true,
          paymentId: paymentId,
          status: PaymentStatus.refunded,
          data: response.data,
        );
      } else {
        return PaymentResponse(
          status: PaymentStatus.failed,
          success: false,
          message: response.message ?? 'Failed to refund payment',
        );
      }
    } catch (e) {
      return PaymentResponse(
        status: PaymentStatus.failed,
        success: false,
        message: 'Error refunding payment: $e',
      );
    }
  }

  /// Map our PaymentMethodType to PhonePe method string
  String _mapMethodType(PaymentMethodType method) {
    switch (method) {
      case PaymentMethodType.upi:
        return 'UPI';
      case PaymentMethodType.netbanking:
        return 'NET_BANKING';
      case PaymentMethodType.card:
        return 'CARD';
      case PaymentMethodType.wallet:
        return 'WALLET';
      case PaymentMethodType.emi:
        return 'EMI';
      case PaymentMethodType.paylater:
        return 'PAYLATER';
    }
  }

  /// Map PhonePe status to our PaymentStatus
  PaymentStatus _mapPaymentStatus(String status) {
    switch (status.toUpperCase()) {
      case 'SUCCESS':
      case 'COMPLETED':
        return PaymentStatus.success;
      case 'PENDING':
        return PaymentStatus.pending;
      case 'FAILED':
      case 'ERROR':
        return PaymentStatus.failed;
      case 'CANCELLED':
        return PaymentStatus.cancelled;
      case 'REFUNDED':
        return PaymentStatus.refunded;
      default:
        return PaymentStatus.pending;
    }
  }

  @override
  PaymentGatewayType get gatewayType => PaymentGatewayType.phonepe;

  @override
  Future<PaymentResponse> capturePayment({
    required String paymentId,
    required int amount,
    String? currency,
  }) async {
    try {
      final response = await _apiClient.post<Map<String, dynamic>>(
        '/phonepe/capture-payment',
        body: {
          'payment_id': paymentId,
          'amount': amount,
          'currency': currency ?? 'INR',
        },
        fromJson: (json) => json,
      );

      if (response.isSuccess && response.data != null) {
        return PaymentResponse.fromJson(response.data!);
      } else {
        return PaymentResponse(
          status: PaymentStatus.failed,
          success: false,
          message: response.message ?? 'Payment capture failed',
        );
      }
    } catch (e) {
      return PaymentResponse(
        status: PaymentStatus.failed,
        success: false,
        message: 'Error capturing payment: $e',
      );
    }
  }

  @override
  Future<PaymentResponse> getPaymentStatus(String paymentId) async {
    try {
      final response = await _apiClient.get<Map<String, dynamic>>(
        '/phonepe/payment-status/$paymentId',
        fromJson: (json) => json,
      );

      if (response.isSuccess && response.data != null) {
        return PaymentResponse.fromJson(response.data!);
      } else {
        return PaymentResponse(
          status: PaymentStatus.failed,
          success: false,
          message: response.message ?? 'Failed to get payment status',
        );
      }
    } catch (e) {
      return PaymentResponse(
        status: PaymentStatus.failed,
        success: false,
        message: 'Error getting payment status: $e',
      );
    }
  }
}
