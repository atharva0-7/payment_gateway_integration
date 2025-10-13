import '../core/network/api_client.dart';
import '../core/payment_gateway/models/upi_collect_models.dart';
import '../di/injection_container.dart' as di;

/// UPI Collect Service for handling UPI collect payments
class UpiCollectService {
  final ApiClient _apiClient;

  UpiCollectService({required ApiClient apiClient}) : _apiClient = apiClient;

  /// Validate VPA (Virtual Payment Address)
  Future<VpaValidationResponse> validateVpa(String vpa) async {
    try {
      final response = await _apiClient.post<Map<String, dynamic>>(
        '/validate-vpa',
        body: {'vpa': vpa},
        fromJson: (json) => json,
      );

      if (response.isSuccess && response.data != null) {
        return VpaValidationResponse.fromJson(response.data!);
      } else {
        return VpaValidationResponse(
          success: false,
          vpa: vpa,
          message: response.message ?? 'VPA validation failed',
        );
      }
    } catch (e) {
      return VpaValidationResponse(
        success: false,
        vpa: vpa,
        message: 'VPA validation error: $e',
      );
    }
  }

  /// Create UPI Collect request
  Future<UpiCollectResponse> createUpiCollectRequest(
    UpiCollectRequest request,
  ) async {
    try {
      // Prepare data for Razorpay collect API
      final collectData = {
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

      final response = await _apiClient.post<Map<String, dynamic>>(
        '/upi-collect',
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

  /// Get UPI Collect status
  Future<UpiCollectResponse> getUpiCollectStatus(String transactionId) async {
    try {
      final response = await _apiClient.get<Map<String, dynamic>>(
        '/upi-collect-status/$transactionId',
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
}

/// Factory function to get UPI Collect Service
UpiCollectService getUpiCollectService() {
  return UpiCollectService(apiClient: di.sl<ApiClient>());
}
