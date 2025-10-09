// import 'package:flutter/material.dart';
// import '../services/mock_payment_gateway.dart';
// import '../models/payment_models.dart';
// import '../config/payment_config.dart';
// import '../interfaces/payment_gateway_interface.dart';

// class MockTestScreen extends StatefulWidget {
//   const MockTestScreen({super.key});

//   @override
//   State<MockTestScreen> createState() => _MockTestScreenState();
// }

// class _MockTestScreenState extends State<MockTestScreen> {
//   late MockPaymentGateway _mockGateway;
//   bool _isInitialized = false;
//   List<String> _testResults = [];

//   @override
//   void initState() {
//     super.initState();
//     _initializeMockGateway();
//   }

//   Future<void> _initializeMockGateway() async {
//     _mockGateway = MockPaymentGateway();
//     await _mockGateway.initialize(PaymentConfig.getCredentials());
//     setState(() {
//       _isInitialized = true;
//     });
//   }

//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       backgroundColor: Colors.grey[50],
//       appBar: AppBar(
//         title: const Text('Mock API Testing'),
//         backgroundColor: Colors.white,
//         foregroundColor: Colors.black87,
//         elevation: 0,
//         centerTitle: true,
//       ),
//       body: _isInitialized ? _buildTestInterface() : _buildLoadingScreen(),
//     );
//   }

//   Widget _buildLoadingScreen() {
//     return const Center(child: CircularProgressIndicator());
//   }

//   Widget _buildTestInterface() {
//     return SingleChildScrollView(
//       padding: const EdgeInsets.all(16),
//       child: Column(
//         crossAxisAlignment: CrossAxisAlignment.stretch,
//         children: [
//           // Configuration Card
//           Card(
//             child: Padding(
//               padding: const EdgeInsets.all(16),
//               child: Column(
//                 crossAxisAlignment: CrossAxisAlignment.start,
//                 children: [
//                   const Text(
//                     'Mock Configuration',
//                     style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
//                   ),
//                   const SizedBox(height: 16),
//                   Row(
//                     children: [
//                       Expanded(
//                         child: SwitchListTile(
//                           title: const Text('Network Delay'),
//                           subtitle: const Text('Simulate API delays'),
//                           value: _mockGateway.simulateNetworkDelay,
//                           onChanged: (value) {
//                             setState(() {
//                               _mockGateway.setSimulateNetworkDelay(value);
//                             });
//                           },
//                         ),
//                       ),
//                     ],
//                   ),
//                   Row(
//                     children: [
//                       Expanded(
//                         child: SwitchListTile(
//                           title: const Text('Random Failures'),
//                           subtitle: const Text('Simulate random API failures'),
//                           value: _mockGateway.simulateRandomFailures,
//                           onChanged: (value) {
//                             setState(() {
//                               _mockGateway.setSimulateRandomFailures(value);
//                             });
//                           },
//                         ),
//                       ),
//                     ],
//                   ),
//                   const SizedBox(height: 8),
//                   Text(
//                     'Failure Rate: ${(_mockGateway.failureRate * 100).toInt()}%',
//                   ),
//                   Slider(
//                     value: _mockGateway.failureRate,
//                     min: 0.0,
//                     max: 1.0,
//                     divisions: 10,
//                     onChanged: (value) {
//                       setState(() {
//                         _mockGateway.setFailureRate(value);
//                       });
//                     },
//                   ),
//                 ],
//               ),
//             ),
//           ),

//           const SizedBox(height: 16),

//           // Test Scenarios Card
//           Card(
//             child: Padding(
//               padding: const EdgeInsets.all(16),
//               child: Column(
//                 crossAxisAlignment: CrossAxisAlignment.start,
//                 children: [
//                   const Text(
//                     'Test Scenarios',
//                     style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
//                   ),
//                   const SizedBox(height: 16),
//                   _buildTestButton(
//                     'Test Successful Payment',
//                     Icons.check_circle,
//                     Colors.green,
//                     () => _testPaymentScenario(PaymentScenario.success),
//                   ),
//                   const SizedBox(height: 8),
//                   _buildTestButton(
//                     'Test Failed Payment',
//                     Icons.error,
//                     Colors.red,
//                     () => _testPaymentScenario(PaymentScenario.failure),
//                   ),
//                   const SizedBox(height: 8),
//                   _buildTestButton(
//                     'Test Network Error',
//                     Icons.wifi_off,
//                     Colors.orange,
//                     () => _testPaymentScenario(PaymentScenario.networkError),
//                   ),
//                   const SizedBox(height: 8),
//                   _buildTestButton(
//                     'Test Timeout',
//                     Icons.timer_off,
//                     Colors.purple,
//                     () => _testPaymentScenario(PaymentScenario.timeout),
//                   ),
//                 ],
//               ),
//             ),
//           ),

//           const SizedBox(height: 16),

//           // API Tests Card
//           Card(
//             child: Padding(
//               padding: const EdgeInsets.all(16),
//               child: Column(
//                 crossAxisAlignment: CrossAxisAlignment.start,
//                 children: [
//                   const Text(
//                     'API Tests',
//                     style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
//                   ),
//                   const SizedBox(height: 16),
//                   _buildTestButton(
//                     'Test Create Order',
//                     Icons.add_shopping_cart,
//                     Colors.blue,
//                     _testCreateOrder,
//                   ),
//                   const SizedBox(height: 8),
//                   _buildTestButton(
//                     'Test Payment Verification',
//                     Icons.verified,
//                     Colors.blue,
//                     _testPaymentVerification,
//                   ),
//                   const SizedBox(height: 8),
//                   _buildTestButton(
//                     'Test Refund',
//                     Icons.undo,
//                     Colors.blue,
//                     _testRefund,
//                   ),
//                   const SizedBox(height: 8),
//                   _buildTestButton(
//                     'Clear Mock Data',
//                     Icons.clear_all,
//                     Colors.grey,
//                     _clearMockData,
//                   ),
//                 ],
//               ),
//             ),
//           ),

//           const SizedBox(height: 16),

//           // Test Results Card
//           if (_testResults.isNotEmpty) ...[
//             Card(
//               child: Padding(
//                 padding: const EdgeInsets.all(16),
//                 child: Column(
//                   crossAxisAlignment: CrossAxisAlignment.start,
//                   children: [
//                     Row(
//                       mainAxisAlignment: MainAxisAlignment.spaceBetween,
//                       children: [
//                         const Text(
//                           'Test Results',
//                           style: TextStyle(
//                             fontSize: 18,
//                             fontWeight: FontWeight.bold,
//                           ),
//                         ),
//                         TextButton(
//                           onPressed: () {
//                             setState(() {
//                               _testResults.clear();
//                             });
//                           },
//                           child: const Text('Clear'),
//                         ),
//                       ],
//                     ),
//                     const SizedBox(height: 8),
//                     ..._testResults.map(
//                       (result) => Padding(
//                         padding: const EdgeInsets.only(bottom: 4),
//                         child: Text(
//                           result,
//                           style: const TextStyle(fontSize: 12),
//                         ),
//                       ),
//                     ),
//                   ],
//                 ),
//               ),
//             ),
//           ],
//         ],
//       ),
//     );
//   }

//   Widget _buildTestButton(
//     String title,
//     IconData icon,
//     Color color,
//     VoidCallback onPressed,
//   ) {
//     return SizedBox(
//       width: double.infinity,
//       child: ElevatedButton.icon(
//         onPressed: onPressed,
//         icon: Icon(icon, color: Colors.white),
//         label: Text(title),
//         style: ElevatedButton.styleFrom(
//           backgroundColor: color,
//           foregroundColor: Colors.white,
//           padding: const EdgeInsets.symmetric(vertical: 12),
//         ),
//       ),
//     );
//   }

//   Future<void> _testPaymentScenario(PaymentScenario scenario) async {
//     _addTestResult('Testing ${scenario.name} scenario...');

//     try {
//       final request = PaymentFlowRequest(
//         amount: 10000,
//         currency: 'INR',
//         receipt: 'test_receipt_${DateTime.now().millisecondsSinceEpoch}',
//         customer: CustomerDetails(
//           name: 'Test User',
//           email: 'test@example.com',
//           phone: '+919876543210',
//         ),
//       );

//       final paymentMethod = PaymentMethodDetails(
//         type: 'card',
//         cardNumber: '4111111111111111',
//         cardHolderName: 'Test User',
//         expiryMonth: '12',
//         expiryYear: '25',
//         cvv: '123',
//       );

//       final response = await _mockGateway.simulatePaymentScenario(
//         request: request,
//         paymentMethod: paymentMethod,
//         scenario: scenario,
//       );

//       _addTestResult(
//         '${scenario.name.toUpperCase()}: ${response.success ? 'SUCCESS' : 'FAILED'} - ${response.message}',
//       );
//     } catch (e) {
//       _addTestResult('${scenario.name.toUpperCase()}: ERROR - $e');
//     }
//   }

//   Future<void> _testCreateOrder() async {
//     _addTestResult('Testing create order...');

//     try {
//       final request = PaymentOrderRequest(
//         amount: 5000,
//         currency: 'INR',
//         receipt: 'test_order_${DateTime.now().millisecondsSinceEpoch}',
//         notes: {'test': 'true'},
//       );

//       final order = await _mockGateway.createOrder(request);
//       _addTestResult('CREATE ORDER: SUCCESS - Order ID: ${order.orderId}');
//     } catch (e) {
//       _addTestResult('CREATE ORDER: ERROR - $e');
//     }
//   }

//   Future<void> _testPaymentVerification() async {
//     _addTestResult('Testing payment verification...');

//     try {
//       final request = PaymentVerificationRequest(
//         orderId: 'test_order_123',
//         paymentId: 'test_payment_123',
//         signature: 'test_signature_123',
//       );

//       final isValid = await _mockGateway.verifyPayment(request);
//       _addTestResult('VERIFICATION: ${isValid ? 'SUCCESS' : 'FAILED'}');
//     } catch (e) {
//       _addTestResult('VERIFICATION: ERROR - $e');
//     }
//   }

//   Future<void> _testRefund() async {
//     _addTestResult('Testing refund...');

//     try {
//       final request = PaymentRefundRequest(
//         paymentId: 'test_payment_123',
//         amount: 1000,
//         reason: 'Test refund',
//       );

//       final refund = await _mockGateway.refundPayment(request);
//       _addTestResult(
//         'REFUND: ${refund.success ? 'SUCCESS' : 'FAILED'} - ${refund.message}',
//       );
//     } catch (e) {
//       _addTestResult('REFUND: ERROR - $e');
//     }
//   }

//   void _clearMockData() {
//     _mockGateway.clearMockData();
//     _addTestResult('Mock data cleared');
//   }

//   void _addTestResult(String result) {
//     setState(() {
//       _testResults.insert(
//         0,
//         '${DateTime.now().toString().substring(11, 19)}: $result',
//       );
//       if (_testResults.length > 20) {
//         _testResults.removeLast();
//       }
//     });
//   }
// }
