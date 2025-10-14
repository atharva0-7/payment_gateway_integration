import 'package:razorpay_flutter/razorpay_flutter.dart';
import 'package:flutter/material.dart';
import 'package:razorpay_flutter_app/data/models/payment_result.dart';
import '../presentation/screens/razorpay_webview_screen.dart';

class RazorpaySdkProcessor {
  late Razorpay _razorpay;
  Function(PaymentResult)? _onPaymentSuccess;
  Function(PaymentFailureResponse)? _onPaymentError;

  void initialize() {
    _razorpay = Razorpay();
    _razorpay.on(Razorpay.EVENT_PAYMENT_SUCCESS, _handlePaymentSuccess);
    _razorpay.on(Razorpay.EVENT_PAYMENT_ERROR, _handlePaymentError);
    _razorpay.on(Razorpay.EVENT_EXTERNAL_WALLET, _handleExternalWallet);
  }

  void _handlePaymentSuccess(PaymentSuccessResponse response) {
    print('🎉 Payment Success: ${response.paymentId}');
    print('🎉 Order ID: ${response.orderId}');
    print('🎉 Signature: ${response.signature}');
    print('🎉 Callback available: ${_onPaymentSuccess != null}');

    _onPaymentSuccess?.call(
      PaymentResult(
        success: true,
        paymentId: response.paymentId ?? '',
        orderId: response.orderId ?? '',
        signature: response.signature ?? '',
        message: 'Payment successful',
      ),
    );
  }

  void _handlePaymentError(PaymentFailureResponse response) {
    print('❌ Payment Error: ${response.code} - ${response.message}');
    print('❌ Callback available: ${_onPaymentError != null}');
    _onPaymentError?.call(response);
  }

  void _handleExternalWallet(ExternalWalletResponse response) {
    print('External Wallet Selected: ${response.walletName}');
  }

  Future<void> processPayment({
    required String orderId,
    required int amount,
    required String currency,
    required String description,
    required Map<String, dynamic> prefill,
    bool useWebView = false,
    BuildContext? context,
    String? bankCode,
    Function(PaymentResult)? onSuccess,
    Function(PaymentFailureResponse)? onError,
  }) async {
    print('🚀 Processing payment with orderId: $orderId');
    print('🚀 Amount: $amount, Currency: $currency');
    print('🚀 Use WebView: $useWebView');
    print('🚀 Bank Code: $bankCode');
    print(
      '🚀 Callbacks - Success: ${onSuccess != null}, Error: ${onError != null}',
    );

    _onPaymentSuccess = onSuccess;
    _onPaymentError = onError;

    try {
      if (useWebView && context != null) {
        // Use WebView for payment
        await _processPaymentWithWebView(
          context: context,
          orderId: orderId,
          amount: amount,
          currency: currency,
          description: description,
          prefill: prefill,
          onSuccess: onSuccess,
          onError: onError,
        );
      } else {
        // Use native Razorpay SDK
        var options = {
          'key': 'rzp_test_RKwdA9DaWfsEjQ',
          'amount': amount,
          'name': 'Payment Gateway Integration',
          'description': description,
          'prefill': prefill,
          'external': {
            'wallets': ['paytm'],
          },
        };

        // Add bank code for NetBanking pre-selection
        if (bankCode != null && bankCode.isNotEmpty) {
          // Razorpay SDK doesn't support bank pre-selection directly
          // We can only set the payment method to netbanking
          options['method'] = 'netbanking';
          // Pass bank code in notes for reference
          options['notes'] = {
            'selected_bank': bankCode,
            'bank_name': _getBankName(bankCode),
          };
          print('🏦 Setting NetBanking method with bank: $bankCode');
        }

        print('🚀 Opening Razorpay with options: $options');
        _razorpay.open(options);
      }
    } catch (e) {
      print('❌ Error processing payment: $e');
      if (onError != null) {
        onError(PaymentFailureResponse(0, e.toString(), null));
      }
    }
  }

  Future<void> _processPaymentWithWebView({
    required BuildContext context,
    required String orderId,
    required int amount,
    required String currency,
    required String description,
    required Map<String, dynamic> prefill,
    Function(PaymentResult)? onSuccess,
    Function(PaymentFailureResponse)? onError,
  }) async {
    // Create payment URL for webview
    final paymentUrl = _createPaymentUrl(
      orderId: orderId,
      amount: amount,
      currency: currency,
      description: description,
      prefill: prefill,
    );

    print('🌐 Creating WebView payment URL: $paymentUrl');
    print('🌐 Order ID: $orderId, Amount: $amount, Currency: $currency');

    await Navigator.of(context).push<Map<String, dynamic>>(
      MaterialPageRoute(
        builder:
            (context) => RazorpayWebviewScreen(
              paymentUrl: paymentUrl,
              orderId: orderId,
              onSuccess: (paymentId, orderId, signature) {
                if (onSuccess != null) {
                  onSuccess(
                    PaymentResult(
                      success: true,
                      paymentId: paymentId,
                      orderId: orderId,
                      signature: signature,
                      message: 'Payment successful',
                    ),
                  );
                }
              },
              onError: (error) {
                if (onError != null) {
                  onError(PaymentFailureResponse(0, error, null));
                }
              },
            ),
      ),
    );
  }

  String _createPaymentUrl({
    required String orderId,
    required int amount,
    required String currency,
    required String description,
    required Map<String, dynamic> prefill,
  }) {
    // Create a payment URL that can be opened in webview
    // Using Android emulator localhost mapping
    final baseUrl = 'http://10.0.2.2:5001'; // Android emulator localhost
    print('🌐 Base URL: $baseUrl');

    // Alternative URLs for different environments:
    // final baseUrl = 'http://10.0.2.2:5001'; // Android emulator localhost
    // final baseUrl = 'http://localhost:5001'; // For iOS simulator
    // final baseUrl = 'https://ebec5672436f.ngrok-free.app'; // For ngrok (if available)
    final params = {
      'order_id': orderId,
      'amount': amount.toString(),
      'currency': currency,
      'description': description,
      'name': prefill['name'] ?? '',
      'email': prefill['email'] ?? '',
      'contact': prefill['contact'] ?? '',
    };

    final queryString = params.entries
        .map(
          (e) =>
              '${Uri.encodeComponent(e.key)}=${Uri.encodeComponent(e.value)}',
        )
        .join('&');

    return '$baseUrl/api/payment/webview?$queryString';
  }

  String _getBankName(String bankCode) {
    final bankMap = {
      'HDFC': 'HDFC Bank',
      'ICIC': 'ICICI Bank',
      'SBIN': 'State Bank of India',
      'UTIB': 'Axis Bank',
      'KKBK': 'Kotak Mahindra Bank',
      'YESB': 'Yes Bank',
      'RATN': 'RBL Bank',
      'INDB': 'Indusind Bank',
      'FDRL': 'Federal Bank',
      'KARB': 'Karnataka Bank',
      'SIBL': 'South Indian Bank',
      'TMBL': 'Tamilnadu Mercantile Bank',
      'KVBL': 'Karur Vysya Bank',
      'CIUB': 'City Union Bank',
      'DCBL': 'DCB Bank',
      'BDBL': 'Bandhan Bank',
      'ESAF': 'ESAF Small Finance Bank',
      'ESFB': 'Equitas Small Finance Bank',
      'JSFB': 'Jana Small Finance Bank',
      'SURY': 'Suryoday Small Finance Bank',
      'NESF': 'North East Small Finance Bank',
      'AUBL': 'AU Small Finance Bank',
      'AIRP': 'Airtel Payments Bank',
      'NSPB': 'NSDL Payments Bank',
      'BARB_R': 'Bank of Baroda - Retail',
      'BKID': 'Bank of India',
      'MAHB': 'Bank of Maharashtra',
      'CNRB': 'Canara Bank',
      'CBIN': 'Central Bank of India',
      'IDIB': 'Indian Bank',
      'IOBA': 'Indian Overseas Bank',
      'PUNB_R': 'Punjab National Bank - Retail',
      'PSIB': 'Punjab & Sind Bank',
      'UBIN': 'Union Bank of India',
      'UCBA': 'UCO Bank',
      'UTBI': 'United Bank of India',
      'ORBC': 'Oriental Bank of Commerce',
      'CORP': 'Corporation Bank',
      'SYNB': 'Syndicate Bank',
      'SBBJ': 'State Bank of Bikaner and Jaipur',
      'SBHY': 'State Bank of Hyderabad',
      'SBMY': 'State Bank of Mysore',
      'SBTR': 'State Bank of Travancore',
      'STBP': 'State Bank of Patiala',
      'HSBC': 'HSBC',
      'SCBL': 'Standard Chartered Bank',
      'DEUT': 'Deutsche Bank',
      'IBKL': 'IDBI',
      'IDFB': 'IDFC FIRST Bank',
      'JAKA': 'Jammu and Kashmir Bank',
      'LAVB_R': 'Lakshmi Vilas Bank - Retail',
      'MSNU': 'Mehsana Urban Bank',
      'NKGS': 'NKGSB Co-operative Bank',
      'PMCB': 'Punjab & Maharashtra Co-operative Bank',
      'SRCB': 'Saraswat Co-operative Bank',
      'SVCB': 'Shamrao Vithal Co-operative Bank',
      'TJSB': 'Thane Janata Sahakari Bank',
      'TNSC': 'Tamilnadu State Apex Co-operative Bank',
      'VARA': 'Varachha Co-operative Bank',
      'COSB': 'Cosmos Co-operative Bank',
      'CSBK': 'Catholic Syrian Bank',
      'KCCB': 'Kalupur Commercial Co-operative Bank',
      'KJSB': 'Kalyan Janata Sahakari Bank',
      'BBKM': 'Bank of Bahrain and Kuwait',
      'BKDN': 'Dena Bank',
      'DLXB': 'Dhanlaxmi Bank',
      'DBSS': 'Development Bank of Singapore',
    };

    return bankMap[bankCode] ?? 'Unknown Bank';
  }

  void dispose() {
    _razorpay.clear();
  }
}
