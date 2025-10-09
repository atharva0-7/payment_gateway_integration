import 'dart:convert';
import 'package:crypto/crypto.dart';
import 'package:http/http.dart' as http;

class RazorpayService {
  static const String _baseUrl = 'https://api.razorpay.com/v1';

  // Create basic auth header
  String _getAuthHeader() {
    final credentials = base64Encode(
      utf8.encode('rzp_test_RKwdA9DaWfsEjQ:GKrGyPL3po72FiDGfY8GbcKm'),
    );
    return 'Basic $credentials';
  }

  // Create order
  Future<Map<String, dynamic>> createOrder({
    required int amount,
    required String currency,
    required String receipt,
    Map<String, dynamic>? notes,
  }) async {
    try {
      final requestBody = {
        'amount': amount,
        'currency': currency,
        'receipt': receipt,
        if (notes != null) 'notes': notes,
      };

      final response = await http.post(
        Uri.parse('$_baseUrl/orders'),
        headers: {
          'Authorization': _getAuthHeader(),
          'Content-Type': 'application/json',
        },
        body: jsonEncode(requestBody),
      );

      if (response.statusCode == 200) {
        final responseData = jsonDecode(response.body);
        return {
          'success': true,
          'orderId': responseData['id'],
          'message': 'Order created successfully',
          'data': responseData,
        };
      } else {
        final errorData = jsonDecode(response.body);
        return {
          'success': false,
          'orderId': '',
          'message':
              'Failed to create order: ${errorData['error']['description']}',
          'data': null,
        };
      }
    } catch (e) {
      return {
        'success': false,
        'orderId': '',
        'message': 'Error creating order: $e',
        'data': null,
      };
    }
  }

  // Verify payment signature
  bool verifyPaymentSignature({
    required String orderId,
    required String paymentId,
    required String signature,
  }) {
    try {
      final body = '$orderId|$paymentId';
      final key = utf8.encode('YOUR_RAZORPAY_KEY_SECRET');
      final bytes = utf8.encode(body);
      final hmacSha256 = Hmac(sha256, key);
      final digest = hmacSha256.convert(bytes);
      final expectedSignature = digest.toString();

      return expectedSignature == signature;
    } catch (e) {
      print('Error verifying signature: $e');
      return false;
    }
  }

  // Capture payment
  Future<Map<String, dynamic>> capturePayment({
    required String paymentId,
    required int amount,
    required String currency,
  }) async {
    try {
      final requestBody = {'amount': amount, 'currency': currency};

      final response = await http.post(
        Uri.parse('$_baseUrl/payments/$paymentId/capture'),
        headers: {
          'Authorization': _getAuthHeader(),
          'Content-Type': 'application/json',
        },
        body: jsonEncode(requestBody),
      );

      if (response.statusCode == 200) {
        return jsonDecode(response.body);
      } else {
        final errorData = jsonDecode(response.body);
        throw Exception(
          'Failed to capture payment: ${errorData['error']['description']}',
        );
      }
    } catch (e) {
      throw Exception('Error capturing payment: $e');
    }
  }

  // Get payment details
  Future<Map<String, dynamic>> getPaymentDetails(String paymentId) async {
    try {
      final response = await http.get(
        Uri.parse('$_baseUrl/payments/$paymentId'),
        headers: {
          'Authorization': _getAuthHeader(),
          'Content-Type': 'application/json',
        },
      );

      if (response.statusCode == 200) {
        return jsonDecode(response.body);
      } else {
        final errorData = jsonDecode(response.body);
        throw Exception(
          'Failed to get payment details: ${errorData['error']['description']}',
        );
      }
    } catch (e) {
      throw Exception('Error getting payment details: $e');
    }
  }

  // Refund payment
  Future<Map<String, dynamic>> refundPayment({
    required String paymentId,
    required int amount,
    String? notes,
  }) async {
    try {
      final requestBody = {
        'amount': amount,
        if (notes != null) 'notes': {'reason': notes},
      };

      final response = await http.post(
        Uri.parse('$_baseUrl/payments/$paymentId/refund'),
        headers: {
          'Authorization': _getAuthHeader(),
          'Content-Type': 'application/json',
        },
        body: jsonEncode(requestBody),
      );

      if (response.statusCode == 200) {
        return jsonDecode(response.body);
      } else {
        final errorData = jsonDecode(response.body);
        throw Exception(
          'Failed to refund payment: ${errorData['error']['description']}',
        );
      }
    } catch (e) {
      throw Exception('Error refunding payment: $e');
    }
  }
}
