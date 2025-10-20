import 'dart:convert';
import 'package:crypto/crypto.dart';
import '../../data/models/upi_collect_request.dart';
import '../../data/models/upi_collect_response.dart';
import '../../config/backend_config.dart';

class PayuFormService {
  /// Generate PayU payment form data
  static Map<String, dynamic> generatePaymentFormData({
    required UpiCollectRequest request,
    required String transactionId,
    String? customerName,
    String? customerEmail,
    String? customerPhone,
  }) {
    final amount = (request.amount / 100).toString(); // Convert paise to rupees
    final txnid = transactionId;

    // Prepare payment data according to PayU's UPI collect format
    final paymentData = {
      'key': BackendConfig.payuMerchantKey,
      'txnid': txnid,
      'amount': amount,
      'productinfo': request.description,
      'firstname': customerName ?? 'Customer',
      'email': customerEmail ?? 'customer@example.com',
      'phone': customerPhone ?? '9999999999',
      'pg': 'UPI', // Payment gateway type for UPI
      'bankcode': 'UPI', // Bank code for UPI
      'vpa': request.vpa, // Customer VPA
      'surl': BackendConfig.payuSuccessUrl,
      'furl': BackendConfig.payuFailureUrl,
      'udf1': request.vpa, // Store VPA in UDF1 for reference
      'udf2': 'UPI_COLLECT', // Payment type
      'udf3': request.referenceId ?? txnid, // Order ID
      'udf4': request.currency, // Currency
      'udf5': jsonEncode({
        'vpa': request.vpa,
        'payment_type': 'upi_collect',
        'gateway': 'payu',
        'amount': request.amount,
        'description': request.description,
      }),
    };

    // Generate hash using PayU's official hash logic:
    // sha512(key|txnid|amount|productinfo|firstname|email|udf1|udf2|udf3|udf4|udf5||||||SALT)
    final hashSequence = [
      paymentData['key'],
      paymentData['txnid'],
      paymentData['amount'],
      paymentData['productinfo'],
      paymentData['firstname'],
      paymentData['email'],
      paymentData['udf1'],
      paymentData['udf2'],
      paymentData['udf3'],
      paymentData['udf4'],
      paymentData['udf5'],
      '', '', '', '', '', // Empty fields as per PayU spec
      BackendConfig.payuMerchantSalt,
    ];

    final hashString = hashSequence.join('|');
    final hash = sha512.convert(utf8.encode(hashString)).toString();
    paymentData['hash'] = hash;

    print('🔍 PayU Payment Data Generated:');
    print('   Merchant Key: ${paymentData['key']}');
    print('   Merchant Salt: ${BackendConfig.payuMerchantSalt}');
    print('   Transaction ID: $txnid');
    print('   Amount: ₹$amount');
    print('   VPA: ${request.vpa}');
    print('   Hash: ${hash.substring(0, 20)}...');
    print('   All Keys: ${paymentData.keys.toList()}');
    print('-' * 60);

    return paymentData;
  }

  /// Generate PayU payment URL (HTML form that auto-submits via POST)
  static String generatePaymentUrl({
    required UpiCollectRequest request,
    required String transactionId,
    String? customerName,
    String? customerEmail,
    String? customerPhone,
  }) {
    final formData = generatePaymentFormData(
      request: request,
      transactionId: transactionId,
      customerName: customerName,
      customerEmail: customerEmail,
      customerPhone: customerPhone,
    );

    // Generate HTML form that auto-submits via POST (PayU requires POST, not GET)
    return _generateHtmlFormDataUrl(formData);
  }

  /// Generate HTML form data URL that auto-submits via POST
  static String _generateHtmlFormDataUrl(Map<String, dynamic> formData) {
    final baseUrl = BackendConfig.payuBaseUrl;

    // Generate HTML form fields
    final formFields = formData.entries
        .map((e) => '<input type="hidden" name="${e.key}" value="${e.value}">')
        .join('\n');

    // Create HTML form that auto-submits via POST
    final htmlContent = '''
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
            text-align: center;
        }
        .loading {
            display: flex;
            flex-direction: column;
            align-items: center;
            gap: 20px;
        }
        .spinner {
            border: 4px solid #f3f3f3;
            border-top: 4px solid #007bff;
            border-radius: 50%;
            width: 40px;
            height: 40px;
            animation: spin 1s linear infinite;
        }
        @keyframes spin {
            0% { transform: rotate(0deg); }
            100% { transform: rotate(360deg); }
        }
        .message {
            color: #666;
            font-size: 16px;
        }
    </style>
</head>
<body>
    <div class="container">
        <div class="loading">
            <div class="spinner"></div>
            <div class="message">Redirecting to PayU Payment...</div>
        </div>
    </div>
    
    <form id="payuForm" action="$baseUrl" method="POST" style="display: none;">
        $formFields
    </form>
    
    <script>
        // Auto-submit form immediately
        document.addEventListener('DOMContentLoaded', function() {
            console.log('Auto-submitting PayU form via POST...');
            document.getElementById('payuForm').submit();
        });
    </script>
</body>
</html>
    ''';

    // Encode HTML as data URL
    final encodedHtml = Uri.encodeComponent(htmlContent);
    final dataUrl = 'data:text/html;charset=utf-8,$encodedHtml';

    print('🌐 Generated PayU HTML Form Data URL:');
    print('   Base URL: $baseUrl');
    print('   Method: POST (not GET)');
    print('   Form Fields: ${formData.keys.length} fields');
    print('   Contains key: ${formData.containsKey('key')}');
    print('   Data URL Length: ${dataUrl.length} characters');
    print('-' * 60);

    return dataUrl;
  }

  /// Generate HTML form for PayU payment
  static String generatePaymentFormHtml({
    required UpiCollectRequest request,
    required String transactionId,
    String? customerName,
    String? customerEmail,
    String? customerPhone,
  }) {
    final formData = generatePaymentFormData(
      request: request,
      transactionId: transactionId,
      customerName: customerName,
      customerEmail: customerEmail,
      customerPhone: customerPhone,
    );

    final formFields = formData.entries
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
    </style>
</head>
<body>
    <div class="container">
        <div class="header">
            <div class="logo">PayU Payment</div>
            <p>Complete your UPI payment securely</p>
        </div>
        
        <div class="payment-details">
            <h3>Payment Details</h3>
            <div class="detail-row">
                <span class="detail-label">Amount:</span>
                <span class="detail-value">₹${(request.amount / 100).toStringAsFixed(2)}</span>
            </div>
            <div class="detail-row">
                <span class="detail-label">VPA:</span>
                <span class="detail-value">${request.vpa}</span>
            </div>
            <div class="detail-row">
                <span class="detail-label">Description:</span>
                <span class="detail-value">${request.description}</span>
            </div>
            <div class="detail-row">
                <span class="detail-label">Transaction ID:</span>
                <span class="detail-value">$transactionId</span>
            </div>
        </div>
        
        <form id="payuForm" action="${BackendConfig.payuBaseUrl}" method="POST">
            $formFields
            <button type="submit" class="submit-btn" onclick="showLoading()">
                Proceed to PayU Payment
            </button>
        </form>
        
        <div class="loading" id="loading">
            <div class="spinner"></div>
            <p>Redirecting to PayU...</p>
        </div>
    </div>
    
    <script>
        function showLoading() {
            document.getElementById('loading').style.display = 'block';
            document.querySelector('.submit-btn').style.display = 'none';
        }
        
        // Auto-submit form after 2 seconds
        setTimeout(function() {
            document.getElementById('payuForm').submit();
        }, 2000);
    </script>
</body>
</html>
    ''';
  }

  /// Parse PayU callback response
  static UpiCollectResponse parseCallbackResponse(
    Map<String, dynamic> response,
  ) {
    try {
      final status = response['status']?.toString().toLowerCase();
      final isSuccess = status == 'success' || status == 'captured';

      return UpiCollectResponse(
        success: isSuccess,
        paymentId: response['txnid'] ?? response['payment_id'],
        orderId: response['order_id'] ?? response['txnid'],
        transactionId: response['txnid'],
        amount: _parseAmount(response['amount']),
        currency: response['currency'] ?? 'INR',
        description: response['productinfo'] ?? '',
        status: isSuccess ? 'success' : 'failed',
        payerVpa: response['udf1'] ?? response['vpa'],
        message:
            isSuccess
                ? 'Payment successful'
                : (response['error'] ?? 'Payment failed'),
        errorCode: response['error_code'],
        gateway: 'payu',
        rawResponse: response,
      );
    } catch (e) {
      return UpiCollectResponse(
        success: false,
        amount: 0,
        currency: 'INR',
        description: '',
        status: 'failed',
        message: 'Error parsing PayU response: $e',
        gateway: 'payu',
        rawResponse: response,
      );
    }
  }

  static int _parseAmount(dynamic amount) {
    if (amount is int) return amount;
    if (amount is String) {
      final parsed = double.tryParse(amount);
      return parsed != null ? (parsed * 100).round() : 0;
    }
    return 0;
  }

  /// Generate UPI deep link for PayU collect
  static String generateUpiDeepLink({
    required String vpa,
    required double amount,
    required String merchantName,
    required String transactionId,
  }) {
    final upiParams = {
      'pa': vpa,
      'pn': merchantName,
      'am': amount.toStringAsFixed(2),
      'cu': 'INR',
      'tr': transactionId,
    };

    final queryString = upiParams.entries
        .map(
          (e) =>
              '${Uri.encodeComponent(e.key)}=${Uri.encodeComponent(e.value)}',
        )
        .join('&');

    return 'upi://pay?$queryString';
  }

  /// Test PayU credentials and generate a test URL
  static String testPayuCredentials() {
    print('🧪 Testing PayU Credentials:');
    print('   Merchant Key: ${BackendConfig.payuMerchantKey}');
    print('   Merchant Salt: ${BackendConfig.payuMerchantSalt}');
    print('   Base URL: ${BackendConfig.payuBaseUrl}');

    // Create a simple test payment data
    final testData = {
      'key': BackendConfig.payuMerchantKey,
      'txnid': 'TEST_${DateTime.now().millisecondsSinceEpoch}',
      'amount': '1.00',
      'productinfo': 'Test Payment',
      'firstname': 'Test',
      'email': 'test@example.com',
      'phone': '9999999999',
      'surl': BackendConfig.payuSuccessUrl,
      'furl': BackendConfig.payuFailureUrl,
    };

    // Generate hash for test data
    final hashSequence = [
      testData['key'],
      testData['txnid'],
      testData['amount'],
      testData['productinfo'],
      testData['firstname'],
      testData['email'],
      '', '', '', '', '', // Empty UDF fields
      '', '', '', '', '', // More empty fields
      BackendConfig.payuMerchantSalt,
    ];

    final hashString = hashSequence.join('|');
    final hash = sha512.convert(utf8.encode(hashString)).toString();
    testData['hash'] = hash;

    // Generate test URL
    final queryParams = testData.entries
        .map(
          (e) =>
              '${Uri.encodeComponent(e.key)}=${Uri.encodeComponent(e.value.toString())}',
        )
        .join('&');

    final testUrl = '${BackendConfig.payuBaseUrl}?$queryParams';

    print('   Test URL: $testUrl');
    print('   Hash: ${hash.substring(0, 20)}...');
    print('-' * 60);

    return testUrl;
  }
}
