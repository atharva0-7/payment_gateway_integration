import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/payment_gateway/payment_gateway_interface.dart';
import '../providers/payment_gateway_provider.dart';
import '../../theme/app_theme.dart';

class PaymentGatewaySelectionScreen extends StatefulWidget {
  final int amount;
  final String currency;
  final String description;
  final Function(PaymentGatewayType) onGatewaySelected;

  const PaymentGatewaySelectionScreen({
    super.key,
    required this.amount,
    required this.currency,
    required this.description,
    required this.onGatewaySelected,
  });

  @override
  State<PaymentGatewaySelectionScreen> createState() =>
      _PaymentGatewaySelectionScreenState();
}

class _PaymentGatewaySelectionScreenState
    extends State<PaymentGatewaySelectionScreen> {
  @override
  void initState() {
    super.initState();
    // Initialize gateways if not already done
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<PaymentGatewayProvider>().initializeGateways();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.surfaceL1,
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
            const Text('Select Payment Gateway'),
          ],
        ),
        backgroundColor: AppTheme.primaryColor,
        foregroundColor: Colors.white,
        elevation: 0,
      ),
      body: Consumer<PaymentGatewayProvider>(
        builder: (context, paymentGateway, child) {
          if (paymentGateway.isLoading) {
            return const Center(
              child: CircularProgressIndicator(
                valueColor: AlwaysStoppedAnimation<Color>(Color(0xFF0F62FE)),
              ),
            );
          }

          if (paymentGateway.error != null) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.error, size: 64, color: AppTheme.errorColor),
                  const SizedBox(height: 16),
                  Text(
                    'Error loading gateways',
                    style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                      color: AppTheme.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    paymentGateway.error!,
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: AppTheme.textSecondary,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 16),
                  ElevatedButton(
                    onPressed: () => paymentGateway.initializeGateways(),
                    child: const Text('Retry'),
                  ),
                ],
              ),
            );
          }

          return _buildGatewayList(paymentGateway.availableGateways);
        },
      ),
    );
  }

  Widget _buildGatewayList(List<PaymentGatewayConfig> gateways) {
    if (gateways.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.payment, size: 64, color: AppTheme.textSecondary),
            const SizedBox(height: 16),
            Text(
              'No Payment Gateways Available',
              style: Theme.of(
                context,
              ).textTheme.headlineSmall?.copyWith(color: AppTheme.textPrimary),
            ),
            const SizedBox(height: 8),
            Text(
              'Please check your configuration',
              style: Theme.of(
                context,
              ).textTheme.bodyMedium?.copyWith(color: AppTheme.textSecondary),
            ),
          ],
        ),
      );
    }

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Payment Summary
          _buildPaymentSummary(),
          const SizedBox(height: 24),

          // Gateway Selection
          Text(
            'Choose Payment Gateway',
            style: Theme.of(context).textTheme.titleLarge?.copyWith(
              fontWeight: FontWeight.bold,
              color: AppTheme.textPrimary,
            ),
          ),
          const SizedBox(height: 16),

          // Gateway Cards
          ...gateways.map((gateway) => _buildGatewayCard(gateway)),
        ],
      ),
    );
  }

  Widget _buildPaymentSummary() {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Payment Summary',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w600,
                color: AppTheme.textPrimary,
              ),
            ),
            const SizedBox(height: 12),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Amount:',
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: AppTheme.textSecondary,
                  ),
                ),
                Text(
                  '₹${(widget.amount / 100).toStringAsFixed(2)}',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                    color: AppTheme.primaryColor,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Currency:',
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: AppTheme.textSecondary,
                  ),
                ),
                Text(
                  widget.currency,
                  style: Theme.of(
                    context,
                  ).textTheme.bodyMedium?.copyWith(color: AppTheme.textPrimary),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Description:',
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: AppTheme.textSecondary,
                  ),
                ),
                Expanded(
                  child: Text(
                    widget.description,
                    textAlign: TextAlign.end,
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: AppTheme.textPrimary,
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildGatewayCard(PaymentGatewayConfig gateway) {
    return Card(
      elevation: 2,
      margin: const EdgeInsets.only(bottom: 12),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: InkWell(
        onTap: () => _selectGateway(gateway.gatewayId),
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Row(
            children: [
              // Gateway Logo
              Container(
                height: 50,
                width: 50,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(8),
                  color: _getGatewayColor(gateway.gatewayId).withOpacity(0.1),
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child:
                      gateway.logoUrl.isNotEmpty
                          ? Image.network(
                            gateway.logoUrl,
                            fit: BoxFit.contain,
                            errorBuilder: (context, error, stackTrace) {
                              return Icon(
                                _getGatewayIcon(gateway.gatewayId),
                                color: _getGatewayColor(gateway.gatewayId),
                                size: 24,
                              );
                            },
                          )
                          : Icon(
                            _getGatewayIcon(gateway.gatewayId),
                            color: _getGatewayColor(gateway.gatewayId),
                            size: 24,
                          ),
                ),
              ),
              const SizedBox(width: 16),

              // Gateway Info
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      gateway.name,
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w600,
                        color: AppTheme.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      gateway.description,
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: AppTheme.textSecondary,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 4,
                      runSpacing: 4,
                      children:
                          gateway.supportedMethods.take(3).map((method) {
                            return Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 6,
                                vertical: 2,
                              ),
                              decoration: BoxDecoration(
                                color: _getGatewayColor(
                                  gateway.gatewayId,
                                ).withOpacity(0.1),
                                borderRadius: BorderRadius.circular(4),
                              ),
                              child: Text(
                                _getMethodDisplayName(method),
                                style: TextStyle(
                                  fontSize: 10,
                                  color: _getGatewayColor(gateway.gatewayId),
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            );
                          }).toList(),
                    ),
                  ],
                ),
              ),

              // Arrow Icon
              Icon(
                Icons.arrow_forward_ios,
                color: AppTheme.textTertiary,
                size: 16,
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _selectGateway(String gatewayId) {
    final gatewayType = PaymentGatewayType.values.firstWhere(
      (type) => type.name == gatewayId,
      orElse: () => PaymentGatewayType.razorpay,
    );

    widget.onGatewaySelected(gatewayType);
    Navigator.of(context).pop();
  }

  Color _getGatewayColor(String gatewayId) {
    switch (gatewayId) {
      case 'razorpay':
        return const Color(0xFF0F62FE);
      case 'phonepe':
        return const Color(0xFF5F259F);
      case 'payu':
        return const Color(0xFF00A651);
      case 'paytm':
        return const Color(0xFF00BAF2);
      default:
        return AppTheme.primaryColor;
    }
  }

  IconData _getGatewayIcon(String gatewayId) {
    switch (gatewayId) {
      case 'razorpay':
        return Icons.payment;
      case 'phonepe':
        return Icons.phone_android;
      case 'payu':
        return Icons.account_balance;
      case 'paytm':
        return Icons.smartphone;
      default:
        return Icons.payment;
    }
  }

  String _getMethodDisplayName(PaymentMethodType method) {
    switch (method) {
      case PaymentMethodType.upi:
        return 'UPI';
      case PaymentMethodType.netbanking:
        return 'NetBanking';
      case PaymentMethodType.card:
        return 'Card';
      case PaymentMethodType.wallet:
        return 'Wallet';
      case PaymentMethodType.emi:
        return 'EMI';
      case PaymentMethodType.paylater:
        return 'Pay Later';
    }
  }
}
