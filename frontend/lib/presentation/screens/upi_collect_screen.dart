import 'package:flutter/material.dart';
import '../../core/payment_gateway/payment_gateway_interface.dart';
import '../../data/services/upi_collect_service.dart';
import '../../data/models/upi_collect_request.dart';
import '../../data/models/upi_collect_response.dart';
import '../../data/models/vpa_validation_response.dart';
import '../../di/injection_container.dart' as di;
import 'payu_webview_screen.dart';

class UpiCollectScreen extends StatefulWidget {
  const UpiCollectScreen({Key? key}) : super(key: key);

  @override
  State<UpiCollectScreen> createState() => _UpiCollectScreenState();
}

class _UpiCollectScreenState extends State<UpiCollectScreen> {
  final _vpaController = TextEditingController();
  final _amountController = TextEditingController(text: '100');
  final _descriptionController = TextEditingController(text: 'UPI Payment');
  PaymentGatewayType? _selectedGateway;

  // State for results
  VpaValidationResponse? _vpaValidationResult;
  UpiCollectResponse? _upiCollectResult;
  bool _isLoading = false;
  String? _error;

  @override
  void dispose() {
    _vpaController.dispose();
    _amountController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('UPI Collect'),
        backgroundColor: Colors.blue[600],
        foregroundColor: Colors.white,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Gateway Selection
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Select Payment Gateway:',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 10),
                    Wrap(
                      spacing: 10,
                      runSpacing: 10,
                      children:
                          PaymentGatewayType.values.map((gateway) {
                            final isSelected = _selectedGateway == gateway;
                            return ChoiceChip(
                              label: Text(_getGatewayName(gateway)),
                              selected: isSelected,
                              onSelected: (selected) {
                                if (selected) {
                                  setState(() {
                                    _selectedGateway = gateway;
                                  });
                                }
                              },
                              selectedColor: _getGatewayColor(
                                gateway,
                              ).withOpacity(0.7),
                              backgroundColor: Colors.grey[200],
                              labelStyle: TextStyle(
                                color:
                                    isSelected ? Colors.white : Colors.black87,
                                fontWeight: FontWeight.bold,
                              ),
                              avatar: Icon(
                                _getGatewayIcon(gateway),
                                color:
                                    isSelected
                                        ? Colors.white
                                        : _getGatewayColor(gateway),
                              ),
                            );
                          }).toList(),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 20),

            // VPA Input
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Enter UPI ID (VPA)',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 10),
                    TextField(
                      controller: _vpaController,
                      decoration: const InputDecoration(
                        hintText: 'e.g., test@upi, user@paytm',
                        border: OutlineInputBorder(),
                        prefixIcon: Icon(Icons.person),
                      ),
                      keyboardType: TextInputType.emailAddress,
                    ),
                    const SizedBox(height: 10),
                    ElevatedButton.icon(
                      onPressed: _validateVpa,
                      icon: const Icon(Icons.verified_user),
                      label: const Text('Validate VPA'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.green,
                        foregroundColor: Colors.white,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 20),

            // Payment Details
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Payment Details',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 15),
                    Row(
                      children: [
                        Expanded(
                          child: TextField(
                            controller: _amountController,
                            decoration: const InputDecoration(
                              labelText: 'Amount (₹)',
                              border: OutlineInputBorder(),
                              prefixIcon: Icon(Icons.currency_rupee),
                            ),
                            keyboardType: TextInputType.number,
                          ),
                        ),
                        const SizedBox(width: 10),
                        const Text(
                          'paise',
                          style: TextStyle(fontSize: 12, color: Colors.grey),
                        ),
                      ],
                    ),
                    const SizedBox(height: 15),
                    TextField(
                      controller: _descriptionController,
                      decoration: const InputDecoration(
                        labelText: 'Description',
                        border: OutlineInputBorder(),
                        prefixIcon: Icon(Icons.description),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 20),

            // Action Buttons
            Row(
              children: [
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed:
                        _selectedGateway != null ? _createCollectRequest : null,
                    icon: const Icon(Icons.send),
                    label: const Text('Create Collect Request'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.blue,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 15),
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: _clearForm,
                    icon: const Icon(Icons.clear),
                    label: const Text('Clear'),
                    style: OutlinedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 15),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),

            // Status Display
            if (_isLoading)
              const Center(
                child: Card(
                  child: Padding(
                    padding: EdgeInsets.all(20.0),
                    child: Column(
                      children: [
                        CircularProgressIndicator(),
                        SizedBox(height: 10),
                        Text('Processing...'),
                      ],
                    ),
                  ),
                ),
              ),

            if (_error != null)
              Card(
                color: Colors.red[50],
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    children: [
                      const Icon(Icons.error, color: Colors.red, size: 30),
                      const SizedBox(height: 10),
                      Text(
                        'Error: $_error',
                        style: const TextStyle(color: Colors.red),
                        textAlign: TextAlign.center,
                      ),
                    ],
                  ),
                ),
              ),

            if (_vpaValidationResult != null)
              Card(
                color:
                    _vpaValidationResult!.isValid
                        ? Colors.green[50]
                        : Colors.orange[50],
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    children: [
                      Icon(
                        _vpaValidationResult!.isValid
                            ? Icons.check_circle
                            : Icons.warning,
                        color:
                            _vpaValidationResult!.isValid
                                ? Colors.green
                                : Colors.orange,
                        size: 30,
                      ),
                      const SizedBox(height: 10),
                      Text(
                        _vpaValidationResult!.isValid
                            ? 'VPA is Valid'
                            : 'VPA is Invalid',
                        style: TextStyle(
                          color:
                              _vpaValidationResult!.isValid
                                  ? Colors.green[700]
                                  : Colors.orange[700],
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      if (_vpaValidationResult!.payerName != null)
                        Text(
                          'Payer: ${_vpaValidationResult!.payerName}',
                          style: const TextStyle(fontSize: 14),
                        ),
                    ],
                  ),
                ),
              ),

            if (_upiCollectResult != null)
              Card(
                color: Colors.blue[50],
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    children: [
                      const Icon(Icons.payment, color: Colors.blue, size: 30),
                      const SizedBox(height: 10),
                      Text(
                        'Collect Request Created',
                        style: TextStyle(
                          color: Colors.blue[700],
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 10),
                      Text(
                        'Transaction ID: ${_upiCollectResult!.transactionId}',
                      ),
                      Text('Status: ${_upiCollectResult!.status}'),
                      if (_upiCollectResult!.collectUrl != null)
                        Text('Collect URL: ${_upiCollectResult!.collectUrl}'),
                      const SizedBox(height: 15),
                      Row(
                        children: [
                          Expanded(
                            child: ElevatedButton.icon(
                              onPressed: _checkPaymentStatus,
                              icon: const Icon(Icons.refresh),
                              label: const Text('Check Status'),
                              style: ElevatedButton.styleFrom(
                                backgroundColor: Colors.green,
                                foregroundColor: Colors.white,
                              ),
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: ElevatedButton.icon(
                              onPressed:
                                  _upiCollectResult!.collectUrl != null
                                      ? _redirectToPayment
                                      : null,
                              icon: const Icon(Icons.open_in_browser),
                              label: const Text('Pay Now'),
                              style: ElevatedButton.styleFrom(
                                backgroundColor: Colors.orange,
                                foregroundColor: Colors.white,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  void _validateVpa() async {
    if (_vpaController.text.isEmpty) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Please enter a VPA')));
      return;
    }

    if (_selectedGateway == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please select a payment gateway')),
      );
      return;
    }

    setState(() {
      _isLoading = true;
      _error = null;
    });

    try {
      final upiCollectService = di.sl<UpiCollectService>();
      final result = await upiCollectService.validateVpa(
        _vpaController.text.trim(),
        gateway: _selectedGateway!,
      );

      setState(() {
        _vpaValidationResult = result;
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _error = 'VPA validation failed: $e';
        _isLoading = false;
      });
    }
  }

  void _createCollectRequest() async {
    if (_vpaController.text.isEmpty) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Please enter a VPA')));
      return;
    }

    if (_amountController.text.isEmpty) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Please enter an amount')));
      return;
    }

    if (_selectedGateway == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please select a payment gateway')),
      );
      return;
    }

    final amount = int.tryParse(_amountController.text);
    if (amount == null || amount <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please enter a valid amount')),
      );
      return;
    }

    setState(() {
      _isLoading = true;
      _error = null;
    });

    try {
      final upiCollectService = di.sl<UpiCollectService>();
      final request = UpiCollectRequest(
        vpa: _vpaController.text.trim(),
        amount: amount * 100, // Convert to paise
        currency: 'INR',
        description: _descriptionController.text.trim(),
      );

      final result = await upiCollectService.createUpiCollectRequest(
        request,
        gateway: _selectedGateway!,
      );

      setState(() {
        _upiCollectResult = result;
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _error = 'Collect request failed: $e';
        _isLoading = false;
      });
    }
  }

  void _checkPaymentStatus() async {
    if (_upiCollectResult?.transactionId == null) return;

    setState(() {
      _isLoading = true;
      _error = null;
    });

    try {
      final upiCollectService = di.sl<UpiCollectService>();
      final result = await upiCollectService.getUpiCollectStatus(
        _upiCollectResult!.transactionId!,
        gateway: _selectedGateway!,
      );

      setState(() {
        _upiCollectResult = result;
        _isLoading = false;
      });

      // Show status update
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Payment Status: ${result.status}'),
          backgroundColor: result.success ? Colors.green : Colors.orange,
        ),
      );
    } catch (e) {
      setState(() {
        _error = 'Failed to check payment status: $e';
        _isLoading = false;
      });
    }
  }

  void _redirectToPayment() async {
    if (_upiCollectResult?.collectUrl == null) return;

    try {
      // Handle different gateways
      if (_selectedGateway == PaymentGatewayType.payu) {
        await _handlePayUPayment();
      } else {
        await _handleRazorpayPayment();
      }
    } catch (e) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Error opening payment: $e')));
    }
  }

  Future<void> _handlePayUPayment() async {
    if (_upiCollectResult?.transactionId == null) return;

    try {
      setState(() {
        _isLoading = true;
        _error = null;
      });

      final upiCollectService = di.sl<UpiCollectService>();
      final request = UpiCollectRequest(
        vpa: _vpaController.text.trim(),
        amount: int.tryParse(_amountController.text) ?? 100 * 100,
        currency: 'INR',
        description: _descriptionController.text.trim(),
      );

      // Get PayU payment data
      final payuData = await upiCollectService.redirectToPayUPayment(
        request: request,
        transactionId: _upiCollectResult!.transactionId!,
        customerName: 'Test Customer',
        customerEmail: 'test@example.com',
        customerPhone: '9999999999',
      );

      if (payuData['success'] == true) {
        // Navigate to PayU WebView
        await Navigator.of(context).push<Map<String, dynamic>>(
          MaterialPageRoute(
            builder:
                (context) => PayuWebviewScreen(
                  paymentUrl: payuData['payment_url'],
                  paymentData: payuData['payment_data'],
                  transactionId: payuData['transaction_id'],
                  onSuccess: (paymentId, orderId, signature) {
                    setState(() {
                      _upiCollectResult = UpiCollectResponse(
                        success: true,
                        paymentId: paymentId,
                        orderId: orderId,
                        transactionId: orderId,
                        amount: request.amount,
                        currency: request.currency,
                        description: request.description,
                        status: 'success',
                        payerVpa: request.vpa,
                        message: 'Payment successful',
                        gateway: 'payu',
                      );
                      _isLoading = false;
                    });

                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('Payment completed successfully!'),
                        backgroundColor: Colors.green,
                      ),
                    );
                  },
                  onError: (error) {
                    setState(() {
                      _error = 'Payment failed: $error';
                      _isLoading = false;
                    });

                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text('Payment failed: $error'),
                        backgroundColor: Colors.red,
                      ),
                    );
                  },
                ),
          ),
        );
      } else {
        setState(() {
          _error = payuData['error'] ?? 'PayU payment setup failed';
          _isLoading = false;
        });
      }
    } catch (e) {
      setState(() {
        _error = 'PayU payment error: $e';
        _isLoading = false;
      });
    }
  }

  Future<void> _handleRazorpayPayment() async {
    // Show instructions to user for Razorpay
    showDialog(
      context: context,
      builder:
          (context) => AlertDialog(
            title: const Text('Complete Payment'),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text('Gateway: ${_upiCollectResult!.gateway?.toUpperCase()}'),
                const SizedBox(height: 10),
                const Text(
                  'Please complete the payment in your UPI app or browser.',
                ),
                const SizedBox(height: 10),
                Text('Amount: ₹${_upiCollectResult!.amount / 100}'),
                Text('VPA: ${_upiCollectResult!.payerVpa}'),
              ],
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: const Text('Cancel'),
              ),
              ElevatedButton(
                onPressed: () {
                  Navigator.pop(context);
                  _checkPaymentStatus();
                },
                child: const Text('I\'ve Paid'),
              ),
            ],
          ),
    );
  }

  void _clearForm() {
    _vpaController.clear();
    _amountController.text = '100';
    _descriptionController.text = 'UPI Payment';
    setState(() {
      _selectedGateway = null;
      _vpaValidationResult = null;
      _upiCollectResult = null;
      _error = null;
    });
  }

  String _getGatewayName(PaymentGatewayType type) {
    switch (type) {
      case PaymentGatewayType.razorpay:
        return 'Razorpay';
      case PaymentGatewayType.payu:
        return 'PayU';
      case PaymentGatewayType.phonepe:
        return 'PhonePe';
      case PaymentGatewayType.paytm:
        return 'Paytm';
      case PaymentGatewayType.stripe:
        return 'Stripe';
    }
  }

  Color _getGatewayColor(PaymentGatewayType type) {
    switch (type) {
      case PaymentGatewayType.razorpay:
        return const Color(0xFF00A651);
      case PaymentGatewayType.payu:
        return const Color(0xFF00A651);
      case PaymentGatewayType.phonepe:
        return const Color(0xFF5F259F);
      case PaymentGatewayType.paytm:
        return const Color(0xFF002970);
      case PaymentGatewayType.stripe:
        return const Color(0xFF635BFF);
    }
  }

  IconData _getGatewayIcon(PaymentGatewayType type) {
    switch (type) {
      case PaymentGatewayType.razorpay:
        return Icons.account_balance;
      case PaymentGatewayType.payu:
        return Icons.payment;
      case PaymentGatewayType.phonepe:
        return Icons.phone_android;
      case PaymentGatewayType.paytm:
        return Icons.wallet;
      case PaymentGatewayType.stripe:
        return Icons.credit_card;
    }
  }
}
