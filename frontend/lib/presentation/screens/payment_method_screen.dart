import 'package:flutter/material.dart';
import '../../data/models/payment_method_entity.dart';
import '../../theme/app_theme.dart';

class PaymentMethodScreen extends StatefulWidget {
  final Function(PaymentMethodEntity) onMethodSelected;

  const PaymentMethodScreen({super.key, required this.onMethodSelected});

  @override
  State<PaymentMethodScreen> createState() => _PaymentMethodScreenState();
}

class _PaymentMethodScreenState extends State<PaymentMethodScreen> {
  String _selectedMethod = 'card';

  final List<Map<String, dynamic>> _paymentMethods = [
    {
      'type': 'card',
      'name': 'Credit/Debit Card',
      'icon': Icons.credit_card,
      'description': 'Visa, Mastercard, RuPay',
    },
    {
      'type': 'upi',
      'name': 'UPI',
      'icon': Icons.phone_android,
      'description': 'Google Pay, PhonePe, Paytm',
    },
    {
      'type': 'netbanking',
      'name': 'Net Banking',
      'icon': Icons.account_balance,
      'description': 'Internet Banking',
    },
    {
      'type': 'wallet',
      'name': 'Wallet',
      'icon': Icons.account_balance_wallet,
      'description': 'Paytm, Mobikwik, Freecharge',
    },
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title:
        // title: Row(
        //   mainAxisSize: MainAxisSize.min,
        //   children: [
        // Image.asset('assets/app_logo.png', height: 52, width: 52),
        // const SizedBox(width: 12),
        const Text('Select Payment Method'),
        // ],
        // ),
        backgroundColor: AppTheme.primaryColor,
        foregroundColor: Colors.white,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              'Choose your preferred payment method',
              style: Theme.of(
                context,
              ).textTheme.titleMedium?.copyWith(color: AppTheme.textSecondary),
            ),
            const SizedBox(height: 24),
            Expanded(
              child: ListView.builder(
                itemCount: _paymentMethods.length,
                itemBuilder: (context, index) {
                  final method = _paymentMethods[index];
                  final isSelected = _selectedMethod == method['type'];

                  return Card(
                    elevation: isSelected ? 4 : 2,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                      side: BorderSide(
                        color:
                            isSelected ? Colors.blue[300]! : Colors.grey[300]!,
                        width: isSelected ? 2 : 1,
                      ),
                    ),
                    child: InkWell(
                      onTap: () {
                        setState(() {
                          _selectedMethod = method['type'];
                        });
                      },
                      borderRadius: BorderRadius.circular(12),
                      child: Padding(
                        padding: const EdgeInsets.all(16.0),
                        child: Row(
                          children: [
                            Container(
                              width: 48,
                              height: 48,
                              decoration: BoxDecoration(
                                color:
                                    isSelected
                                        ? Colors.blue[100]
                                        : Colors.grey[100],
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Icon(
                                method['icon'],
                                color:
                                    isSelected
                                        ? Colors.blue[700]
                                        : Colors.grey[600],
                              ),
                            ),
                            const SizedBox(width: 16),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    method['name'],
                                    style: TextStyle(
                                      fontSize: 16,
                                      fontWeight: FontWeight.w600,
                                      color:
                                          isSelected
                                              ? Colors.blue[700]
                                              : Colors.grey[700],
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    method['description'],
                                    style: TextStyle(
                                      fontSize: 14,
                                      color:
                                          isSelected
                                              ? Colors.blue[600]
                                              : Colors.grey[600],
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            if (isSelected)
                              Icon(Icons.check_circle, color: Colors.blue[700]),
                          ],
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: _selectedMethod.isNotEmpty ? _proceedToDetails : null,
              style: ElevatedButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 16),
                backgroundColor: AppTheme.primaryColor,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              child: const Text(
                'Continue',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _proceedToDetails() {
    final paymentMethod = PaymentMethodEntity(type: _selectedMethod);
    widget.onMethodSelected(paymentMethod);
  }
}
