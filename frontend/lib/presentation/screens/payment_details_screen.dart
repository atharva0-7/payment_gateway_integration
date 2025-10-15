import 'package:flutter/material.dart';
import '../../data/models/payment_method_entity.dart';
import '../../data/models/customer_entity.dart';
import '../../config/merchant_config.dart';
import '../../theme/app_theme.dart';
import '../../data/services/bank_service.dart';
import '../../di/injection_container.dart' as di;

class PaymentDetailsScreen extends StatefulWidget {
  final PaymentMethodEntity paymentMethod;
  final Function(CustomerEntity, String?) onDetailsSubmitted;

  const PaymentDetailsScreen({
    super.key,
    required this.paymentMethod,
    required this.onDetailsSubmitted,
  });

  @override
  State<PaymentDetailsScreen> createState() => _PaymentDetailsScreenState();
}

class _PaymentDetailsScreenState extends State<PaymentDetailsScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _phoneController = TextEditingController();
  final _cardNumberController = TextEditingController();
  final _cardNameController = TextEditingController();
  final _expiryMonthController = TextEditingController();
  final _expiryYearController = TextEditingController();
  final _cvvController = TextEditingController();
  final _bankCodeController = TextEditingController();

  // Bank selection state
  List<Map<String, String>> _supportedBanks = [];
  bool _isLoadingBanks = false;
  String? _selectedBankCode;
  String? _selectedBankName;

  @override
  void initState() {
    super.initState();
    _nameController.text = 'Demo User';
    _emailController.text = 'demo@example.com';
    _phoneController.text = '+919876543210';

    // Load banks if NetBanking is selected
    if (widget.paymentMethod.type == 'netbanking') {
      _loadBanks();
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    _cardNumberController.dispose();
    _cardNameController.dispose();
    _expiryMonthController.dispose();
    _expiryYearController.dispose();
    _cvvController.dispose();
    _bankCodeController.dispose();
    super.dispose();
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
        const Text('Payment Details'),
        // ],
        // ),
        backgroundColor: AppTheme.primaryColor,
        foregroundColor: Colors.white,
      ),
      body: Form(
        key: _formKey,
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Customer Details
              _buildSectionTitle('Customer Details'),
              const SizedBox(height: 16),
              _buildTextField(
                controller: _nameController,
                label: 'Full Name',
                validator:
                    (value) =>
                        value?.isEmpty == true ? 'Enter your name' : null,
              ),
              const SizedBox(height: 16),
              _buildTextField(
                controller: _emailController,
                label: 'Email',
                keyboardType: TextInputType.emailAddress,
                validator:
                    (value) =>
                        value?.isEmpty == true ? 'Enter your email' : null,
              ),
              const SizedBox(height: 16),
              _buildTextField(
                controller: _phoneController,
                label: 'Phone Number',
                keyboardType: TextInputType.phone,
                validator:
                    (value) =>
                        value?.isEmpty == true
                            ? 'Enter your phone number'
                            : null,
              ),
              const SizedBox(height: 24),

              // Payment Method Details
              _buildSectionTitle(
                '${widget.paymentMethod.type.toUpperCase()} Details',
              ),
              const SizedBox(height: 16),
              _buildPaymentMethodFields(),
              const SizedBox(height: 32),

              // Submit Button
              ElevatedButton(
                onPressed: _submitDetails,
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  backgroundColor: AppTheme.primaryColor,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                child: const Text(
                  'Continue to Payment',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Text(
      title,
      style: Theme.of(context).textTheme.titleMedium?.copyWith(
        fontWeight: FontWeight.bold,
        color: Colors.blue[700],
      ),
    );
  }

  Widget _buildTextField({
    required TextEditingController controller,
    required String label,
    TextInputType? keyboardType,
    String? Function(String?)? validator,
  }) {
    return TextFormField(
      controller: controller,
      keyboardType: keyboardType,
      validator: validator,
      decoration: InputDecoration(
        labelText: label,
        border: const OutlineInputBorder(),
        focusedBorder: OutlineInputBorder(
          borderSide: BorderSide(color: Colors.blue[700]!),
        ),
      ),
    );
  }

  Widget _buildPaymentMethodFields() {
    switch (widget.paymentMethod.type) {
      case 'card':
        return _buildCardFields();
      case 'upi':
        return _buildUpiFields();
      case 'netbanking':
        return _buildNetBankingFields();
      case 'wallet':
        return _buildWalletFields();
      default:
        return const SizedBox.shrink();
    }
  }

  Widget _buildCardFields() {
    return Column(
      children: [
        _buildTextField(
          controller: _cardNameController,
          label: 'Card Holder Name',
          validator:
              (value) =>
                  value?.isEmpty == true ? 'Enter card holder name' : null,
        ),
        const SizedBox(height: 16),
        _buildTextField(
          controller: _cardNumberController,
          label: 'Card Number',
          keyboardType: TextInputType.number,
          validator:
              (value) => value?.isEmpty == true ? 'Enter card number' : null,
        ),
        const SizedBox(height: 16),
        Row(
          children: [
            Expanded(
              child: _buildTextField(
                controller: _expiryMonthController,
                label: 'MM',
                keyboardType: TextInputType.number,
                validator:
                    (value) => value?.isEmpty == true ? 'Enter month' : null,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _buildTextField(
                controller: _expiryYearController,
                label: 'YY',
                keyboardType: TextInputType.number,
                validator:
                    (value) => value?.isEmpty == true ? 'Enter year' : null,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _buildTextField(
                controller: _cvvController,
                label: 'CVV',
                keyboardType: TextInputType.number,
                validator:
                    (value) => value?.isEmpty == true ? 'Enter CVV' : null,
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildUpiFields() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.blue[50],
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: Colors.blue[200]!),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Payment will be sent to:',
            style: TextStyle(fontSize: 14, color: Colors.grey[600]),
          ),
          const SizedBox(height: 8),
          Text(
            MerchantConfig.merchantUpiId,
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: Colors.blue[700],
            ),
          ),
          const SizedBox(height: 4),
          Text(
            'This is our merchant UPI ID',
            style: TextStyle(fontSize: 12, color: Colors.grey[500]),
          ),
        ],
      ),
    );
  }

  Widget _buildNetBankingFields() {
    if (_isLoadingBanks) {
      return const Center(
        child: Padding(
          padding: EdgeInsets.all(32.0),
          child: Column(
            children: [
              CircularProgressIndicator(),
              SizedBox(height: 16),
              Text('Loading banks...'),
            ],
          ),
        ),
      );
    }

    if (_supportedBanks.isEmpty) {
      return Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.red[50],
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: Colors.red[200]!),
        ),
        child: Column(
          children: [
            Icon(Icons.error, color: Colors.red[700]),
            const SizedBox(height: 8),
            Text(
              'Failed to load banks. Please try again.',
              style: TextStyle(color: Colors.red[700]),
            ),
            const SizedBox(height: 8),
            ElevatedButton(onPressed: _loadBanks, child: const Text('Retry')),
          ],
        ),
      );
    }

    return Column(
      children: [
        // Bank selection dropdown
        DropdownButtonFormField<String>(
          value: _selectedBankCode,
          decoration: const InputDecoration(
            labelText: 'Select Bank',
            border: OutlineInputBorder(),
          ),
          isExpanded: true,
          items:
              _supportedBanks.map((bank) {
                return DropdownMenuItem<String>(
                  value: bank['code'],
                  child: Text(
                    '${bank['name']} (${bank['code']})',
                    overflow: TextOverflow.ellipsis,
                    maxLines: 1,
                    softWrap: false,
                  ),
                );
              }).toList(),
          onChanged: (value) {
            setState(() {
              _selectedBankCode = value;
              _selectedBankName =
                  _supportedBanks.firstWhere(
                    (bank) => bank['code'] == value,
                  )['name'];
              _bankCodeController.text = value ?? '';
            });
          },
          validator: (value) => value == null ? 'Please select a bank' : null,
        ),
        const SizedBox(height: 16),

        // Selected bank info
        if (_selectedBankCode != null)
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.blue[50],
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: Colors.blue[200]!),
            ),
            child: Row(
              children: [
                Icon(Icons.check_circle, color: Colors.blue[700], size: 20),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    'Selected: $_selectedBankName',
                    style: TextStyle(
                      color: Colors.blue[700],
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }

  Widget _buildWalletFields() {
    return const Text(
      'Wallet payment details will be collected during payment processing.',
      style: TextStyle(color: Colors.grey),
    );
  }

  Future<void> _loadBanks() async {
    setState(() {
      _isLoadingBanks = true;
    });

    try {
      final bankService = di.sl<BankService>();
      final response = await bankService.getSupportedBanks();

      if (response['success'] == true && response['banks'] != null) {
        final banks = response['banks'] as Map<String, dynamic>;
        final bankList =
            banks.entries.map((entry) {
              return {'code': entry.key, 'name': entry.value.toString()};
            }).toList();

        setState(() {
          _supportedBanks = bankList;
          _isLoadingBanks = false;
        });
      } else {
        throw Exception(response['message'] ?? 'Failed to load banks');
      }
    } catch (e) {
      print('Error loading banks: $e');
      setState(() {
        _supportedBanks = [];
        _isLoadingBanks = false;
      });
    }
  }

  void _submitDetails() {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    // Create customer entity
    final customer = CustomerEntity(
      name: _nameController.text,
      email: _emailController.text,
      phone: _phoneController.text,
    );

    // Get UPI ID if it's UPI payment (hardcoded merchant UPI ID)
    String? upiId;
    if (widget.paymentMethod.type == 'upi') {
      upiId = MerchantConfig.merchantUpiId; // Hardcoded merchant UPI ID
      print('🔍 Payment Details - Using hardcoded UPI ID: $upiId');
    }

    widget.onDetailsSubmitted(customer, upiId);
  }
}
