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
