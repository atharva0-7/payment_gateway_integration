# Flutter Payment App Frontend

A Flutter mobile application with comprehensive payment integration supporting multiple payment methods and custom UI flows.

## 📱 Features

- **Custom Payment UI**: Complete payment flow with custom screens
- **Multiple Payment Methods**: UPI, Cards, Net Banking, Wallets
- **UPI Deep Linking**: Direct integration with UPI apps
- **Razorpay SDK Integration**: Alternative SDK-based payment flow
- **Real-time Status Updates**: Payment status polling
- **Clean Architecture**: Domain, Data, and Presentation layers

## 🏗️ Architecture

```
lib/
├── config/                  # Configuration files
├── data/                   # Data layer
│   ├── datasources/       # Remote and local data sources
│   ├── repositories/      # Repository implementations
│   └── models/           # Data models
├── domain/               # Domain layer
│   ├── entities/        # Business entities
│   ├── repositories/    # Repository interfaces
│   └── usecases/       # Use cases
├── presentation/        # Presentation layer
│   ├── providers/      # State management
│   └── screens/       # UI screens
└── services/          # External services
```

## 🚀 Getting Started

### Prerequisites
- Flutter SDK 3.0+
- Android Studio / Xcode
- Backend API running

### Installation
```bash
flutter pub get
```

### Configuration
Update `lib/config/backend_config.dart`:
```dart
static String get baseUrl => 'https://your-backend-url.com/api';
```

### Running the App
```bash
flutter run
```

## 📱 Screens

### Home Screen
- Payment flow selection (Custom UI vs SDK)
- Payment method selection
- Payment status display

### Payment Flow Screens
- **Payment Method Screen**: Select payment method
- **Payment Details Screen**: Enter payment details
- **Payment Processing Screen**: Show processing status
- **Payment Result Screen**: Display success/failure
- **UPI App Selection Screen**: Select UPI app for deep linking

## 🔧 Configuration

### Backend URL
Update the backend URL in `lib/config/backend_config.dart`:
```dart
static String get baseUrl => 'http://your-backend-url:port/api';
```

### Razorpay Keys
Update Razorpay keys in `lib/services/razorpay_service.dart`:
```dart
static const String _keyId = 'YOUR_RAZORPAY_KEY_ID';
static const String _keySecret = 'YOUR_RAZORPAY_KEY_SECRET';
```

## 🧪 Testing

### Unit Tests
```bash
flutter test
```

### Integration Tests
```bash
flutter test integration_test/
```

## 📦 Dependencies

### Core Dependencies
- `flutter`: Flutter framework
- `provider`: State management
- `http`: HTTP client
- `get_it`: Dependency injection

### Payment Dependencies
- `razorpay_flutter`: Razorpay SDK
- `url_launcher`: Deep linking
- `crypto`: Signature verification

### UI Dependencies
- `fluttertoast`: Toast messages
- `intl`: Internationalization

## 🔄 Payment Flows

### 1. Custom UI Flow
1. User selects payment method
2. Enters payment details
3. Creates order via backend API
4. Processes payment with selected gateway
5. Shows success/failure result

### 2. UPI Deep Link Flow
1. User selects UPI app
2. App creates Razorpay order
3. Launches UPI app with deep link
4. User completes payment in UPI app
5. Returns to app with status

### 3. Razorpay SDK Flow
1. User initiates payment
2. App creates order
3. Launches Razorpay SDK
4. User completes payment in Razorpay UI
5. Returns to app with result

## 🛠️ Development

### Adding New Payment Methods
1. Update `PaymentMethodEntity` in domain layer
2. Add UI components in presentation layer
3. Update backend API calls in data layer

### Adding New Screens
1. Create screen in `lib/presentation/screens/`
2. Add navigation in `home_screen.dart`
3. Update routing if needed

### State Management
The app uses Provider for state management:
- `PaymentProvider`: Manages payment state
- `PaymentFlowProvider`: Manages payment flow state

## 📱 Platform Support

- **Android**: API level 21+
- **iOS**: iOS 11.0+
- **Web**: Chrome, Firefox, Safari

## 🔒 Security

- All API calls use HTTPS
- Payment data is not stored locally
- Signature verification for webhooks
- Secure key management

## 🐛 Troubleshooting

### Common Issues
1. **Backend Connection**: Check backend URL and network
2. **Razorpay Keys**: Verify key configuration
3. **UPI Deep Links**: Check UPI app installation
4. **Build Issues**: Run `flutter clean && flutter pub get`

### Debug Mode
Enable debug logging in `main.dart`:
```dart
debugPrint('Debug message');
```

## 📄 License

This project is licensed under the MIT License.