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
    print('Payment Success: ${response.paymentId}');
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
    print('Payment Error: ${response.code} - ${response.message}');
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
    Function(PaymentResult)? onSuccess,
    Function(PaymentFailureResponse)? onError,
  }) async {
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
        _razorpay.open(options);
      }
    } catch (e) {
      print('Error processing payment: $e');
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

  void dispose() {
    _razorpay.clear();
  }
}
