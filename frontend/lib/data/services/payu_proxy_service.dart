import '../../core/network/api_client.dart';

class PayuProxyService {
  final ApiClient _apiClient;

  PayuProxyService({required ApiClient apiClient}) : _apiClient = apiClient;

  /// Create PayU payment through backend proxy to avoid CORS issues
  Future<Map<String, dynamic>> createPayuPayment({
    required Map<String, dynamic> paymentData,
  }) async {
    try {
      print('🔄 Creating PayU payment through proxy...');

      final response = await _apiClient.post<Map<String, dynamic>>(
        '/payu/create-payment-proxy',
        body: paymentData,
        fromJson: (json) => json,
      );

      if (response.isSuccess && response.data != null) {
        print('✅ PayU payment created successfully');
        return response.data!;
      } else {
        throw Exception(response.message ?? 'Failed to create PayU payment');
      }
    } catch (e) {
      print('❌ PayU proxy error: $e');
      return {'success': false, 'error': 'PayU proxy failed: $e'};
    }
  }

  /// Get PayU payment status through backend proxy
  Future<Map<String, dynamic>> getPayuPaymentStatus({
    required String transactionId,
  }) async {
    try {
      print('🔄 Getting PayU payment status through proxy...');

      final response = await _apiClient.get<Map<String, dynamic>>(
        '/payu/payment-status-proxy/$transactionId',
        fromJson: (json) => json,
      );

      if (response.isSuccess && response.data != null) {
        print('✅ PayU payment status retrieved successfully');
        return response.data!;
      } else {
        throw Exception(
          response.message ?? 'Failed to get PayU payment status',
        );
      }
    } catch (e) {
      print('❌ PayU status proxy error: $e');
      return {'success': false, 'error': 'PayU status proxy failed: $e'};
    }
  }

  /// Generate PayU payment URL with proxy
  static String generatePayuProxyUrl({
    required String baseUrl,
    required Map<String, dynamic> paymentData,
  }) {
    // Create a proxy URL that will handle the PayU request
    final proxyUrl = '$baseUrl/payu/proxy-payment';
    final queryParams = paymentData.entries
        .map(
          (e) =>
              '${Uri.encodeComponent(e.key)}=${Uri.encodeComponent(e.value.toString())}',
        )
        .join('&');

    return '$proxyUrl?$queryParams';
  }

  /// Generate HTML form that submits to proxy
  static String generateProxyHtmlForm({
    required Map<String, dynamic> paymentData,
    required String proxyUrl,
  }) {
    final formFields = paymentData.entries
        .map((e) => '<input type="hidden" name="${e.key}" value="${e.value}">')
        .join('\n');

    return '''
<!DOCTYPE html>
<html>
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>PayU Payment</title>
    <style>
        body {
            font-family: Arial, sans-serif;
            max-width: 600px;
            margin: 0 auto;
            padding: 20px;
            background-color: #f5f5f5;
        }
        .container {
            background: white;
            padding: 30px;
            border-radius: 10px;
            box-shadow: 0 2px 10px rgba(0,0,0,0.1);
        }
        .header {
            text-align: center;
            margin-bottom: 30px;
        }
        .logo {
            font-size: 24px;
            font-weight: bold;
            color: #2c3e50;
        }
        .payment-details {
            background: #f8f9fa;
            padding: 20px;
            border-radius: 8px;
            margin-bottom: 20px;
        }
        .detail-row {
            display: flex;
            justify-content: space-between;
            margin-bottom: 10px;
            padding: 5px 0;
            border-bottom: 1px solid #eee;
        }
        .detail-label {
            font-weight: bold;
            color: #555;
        }
        .detail-value {
            color: #333;
        }
        .submit-btn {
            width: 100%;
            padding: 15px;
            background: #007bff;
            color: white;
            border: none;
            border-radius: 8px;
            font-size: 16px;
            font-weight: bold;
            cursor: pointer;
            transition: background 0.3s;
        }
        .submit-btn:hover {
            background: #0056b3;
        }
        .loading {
            display: none;
            text-align: center;
            margin-top: 20px;
        }
        .spinner {
            border: 4px solid #f3f3f3;
            border-top: 4px solid #007bff;
            border-radius: 50%;
            width: 40px;
            height: 40px;
            animation: spin 1s linear infinite;
            margin: 0 auto;
        }
        @keyframes spin {
            0% { transform: rotate(0deg); }
            100% { transform: rotate(360deg); }
        }
        .info-box {
            background: #e3f2fd;
            padding: 15px;
            border-radius: 8px;
            margin-bottom: 20px;
            text-align: center;
        }
        .info-box h4 {
            margin: 0 0 8px 0;
            color: #1976d2;
        }
        .info-box p {
            margin: 0;
            color: #666;
            font-size: 14px;
        }
    </style>
</head>
<body>
    <div class="container">
        <div class="header">
            <div class="logo">PayU Payment</div>
            <p>Complete your UPI payment securely</p>
        </div>
        
        <div class="info-box">
            <h4>🔄 Using Proxy Server</h4>
            <p>This payment is being processed through a secure proxy to avoid CORS issues.</p>
        </div>
        
        <div class="payment-details">
            <h3>Payment Details</h3>
            <div class="detail-row">
                <span class="detail-label">Amount:</span>
                <span class="detail-value">₹${(double.tryParse(paymentData['amount']?.toString() ?? '0') ?? 0).toStringAsFixed(2)}</span>
            </div>
            <div class="detail-row">
                <span class="detail-label">VPA:</span>
                <span class="detail-value">${paymentData['vpa'] ?? 'N/A'}</span>
            </div>
            <div class="detail-row">
                <span class="detail-label">Description:</span>
                <span class="detail-value">${paymentData['productinfo'] ?? 'N/A'}</span>
            </div>
            <div class="detail-row">
                <span class="detail-label">Transaction ID:</span>
                <span class="detail-value">${paymentData['txnid'] ?? 'N/A'}</span>
            </div>
        </div>
        
        <form id="payuForm" action="$proxyUrl" method="POST">
            $formFields
            <button type="submit" class="submit-btn" onclick="showLoading()">
                Proceed to PayU Payment
            </button>
        </form>
        
        <div class="loading" id="loading">
            <div class="spinner"></div>
            <p>Processing payment...</p>
        </div>
    </div>
    
    <script>
        function showLoading() {
            document.getElementById('loading').style.display = 'block';
            document.querySelector('.submit-btn').style.display = 'none';
        }
        
        // Auto-submit form after 2 seconds (only once)
        if (!window.formSubmitted) {
            window.formSubmitted = true;
            setTimeout(function() {
                const form = document.getElementById('payuForm');
                if (form) {
                    console.log('Auto-submitting form...');
                    form.submit();
                }
            }, 2000);
        }
    </script>
</body>
</html>
    ''';
  }
}
