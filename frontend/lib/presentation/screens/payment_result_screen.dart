import 'package:flutter/material.dart';
import '../../domain/entities/payment_entity.dart';
import '../../theme/app_theme.dart';

class PaymentResultScreen extends StatelessWidget {
  final PaymentEntity payment;
  final VoidCallback onRetry;
  final VoidCallback onFinish;

  const PaymentResultScreen({
    super.key,
    required this.payment,
    required this.onRetry,
    required this.onFinish,
  });

  @override
  Widget build(BuildContext context) {
    final isSuccess = payment.status == 'captured';
    final isFailed = payment.status == 'failed';
    final isCancelled = payment.status == 'cancelled';

    return Scaffold(
      appBar: AppBar(
        title:
        // title: Row(
        // mainAxisSize: MainAxisSize.min,
        // children: [
        // Image.asset('assets/app_logo.png', height: 52, width: 52),
        // const SizedBox(width: 12),
        const Text('Payment Result'),
        // ],
        // ),
        backgroundColor:
            isSuccess ? AppTheme.successColor : AppTheme.errorColor,
        foregroundColor: Colors.white,
        automaticallyImplyLeading: false,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // Result Icon
            Container(
              width: 120,
              height: 120,
              decoration: BoxDecoration(
                color: _getStatusColor().withOpacity(0.1),
                shape: BoxShape.circle,
              ),
              child: Icon(_getStatusIcon(), size: 60, color: _getStatusColor()),
            ),
            const SizedBox(height: 32),

            // Result Title
            Text(
              _getStatusTitle(),
              style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                color: _getStatusColor(),
                fontWeight: FontWeight.bold,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 16),

            // Result Message
            Text(
              _getStatusMessage(),
              style: Theme.of(
                context,
              ).textTheme.bodyLarge?.copyWith(color: Colors.grey[600]),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 32),

            // Payment Details Card
            Card(
              elevation: 4,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              child: Padding(
                padding: const EdgeInsets.all(20.0),
                child: Column(
                  children: [
                    Text(
                      'Payment Details',
                      style: Theme.of(context).textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 16),
                    _buildDetailRow('Payment ID', payment.id),
                    _buildDetailRow('Order ID', payment.orderId),
                    _buildDetailRow(
                      'Amount',
                      '₹${(payment.amount / 100).toStringAsFixed(2)}',
                    ),
                    _buildDetailRow('Currency', payment.currency),
                    _buildDetailRow('Method', payment.method.toUpperCase()),
                    _buildDetailRow('Status', payment.status.toUpperCase()),
                    _buildDetailRow('Date', _formatDate(payment.createdAt)),
                    if (payment.capturedAt != null)
                      _buildDetailRow(
                        'Captured At',
                        _formatDate(payment.capturedAt!),
                      ),
                    if (payment.failedReason != null)
                      _buildDetailRow('Error', payment.failedReason!),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 32),

            // Action Buttons
            Row(
              children: [
                if (isFailed || isCancelled) ...[
                  Expanded(
                    child: OutlinedButton(
                      onPressed: onRetry,
                      style: OutlinedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      child: const Text('Retry Payment'),
                    ),
                  ),
                  const SizedBox(width: 16),
                ],
                Expanded(
                  child: ElevatedButton(
                    onPressed: onFinish,
                    style: ElevatedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      backgroundColor: _getStatusColor(),
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    child: Text(isSuccess ? 'Done' : 'Close'),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Color _getStatusColor() {
    switch (payment.status) {
      case 'captured':
        return AppTheme.successColor;
      case 'failed':
        return AppTheme.errorColor;
      case 'cancelled':
        return AppTheme.warningColor;
      default:
        return AppTheme.primaryColor;
    }
  }

  IconData _getStatusIcon() {
    switch (payment.status) {
      case 'captured':
        return Icons.check_circle;
      case 'failed':
        return Icons.error;
      case 'cancelled':
        return Icons.cancel;
      default:
        return Icons.payment;
    }
  }

  String _getStatusTitle() {
    switch (payment.status) {
      case 'captured':
        return 'Payment Successful!';
      case 'failed':
        return 'Payment Failed';
      case 'cancelled':
        return 'Payment Cancelled';
      default:
        return 'Payment Status';
    }
  }

  String _getStatusMessage() {
    switch (payment.status) {
      case 'captured':
        return 'Your payment has been processed successfully.';
      case 'failed':
        return 'Your payment could not be processed. Please try again.';
      case 'cancelled':
        return 'Your payment was cancelled. You can try again anytime.';
      default:
        return 'Payment is being processed.';
    }
  }

  Widget _buildDetailRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: const TextStyle(fontWeight: FontWeight.w500)),
          Flexible(
            child: Text(
              value,
              style: TextStyle(color: AppTheme.textSecondary),
              textAlign: TextAlign.end,
            ),
          ),
        ],
      ),
    );
  }

  String _formatDate(DateTime date) {
    return '${date.day}/${date.month}/${date.year} ${date.hour}:${date.minute.toString().padLeft(2, '0')}';
  }
}
