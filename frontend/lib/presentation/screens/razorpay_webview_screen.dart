import 'package:flutter/material.dart';
import 'package:webview_flutter/webview_flutter.dart';
import '../../theme/app_theme.dart';

class RazorpayWebviewScreen extends StatefulWidget {
  final String paymentUrl;
  final String orderId;
  final Function(String paymentId, String orderId, String signature)? onSuccess;
  final Function(String error)? onError;
  final VoidCallback? onCancel;

  const RazorpayWebviewScreen({
    super.key,
    required this.paymentUrl,
    required this.orderId,
    this.onSuccess,
    this.onError,
    this.onCancel,
  });

  @override
  State<RazorpayWebviewScreen> createState() => _RazorpayWebviewScreenState();
}

class _RazorpayWebviewScreenState extends State<RazorpayWebviewScreen> {
  late final WebViewController _controller;
  bool _isLoading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _initializeWebView();
  }

  void _initializeWebView() {
    print('🌐 Initializing WebView with URL: ${widget.paymentUrl}');
    _controller =
        WebViewController()
          ..setJavaScriptMode(JavaScriptMode.unrestricted)
          ..setUserAgent(
            'Mozilla/5.0 (Linux; Android 10; Mobile) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/91.0.4472.120 Mobile Safari/537.36',
          )
          ..enableZoom(true)
          ..setBackgroundColor(Colors.white)
          ..setNavigationDelegate(
            NavigationDelegate(
              onProgress: (int progress) {
                // Update loading progress
              },
              onPageStarted: (String url) {
                setState(() {
                  _isLoading = true;
                  _error = null;
                });
              },
              onPageFinished: (String url) {
                setState(() {
                  _isLoading = false;
                });
              },
              onWebResourceError: (WebResourceError error) {
                setState(() {
                  _isLoading = false;
                  if (error.description.contains('SSL') ||
                      error.description.contains('handshake')) {
                    _error =
                        'SSL connection error. Please check your internet connection and try again.';
                  } else if (error.description.contains('name_not_resolved') ||
                      error.description.contains(
                        'net::ERR_NAME_NOT_RESOLVED',
                      )) {
                    _error =
                        'Cannot connect to server. Please check your internet connection and try again.';
                  } else if (error.description.contains('connection_refused') ||
                      error.description.contains(
                        'net::ERR_CONNECTION_REFUSED',
                      )) {
                    _error =
                        'Server is not responding. Please make sure the backend server is running.';
                  } else if (error.description.contains(
                        'cleartext_not_permitted',
                      ) ||
                      error.description.contains(
                        'net::ERR_CLEARTEXT_NOT_PERMITTED',
                      )) {
                    _error =
                        'HTTP connection blocked. Please check network security settings.';
                  } else {
                    _error = 'Network error: ${error.description}';
                  }
                });
                print('🌐 WebView error: ${error.description}');
              },
              onNavigationRequest: (NavigationRequest request) {
                print('🌐 Navigation request: ${request.url}');
                // Handle payment success/failure URLs
                if (request.url.contains('payment_success') ||
                    request.url.contains('payment_cancelled') ||
                    request.url.contains('payment_failed')) {
                  _handlePaymentResult(request.url);
                  return NavigationDecision.prevent;
                }
                return NavigationDecision.navigate;
              },
            ),
          )
          ..loadRequest(Uri.parse(widget.paymentUrl));
  }

  void _handlePaymentResult(String url) {
    print('🌐 Handling payment result URL: $url');

    // Check if this is a success URL
    if (url.contains('payment_success')) {
      // Extract payment details from URL parameters
      final uri = Uri.parse(url);
      final paymentId = uri.queryParameters['razorpay_payment_id'] ?? '';
      final signature = uri.queryParameters['razorpay_signature'] ?? '';

      print('🌐 Payment success - ID: $paymentId, Signature: $signature');

      if (paymentId.isNotEmpty) {
        widget.onSuccess?.call(paymentId, widget.orderId, signature);
        Navigator.of(context).pop();
      }
    } else if (url.contains('payment_failed') ||
        url.contains('payment_cancelled')) {
      print('🌐 Payment failed or cancelled');
      final uri = Uri.parse(url);
      final error =
          uri.queryParameters['error'] ?? 'Payment was cancelled or failed';
      widget.onError?.call(error);
      Navigator.of(context).pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            SizedBox(
              height: 40,
              width: 40,
              child: Image.asset('assets/app_logo.png', fit: BoxFit.contain),
            ),
            const SizedBox(width: 12),
            const Text('Payment Gateway'),
          ],
        ),
        backgroundColor: AppTheme.primaryColor,
        foregroundColor: Colors.white,
        leading: IconButton(
          icon: const Icon(Icons.close),
          onPressed: () {
            widget.onCancel?.call();
            Navigator.of(context).pop();
          },
        ),
      ),
      body: Stack(
        children: [
          if (_error != null)
            Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.error_outline,
                    size: 64,
                    color: AppTheme.errorColor,
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'Payment Error',
                    style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                      color: AppTheme.errorColor,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    _error!,
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: AppTheme.textSecondary,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 24),
                  ElevatedButton(
                    onPressed: () {
                      setState(() {
                        _error = null;
                      });
                      _controller.loadRequest(Uri.parse(widget.paymentUrl));
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppTheme.primaryColor,
                      foregroundColor: Colors.white,
                    ),
                    child: const Text('Retry'),
                  ),
                ],
              ),
            )
          else
            WebViewWidget(controller: _controller),
          if (_isLoading)
            Container(
              color: Colors.white,
              child: Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    CircularProgressIndicator(
                      valueColor: AlwaysStoppedAnimation<Color>(
                        AppTheme.primaryColor,
                      ),
                    ),
                    const SizedBox(height: 16),
                    Text(
                      'Loading payment gateway...',
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: AppTheme.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }
}
