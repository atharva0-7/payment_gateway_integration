# Payment Gateway Abstraction Layer

This module provides a flexible, extensible payment gateway abstraction layer that allows easy integration of multiple payment providers in your Flutter application.

## 🏗️ Architecture

### Core Components

1. **PaymentGatewayInterface** - Abstract interface defining common payment operations
2. **PaymentGatewayFactory** - Factory for creating gateway instances
3. **PaymentGatewayManager** - Manager for handling multiple gateways
4. **PaymentGatewayConfig** - Configuration management system
5. **Gateway Implementations** - Concrete implementations for each provider

### Supported Payment Gateways

- ✅ **Razorpay** - Complete implementation
- ✅ **PhonePe** - Complete implementation  
- ✅ **PayU** - Complete implementation
- ✅ **PayTM** - Complete implementation

## 🚀 Quick Start

### 1. Basic Usage

```dart
// Get gateway manager
final gatewayManager = di.sl<PaymentGatewayManager>();

// Get specific gateway
final razorpayGateway = gatewayManager.getGateway(PaymentGatewayType.razorpay);

// Create order
final orderResponse = await razorpayGateway.createOrder(
  amount: 10000, // ₹100.00 in paise
  currency: 'INR',
  description: 'Test Payment',
);

// Process payment
final paymentRequest = PaymentRequest(
  orderId: orderResponse.orderId!,
  amount: 10000,
  currency: 'INR',
  description: 'Test Payment',
  method: PaymentMethodType.upi,
  customer: {
    'name': 'John Doe',
    'email': 'john@example.com',
    'phone': '+919876543210',
  },
);

final paymentResponse = await razorpayGateway.processPayment(paymentRequest);
```

### 2. Multi-Gateway Selection

```dart
// Show gateway selection screen
Navigator.of(context).push(
  MaterialPageRoute(
    builder: (context) => PaymentGatewaySelectionScreen(
      amount: 10000,
      currency: 'INR',
      description: 'Test Payment',
      onGatewaySelected: (gatewayType) {
        // Handle selected gateway
        _processPaymentWithGateway(gatewayType, 10000, 'Test Payment');
      },
    ),
  ),
);
```

## 🔧 Configuration

### Gateway Configuration

Each payment gateway is configured with hardcoded settings in their respective implementation files. The configuration includes:

- **Gateway Details** - Name, description, logo URL
- **Supported Methods** - UPI, NetBanking, Cards, Wallets, etc.
- **UI Specifications** - Colors, styling, features
- **Credentials** - API keys and secrets (handled securely)

### Gateway Initialization

```dart
// Gateways are automatically initialized with their configurations
final gatewayManager = di.sl<PaymentGatewayManager>();
await gatewayManager.initializeAll();

// Get specific gateway
final razorpayGateway = gatewayManager.getGateway(PaymentGatewayType.razorpay);
```

## 🎯 Payment Methods

### Supported Payment Methods

- **UPI** - Unified Payments Interface
- **NetBanking** - Internet Banking
- **Card** - Credit/Debit Cards
- **Wallet** - Digital Wallets
- **EMI** - Equated Monthly Installments
- **Pay Later** - Buy Now Pay Later

### Payment Method Selection

```dart
// Check if method is supported
final isUpiSupported = gateway.isMethodSupported(PaymentMethodType.upi);

// Get supported methods
final supportedMethods = gateway.getSupportedMethods();

// Create payment with specific method
final paymentRequest = PaymentRequest(
  orderId: 'order_123',
  amount: 10000,
  currency: 'INR',
  description: 'Test Payment',
  method: PaymentMethodType.upi,
  upiId: 'user@paytm', // For UPI payments
  bankCode: 'HDFC', // For NetBanking
);
```

## 🔄 UPI Collect Flow

### Create UPI Collect Request

```dart
final upiCollectRequest = UpiCollectRequest(
  upiId: 'user@paytm',
  amount: 10000,
  currency: 'INR',
  description: 'Test UPI Collect',
  merchantId: 'MERCHANT123',
  merchantName: 'Your Store',
);

final upiResponse = await gateway.createUpiCollectRequest(upiCollectRequest);

if (upiResponse.success && upiResponse.deepLink != null) {
  // Launch UPI app with deep link
  await launchUrl(Uri.parse(upiResponse.deepLink!));
}
```

### Verify UPI ID

```dart
final isValid = await gateway.verifyUpiId('user@paytm');
if (isValid) {
  // Proceed with UPI payment
}
```

## 🎨 UI Integration

### Gateway Selection Screen

The `PaymentGatewaySelectionScreen` provides a beautiful UI for gateway selection:

- **Payment Summary** - Shows amount, currency, description
- **Gateway Cards** - Displays available gateways with logos and features
- **Method Tags** - Shows supported payment methods
- **Responsive Design** - Adapts to different screen sizes

### Custom UI Specifications

```dart
// Get UI specifications for a gateway
final uiSpecs = gateway.getUISpecifications();

// Access colors, logos, and features
final primaryColor = Color(int.parse(uiSpecs['primaryColor'].substring(1), radix: 16));
final logoUrl = uiSpecs['logoUrl'];
final features = uiSpecs['features'] as List<String>;
```

## 🔒 Security

### Signature Verification

```dart
// Verify payment signature
final isValid = await gateway.verifySignature(
  payload: webhookPayload,
  signature: webhookSignature,
);
```

### Callback Handling

```dart
// Handle payment callbacks
final paymentResponse = await gateway.handleCallback(callbackData);

if (paymentResponse.success) {
  // Payment successful
  print('Payment ID: ${paymentResponse.paymentId}');
} else {
  // Payment failed
  print('Error: ${paymentResponse.message}');
}
```

## 🚀 Adding New Payment Gateways

### 1. Create Gateway Implementation

```dart
class NewGateway implements PaymentGatewayInterface {
  @override
  PaymentGatewayType get gatewayType => PaymentGatewayType.newGateway;

  @override
  Future<void> initialize() async {
    _config = const PaymentGatewayConfig(
      gatewayId: 'newgateway',
      name: 'New Gateway',
      description: 'New Payment Gateway',
      logoUrl: 'https://example.com/logo.svg',
      supportedMethods: [PaymentMethodType.upi, PaymentMethodType.card],
      isEnabled: true,
    );
  }

  // Implement all required methods...
}
```

### 2. Register Gateway

```dart
// In PaymentGatewayFactory
static final Map<PaymentGatewayType, PaymentGatewayInterface Function()> _gateways = {
  PaymentGatewayType.razorpay: () => RazorpayGateway(),
  PaymentGatewayType.phonepe: () => PhonepeGateway(),
  PaymentGatewayType.payu: () => PayuGateway(),
  PaymentGatewayType.paytm: () => PaytmGateway(),
  PaymentGatewayType.newGateway: () => NewGateway(), // Add new gateway
};
```

### 3. Update Gateway Factory

```dart
// Add new gateway to the factory
static final Map<PaymentGatewayType, PaymentGatewayInterface Function()> _gateways = {
  PaymentGatewayType.razorpay: () => RazorpayGateway(apiClient: di.sl<ApiClient>()),
  PaymentGatewayType.phonepe: () => PhonepeGateway(apiClient: di.sl<ApiClient>()),
  PaymentGatewayType.payu: () => PayuGateway(apiClient: di.sl<ApiClient>()),
  PaymentGatewayType.paytm: () => PaytmGateway(apiClient: di.sl<ApiClient>()),
  PaymentGatewayType.newGateway: () => NewGateway(apiClient: di.sl<ApiClient>()), // Add new gateway
};
```

## 📊 Error Handling

### Payment Response

```dart
final paymentResponse = await gateway.processPayment(request);

if (paymentResponse.success) {
  // Success
  print('Payment ID: ${paymentResponse.paymentId}');
  print('Status: ${paymentResponse.status}');
} else {
  // Error
  print('Error: ${paymentResponse.message}');
  print('Status: ${paymentResponse.status}');
}
```

### Exception Handling

```dart
try {
  final response = await gateway.processPayment(request);
  // Handle response
} on PaymentGatewayException catch (e) {
  // Handle gateway-specific errors
  print('Gateway Error: ${e.message}');
} catch (e) {
  // Handle general errors
  print('General Error: $e');
}
```

## 🧪 Testing

### Unit Testing

```dart
// Mock gateway for testing
class MockGateway implements PaymentGatewayInterface {
  @override
  Future<PaymentResponse> processPayment(PaymentRequest request) async {
    return PaymentResponse(
      success: true,
      paymentId: 'mock_payment_123',
      orderId: request.orderId,
      status: PaymentStatus.captured,
      message: 'Mock payment successful',
    );
  }
  
  // Implement other methods...
}
```

### Integration Testing

```dart
// Test with real gateway
final gateway = PaymentGatewayFactory.createGateway(PaymentGatewayType.razorpay);
await gateway.initialize();

final response = await gateway.createOrder(
  amount: 100,
  currency: 'INR',
  description: 'Test Order',
);

expect(response.success, true);
expect(response.orderId, isNotNull);
```

## 📈 Performance

### Lazy Loading

Gateways are initialized only when needed:

```dart
// Gateway is initialized on first access
final gateway = gatewayManager.getGateway(PaymentGatewayType.razorpay);
```

### Caching

Gateway instances are cached for better performance:

```dart
// Gateways are initialized once and cached
final gateway = gatewayManager.getGateway(PaymentGatewayType.razorpay);
```

## 🔧 Troubleshooting

### Common Issues

1. **Gateway not initialized**
   ```dart
   // Ensure gateway is initialized
   await gatewayManager.initializeGateway(PaymentGatewayType.razorpay);
   ```

2. **Gateway not available**
   ```dart
   // Check if gateway is initialized
   final isInitialized = gatewayManager.isGatewayInitialized(PaymentGatewayType.razorpay);
   ```

3. **Payment method not supported**
   ```dart
   // Check supported methods
   final isSupported = gateway.isMethodSupported(PaymentMethodType.upi);
   ```

### Debug Logging

Enable debug logging for troubleshooting:

```dart
// In main.dart
LoggingConfig.configureForEnvironment('development');
```

## 📚 API Reference

### PaymentGatewayInterface

- `createOrder()` - Create payment order
- `processPayment()` - Process payment
- `capturePayment()` - Capture authorized payment
- `getPaymentStatus()` - Get payment status
- `verifySignature()` - Verify payment signature
- `createUpiCollectRequest()` - Create UPI collect request
- `verifyUpiId()` - Verify UPI ID
- `handleCallback()` - Handle payment callback
- `cancelPayment()` - Cancel payment
- `refundPayment()` - Refund payment

### PaymentGatewayManager

- `initializeAll()` - Initialize all gateways
- `getGateway()` - Get specific gateway
- `getAllGateways()` - Get all initialized gateways
- `getGatewaysForMethod()` - Get gateways supporting specific method

## 🤝 Contributing

1. Fork the repository
2. Create feature branch
3. Implement new gateway
4. Add tests
5. Update documentation
6. Submit pull request

## 📄 License

This project is licensed under the MIT License - see the LICENSE file for details.
