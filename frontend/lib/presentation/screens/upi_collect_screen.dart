import 'package:flutter/material.dart';
import '../../core/payment_gateway/models/upi_collect_models.dart';
import '../../services/upi_collect_service.dart';
import '../../theme/app_theme.dart';

class UpiCollectScreen extends StatefulWidget {
  final int amount;
  final String currency;
  final String description;

  const UpiCollectScreen({
    super.key,
    required this.amount,
    required this.currency,
    required this.description,
  });

  @override
  State<UpiCollectScreen> createState() => _UpiCollectScreenState();
}

class _UpiCollectScreenState extends State<UpiCollectScreen> {
  final TextEditingController _vpaController = TextEditingController();
  final TextEditingController _customerNameController = TextEditingController();
  bool _isValidatingVpa = false;
  bool _isCreatingCollect = false;
  VpaValidationResponse? _vpaValidationResult;
  UpiCollectResponse? _collectResponse;

  @override
  void dispose() {
    _vpaController.dispose();
    _customerNameController.dispose();
    super.dispose();
  }

  Future<void> _validateVpa() async {
    if (_vpaController.text.trim().isEmpty) {
      _showSnackBar('Please enter a VPA', isError: true);
      return;
    }

    setState(() {
      _isValidatingVpa = true;
      _vpaValidationResult = null;
    });

    try {
      final upiCollectService = getUpiCollectService();
      final result = await upiCollectService.validateVpa(
        _vpaController.text.trim(),
      );

      setState(() {
        _vpaValidationResult = result;
      });

      if (result.success) {
        _customerNameController.text = result.customerName ?? '';
        _showSnackBar('VPA is valid!', isError: false);
      } else {
        _showSnackBar(result.message ?? 'Invalid VPA', isError: true);
      }
    } catch (e) {
      _showSnackBar('VPA validation failed: $e', isError: true);
    } finally {
      setState(() {
        _isValidatingVpa = false;
      });
    }
  }

  Future<void> _createUpiCollect() async {
    if (_vpaController.text.trim().isEmpty) {
      _showSnackBar('Please enter a VPA', isError: true);
      return;
    }

    if (_vpaValidationResult?.success != true) {
      _showSnackBar('Please validate VPA first', isError: true);
      return;
    }

    setState(() {
      _isCreatingCollect = true;
      _collectResponse = null;
    });

    try {
      final upiCollectService = getUpiCollectService();

      final request = UpiCollectRequest(
        vpa: _vpaController.text.trim(),
        amount: widget.amount,
        currency: widget.currency,
        description: widget.description,
        referenceId: 'collect_${DateTime.now().millisecondsSinceEpoch}',
        customerReference:
            _customerNameController.text.trim().isNotEmpty
                ? _customerNameController.text.trim()
                : null,
        expireAt: DateTime.now().add(const Duration(hours: 1)),
      );

      final result = await upiCollectService.createUpiCollectRequest(request);

      setState(() {
        _collectResponse = result;
      });

      if (result.success) {
        _showSnackBar(
          'UPI Collect request created successfully!',
          isError: false,
        );
        _showCollectResult(result);
      } else {
        _showSnackBar(
          result.message ?? 'Failed to create UPI Collect request',
          isError: true,
        );
      }
    } catch (e) {
      _showSnackBar('UPI Collect creation failed: $e', isError: true);
    } finally {
      setState(() {
        _isCreatingCollect = false;
      });
    }
  }

  void _showCollectResult(UpiCollectResponse result) {
    showDialog(
      context: context,
      builder:
          (context) => AlertDialog(
            title: const Text('UPI Collect Created'),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Transaction ID: ${result.upiTransactionId ?? 'N/A'}'),
                const SizedBox(height: 8),
                Text('Reference ID: ${result.referenceId ?? 'N/A'}'),
                const SizedBox(height: 8),
                Text('Amount: ₹${(result.amount / 100).toStringAsFixed(2)}'),
                const SizedBox(height: 8),
                Text('Status: ${result.status}'),
                const SizedBox(height: 8),
                Text('Payer VPA: ${result.payerVpa ?? 'N/A'}'),
                const SizedBox(height: 8),
                Text('Payee VPA: ${result.payeeVpa ?? 'N/A'}'),
              ],
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.of(context).pop(),
                child: const Text('OK'),
              ),
            ],
          ),
    );
  }

  void _showSnackBar(String message, {required bool isError}) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: isError ? AppTheme.errorColor : AppTheme.successColor,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.surfaceL1,
      appBar: AppBar(
        title: const Text('UPI Collect'),
        backgroundColor: AppTheme.primaryColor,
        foregroundColor: Colors.white,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Payment Summary Card
            Card(
              elevation: 2,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Payment Summary',
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text('Amount:'),
                        Text(
                          '₹${(widget.amount / 100).toStringAsFixed(2)}',
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 18,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text('Currency:'),
                        Text(widget.currency),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text('Description:'),
                        Expanded(
                          child: Text(
                            widget.description,
                            textAlign: TextAlign.end,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 24),

            // VPA Input
            TextField(
              controller: _vpaController,
              decoration: InputDecoration(
                labelText: 'Virtual Payment Address (VPA)',
                hintText: 'e.g., user@paytm, user@ybl',
                prefixIcon: const Icon(Icons.account_balance_wallet),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
                suffixIcon:
                    _isValidatingVpa
                        ? const SizedBox(
                          width: 20,
                          height: 20,
                          child: Padding(
                            padding: EdgeInsets.all(12),
                            child: CircularProgressIndicator(strokeWidth: 2),
                          ),
                        )
                        : IconButton(
                          icon: const Icon(Icons.check_circle_outline),
                          onPressed: _validateVpa,
                        ),
              ),
              enabled: !_isValidatingVpa,
            ),

            // VPA Validation Result
            if (_vpaValidationResult != null) ...[
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color:
                      _vpaValidationResult!.success
                          ? AppTheme.successColor.withOpacity(0.1)
                          : AppTheme.errorColor.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(
                    color:
                        _vpaValidationResult!.success
                            ? AppTheme.successColor
                            : AppTheme.errorColor,
                  ),
                ),
                child: Row(
                  children: [
                    Icon(
                      _vpaValidationResult!.success
                          ? Icons.check_circle
                          : Icons.error,
                      color:
                          _vpaValidationResult!.success
                              ? AppTheme.successColor
                              : AppTheme.errorColor,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        _vpaValidationResult!.success
                            ? 'VPA is valid${_vpaValidationResult!.customerName != null ? ' - ${_vpaValidationResult!.customerName}' : ''}'
                            : _vpaValidationResult!.message ?? 'Invalid VPA',
                        style: TextStyle(
                          color:
                              _vpaValidationResult!.success
                                  ? AppTheme.successColor
                                  : AppTheme.errorColor,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],

            const SizedBox(height: 16),

            // Customer Name Input
            TextField(
              controller: _customerNameController,
              decoration: InputDecoration(
                labelText: 'Customer Name (Optional)',
                hintText: 'Enter customer name',
                prefixIcon: const Icon(Icons.person),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
            ),

            const SizedBox(height: 24),

            // Create UPI Collect Button
            ElevatedButton(
              onPressed:
                  _isCreatingCollect || _vpaValidationResult?.success != true
                      ? null
                      : _createUpiCollect,
              style: ElevatedButton.styleFrom(
                backgroundColor: AppTheme.primaryColor,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 16),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
              child:
                  _isCreatingCollect
                      ? const Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          SizedBox(
                            width: 20,
                            height: 20,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              valueColor: AlwaysStoppedAnimation<Color>(
                                Colors.white,
                              ),
                            ),
                          ),
                          SizedBox(width: 12),
                          Text('Creating UPI Collect...'),
                        ],
                      )
                      : const Text(
                        'Create UPI Collect Request',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
            ),

            const SizedBox(height: 16),

            // Info Card
            Card(
              color: AppTheme.primaryColor.withOpacity(0.1),
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Row(
                  children: [
                    Icon(Icons.info_outline, color: AppTheme.primaryColor),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        'UPI Collect allows you to request payment from customers. The customer will receive a payment request on their UPI app.',
                        style: TextStyle(
                          color: AppTheme.primaryColor,
                          fontSize: 12,
                        ),
                      ),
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
}
