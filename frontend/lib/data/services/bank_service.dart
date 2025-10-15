import '../../core/network/api_client.dart';
import '../../di/injection_container.dart' as di;

class BankService {
  final ApiClient _apiClient;

  BankService({required ApiClient apiClient}) : _apiClient = apiClient;

  Future<Map<String, dynamic>> getSupportedBanks() async {
    try {
      final response = await _apiClient.get<Map<String, dynamic>>(
        '/supported-banks',
        fromJson: (json) => json,
      );

      if (response.isSuccess && response.data != null) {
        return response.data!;
      } else {
        throw Exception(response.message ?? 'Failed to fetch supported banks');
      }
    } catch (e) {
      throw Exception('Error fetching supported banks: $e');
    }
  }
}

// Helper function to get BankService instance
BankService getBankService() {
  return di.sl<BankService>();
}
