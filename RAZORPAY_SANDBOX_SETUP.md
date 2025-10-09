# 🚀 Razorpay Sandbox Setup Guide

## 📋 **Quick Setup Checklist**

### ✅ **Step 1: Get Razorpay Sandbox Credentials**

1. **Go to Razorpay Dashboard**: https://dashboard.razorpay.com/
2. **Sign up/Login** with your account
3. **Go to Settings → API Keys**
4. **Make sure you're in TEST MODE** (not LIVE MODE)
5. **Copy your credentials**:
   - **Key ID**: `rzp_test_xxxxxxxxxxxxx`
   - **Key Secret**: `xxxxxxxxxxxxxxxxxxxxxxxx`

### ✅ **Step 2: Update Configuration**

1. **Open**: `lib/config/razorpay_config.dart`
2. **Replace the placeholder values**:
   ```dart
   static const String sandboxKeyId = 'rzp_test_YOUR_ACTUAL_KEY_ID';
   static const String sandboxKeySecret = 'YOUR_ACTUAL_KEY_SECRET';
   ```

### ✅ **Step 3: Switch to Razorpay Sandbox**

1. **Open**: `lib/config/payment_config.dart`
2. **Set**: `useMockGateway = false` (already done)
3. **Run the app** to test with real Razorpay sandbox

## 🔧 **Configuration Files**

### **lib/config/razorpay_config.dart**
```dart
class RazorpayConfig {
  // SANDBOX CREDENTIALS (for testing)
  static const String sandboxKeyId = 'rzp_test_YOUR_ACTUAL_KEY_ID';
  static const String sandboxKeySecret = 'YOUR_ACTUAL_KEY_SECRET';
  
  // PRODUCTION CREDENTIALS (for live)
  static const String productionKeyId = 'rzp_live_YOUR_LIVE_KEY_ID';
  static const String productionKeySecret = 'YOUR_LIVE_KEY_SECRET';
  
  // ENVIRONMENT (false = sandbox, true = production)
  static const bool isProduction = false;
}
```

### **lib/config/payment_config.dart**
```dart
class PaymentConfig {
  // GATEWAY SELECTION (false = Razorpay, true = Mock)
  static const bool useMockGateway = false;
  
  // Automatically uses RazorpayConfig credentials
  static String get razorpayKeyId => RazorpayConfig.currentKeyId;
  static String get razorpayKeySecret => RazorpayConfig.currentKeySecret;
}
```

## 🧪 **Testing with Sandbox**

### **Test Payment Flow**
1. **Run the app**: `flutter run`
2. **Click "Small Payment"** or "Large Payment"
3. **Select payment method** (Card, UPI, Net Banking)
4. **Use test data**:
   - **Card**: `4111 1111 1111 1111`
   - **CVV**: Any 3 digits
   - **Expiry**: Any future date
   - **UPI ID**: Any valid UPI ID format

### **Test UPI Apps**
1. **Select UPI payment method**
2. **Click "Select UPI App"**
3. **Choose Google Pay, PhonePe, etc.**
4. **App will redirect to UPI app**
5. **Complete payment in UPI app**
6. **Return to your app** to see status

## 🔍 **Verification**

### **Check Configuration Status**
The app will show:
- ✅ **"Razorpay (Sandbox)"** - if configured correctly
- ❌ **"Please update credentials"** - if credentials are missing

### **Test API Calls**
1. **Go to Mock Test Screen**
2. **Click "Test Create Order"**
3. **Should create real Razorpay order** (if credentials are valid)

## 🚨 **Common Issues**

### **Issue 1: "Transaction failed, create order first"**
- **Cause**: Invalid or missing Razorpay credentials
- **Fix**: Update `sandboxKeyId` and `sandboxKeySecret` in `razorpay_config.dart`

### **Issue 2: "No active order, please start payment first"**
- **Cause**: Order creation failed
- **Fix**: Check Razorpay credentials and network connection

### **Issue 3: Build errors**
- **Cause**: Missing dependencies
- **Fix**: Run `flutter pub get`

## 📱 **Sandbox vs Production**

| Feature | Sandbox | Production |
|---------|---------|------------|
| **Credentials** | `rzp_test_...` | `rzp_live_...` |
| **Payments** | Test mode | Real money |
| **API Calls** | Test endpoints | Live endpoints |
| **Webhooks** | Test webhooks | Live webhooks |

## 🔐 **Security Notes**

- **Never commit real credentials** to version control
- **Use environment variables** for production
- **Test thoroughly** in sandbox before going live
- **Keep credentials secure** and rotate regularly

## 📞 **Support**

- **Razorpay Docs**: https://razorpay.com/docs/
- **Test Cards**: https://razorpay.com/docs/payment-gateway/test-card-details/
- **API Reference**: https://razorpay.com/docs/api/

---

**🎯 Next Steps:**
1. Get your Razorpay sandbox credentials
2. Update `lib/config/razorpay_config.dart`
3. Run the app and test payments
4. Check the status in the app
