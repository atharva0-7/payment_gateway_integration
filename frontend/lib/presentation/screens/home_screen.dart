import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/payment_provider.dart';
import '../providers/payment_gateway_provider.dart';
import '../providers/payment_flow_provider.dart';
import 'payment_flow_screen.dart';
import 'payment_gateway_selection_screen.dart';
import 'payment_result_screen.dart';
import 'upi_collect_screen.dart';
import '../../data/services/razorpay_sdk_processor.dart';
import '../../core/payment_gateway/payment_gateway_interface.dart';
import '../../domain/services/payment_service.dart';
import '../../theme/app_theme.dart';
import '../../di/injection_container.dart' as di;

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  bool _useCustomUI = true;
  bool _useWebView = false;
  final TextEditingController _amountController = TextEditingController();
  late PaymentService _paymentService;

  @override
  void initState() {
    super.initState();
    _paymentService = di.sl<PaymentService>();
    _amountController.text = '100.00'; // Initialize with default value

    // Initialize payment gateways
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<PaymentGatewayProvider>().initializeGateways();
    });
  }

  @override
  void dispose() {
    _amountController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.surfaceL1,
      appBar: PreferredSize(
        preferredSize: const Size.fromHeight(100),
        child: Container(
          height: 100,
          decoration: BoxDecoration(
            color: AppTheme.primaryColor,
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.1),
                blurRadius: 4,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: SafeArea(
            child: Center(
              // child: Row(
              //   mainAxisSize: MainAxisSize.min,
              //   children: [
              //     Container(
              //       height: 70,
              //       width: 70,
              //       decoration: BoxDecoration(
              //         borderRadius: BorderRadius.circular(8),
              //         color: Colors.white.withOpacity(0.1),
              //       ),
              //       padding: const EdgeInsets.all(8),
              //       child: Image.asset(
              //         'assets/app_logo.png',
              //         fit: BoxFit.contain,
              //       ),
              //     ),
              //     const SizedBox(width: 20),
              child: const Text(
                'Payment Gateway',
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
              // ],
              // ),
            ),
          ),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // App Header with Logo
            _buildAppHeader(),
            const SizedBox(height: 24),

            // Payment Flow Selection
            _buildPaymentFlowSelection(),
            const SizedBox(height: 16),

            // WebView Option (only show when Razorpay SDK is selected)
            if (!_useCustomUI) _buildWebViewOption(),
            const SizedBox(height: 24),

            // Payment Options
            _buildPaymentOptions(),
            const SizedBox(height: 24),

            // Payment Status
            _buildPaymentStatus(),
          ],
        ),
      ),
    );
  }

  Widget _buildAppHeader() {
    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Container(
        padding: const EdgeInsets.all(24.0),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(16),
          gradient: LinearGradient(
            colors: [
              AppTheme.primaryColor.withOpacity(0.1),
              AppTheme.surfaceL2,
            ],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: Column(
          children: [
            Image.asset('assets/app_logo.png', height: 80, width: 80),
            const SizedBox(height: 16),
            Text(
              'Payment Gateway Integratoin',
              style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                fontWeight: FontWeight.bold,
                color: AppTheme.primaryColor,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Test Razorpay integration with multiple payment methods',
              style: Theme.of(
                context,
              ).textTheme.bodyMedium?.copyWith(color: AppTheme.textSecondary),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildWebViewOption() {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Razorpay SDK Options',
              style: Theme.of(
                context,
              ).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: _buildWebViewOptionCard(
                    title: 'Native SDK',
                    description: 'Use Razorpay native UI',
                    isSelected: !_useWebView,
                    onTap: () => setState(() => _useWebView = false),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _buildWebViewOptionCard(
                    title: 'WebView',
                    description: 'Use WebView for payments',
                    isSelected: _useWebView,
                    onTap: () {
                      print('🌐 WebView option selected');
                      setState(() => _useWebView = true);
                    },
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildWebViewOptionCard({
    required String title,
    required String description,
    required bool isSelected,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color:
              isSelected
                  ? AppTheme.primaryColor.withOpacity(0.1)
                  : AppTheme.surfaceL1,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(
            color: isSelected ? AppTheme.primaryColor : AppTheme.borderColor,
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: TextStyle(
                fontWeight: FontWeight.w600,
                color:
                    isSelected ? AppTheme.primaryColor : AppTheme.textPrimary,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              description,
              style: TextStyle(
                fontSize: 12,
                color:
                    isSelected ? AppTheme.primaryColor : AppTheme.textSecondary,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPaymentFlowSelection() {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Payment Flow Selection',
              style: Theme.of(
                context,
              ).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: _buildFlowOption(
                    title: 'Custom UI Flow',
                    description: 'Use custom payment screens',
                    isSelected: _useCustomUI,
                    onTap: () => setState(() => _useCustomUI = true),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _buildFlowOption(
                    title: 'Razorpay SDK Flow',
                    description: 'Use Razorpay hosted UI',
                    isSelected: !_useCustomUI,
                    onTap: () => setState(() => _useCustomUI = false),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFlowOption({
    required String title,
    required String description,
    required bool isSelected,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color:
              isSelected
                  ? AppTheme.primaryColor.withOpacity(0.1)
                  : AppTheme.surfaceL1,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(
            color: isSelected ? AppTheme.primaryColor : AppTheme.borderColor,
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: TextStyle(
                fontWeight: FontWeight.w600,
                color:
                    isSelected ? AppTheme.primaryColor : AppTheme.textPrimary,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              description,
              style: TextStyle(
                fontSize: 12,
                color:
                    isSelected ? AppTheme.primaryColor : AppTheme.textSecondary,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPaymentOptions() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Payment Options',
          style: Theme.of(
            context,
          ).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 16),

        // Custom Amount Input
        _buildCustomAmountInput(),
        const SizedBox(height: 16),

        // Multi-Gateway Payment Option
        _buildMultiGatewayPaymentOption(),
        const SizedBox(height: 16),

        // UPI Collect Option
        _buildUpiCollectOption(),
        const SizedBox(height: 12),

        // PayU Test Option
        _buildPayuTestOption(),
        const SizedBox(height: 16),

        // Quick Amount Buttons
        Text(
          'Quick Amounts',
          style: Theme.of(context).textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.w600,
            color: AppTheme.textSecondary,
          ),
        ),
        const SizedBox(height: 12),
        _buildPaymentOption(
          title: 'Small Payment',
          amount: 500, // ₹5.00
          description: 'Test with a small amount',
          icon: Icons.shopping_cart,
        ),
        const SizedBox(height: 12),
        _buildPaymentOption(
          title: 'Medium Payment',
          amount: 50000, // ₹500.00
          description: 'Test with a medium amount',
          icon: Icons.laptop,
        ),
        const SizedBox(height: 12),
        _buildPaymentOption(
          title: 'Large Payment',
          amount: 100000, // ₹1000.00
          description: 'Test with a large amount',
          icon: Icons.home,
        ),
      ],
    );
  }

  Widget _buildPaymentOption({
    required String title,
    required int amount,
    required String description,
    required IconData icon,
  }) {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: InkWell(
        onTap: () => _startPayment(amount, title),
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: AppTheme.primaryColor.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Icon(icon, color: AppTheme.primaryColor),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      description,
                      style: TextStyle(
                        fontSize: 14,
                        color: AppTheme.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    '₹${(amount / 100).toStringAsFixed(2)}',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: AppTheme.primaryColor,
                    ),
                  ),
                  Icon(
                    Icons.arrow_forward_ios,
                    size: 16,
                    color: AppTheme.textTertiary,
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildCustomAmountInput() {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Custom Amount',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w600,
                color: AppTheme.textPrimary,
              ),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _amountController,
                    keyboardType: TextInputType.number,
                    decoration: InputDecoration(
                      hintText: 'Enter amount in rupees',
                      prefixText: '₹ ',
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(8),
                        borderSide: BorderSide(
                          color: AppTheme.primaryColor,
                          width: 2,
                        ),
                      ),
                    ),
                    onChanged: (value) {
                      final amount = double.tryParse(value) ?? 0;
                      context.read<PaymentFlowProvider>().setAmountFromRupees(
                        amount,
                      );
                    },
                  ),
                ),
                const SizedBox(width: 12),
                Consumer<PaymentFlowProvider>(
                  builder: (context, paymentFlow, child) {
                    return ElevatedButton(
                      onPressed:
                          paymentFlow.amount > 0
                              ? () => _startPayment(
                                paymentFlow.amount,
                                'Custom Payment',
                              )
                              : null,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppTheme.primaryColor,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 24,
                          vertical: 16,
                        ),
                      ),
                      child: const Text('Pay'),
                    );
                  },
                ),
              ],
            ),
            Consumer<PaymentFlowProvider>(
              builder: (context, paymentFlow, child) {
                return Column(
                  children: [
                    if (paymentFlow.amount > 0) ...[
                      const SizedBox(height: 8),
                      Text(
                        'Amount: ${paymentFlow.formattedAmount}',
                        style: TextStyle(
                          color: AppTheme.textSecondary,
                          fontSize: 12,
                        ),
                      ),
                    ],
                    if (paymentFlow.error != null) ...[
                      const SizedBox(height: 8),
                      Text(
                        paymentFlow.error!,
                        style: TextStyle(
                          color: AppTheme.errorColor,
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ],
                );
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPaymentStatus() {
    return Consumer<PaymentProvider>(
      builder: (context, paymentProvider, child) {
        if (paymentProvider.isLoading) {
          return Card(
            elevation: 2,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  const CircularProgressIndicator(),
                  const SizedBox(width: 16),
                  Text(
                    'Processing payment...',
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                ],
              ),
            ),
          );
        }

        if (paymentProvider.error != null) {
          return Card(
            elevation: 2,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  Icon(Icons.error, color: AppTheme.errorColor),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Text(
                      paymentProvider.error!,
                      style: TextStyle(color: AppTheme.errorColor),
                    ),
                  ),
                ],
              ),
            ),
          );
        }

        if (paymentProvider.currentPayment != null) {
          return Card(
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
                    'Last Payment Status',
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text('Status: ${paymentProvider.currentPayment!.status}'),
                  Text(
                    'Amount: ₹${(paymentProvider.currentPayment!.amount / 100).toStringAsFixed(2)}',
                  ),
                  Text('Method: ${paymentProvider.currentPayment!.method}'),
                ],
              ),
            ),
          );
        }

        return const SizedBox.shrink();
      },
    );
  }

  Future<void> _startPayment(int amount, String title) async {
    if (_useCustomUI) {
      await _navigateToCustomUI(amount, title);
    } else {
      await _navigateToRazorpaySDK(amount, title);
    }
  }

  Future<void> _navigateToCustomUI(int amount, String title) async {
    // Navigate to the custom UI payment flow
    Navigator.of(context).push(
      MaterialPageRoute(
        builder:
            (context) => PaymentFlowScreen(
              amount: amount,
              currency: 'INR',
              receipt: 'receipt_${DateTime.now().millisecondsSinceEpoch}',
            ),
      ),
    );
  }

  //TODO: PUT IN PROVIDER
  Future<void> _navigateToRazorpaySDK(int amount, String title) async {
    // Navigate to Razorpay SDK flow
    print('🌐 Starting Razorpay SDK payment - WebView: $_useWebView');

    final paymentProvider = Provider.of<PaymentProvider>(
      context,
      listen: false,
    );

    try {
      // Create order first
      await paymentProvider.createOrder(
        amount: amount,
        currency: 'INR',
        receipt: 'sdk_${DateTime.now().millisecondsSinceEpoch}',
      );

      if (paymentProvider.error != null) {
        print('🌐 Order creation error: ${paymentProvider.error}');
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error: ${paymentProvider.error}'),
            backgroundColor: AppTheme.errorColor,
          ),
        );
        return;
      }

      print(
        '🌐 Order created successfully: ${paymentProvider.currentOrder?.id}',
      );

      // Launch Razorpay SDK payment
      final razorpaySdkProcessor = RazorpaySdkProcessor();
      razorpaySdkProcessor.initialize();

      razorpaySdkProcessor.processPayment(
        orderId: paymentProvider.currentOrder!.id,
        amount: amount,
        currency: 'INR',
        description: title,
        prefill: {
          'name': 'Demo User',
          'email': 'demo@example.com',
          'contact': '+919876543210',
        },
        useWebView: _useWebView,
        context: context,
        onSuccess: (result) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Payment Success: ${result.paymentId}'),
              backgroundColor: AppTheme.successColor,
            ),
          );
        },
        onError: (error) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Payment Failed: ${error.message}'),
              backgroundColor: AppTheme.errorColor,
            ),
          );
        },
      );

      // Show success message
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Razorpay SDK launched for order: ${paymentProvider.currentOrder?.id}',
          ),
          backgroundColor: AppTheme.successColor,
        ),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Error: $e'),
          backgroundColor: AppTheme.errorColor,
        ),
      );
    }
  }

  Widget _buildMultiGatewayPaymentOption() {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: InkWell(
        onTap: () => _showGatewaySelection(),
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              Container(
                height: 50,
                width: 50,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(8),
                  gradient: LinearGradient(
                    colors: [
                      AppTheme.primaryColor,
                      AppTheme.primaryColor.withOpacity(0.8),
                    ],
                  ),
                ),
                child: const Icon(Icons.payment, color: Colors.white, size: 24),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Multi-Gateway Payment',
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w600,
                        color: AppTheme.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Choose from Razorpay, PhonePe, PayU, PayTM',
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: AppTheme.textSecondary,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 6,
                            vertical: 2,
                          ),
                          decoration: BoxDecoration(
                            color: AppTheme.primaryColor.withOpacity(0.1),
                            borderRadius: BorderRadius.circular(4),
                          ),
                          child: Text(
                            'UPI',
                            style: TextStyle(
                              fontSize: 10,
                              color: AppTheme.primaryColor,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ),
                        const SizedBox(width: 4),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 6,
                            vertical: 2,
                          ),
                          decoration: BoxDecoration(
                            color: AppTheme.primaryColor.withOpacity(0.1),
                            borderRadius: BorderRadius.circular(4),
                          ),
                          child: Text(
                            'Cards',
                            style: TextStyle(
                              fontSize: 10,
                              color: AppTheme.primaryColor,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ),
                        const SizedBox(width: 4),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 6,
                            vertical: 2,
                          ),
                          decoration: BoxDecoration(
                            color: AppTheme.primaryColor.withOpacity(0.1),
                            borderRadius: BorderRadius.circular(4),
                          ),
                          child: Text(
                            'NetBanking',
                            style: TextStyle(
                              fontSize: 10,
                              color: AppTheme.primaryColor,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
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

  void _showGatewaySelection() {
    final paymentFlow = context.read<PaymentFlowProvider>();
    Navigator.of(context).push(
      MaterialPageRoute(
        builder:
            (context) => PaymentGatewaySelectionScreen(
              amount: paymentFlow.amount,
              currency: paymentFlow.currency,
              description: paymentFlow.description,
              onGatewaySelected: (gatewayType) {
                _processPaymentWithGateway(
                  gatewayType,
                  paymentFlow.amount,
                  paymentFlow.description,
                );
              },
            ),
      ),
    );
  }

  Future<void> _processPaymentWithGateway(
    PaymentGatewayType gatewayType,
    int amount,
    String description,
  ) async {
    final paymentFlow = context.read<PaymentFlowProvider>();

    // Set loading state
    paymentFlow.setProcessing(true);

    // Clear error after the current build cycle
    WidgetsBinding.instance.addPostFrameCallback((_) {
      paymentFlow.clearError();
    });

    try {
      // Use the PaymentService for business logic
      final result = await _paymentService.processPayment(
        gatewayType: gatewayType,
        amount: amount,
        currency: 'INR',
        description: description,
        method: PaymentMethodType.upi, // Default to UPI for now
        customer: {
          'name': 'Demo User',
          'email': 'demo@example.com',
          'phone': '+919876543210',
        },
      );

      if (result.success) {
        // Set the current payment in the flow provider
        paymentFlow.setCurrentPayment(result.toPaymentEntity());

        // Navigate to success screen
        if (mounted) {
          Navigator.of(context).push(
            MaterialPageRoute(
              builder:
                  (context) => PaymentResultScreen(
                    payment: result.toPaymentEntity(),
                    onRetry: () {
                      // Handle retry logic
                      _processPaymentWithGateway(
                        gatewayType,
                        amount,
                        description,
                      );
                    },
                    onFinish: () {
                      Navigator.of(context).pop();
                      paymentFlow.setCurrentPayment(null);
                    },
                  ),
            ),
          );
        }
      } else {
        paymentFlow.setError(result.error ?? 'Payment failed');
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(result.error ?? 'Payment failed'),
              backgroundColor: AppTheme.errorColor,
            ),
          );
        }
      }
    } catch (e) {
      paymentFlow.setError('Error processing payment: $e');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error processing payment: $e'),
            backgroundColor: AppTheme.errorColor,
          ),
        );
      }
    } finally {
      paymentFlow.setProcessing(false);
    }
  }

  Widget _buildUpiCollectOption() {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: InkWell(
        onTap: () => _navigateToUpiCollect(),
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              Container(
                height: 50,
                width: 50,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(8),
                  gradient: LinearGradient(
                    colors: [Colors.purple, Colors.purple.withOpacity(0.8)],
                  ),
                ),
                child: const Icon(
                  Icons.request_page,
                  color: Colors.white,
                  size: 24,
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'UPI Collect',
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Request payment from customers via UPI',
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: AppTheme.textSecondary,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 6,
                            vertical: 2,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.purple.withOpacity(0.1),
                            borderRadius: BorderRadius.circular(4),
                          ),
                          child: Text(
                            'UPI',
                            style: TextStyle(
                              fontSize: 10,
                              color: Colors.purple,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ),
                        const SizedBox(width: 4),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 6,
                            vertical: 2,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.purple.withOpacity(0.1),
                            borderRadius: BorderRadius.circular(4),
                          ),
                          child: Text(
                            'Collect',
                            style: TextStyle(
                              fontSize: 10,
                              color: Colors.purple,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              Icon(
                Icons.arrow_forward_ios,
                color: AppTheme.textSecondary,
                size: 16,
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _navigateToUpiCollect() {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => const UpiCollectScreen()),
    );
  }

  void _navigateToPayuTest() {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => const UpiCollectScreen()),
    );
  }

  Widget _buildPayuTestOption() {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: InkWell(
        onTap: () => _navigateToPayuTest(),
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              Container(
                height: 50,
                width: 50,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(8),
                  gradient: LinearGradient(
                    colors: [Colors.orange, Colors.orange.withOpacity(0.8)],
                  ),
                ),
                child: const Icon(Icons.payment, color: Colors.white, size: 24),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'PayU Payment Test',
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Test PayU WebView payment flow',
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: AppTheme.textSecondary,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 6,
                            vertical: 2,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.orange.withOpacity(0.1),
                            borderRadius: BorderRadius.circular(4),
                          ),
                          child: Text(
                            'PayU',
                            style: TextStyle(
                              fontSize: 10,
                              color: Colors.orange,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 6,
                            vertical: 2,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.blue.withOpacity(0.1),
                            borderRadius: BorderRadius.circular(4),
                          ),
                          child: Text(
                            'WebView',
                            style: TextStyle(
                              fontSize: 10,
                              color: Colors.blue,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              Icon(
                Icons.arrow_forward_ios,
                size: 16,
                color: AppTheme.textSecondary,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
