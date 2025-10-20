import 'package:http/http.dart' as http;

class BackendConfig {
  // Backend URL configuration
  // For Android emulator, use 10.0.2.2 to reach host machine
  // For iOS simulator, use localhost
  // For physical device, use your computer's IP address

  // Get the appropriate URL based on platform
  static String get baseUrl {
    // For real device testing, use ngrok URL
    // For emulator testing, use localhost
    return 'http://10.0.2.2:5001/api';
  }

  // PayU Configuration
  // Test credentials provided by user
  static const String payuMerchantKey = 'COzV3P'; // Test merchant key
  static const String payuMerchantSalt =
      '6W6eQ3UtCSs9QxxqKapzCVJaflbIXFLT'; // Test merchant salt

  // Previous test credentials (for reference)
  // static const String payuMerchantKey = 'rjQUPktU'; // Alternative test key
  // static const String payuMerchantSalt = 'e5iIg1jwi8'; // Alternative test salt
  // static const String payuMerchantKey = 'gtKFFx'; // Original test key
  // static const String payuMerchantSalt = 'eCwWELxi'; // Original test salt

  // PayU URLs
  // Using test environment for test credentials
  static const String payuBaseUrl = 'https://test.payu.in/_payment';
  // Alternative sandbox URL if test doesn't work
  // static const String payuBaseUrl = 'https://sandboxsecure.payu.in/_payment';

  static const String payuSuccessUrl = 'https://your-success-url.com/success';
  static const String payuFailureUrl = 'https://your-failure-url.com/failure';

  // Test if backend is reachable
  static Future<bool> isBackendReachable() async {
    try {
      final response = await http.get(
        Uri.parse('$baseUrl/health'),
        headers: {'Content-Type': 'application/json'},
      );
      return response.statusCode == 200;
    } catch (e) {
      return false;
    }
  }
}
