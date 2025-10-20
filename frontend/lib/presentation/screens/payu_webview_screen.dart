import 'package:flutter/material.dart';
import 'package:webview_flutter/webview_flutter.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../theme/app_theme.dart';

class PayuWebviewScreen extends StatefulWidget {
  final String paymentUrl;
  final Map<String, dynamic> paymentData;
  final String transactionId;
  final Function(String paymentId, String orderId, String signature)? onSuccess;
  final Function(String error)? onError;

  const PayuWebviewScreen({
    Key? key,
    required this.paymentUrl,
    required this.paymentData,
    required this.transactionId,
    this.onSuccess,
    this.onError,
  }) : super(key: key);

  @override
  State<PayuWebviewScreen> createState() => _PayuWebviewScreenState();
}

class _PayuWebviewScreenState extends State<PayuWebviewScreen> {
  late WebViewController _controller;
  bool _isLoading = true;
  String? _error;
  bool _paymentCompleted = false;
  bool _formSubmitted = false;
  bool _isInitialLoad = true;

  @override
  void initState() {
    super.initState();
    _initializeWebView();
    // Load the payment URL after WebView is initialized
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadPaymentUrl();
    });
  }

  Future<void> _loadPaymentUrl() async {
    try {
      print('🌐 Loading PayU URL: ${widget.paymentUrl}');
      await _controller.loadRequest(Uri.parse(widget.paymentUrl));
    } catch (e) {
      print('❌ Error loading PayU URL: $e');
      setState(() {
        _error = 'Failed to load payment page: $e';
      });
    }
  }

  void _initializeWebView() {
    _controller =
        WebViewController()
          ..setJavaScriptMode(JavaScriptMode.unrestricted)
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
                print('🌐 PayU WebView - Page started: $url');
              },
              onPageFinished: (String url) {
                setState(() {
                  _isLoading = false;
                });
                print('🌐 PayU WebView - Page finished: $url');

                // Only handle page finished for initial load or external URLs
                if (_isInitialLoad || !url.startsWith('data:')) {
                  _handlePageFinished(url);
                  _isInitialLoad = false;
                }
              },
              onWebResourceError: (WebResourceError error) {
                setState(() {
                  _isLoading = false;
                  _error = 'WebView Error: ${error.description}';
                });
                print('❌ PayU WebView Error: ${error.description}');
              },
              onNavigationRequest: (NavigationRequest request) {
                print('🌐 PayU WebView - Navigation request: ${request.url}');
                return _handleNavigationRequest(request.url);
              },
            ),
          );
  }

  NavigationDecision _handleNavigationRequest(String url) {
    print('🔍 PayU WebView - Handling navigation: $url');

    // Handle PayU success/failure URLs
    if (url.contains('success') || url.contains('SUCCESS')) {
      _handlePaymentSuccess(url);
      return NavigationDecision.prevent;
    }

    if (url.contains('failure') ||
        url.contains('FAILURE') ||
        url.contains('cancel')) {
      _handlePaymentFailure(url);
      return NavigationDecision.prevent;
    }

    // Handle UPI app deep links
    if (url.startsWith('upi://') || url.startsWith('intent://')) {
      _launchUpiApp(url);
      return NavigationDecision.prevent;
    }

    // Handle external URLs (like PayU payment page)
    if (url.startsWith('https://test.payu.in') ||
        url.startsWith('https://secure.payu.in') ||
        url.startsWith('https://www.payu.in') ||
        url.startsWith('https://payu.in')) {
      // Allow navigation to PayU domains
      print('🌐 Allowing navigation to PayU: $url');
      return NavigationDecision.navigate;
    }

    // Block other external URLs to prevent navigation away
    if (url.startsWith('http://') || url.startsWith('https://')) {
      print('🚫 Blocking external URL: $url');
      return NavigationDecision.prevent;
    }

    // Allow normal navigation for data URLs and other safe URLs
    return NavigationDecision.navigate;
  }

  void _handlePageFinished(String url) {
    print('🔍 _handlePageFinished called with URL: $url');
    print(
      '🔍 _formSubmitted: $_formSubmitted, _isInitialLoad: $_isInitialLoad',
    );

    // Handle data URLs (HTML forms that auto-submit via POST)
    if (!_formSubmitted && url.startsWith('data:')) {
      _formSubmitted = true;
      print('🚀 HTML form loaded, will auto-submit via POST...');

      // The HTML form will auto-submit via POST, so we just wait
      // No need to inject JavaScript as the form auto-submits
    }

    // Handle PayU payment page after POST submission
    if (url.startsWith('https://test.payu.in') ||
        url.startsWith('https://secure.payu.in') ||
        url.startsWith('https://payu.in')) {
      print('🌐 PayU payment page loaded successfully after POST submission');
      setState(() {
        _isLoading = false;
      });
    }
  }

  void _handlePaymentSuccess(String url) {
    print('✅ PayU Payment Success: $url');
    setState(() {
      _paymentCompleted = true;
    });

    // Extract payment details from URL or make API call
    _extractPaymentDetails(url, 'success');
  }

  void _handlePaymentFailure(String url) {
    print('❌ PayU Payment Failure: $url');
    setState(() {
      _paymentCompleted = true;
    });

    // Extract error details from URL
    _extractPaymentDetails(url, 'failure');
  }

  void _extractPaymentDetails(String url, String status) {
    try {
      final uri = Uri.parse(url);
      final params = uri.queryParameters;

      String? paymentId = params['txnid'] ?? params['payment_id'];
      String orderId = params['order_id'] ?? widget.transactionId;
      String? signature = params['hash'] ?? params['signature'];

      if (status == 'success' && paymentId != null) {
        widget.onSuccess?.call(paymentId, orderId, signature ?? '');
      } else {
        widget.onError?.call(
          params['error'] ?? params['message'] ?? 'Payment failed',
        );
      }
    } catch (e) {
      print('❌ Error extracting payment details: $e');
      if (status == 'success') {
        widget.onSuccess?.call(widget.transactionId, widget.transactionId, '');
      } else {
        widget.onError?.call('Payment processing error');
      }
    }
  }

  Future<void> _launchUpiApp(String upiUrl) async {
    try {
      print('🚀 Launching UPI App: $upiUrl');
      final uri = Uri.parse(upiUrl);

      if (await canLaunchUrl(uri)) {
        await launchUrl(uri, mode: LaunchMode.externalApplication);
      } else {
        // Fallback to browser
        await launchUrl(uri, mode: LaunchMode.externalApplication);
      }
    } catch (e) {
      print('❌ Error launching UPI app: $e');
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Error launching UPI app: $e'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('PayU Payment'),
        backgroundColor: AppTheme.primaryColor,
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: () {
              _controller.reload();
            },
          ),
        ],
      ),
      body: Stack(
        children: [
          if (_error != null)
            _buildErrorWidget()
          else if (_paymentCompleted)
            _buildPaymentCompletedWidget()
          else
            _buildWebView(),
          if (_isLoading) _buildLoadingWidget(),
        ],
      ),
    );
  }

  Widget _buildWebView() {
    return WebViewWidget(controller: _controller);
  }

  Widget _buildLoadingWidget() {
    return Container(
      color: Colors.white,
      child: const Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            CircularProgressIndicator(),
            SizedBox(height: 16),
            Text(
              'Loading PayU Payment Page...',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.w500),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildErrorWidget() {
    return Container(
      padding: const EdgeInsets.all(16),
      child: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.error_outline, size: 64, color: Colors.red),
            const SizedBox(height: 16),
            Text(
              'Payment Error',
              style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                color: Colors.red,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              _error ?? 'An unknown error occurred',
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodyLarge,
            ),
            const SizedBox(height: 16),
            if (_error?.contains('ERR_BLOCKED_BY_ORB') == true)
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.orange.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: Colors.orange),
                ),
                child: Column(
                  children: [
                    const Icon(Icons.info, color: Colors.orange),
                    const SizedBox(height: 8),
                    const Text(
                      'CORS Error Detected',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        color: Colors.orange,
                      ),
                    ),
                    const SizedBox(height: 4),
                    const Text(
                      'This is a common issue with PayU test environment. The payment form will auto-submit to PayU in a new tab.',
                      textAlign: TextAlign.center,
                      style: TextStyle(fontSize: 12),
                    ),
                  ],
                ),
              ),
            const SizedBox(height: 24),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                ElevatedButton(
                  onPressed: () {
                    setState(() {
                      _error = null;
                      _isLoading = true;
                    });
                    _controller.reload();
                  },
                  child: const Text('Retry'),
                ),
                ElevatedButton(
                  onPressed: () {
                    // Open PayU payment page in external browser as fallback
                    _openPayuInBrowser();
                  },
                  style: ElevatedButton.styleFrom(backgroundColor: Colors.blue),
                  child: const Text('Open in Browser'),
                ),
                ElevatedButton(
                  onPressed: () {
                    widget.onError?.call(_error ?? 'Payment failed');
                    Navigator.of(context).pop();
                  },
                  child: const Text('Cancel'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _openPayuInBrowser() async {
    try {
      final uri = Uri.parse(widget.paymentUrl);
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    } catch (e) {
      print('❌ Error opening PayU in browser: $e');
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Error opening browser: $e'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  Widget _buildPaymentCompletedWidget() {
    return Container(
      padding: const EdgeInsets.all(16),
      child: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(
              Icons.check_circle_outline,
              size: 64,
              color: Colors.green,
            ),
            const SizedBox(height: 16),
            Text(
              'Payment Completed',
              style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                color: Colors.green,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            const Text(
              'Please wait while we process your payment...',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 16),
            ),
            const SizedBox(height: 24),
            ElevatedButton(
              onPressed: () {
                Navigator.of(context).pop();
              },
              child: const Text('Continue'),
            ),
          ],
        ),
      ),
    );
  }
}
