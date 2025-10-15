import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../data/models/payment_entity.dart';
import '../../data/models/payment_method_entity.dart';
import '../../data/models/customer_entity.dart';
import '../providers/payment_provider.dart';
import '../../config/merchant_config.dart';
import '../../theme/app_theme.dart';

class UpiAppSelectionScreen extends StatefulWidget {
  final String orderId;
  final int amount;
  final String currency;
  final String upiId;
  final String customerName;
  final Function(PaymentEntity) onPaymentComplete;
  final Function(String) onPaymentError;

  const UpiAppSelectionScreen({
    super.key,
    required this.orderId,
    required this.amount,
    required this.currency,
    required this.upiId,
    required this.customerName,
    required this.onPaymentComplete,
    required this.onPaymentError,
  });

  @override
  State<UpiAppSelectionScreen> createState() => _UpiAppSelectionScreenState();
}

class _UpiAppSelectionScreenState extends State<UpiAppSelectionScreen> {
  bool _isProcessing = false;
  PaymentEntity? _currentPayment;

  final List<UpiApp> _upiApps = [
    UpiApp(
      name: 'Google Pay',
      package: 'com.google.android.apps.nfp',
      scheme: 'gpay',
      icon: '💳',
      color: Colors.blue,
    ),
    UpiApp(
      name: 'PhonePe',
      package: 'com.phonepe.app',
      scheme: 'phonepe',
      icon: '📱',
      color: Colors.purple,
    ),
    UpiApp(
      name: 'Paytm',
      package: 'net.one97.paytm',
      scheme: 'paytmmp',
      icon: '💰',
      color: Colors.blue,
    ),
    UpiApp(
      name: 'BHIM UPI',
      package: 'in.org.npci.upiapp',
      scheme: 'bhim',
      icon: '🏦',
      color: Colors.orange,
    ),
    UpiApp(
      name: 'Amazon Pay',
      package: 'in.amazon.mShop.android.shopping',
      scheme: 'amazonpay',
      icon: '🛒',
      color: Colors.orange,
    ),
    UpiApp(
      name: 'Mobikwik',
      package: 'com.mobikwik_new',
      scheme: 'mobikwik',
      icon: '💎',
      color: Colors.blue,
    ),
  ];

  @override
  void initState() {
    super.initState();
    print('🔍 UPI App Selection - UPI ID: ${widget.upiId}');
    // Use addPostFrameCallback to avoid setState during build
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _initiatePayment();
    });
  }

  Future<void> _initiatePayment() async {
    try {
      // Create order with Razorpay backend
      final paymentProvider = Provider.of<PaymentProvider>(
        context,
        listen: false,
      );

      // Create order if not exists
      if (paymentProvider.currentOrder == null) {
        await paymentProvider.createOrder(
          amount: widget.amount,
          currency: widget.currency,
          receipt: 'upi_${DateTime.now().millisecondsSinceEpoch}',
        );
      }

      // Create payment with Razorpay backend
      await paymentProvider.createPayment(
        orderId: widget.orderId,
        amount: widget.amount,
        currency: widget.currency,
        paymentMethod: PaymentMethodEntity(type: 'upi', upiId: widget.upiId),
        customer: CustomerEntity(
          name: widget.customerName,
          email: 'customer@example.com',
          phone: '9876543210',
        ),
      );

      setState(() {
        _currentPayment = paymentProvider.currentPayment;
      });
    } catch (e) {
      widget.onPaymentError('Failed to initiate payment: $e');
    }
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
        const Text('Select UPI App'),
        // ],
        // ),
        backgroundColor: AppTheme.primaryColor,
        foregroundColor: Colors.white,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Payment Details Card
            Card(
              elevation: 4,
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Payment Details',
                      style: Theme.of(context).textTheme.titleLarge?.copyWith(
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
                    const SizedBox(height: 8),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text('Merchant UPI ID:'),
                        Text(
                          MerchantConfig.merchantUpiId,
                          style: const TextStyle(fontWeight: FontWeight.w500),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text('Order ID:'),
                        Text(
                          widget.orderId,
                          style: const TextStyle(
                            fontFamily: 'monospace',
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 24),

            // UPI Apps Selection
            Text(
              'Choose your UPI app:',
              style: Theme.of(
                context,
              ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
            ),

            const SizedBox(height: 16),

            // UPI Apps Grid
            Expanded(
              child: GridView.builder(
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2,
                  childAspectRatio: 1.2,
                  crossAxisSpacing: 12,
                  mainAxisSpacing: 12,
                ),
                itemCount: _upiApps.length,
                itemBuilder: (context, index) {
                  final app = _upiApps[index];
                  return _buildUpiAppCard(app);
                },
              ),
            ),

            // Processing Indicator
            if (_isProcessing)
              const Center(
                child: Column(
                  children: [
                    CircularProgressIndicator(),
                    SizedBox(height: 16),
                    Text('Opening UPI app...'),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildUpiAppCard(UpiApp app) {
    return Card(
      elevation: 2,
      child: InkWell(
        onTap: _isProcessing ? null : () => _launchUpiApp(app),
        borderRadius: BorderRadius.circular(8),
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(8),
            gradient: LinearGradient(
              colors: [app.color.withOpacity(0.1), app.color.withOpacity(0.05)],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(app.icon, style: const TextStyle(fontSize: 32)),
              const SizedBox(height: 8),
              Text(
                app.name,
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 14,
                ),
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _launchUpiApp(UpiApp app) async {
    if (_currentPayment == null) {
      widget.onPaymentError('Payment not initialized');
      return;
    }

    setState(() {
      _isProcessing = true;
    });

    try {
      // Launch UPI app with real Razorpay order ID
      final success = await _launchUpiAppWithOrderId(
        upiId: widget.upiId,
        amount: widget.amount,
        currency: widget.currency,
        customerName: widget.customerName,
        orderId: widget.orderId,
        appScheme: app.scheme,
      );

      if (success) {
        // Show success message
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Opening ${app.name}...'),
              backgroundColor: Colors.green,
            ),
          );
        }

        // Start monitoring payment status
        _startPaymentMonitoring(app);
      } else {
        throw Exception('Unable to open ${app.name}');
      }
    } catch (e) {
      if (mounted) {
        widget.onPaymentError('Failed to open ${app.name}: $e');
      }
    } finally {
      if (mounted) {
        setState(() {
          _isProcessing = false;
        });
      }
    }
  }

  Future<bool> _launchUpiAppWithOrderId({
    required String upiId,
    required int amount,
    required String currency,
    required String customerName,
    required String orderId,
    required String appScheme,
  }) async {
    try {
      final amountStr = (amount / 100).toStringAsFixed(2);
      final encodedName = Uri.encodeComponent(MerchantConfig.merchantName);
      final encodedUpiId = Uri.encodeComponent(upiId);

      // Create app-specific UPI deep links
      String upiUrl;

      switch (appScheme) {
        case 'gpay':
          // Google Pay specific deep link - use tez:// for Google Pay
          upiUrl =
              'tez://upi/pay?pa=$encodedUpiId&pn=$encodedName&am=$amountStr&cu=$currency&tr=$orderId';
          break;
        case 'phonepe':
          // PhonePe specific deep link
          upiUrl =
              'phonepe://pay?pa=$encodedUpiId&pn=$encodedName&am=$amountStr&cu=$currency&tr=$orderId';
          break;
        case 'paytmmp':
          // Paytm specific deep link
          upiUrl =
              'paytmmp://pay?pa=$encodedUpiId&pn=$encodedName&am=$amountStr&cu=$currency&tr=$orderId';
          break;
        case 'bhim':
          // BHIM UPI specific deep link
          upiUrl =
              'bhim://pay?pa=$encodedUpiId&pn=$encodedName&am=$amountStr&cu=$currency&tr=$orderId';
          break;
        case 'amazonpay':
          // Amazon Pay specific deep link
          upiUrl =
              'amazonpay://pay?pa=$encodedUpiId&pn=$encodedName&am=$amountStr&cu=$currency&tr=$orderId';
          break;
        case 'mobikwik':
          // Mobikwik specific deep link
          upiUrl =
              'mobikwik://pay?pa=$encodedUpiId&pn=$encodedName&am=$amountStr&cu=$currency&tr=$orderId';
          break;
        default:
          // Generic UPI deep link
          upiUrl =
              'upi://pay?pa=$encodedUpiId&pn=$encodedName&am=$amountStr&cu=$currency&tr=$orderId';
      }

      print('🚀 Launching UPI app: $appScheme');
      print('🔗 UPI URL: $upiUrl');

      // Try to launch the UPI app
      final uri = Uri.parse(upiUrl);
      if (await canLaunchUrl(uri)) {
        await launchUrl(uri, mode: LaunchMode.externalApplication);
        print('✅ Successfully launched $appScheme');
        return true;
      } else {
        print('❌ Cannot launch $appScheme, trying generic UPI URL');

        // Fallback: try generic UPI URL
        final genericUpiUrl =
            'upi://pay?pa=$encodedUpiId&pn=$encodedName&am=$amountStr&cu=$currency&tr=$orderId';
        final genericUri = Uri.parse(genericUpiUrl);

        if (await canLaunchUrl(genericUri)) {
          await launchUrl(genericUri, mode: LaunchMode.externalApplication);
          print('✅ Successfully launched generic UPI');
          return true;
        }
      }

      print('❌ Failed to launch any UPI app');
      return false;
    } catch (e) {
      print('💥 Error launching UPI app: $e');
      return false;
    }
  }

  void _startPaymentMonitoring(UpiApp app) {
    // Start monitoring payment status with real backend
    final paymentProvider = Provider.of<PaymentProvider>(
      context,
      listen: false,
    );

    print('🔍 Starting payment monitoring for payment: ${_currentPayment!.id}');

    // Start watching payment status
    paymentProvider
        .watchPaymentStatus(_currentPayment!.id)
        .listen(
          (payment) {
            print('📊 Payment status update: ${payment.status}');
            if (mounted) {
              final updatedPayment = payment.copyWith(
                metadata: {...?payment.metadata, 'upi_app': app.name},
              );

              // Check if payment is in final state
              if (payment.status == 'captured' ||
                  payment.status == 'failed' ||
                  payment.status == 'cancelled') {
                print('✅ Payment completed with status: ${payment.status}');
                widget.onPaymentComplete(updatedPayment);
              }
            }
          },
          onError: (error) {
            print('❌ Payment monitoring error: $error');
            if (mounted) {
              widget.onPaymentError('Payment monitoring error: $error');
            }
          },
        );
  }
}

class UpiApp {
  final String name;
  final String package;
  final String scheme;
  final String icon;
  final Color color;

  UpiApp({
    required this.name,
    required this.package,
    required this.scheme,
    required this.icon,
    required this.color,
  });
}
