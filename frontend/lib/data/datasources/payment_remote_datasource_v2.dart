import '../../core/network/api_client.dart';
import '../../core/network/api_exception.dart';
import '../../core/network/endpoints.dart';
import '../models/payment_entity.dart';
import '../models/order_entity.dart';
import '../models/payment_method_entity.dart';
import '../models/customer_entity.dart';

abstract class PaymentRemoteDataSource {
  Future<OrderEntity> createOrder({
    required int amount,
    required String currency,
    required String receipt,
    Map<String, dynamic>? notes,
  });

  Future<PaymentEntity> createPayment({
    required String orderId,
    required int amount,
    required String currency,
    required PaymentMethodEntity paymentMethod,
    CustomerEntity? customer,
  });

  Future<PaymentEntity> capturePayment({
    required String paymentId,
    required int amount,
  });

  Future<PaymentEntity> getPaymentStatus(String paymentId);

  Future<bool> verifyWebhookSignature({
    required String payload,
    required String signature,
  });
}

class PaymentRemoteDataSourceImpl implements PaymentRemoteDataSource {
  final ApiClient _apiClient;

  PaymentRemoteDataSourceImpl({required ApiClient apiClient})
    : _apiClient = apiClient;

  @override
  Future<OrderEntity> createOrder({
    required int amount,
    required String currency,
    required String receipt,
    Map<String, dynamic>? notes,
  }) async {
    final response = await _apiClient.post<OrderEntity>(
      ApiEndpoints.createOrder,
      body: {
        'amount': amount,
        'currency': currency,
        'receipt': receipt,
        'notes': notes,
      },
      fromJson: _orderFromJson,
    );

    return response.requireData;
  }

  @override
  Future<PaymentEntity> createPayment({
    required String orderId,
    required int amount,
    required String currency,
    required PaymentMethodEntity paymentMethod,
    CustomerEntity? customer,
  }) async {
    final requestBody = _buildPaymentRequestBody(
      orderId: orderId,
      amount: amount,
      currency: currency,
      paymentMethod: paymentMethod,
      customer: customer,
    );

    final response = await _apiClient.post<PaymentEntity>(
      ApiEndpoints.createPayment,
      body: requestBody,
      fromJson: _paymentFromJson,
    );

    return response.requireData;
  }

  @override
  Future<PaymentEntity> capturePayment({
    required String paymentId,
    required int amount,
  }) async {
    final response = await _apiClient.post<PaymentEntity>(
      ApiEndpoints.capturePayment,
      body: {'payment_id': paymentId, 'amount': amount},
      fromJson: _paymentFromJson,
    );

    return response.requireData;
  }

  @override
  Future<PaymentEntity> getPaymentStatus(String paymentId) async {
    final response = await _apiClient.get<PaymentEntity>(
      ApiEndpoints.getPaymentStatusUrl(paymentId),
      fromJson: _paymentFromJson,
    );

    return response.requireData;
  }

  @override
  Future<bool> verifyWebhookSignature({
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
    } on ApiException {
      return false;
    }
  }

  /// Build payment request body based on payment method
  Map<String, dynamic> _buildPaymentRequestBody({
    required String orderId,
    required int amount,
    required String currency,
    required PaymentMethodEntity paymentMethod,
    CustomerEntity? customer,
  }) {
    final requestBody = {
      'order_id': orderId,
      'amount': amount,
      'currency': currency,
      'method': paymentMethod.type,
      'customer_name': customer?.name,
      'customer_email': customer?.email,
      'customer_phone': customer?.phone,
    };

    // Add payment method specific data
    switch (paymentMethod.type) {
      case 'card':
        requestBody.addAll({
          'card_number': paymentMethod.cardNumber,
          'card_name': paymentMethod.cardHolderName,
          'card_expiry_month': paymentMethod.expiryMonth,
          'card_expiry_year': paymentMethod.expiryYear,
          'card_cvv': paymentMethod.cvv,
        });
        break;
      case 'upi':
        requestBody['upi_id'] = paymentMethod.upiId;
        break;
      case 'netbanking':
        requestBody['bank_code'] = paymentMethod.bankCode;
        break;
    }

    return requestBody;
  }

  /// Convert JSON to OrderEntity
  OrderEntity _orderFromJson(Map<String, dynamic> json) {
    // Handle notes type conversion - ensure it's Map<String, dynamic>
    Map<String, dynamic>? notes;
    if (json['notes'] != null) {
      if (json['notes'] is Map<String, dynamic>) {
        notes = json['notes'] as Map<String, dynamic>;
      } else if (json['notes'] is List) {
        // Convert List to Map if needed
        notes = {'items': json['notes']};
      }
    }

    return OrderEntity(
      id: json['order_id'] as String? ?? '',
      amount: json['amount'] as int? ?? 0,
      currency: json['currency'] as String? ?? '',
      receipt: json['receipt'] as String? ?? '',
      status: json['status'] as String? ?? 'created',
      createdAt: DateTime.now(),
      notes: notes,
    );
  }

  /// Convert JSON to PaymentEntity
  PaymentEntity _paymentFromJson(Map<String, dynamic> json) {
    // Handle metadata type conversion - ensure it's Map<String, dynamic>
    Map<String, dynamic>? metadata;
    if (json['data'] != null) {
      if (json['data'] is Map<String, dynamic>) {
        metadata = json['data'] as Map<String, dynamic>;
      } else if (json['data'] is List) {
        // Convert List to Map if needed
        metadata = {'items': json['data']};
      }
    }

    return PaymentEntity(
      id: json['payment_id'] as String? ?? '',
      orderId: json['order_id'] as String? ?? '',
      amount: json['amount'] as int? ?? 0,
      currency: json['currency'] as String? ?? 'INR',
      status: json['status'] as String? ?? 'unknown',
      method: json['method'] as String? ?? 'unknown',
      createdAt:
          DateTime.tryParse(json['created_at'] as String? ?? '') ??
          DateTime.now(),
      capturedAt:
          json['captured_at'] != null
              ? DateTime.tryParse(json['captured_at'] as String)
              : null,
      failedReason: json['failed_reason'] as String?,
      metadata: metadata ?? json,
    );
  }
}
