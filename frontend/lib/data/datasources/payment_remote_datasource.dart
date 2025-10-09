import 'dart:convert';
import 'package:http/http.dart' as http;
import '../../domain/entities/payment_entity.dart';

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
  final http.Client _client;
  final String _baseUrl;

  PaymentRemoteDataSourceImpl({
    required http.Client client,
    required String baseUrl,
  }) : _client = client,
       _baseUrl = baseUrl;

  @override
  Future<OrderEntity> createOrder({
    required int amount,
    required String currency,
    required String receipt,
    Map<String, dynamic>? notes,
  }) async {
    try {
      final response = await _client.post(
        Uri.parse('$_baseUrl/create-order'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'amount': amount,
          'currency': currency,
          'receipt': receipt,
          'notes': notes,
        }),
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        
        // Handle notes type conversion - ensure it's Map<String, dynamic>
        Map<String, dynamic>? notes;
        if (data['notes'] != null) {
          if (data['notes'] is Map<String, dynamic>) {
            notes = data['notes'] as Map<String, dynamic>;
          } else if (data['notes'] is List) {
            // Convert List to Map if needed
            notes = {'items': data['notes']};
          }
        }
        
        return OrderEntity(
          id: data['order_id'] ?? '',
          amount: data['amount'] ?? 0,
          currency: data['currency'] ?? '',
          receipt: data['receipt'] ?? '',
          status: data['status'] ?? 'created',
          createdAt: DateTime.now(),
          notes: notes,
        );
      } else {
        throw Exception('Failed to create order: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Error creating order: $e');
    }
  }

  @override
  Future<PaymentEntity> createPayment({
    required String orderId,
    required int amount,
    required String currency,
    required PaymentMethodEntity paymentMethod,
    CustomerEntity? customer,
  }) async {
    try {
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
      if (paymentMethod.type == 'card') {
        requestBody['card_number'] = paymentMethod.cardNumber;
        requestBody['card_name'] = paymentMethod.cardHolderName;
        requestBody['card_expiry_month'] = paymentMethod.expiryMonth;
        requestBody['card_expiry_year'] = paymentMethod.expiryYear;
        requestBody['card_cvv'] = paymentMethod.cvv;
      } else if (paymentMethod.type == 'upi') {
        requestBody['upi_id'] = paymentMethod.upiId;
      } else if (paymentMethod.type == 'netbanking') {
        requestBody['bank_code'] = paymentMethod.bankCode;
      }

      final response = await _client.post(
        Uri.parse('$_baseUrl/create-order'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode(requestBody),
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        
        // Handle metadata type conversion - ensure it's Map<String, dynamic>
        Map<String, dynamic>? metadata;
        if (data['data'] != null) {
          if (data['data'] is Map<String, dynamic>) {
            metadata = data['data'] as Map<String, dynamic>;
          } else if (data['data'] is List) {
            // Convert List to Map if needed
            metadata = {'items': data['data']};
          }
        }
        
        return PaymentEntity(
          id: data['payment_id'] ?? '',
          orderId: data['order_id'] ?? orderId,
          amount: data['amount'] ?? amount,
          currency: data['currency'] ?? currency,
          status: data['status'] ?? 'created',
          method: data['method'] ?? paymentMethod.type,
          createdAt: DateTime.now(),
          metadata: metadata,
        );
      } else {
        final errorData = jsonDecode(response.body);
        throw Exception(errorData['message'] ?? 'Payment creation failed');
      }
    } catch (e) {
      throw Exception('Error creating payment: $e');
    }
  }

  @override
  Future<PaymentEntity> capturePayment({
    required String paymentId,
    required int amount,
  }) async {
    try {
      final response = await _client.post(
        Uri.parse('$_baseUrl/capture-payment'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({'payment_id': paymentId, 'amount': amount}),
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        
        // Handle metadata type conversion - ensure it's Map<String, dynamic>
        Map<String, dynamic>? metadata;
        if (data['data'] != null) {
          if (data['data'] is Map<String, dynamic>) {
            metadata = data['data'] as Map<String, dynamic>;
          } else if (data['data'] is List) {
            // Convert List to Map if needed
            metadata = {'items': data['data']};
          }
        }
        
        return PaymentEntity(
          id: data['payment_id'] ?? paymentId,
          orderId: data['order_id'] ?? '',
          amount: data['amount'] ?? amount,
          currency: data['currency'] ?? 'INR',
          status: data['status'] ?? 'captured',
          method: data['method'] ?? 'unknown',
          createdAt: DateTime.now(),
          capturedAt: DateTime.now(),
          metadata: metadata,
        );
      } else {
        final errorData = jsonDecode(response.body);
        throw Exception(errorData['message'] ?? 'Payment capture failed');
      }
    } catch (e) {
      throw Exception('Error capturing payment: $e');
    }
  }

  @override
  Future<PaymentEntity> getPaymentStatus(String paymentId) async {
    try {
      final response = await _client.get(
        Uri.parse('$_baseUrl/payment-status/$paymentId'),
        headers: {'Content-Type': 'application/json'},
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return PaymentEntity(
          id: data['payment_id'] ?? paymentId,
          orderId: data['order_id'] ?? '',
          amount: data['amount'] ?? 0,
          currency: data['currency'] ?? 'INR',
          status: data['status'] ?? 'unknown',
          method: data['method'] ?? 'unknown',
          createdAt:
              DateTime.tryParse(data['created_at'] ?? '') ?? DateTime.now(),
          capturedAt:
              data['captured_at'] != null
                  ? DateTime.tryParse(data['captured_at'])
                  : null,
          failedReason: data['failed_reason'],
          metadata: data,
        );
      } else {
        final errorData = jsonDecode(response.body);
        throw Exception(errorData['message'] ?? 'Failed to get payment status');
      }
    } catch (e) {
      throw Exception('Error getting payment status: $e');
    }
  }

  @override
  Future<bool> verifyWebhookSignature({
    required String payload,
    required String signature,
  }) async {
    try {
      final response = await _client.post(
        Uri.parse('$_baseUrl/webhook'),
        headers: {
          'Content-Type': 'application/json',
          'X-Razorpay-Signature': signature,
        },
        body: payload,
      );

      return response.statusCode == 200;
    } catch (e) {
      return false;
    }
  }
}
