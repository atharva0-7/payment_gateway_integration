import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../data/models/payment_entity.dart';
import '../../data/models/payment_method_entity.dart';
import '../../data/models/customer_entity.dart';
import '../providers/payment_provider.dart';
import 'payment_method_screen.dart';
import 'payment_details_screen.dart';
import 'payment_processing_screen.dart';
import 'payment_result_screen.dart';
import 'upi_app_selection_screen.dart';
import '../../theme/app_theme.dart';

class PaymentFlowScreen extends StatefulWidget {
  final int amount;
  final String currency;
  final String receipt;
  final Map<String, dynamic>? notes;

  const PaymentFlowScreen({
    super.key,
    required this.amount,
    required this.currency,
    required this.receipt,
    this.notes,
  });

  @override
  State<PaymentFlowScreen> createState() => _PaymentFlowScreenState();
}

class _PaymentFlowScreenState extends State<PaymentFlowScreen> {
  PaymentMethodEntity? _selectedPaymentMethod;
  CustomerEntity? _customer;
  String? _upiId;

  @override
  void initState() {
    super.initState();
    // Use WidgetsBinding to avoid setState during build
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _initializePayment();
    });
  }

  Future<void> _initializePayment() async {
    final paymentProvider = Provider.of<PaymentProvider>(
      context,
      listen: false,
    );

    // Create order first
    await paymentProvider.createOrder(
      amount: widget.amount,
      currency: widget.currency,
      receipt: widget.receipt,
      notes: widget.notes,
    );

    if (paymentProvider.error != null) {
      _showErrorDialog(paymentProvider.error!);
      return;
    }

    // Navigate to payment method selection
    _navigateToPaymentMethod();
  }

  void _navigateToPaymentMethod() {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder:
            (context) => PaymentMethodScreen(
              onMethodSelected: (method) {
                setState(() {
                  _selectedPaymentMethod = method;
                });
                _navigateToPaymentDetails();
              },
            ),
      ),
    );
  }

  void _navigateToPaymentDetails() {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder:
            (context) => PaymentDetailsScreen(
              paymentMethod: _selectedPaymentMethod!,
              onDetailsSubmitted: (customer, upiId) {
                print('🔍 Payment Flow - UPI ID received: $upiId');
                setState(() {
                  _customer = customer;
                  _upiId = upiId;
                });
                _processPayment();
              },
            ),
      ),
    );
  }

  Future<void> _processPayment() async {
    final paymentProvider = Provider.of<PaymentProvider>(
      context,
      listen: false,
    );

    if (paymentProvider.currentOrder == null) {
      _showErrorDialog('No order found. Please try again.');
      return;
    }

    // Check if this is UPI payment
    if (_selectedPaymentMethod!.type == 'upi') {
      _navigateToUpiAppSelection();
    } else {
      _navigateToProcessing();
    }
  }

  void _navigateToUpiAppSelection() {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder:
            (context) => UpiAppSelectionScreen(
              orderId:
                  Provider.of<PaymentProvider>(
                    context,
                    listen: false,
                  ).currentOrder!.id,
              amount: widget.amount,
              currency: widget.currency,
              upiId: _upiId ?? 'test@upi',
              customerName: _customer?.name ?? 'Customer',
              onPaymentComplete: (payment) {
                _navigateToResult(payment);
              },
              onPaymentError: (error) {
                _showErrorDialog(error);
              },
            ),
      ),
    );
  }

  void _navigateToProcessing() {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder:
            (context) => PaymentProcessingScreen(
              orderId:
                  Provider.of<PaymentProvider>(
                    context,
                    listen: false,
                  ).currentOrder!.id,
              amount: widget.amount,
              currency: widget.currency,
              paymentMethod: _selectedPaymentMethod!,
              customer: _customer,
              onPaymentComplete: (payment) {
                _navigateToResult(payment);
              },
              onPaymentError: (error) {
                _showErrorDialog(error);
              },
            ),
      ),
    );
  }

  void _navigateToResult(PaymentEntity payment) {
    Navigator.of(context).pushReplacement(
      MaterialPageRoute(
        builder:
            (context) => PaymentResultScreen(
              payment: payment,
              onRetry: () {
                Navigator.of(context).pop();
                _initializePayment();
              },
              onFinish: () {
                Navigator.of(context).pop();
              },
            ),
      ),
    );
  }

  void _showErrorDialog(String error) {
    showDialog(
      context: context,
      builder:
          (context) => AlertDialog(
            title: const Text('Error'),
            content: Text(error),
            actions: [
              TextButton(
                onPressed: () {
                  Navigator.of(context).pop();
                  Navigator.of(context).pop();
                },
                child: const Text('OK'),
              ),
            ],
          ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title:
        // title: Row(
        // mainAxisSize: MainAxisSize.min,
        // children: [
        // Image.asset('assets/app_logo.png', height: 52, width: 52),
        // const SizedBox(width: 12),
        const Text('Payment Flow'),
        // ],
        // ),
        backgroundColor: AppTheme.primaryColor,
        foregroundColor: Colors.white,
      ),
      body: const Center(child: CircularProgressIndicator()),
    );
  }
}
