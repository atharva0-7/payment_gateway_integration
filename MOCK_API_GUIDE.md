# Mock API Testing Guide

This guide explains how to use the comprehensive mock API system I've implemented for testing your payment gateway without making real API calls.

## 🎯 **What is Mock API Testing?**

Mock API testing allows you to:
- **Test payment flows** without real money transactions
- **Simulate different scenarios** (success, failure, network errors)
- **Develop and debug** without Razorpay credentials
- **Test edge cases** and error conditions safely
- **Speed up development** with instant responses

## 🔧 **How to Use Mock APIs**

### **1. Enable Mock Mode**

In `lib/config/payment_config.dart`, set:

```dart
class PaymentConfig {
  static const bool useMockGateway = true; // Set to true for mock mode
  static const bool enableNetworkDelay = true; // Simulate real API delays
  static const bool enableRandomFailures = false; // Simulate random failures
  static const double failureRate = 0.1; // 10% chance of failure
}
```

### **2. Run the App**

```bash
flutter run
```

You'll see a **"Mock API Testing"** button on the main screen when mock mode is enabled.

### **3. Access Mock Testing Screen**

Tap the **"Mock API Testing"** button to access the comprehensive testing interface.

## 🧪 **Mock Testing Features**

### **Configuration Controls**

- **Network Delay**: Simulate real API response times (500ms - 1.5s)
- **Random Failures**: Enable random API failures for stress testing
- **Failure Rate**: Control the percentage of random failures (0-100%)

### **Test Scenarios**

#### **1. Successful Payment**
- Tests normal payment processing
- Returns success response with payment details
- Simulates real payment flow

#### **2. Failed Payment**
- Tests payment failure scenarios
- Simulates insufficient funds, card declined, etc.
- Tests error handling

#### **3. Network Error**
- Tests network connectivity issues
- Simulates API timeouts and connection failures
- Tests offline scenarios

#### **4. Timeout Error**
- Tests payment timeout scenarios
- Simulates slow API responses
- Tests timeout handling

### **API Tests**

#### **Create Order Test**
- Tests order creation API
- Generates mock order responses
- Validates order data structure

#### **Payment Verification Test**
- Tests payment signature verification
- Simulates verification process
- Tests security validation

#### **Refund Test**
- Tests refund processing
- Simulates refund scenarios
- Tests refund data handling

## 📊 **Mock Data Generation**

The system includes a comprehensive mock data generator:

### **Customer Data**
```dart
final customer = MockDataGenerator.generateCustomer();
// Generates: name, email, phone, ID
```

### **Payment Methods**
```dart
final cardMethod = MockDataGenerator.generatePaymentMethod(PaymentMethodType.card);
// Generates: card number, expiry, CVV, holder name

final upiMethod = MockDataGenerator.generatePaymentMethod(PaymentMethodType.upi);
// Generates: UPI ID
```

### **Payment Requests**
```dart
final request = MockDataGenerator.generatePaymentRequest(
  amount: 10000,
  currency: 'INR',
  receipt: 'test_receipt',
);
```

### **API Responses**
```dart
final response = MockDataGenerator.generateApiResponse('create_order', {
  'amount': 10000,
  'currency': 'INR',
});
```

## 🔄 **Switching Between Mock and Real APIs**

### **For Development (Mock Mode)**
```dart
// In payment_config.dart
static const bool useMockGateway = true;
```

### **For Production (Real APIs)**
```dart
// In payment_config.dart
static const bool useMockGateway = false;

// Update with real credentials
static const String razorpayKeyId = 'rzp_live_YOUR_ACTUAL_KEY_ID';
static const String razorpayKeySecret = 'YOUR_ACTUAL_KEY_SECRET';
```

## 🎮 **Interactive Testing**

### **Real-time Configuration**
- Toggle network delays on/off
- Adjust failure rates with slider
- Enable/disable random failures
- Clear mock data for fresh testing

### **Live Test Results**
- Real-time test result logging
- Timestamped test outcomes
- Success/failure tracking
- Error message display

### **Mock Data Inspection**
- View all created orders
- Inspect payment details
- Check refund records
- Clear data for fresh tests

## 🚀 **Advanced Mock Features**

### **Scenario-based Testing**
```dart
// Test specific scenarios
final response = await mockGateway.simulatePaymentScenario(
  request: paymentRequest,
  paymentMethod: paymentMethod,
  scenario: PaymentScenario.success, // or failure, networkError, timeout
);
```

### **Custom Mock Behavior**
```dart
// Configure mock gateway
mockGateway.setSimulateNetworkDelay(true);
mockGateway.setSimulateRandomFailures(true);
mockGateway.setFailureRate(0.2); // 20% failure rate
```

### **Mock Data Management**
```dart
// Get mock data
final orders = mockGateway.getMockOrders();
final payments = mockGateway.getMockPayments();
final refunds = mockGateway.getMockRefunds();

// Clear all mock data
mockGateway.clearMockData();
```

## 📱 **UI Testing Features**

### **Payment Method Testing**
- Test all payment methods (cards, UPI, net banking, etc.)
- Validate form inputs and validation
- Test different payment scenarios

### **Error Handling Testing**
- Test network error displays
- Test validation error messages
- Test timeout handling
- Test retry mechanisms

### **Flow Testing**
- Test complete payment flows
- Test navigation between screens
- Test state management
- Test user interactions

## 🔍 **Debugging with Mock APIs**

### **Console Logging**
- All mock API calls are logged
- Response data is displayed
- Error messages are shown
- Timing information is provided

### **State Inspection**
- View current payment state
- Inspect order data
- Check payment details
- Monitor refund status

### **Error Simulation**
- Simulate specific error conditions
- Test error recovery
- Validate error messages
- Test retry logic

## 🎯 **Best Practices**

### **1. Start with Mock Mode**
- Always start development with mock APIs
- Test all scenarios before switching to real APIs
- Validate error handling with mock failures

### **2. Test Edge Cases**
- Test with different amounts
- Test with various payment methods
- Test error conditions
- Test network issues

### **3. Validate Real API Integration**
- Switch to real APIs for final testing
- Test with actual Razorpay credentials
- Validate production scenarios
- Test with real payment methods

### **4. Monitor Test Results**
- Use the test results panel
- Track success/failure rates
- Monitor error patterns
- Validate response data

## 🛠 **Troubleshooting**

### **Mock API Not Working**
- Check `useMockGateway = true` in config
- Verify mock gateway initialization
- Check console for error messages

### **Tests Not Running**
- Ensure mock gateway is initialized
- Check test method implementations
- Verify import statements

### **Data Not Clearing**
- Use "Clear Mock Data" button
- Restart the app
- Check mock data storage

## 📈 **Performance Testing**

### **Load Testing**
- Test with multiple concurrent requests
- Simulate high-volume scenarios
- Test with random failures enabled
- Monitor response times

### **Stress Testing**
- Enable random failures
- Set high failure rates
- Test error recovery
- Validate system stability

## 🎉 **Benefits of Mock API Testing**

✅ **No Real Money**: Test without financial risk
✅ **Fast Development**: Instant API responses
✅ **Comprehensive Testing**: All scenarios covered
✅ **Error Simulation**: Test failure conditions
✅ **Offline Development**: Work without internet
✅ **Cost Effective**: No API call charges
✅ **Safe Testing**: No production data risk
✅ **Rapid Iteration**: Quick test cycles

## 🚀 **Next Steps**

1. **Enable mock mode** in your configuration
2. **Run the app** and access mock testing
3. **Test all scenarios** using the testing interface
4. **Validate your UI** with different payment flows
5. **Switch to real APIs** when ready for production
6. **Test with real credentials** for final validation

The mock API system provides a complete testing environment that allows you to develop, test, and validate your payment gateway implementation safely and efficiently!
