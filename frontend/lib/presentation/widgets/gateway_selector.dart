import 'package:flutter/material.dart';
import '../../core/payment_gateway/payment_gateway_interface.dart';

/// Widget for selecting payment gateway
class GatewaySelector extends StatelessWidget {
  final List<PaymentGatewayConfig> availableGateways;
  final PaymentGatewayType? selectedGateway;
  final ValueChanged<PaymentGatewayType?> onGatewayChanged;
  final bool enabled;

  const GatewaySelector({
    Key? key,
    required this.availableGateways,
    required this.selectedGateway,
    required this.onGatewayChanged,
    this.enabled = true,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 2,
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Select Payment Gateway',
              style: Theme.of(
                context,
              ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12),
            ...availableGateways.map(
              (gateway) => _buildGatewayOption(
                context,
                gateway,
                selectedGateway == gateway.gatewayType,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildGatewayOption(
    BuildContext context,
    PaymentGatewayConfig gateway,
    bool isSelected,
  ) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      child: InkWell(
        onTap: enabled ? () => onGatewayChanged(gateway.gatewayType) : null,
        borderRadius: BorderRadius.circular(8),
        child: Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            border: Border.all(
              color:
                  isSelected
                      ? Theme.of(context).primaryColor
                      : Colors.grey.shade300,
              width: isSelected ? 2 : 1,
            ),
            borderRadius: BorderRadius.circular(8),
            color:
                isSelected
                    ? Theme.of(context).primaryColor.withOpacity(0.1)
                    : Colors.grey.shade50,
          ),
          child: Row(
            children: [
              Radio<PaymentGatewayType>(
                value: gateway.gatewayType,
                groupValue: selectedGateway,
                onChanged: enabled ? onGatewayChanged : null,
                activeColor: Theme.of(context).primaryColor,
              ),
              const SizedBox(width: 12),
              // Gateway logo placeholder
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: _getGatewayColor(gateway.gatewayType),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Icon(
                  _getGatewayIcon(gateway.gatewayType),
                  color: Colors.white,
                  size: 20,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      gateway.name,
                      style: Theme.of(context).textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    Text(
                      gateway.description,
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: Colors.grey.shade600,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Wrap(
                      spacing: 4,
                      children:
                          gateway.supportedMethods
                              .map(
                                (method) => Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 6,
                                    vertical: 2,
                                  ),
                                  decoration: BoxDecoration(
                                    color: Theme.of(
                                      context,
                                    ).primaryColor.withOpacity(0.1),
                                    borderRadius: BorderRadius.circular(4),
                                  ),
                                  child: Text(
                                    method.name.toUpperCase(),
                                    style: TextStyle(
                                      fontSize: 10,
                                      color: Theme.of(context).primaryColor,
                                      fontWeight: FontWeight.w500,
                                    ),
                                  ),
                                ),
                              )
                              .toList(),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Color _getGatewayColor(PaymentGatewayType type) {
    switch (type) {
      case PaymentGatewayType.razorpay:
        return const Color(0xFF3395FF);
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
        return Icons.payment;
      case PaymentGatewayType.payu:
        return Icons.account_balance;
      case PaymentGatewayType.phonepe:
        return Icons.phone_android;
      case PaymentGatewayType.paytm:
        return Icons.wallet;
      case PaymentGatewayType.stripe:
        return Icons.credit_card;
    }
  }
}
