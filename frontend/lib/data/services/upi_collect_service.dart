import '../../core/network/api_client.dart';
import '../models/upi_collect_request.dart';
import '../models/upi_collect_response.dart';
import '../models/vpa_validation_response.dart';
import '../../core/payment_gateway/payment_gateway_interface.dart';
import '../../di/injection_container.dart' as di;
import 'payu_form_service.dart';
import 'payu_proxy_service.dart';

/// UPI Collect Service for handling UPI collect payments with multiple gateways
class UpiCollectService {
  final ApiClient _apiClient;

  UpiCollectService({required ApiClient apiClient}) : _apiClient = apiClient;

  /// Validate VPA (Virtual Payment Address) with specific gateway
  Future<VpaValidationResponse> validateVpa(
    String vpa, {
    PaymentGatewayType? gateway,
  }) async {
    try {
      String endpoint = '/validate-vpa';

      // Use gateway-specific endpoint if specified
      if (gateway != null) {
        switch (gateway) {
          case PaymentGatewayType.razorpay:
            endpoint = '/validate-vpa';
            break;
          case PaymentGatewayType.payu:
            endpoint = '/payu/validate-vpa';
            break;
          default:
            endpoint = '/validate-vpa';
        }
      }

      final response = await _apiClient.post<Map<String, dynamic>>(
        endpoint,
        body: {'vpa': vpa},
        fromJson: (json) => json,
      );

      if (response.isSuccess && response.data != null) {
        return VpaValidationResponse.fromJson(response.data!);
      } else {
        return VpaValidationResponse(
          success: false,
          vpa: vpa,
          isValid: false,
          message: response.message ?? 'VPA validation failed',
        );
      }
    } catch (e) {
      return VpaValidationResponse(
        success: false,
        vpa: vpa,
        isValid: false,
        message: 'VPA validation error: $e',
      );
    }
  }

  /// Create UPI Collect request with specific gateway
  Future<UpiCollectResponse> createUpiCollectRequest(
    UpiCollectRequest request, {
    PaymentGatewayType? gateway,
  }) async {
    try {
      String endpoint = '/upi-collect';
      Map<String, dynamic> collectData;

      // Use gateway-specific endpoint and data format
      if (gateway == PaymentGatewayType.payu) {
        endpoint = '/payu/create-collect';
        collectData = {
          'vpa': request.vpa,
          'amount': request.amount,
          'currency': request.currency,
          'description': request.description,
          'reference_id':
              request.referenceId ??
              'collect_${DateTime.now().millisecondsSinceEpoch}',
          'firstname': request.customerReference ?? 'Customer',
          'email': 'customer@example.com',
          'phone': '9999999999',
          'order_id':
              request.referenceId ??
              'order_${DateTime.now().millisecondsSinceEpoch}',
        };
      } else {
        // Default to Razorpay format
        collectData = {
          'reference_id':
              request.referenceId ??
              'collect_${DateTime.now().millisecondsSinceEpoch}',
          'upi_initiation_mode': '00',
          'upi_purpose_code': '00',
          'upi_reference_url': 'https://www.example.com',
          'upi_reference_category': '00',
          'device': {'geocode': '1234.1213', 'ip': '198.1.1.1'},
          'currency': request.currency,
          'amount': request.amount,
          'description': request.description,
          'payer': {'vpa': request.vpa},
          'payees': [
            {
              'vpa': 'merchant@rzp', // Your merchant VPA
            },
          ],
          'expire_at':
              request.expireAt?.millisecondsSinceEpoch ??
              (DateTime.now().millisecondsSinceEpoch +
                  3600000), // 1 hour from now
        };
      }

      final response = await _apiClient.post<Map<String, dynamic>>(
        endpoint,
        body: collectData,
        fromJson: (json) => json,
      );

      if (response.isSuccess && response.data != null) {
        return UpiCollectResponse.fromJson(response.data!);
      } else {
        return UpiCollectResponse(
          success: false,
          amount: request.amount,
          currency: request.currency,
          description: request.description,
          status: 'failed',
          message: response.message ?? 'UPI collect creation failed',
        );
      }
    } catch (e) {
      return UpiCollectResponse(
        success: false,
        amount: request.amount,
        currency: request.currency,
        description: request.description,
        status: 'failed',
        message: 'UPI collect error: $e',
      );
    }
  }

  /// Get UPI Collect status with specific gateway
  Future<UpiCollectResponse> getUpiCollectStatus(
    String transactionId, {
    PaymentGatewayType? gateway,
  }) async {
    try {
      String endpoint = '/upi-collect-status/$transactionId';

      // Use gateway-specific endpoint if specified
      if (gateway == PaymentGatewayType.payu) {
        endpoint = '/payu/collect-status/$transactionId';
      }

      final response = await _apiClient.get<Map<String, dynamic>>(
        endpoint,
        fromJson: (json) => json,
      );

      if (response.isSuccess && response.data != null) {
        return UpiCollectResponse.fromJson(response.data!);
      } else {
        return UpiCollectResponse(
          success: false,
          amount: 0,
          currency: 'INR',
          description: '',
          status: 'failed',
          message: response.message ?? 'Failed to get UPI collect status',
        );
      }
    } catch (e) {
      return UpiCollectResponse(
        success: false,
        amount: 0,
        currency: 'INR',
        description: '',
        status: 'failed',
        message: 'UPI collect status error: $e',
      );
    }
  }

  /// Handle PayU payment redirection
  /// This method should be called after creating a PayU collect request
  /// to redirect the user to PayU's payment page
  Future<Map<String, dynamic>> redirectToPayUPayment({
    required UpiCollectRequest request,
    required String transactionId,
    String? customerName,
    String? customerEmail,
    String? customerPhone,
  }) async {
    try {
      print('🔗 PayU Payment Redirection:');
      print('   Transaction ID: $transactionId');
      print('   VPA: ${request.vpa}');
      print('   Amount: ₹${request.amount / 100}');

      // Test PayU credentials first
      PayuFormService.testPayuCredentials();

      // Generate PayU payment form data
      final paymentData = PayuFormService.generatePaymentFormData(
        request: request,
        transactionId: transactionId,
        customerName: customerName,
        customerEmail: customerEmail,
        customerPhone: customerPhone,
      );

      // Try proxy approach first
      try {
        final proxyService = PayuProxyService(apiClient: _apiClient);
        final proxyResult = await proxyService.createPayuPayment(
          paymentData: paymentData,
        );

        if (proxyResult['success'] == true) {
          print('✅ PayU payment created via proxy');
          return {
            'success': true,
            'payment_url': proxyResult['payment_url'],
            'payment_data': paymentData,
            'html_form': proxyResult['html_form'],
            'transaction_id': transactionId,
            'upi_deep_link': PayuFormService.generateUpiDeepLink(
              vpa: request.vpa,
              amount: request.amount / 100,
              merchantName: 'Test Merchant',
              transactionId: transactionId,
            ),
            'method': 'proxy',
          };
        }
      } catch (proxyError) {
        print(
          '⚠️ Proxy method failed, falling back to direct method: $proxyError',
        );
      }

      // Fallback to direct method with PayU URL
      final paymentUrl = PayuFormService.generatePaymentUrl(
        request: request,
        transactionId: transactionId,
        customerName: customerName,
        customerEmail: customerEmail,
        customerPhone: customerPhone,
      );

      print('🔗 Generated PayU URL: $paymentUrl');

      return {
        'success': true,
        'payment_url': paymentUrl,
        'payment_data': paymentData,
        'transaction_id': transactionId,
        'upi_deep_link': PayuFormService.generateUpiDeepLink(
          vpa: request.vpa,
          amount: request.amount / 100,
          merchantName: 'Test Merchant',
          transactionId: transactionId,
        ),
        'method': 'direct',
      };
    } catch (e) {
      print('❌ PayU redirection error: $e');
      return {'success': false, 'error': 'PayU redirection failed: $e'};
    }
  }
}

/// Factory function to get UPI Collect Service
UpiCollectService getUpiCollectService() {
  return UpiCollectService(apiClient: di.sl<ApiClient>());
}
