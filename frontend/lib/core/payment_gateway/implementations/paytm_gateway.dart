import '../payment_gateway_interface.dart';
import '../../network/api_client.dart';

/// PayTM payment gateway implementation
class PaytmGateway implements PaymentGatewayInterface {
  final ApiClient _apiClient;
  late PaymentGatewayConfig _config;

  PaytmGateway({required ApiClient apiClient}) : _apiClient = apiClient;

  @override
  PaymentGatewayType get gatewayType => PaymentGatewayType.paytm;

  @override
  PaymentGatewayConfig get config => _config;

  @override
  Future<void> initialize() async {
    _config = const PaymentGatewayConfig(
      gatewayId: 'paytm',
      name: 'PayTM',
      description: 'PayTM Payment Gateway',
      logoUrl: 'https://paytm.com/assets/images/paytm-logo.svg',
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
        'merchant_id': 'your_merchant_id',
        'merchant_key': 'your_merchant_key',
        'website': 'WEBSTAGING',
        'industry_type': 'Retail',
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
        '/paytm/create-order',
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
        '/paytm/process-payment',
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
        '/paytm/capture-payment',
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
        '/paytm/payment-status/$paymentId',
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
        '/paytm/verify-signature',
        headers: {'X-PayTM-Signature': signature},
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
        '/paytm/upi-collect',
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
        '/paytm/verify-upi-id',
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
      'primaryColor': '#00BAF2',
      'secondaryColor': '#0099CC',
      'logoUrl': config.logoUrl,
      'supportedMethods': config.supportedMethods.map((e) => e.name).toList(),
      'features': [
        'UPI Payments',
        'NetBanking',
        'Credit/Debit Cards',
        'Wallets',
        'EMI',
        'Pay Later',
        'UPI Collect',
      ],
    };
  }

  @override
  Future<PaymentResponse> handleCallback(
    Map<String, dynamic> callbackData,
  ) async {
    // Handle PayTM specific callback
    final paymentId = callbackData['TXNID'] as String?;
    final orderId = callbackData['ORDERID'] as String?;
    final status = callbackData['STATUS'] as String?;

    if (paymentId != null && orderId != null) {
      return PaymentResponse(
        success: status == 'TXN_SUCCESS',
        paymentId: paymentId,
        orderId: orderId,
        status: _mapStatus(status),
        message:
            status == 'TXN_SUCCESS' ? 'Payment successful' : 'Payment failed',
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
        '/paytm/cancel-payment',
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
        '/paytm/refund-payment',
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

  /// Map PayTM status to our PaymentStatus enum
  PaymentStatus _mapStatus(String? status) {
    switch (status?.toUpperCase()) {
      case 'TXN_SUCCESS':
        return PaymentStatus.captured;
      case 'TXN_FAILURE':
        return PaymentStatus.failed;
      case 'TXN_CANCELLED':
        return PaymentStatus.cancelled;
      case 'PENDING':
        return PaymentStatus.pending;
      case 'REFUNDED':
        return PaymentStatus.refunded;
      default:
        return PaymentStatus.pending;
    }
  }

  /// Map our PaymentMethodType to PayTM method string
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
