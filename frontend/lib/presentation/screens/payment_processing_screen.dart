import 'dart:async';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../data/models/payment_entity.dart';
import '../../data/models/payment_method_entity.dart';
import '../../data/models/customer_entity.dart';
import '../providers/payment_provider.dart';
import '../../theme/app_theme.dart';

class PaymentProcessingScreen extends StatefulWidget {
  final String orderId;
  final int amount;
  final String currency;
  final PaymentMethodEntity paymentMethod;
  final CustomerEntity? customer;
  final Function(PaymentEntity) onPaymentComplete;
  final Function(String) onPaymentError;

  const PaymentProcessingScreen({
    super.key,
    required this.orderId,
    required this.amount,
    required this.currency,
    required this.paymentMethod,
    this.customer,
    required this.onPaymentComplete,
    required this.onPaymentError,
  });

  @override
  State<PaymentProcessingScreen> createState() =>
      _PaymentProcessingScreenState();
}

class _PaymentProcessingScreenState extends State<PaymentProcessingScreen>
    with WidgetsBindingObserver {
  StreamSubscription<PaymentEntity>? _statusSubscription;
  PaymentEntity? _currentPayment;
  String _statusMessage = 'Initializing payment...';

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _startPaymentProcessing();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // Check if we're returning from WebView and payment might be complete
    _checkPaymentStatusOnResume();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    super.didChangeAppLifecycleState(state);
    if (state == AppLifecycleState.resumed) {
      // App came back to foreground, check payment status
      _checkPaymentStatusOnResume();
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _statusSubscription?.cancel();
    super.dispose();
  }

  Future<void> _checkPaymentStatusOnResume() async {
    // Only check if we have a current payment and it's not in a final state
    if (_currentPayment != null &&
        _currentPayment!.status != 'captured' &&
        _currentPayment!.status != 'failed' &&
        _currentPayment!.status != 'cancelled') {
      print('🔄 Checking payment status on resume...');
      final paymentProvider = Provider.of<PaymentProvider>(
        context,
        listen: false,
      );

      try {
        // Get fresh payment status
        await paymentProvider.getPaymentStatus(_currentPayment!.id);

        if (paymentProvider.currentPayment != null) {
          final updatedPayment = paymentProvider.currentPayment!;
          print('🔄 Updated payment status: ${updatedPayment.status}');

          setState(() {
            _currentPayment = updatedPayment;
            _statusMessage = _getStatusMessage(updatedPayment.status);
          });

          // If payment is in final state, complete the flow
          if (updatedPayment.status == 'captured' ||
              updatedPayment.status == 'failed' ||
              updatedPayment.status == 'cancelled') {
            _statusSubscription?.cancel();
            widget.onPaymentComplete(updatedPayment);
          }
        }
      } catch (e) {
        print('❌ Error checking payment status on resume: $e');
      }
    }
  }

  Future<void> _startPaymentProcessing() async {
    final paymentProvider = Provider.of<PaymentProvider>(
      context,
      listen: false,
    );

    try {
      // Create payment
      await paymentProvider.createPayment(
        orderId: widget.orderId,
        amount: widget.amount,
        currency: widget.currency,
        paymentMethod: widget.paymentMethod,
        customer: widget.customer,
      );

      if (paymentProvider.error != null) {
        widget.onPaymentError(paymentProvider.error!);
        return;
      }

      _currentPayment = paymentProvider.currentPayment;
      _statusMessage = 'Payment created. Processing...';

      // Check if this is a hosted payment (UPI, Net Banking, Wallet)
      if (_isHostedPayment(widget.paymentMethod.type)) {
        await _handleHostedPayment();
      } else {
        // For direct payments (cards), start watching status
        _startStatusWatching();
      }
    } catch (e) {
      widget.onPaymentError('Failed to start payment: $e');
    }
  }

  bool _isHostedPayment(String method) {
    return ['upi', 'netbanking', 'wallet'].contains(method);
  }

  Future<void> _handleHostedPayment() async {
    try {
      // Get the payment link from the response
      final paymentData = _currentPayment?.metadata;
      final shortUrl = paymentData?['short_url'] as String?;
      final hostedUrl = paymentData?['hosted_url'] as String?;

      if (shortUrl == null && hostedUrl == null) {
        widget.onPaymentError('No payment link received');
        return;
      }

      // Update status message
      setState(() {
        _statusMessage = 'Redirecting to payment page...';
      });

      // Launch the payment URL
      final url = shortUrl ?? hostedUrl!;
      final uri = Uri.parse(url);

      if (await canLaunchUrl(uri)) {
        await launchUrl(uri, mode: LaunchMode.externalApplication);

        // Update status message
        setState(() {
          _statusMessage = 'Please complete payment in the opened page...';
        });

        // Start watching for payment completion
        _startStatusWatching();
      } else {
        widget.onPaymentError('Unable to open payment page');
      }
    } catch (e) {
      widget.onPaymentError('Failed to open payment page: $e');
    }
  }

  void _startStatusWatching() {
    final paymentProvider = Provider.of<PaymentProvider>(
      context,
      listen: false,
    );
    _statusSubscription = paymentProvider
        .watchPaymentStatus(_currentPayment!.id)
        .listen(
          (payment) {
            setState(() {
              _currentPayment = payment;
              _statusMessage = _getStatusMessage(payment.status);
            });

            // Check if payment is in final state
            if (payment.status == 'captured' ||
                payment.status == 'failed' ||
                payment.status == 'cancelled') {
              _statusSubscription?.cancel();
              widget.onPaymentComplete(payment);
            }
          },
          onError: (error) {
            widget.onPaymentError('Payment processing error: $error');
          },
        );
  }

  String _getStatusMessage(String status) {
    switch (status) {
      case 'created':
        return 'Payment created. Processing...';
      case 'authorized':
        return 'Payment authorized. Capturing...';
      case 'captured':
        return 'Payment successful!';
      case 'failed':
        return 'Payment failed.';
      case 'cancelled':
        return 'Payment cancelled.';
      default:
        return 'Processing payment...';
    }
  }

  Color _getStatusColor(String status) {
    switch (status) {
      case 'created':
      case 'authorized':
        return Colors.blue;
      case 'captured':
        return Colors.green;
      case 'failed':
      case 'cancelled':
        return Colors.red;
      default:
        return Colors.orange;
    }
  }

  IconData _getStatusIcon(String status) {
    switch (status) {
      case 'created':
      case 'authorized':
        return Icons.hourglass_empty;
      case 'captured':
        return Icons.check_circle;
      case 'failed':
      case 'cancelled':
        return Icons.error;
      default:
        return Icons.payment;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Image.asset('assets/app_logo.png', height: 52, width: 52),
            const SizedBox(width: 12),
            const Text('Processing Payment'),
          ],
        ),
        backgroundColor: AppTheme.primaryColor,
        foregroundColor: Colors.white,
        automaticallyImplyLeading: false,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // Status Icon
            Container(
              width: 120,
              height: 120,
              decoration: BoxDecoration(
                color:
                    _currentPayment != null
                        ? _getStatusColor(
                          _currentPayment!.status,
                        ).withOpacity(0.1)
                        : Colors.blue.withOpacity(0.1),
                shape: BoxShape.circle,
              ),
              child: Icon(
                _currentPayment != null
                    ? _getStatusIcon(_currentPayment!.status)
                    : Icons.payment,
                size: 60,
                color:
                    _currentPayment != null
                        ? _getStatusColor(_currentPayment!.status)
                        : Colors.blue,
              ),
            ),
            const SizedBox(height: 32),

            // Status Message
            Text(
              _statusMessage,
              style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                color:
                    _currentPayment != null
                        ? _getStatusColor(_currentPayment!.status)
                        : Colors.blue,
                fontWeight: FontWeight.bold,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 16),

            // Payment Details
            if (_currentPayment != null) ...[
              Card(
                elevation: 2,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    children: [
                      _buildDetailRow(
                        'Amount',
                        '₹${(widget.amount / 100).toStringAsFixed(2)}',
                      ),
                      _buildDetailRow('Currency', widget.currency),
                      _buildDetailRow(
                        'Method',
                        widget.paymentMethod.type.toUpperCase(),
                      ),
                      _buildDetailRow(
                        'Status',
                        _currentPayment!.status.toUpperCase(),
                      ),
                      if (_currentPayment!.failedReason != null)
                        _buildDetailRow(
                          'Error',
                          _currentPayment!.failedReason!,
                        ),
                    ],
                  ),
                ),
              ),
            ],

            const SizedBox(height: 32),

            // Progress Indicator
            if (_currentPayment == null ||
                (_currentPayment!.status != 'captured' &&
                    _currentPayment!.status != 'failed' &&
                    _currentPayment!.status != 'cancelled'))
              const CircularProgressIndicator(),

            const SizedBox(height: 32),

            // Action Buttons
            if (_currentPayment == null ||
                (_currentPayment!.status != 'captured' &&
                    _currentPayment!.status != 'failed' &&
                    _currentPayment!.status != 'cancelled'))
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  TextButton(
                    onPressed: () {
                      _statusSubscription?.cancel();
                      Navigator.of(context).pop();
                    },
                    child: const Text('Cancel Payment'),
                  ),
                  ElevatedButton(
                    onPressed: _checkPaymentStatusOnResume,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppTheme.primaryColor,
                      foregroundColor: Colors.white,
                    ),
                    child: const Text('Check Status'),
                  ),
                ],
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildDetailRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: const TextStyle(fontWeight: FontWeight.w500)),
          Text(value, style: TextStyle(color: Colors.grey[600])),
        ],
      ),
    );
  }
}
