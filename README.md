# Razorpay Flutter Payment App

A comprehensive payment integration app with Flutter frontend and Python backend, supporting multiple payment gateways and custom UI flows.

## 📁 Project Structure

```
razorpay_flutter_app/
├── frontend/                 # Flutter Mobile App
│   ├── lib/                 # Flutter source code
│   ├── android/             # Android platform files
│   ├── ios/                 # iOS platform files
│   ├── pubspec.yaml         # Flutter dependencies
│   └── README.md            # Frontend documentation
├── backend/                 # Python Flask Backend
│   ├── app.py              # Main Flask application
│   ├── config.py           # Configuration settings
│   ├── models/             # Data models
│   ├── routes/             # API routes
│   ├── services/           # Business logic
│   ├── utils/              # Utility functions
│   ├── requirements.txt    # Python dependencies
│   └── README.md           # Backend documentation
├── *.md                    # Project documentation
└── README.md               # This file
```

## 🚀 Features

### Frontend (Flutter)
- **Custom Payment UI**: Complete payment flow with custom screens
- **Multiple Payment Methods**: UPI, Cards, Net Banking, Wallets
- **UPI Deep Linking**: Direct integration with UPI apps (Google Pay, PhonePe, Paytm, etc.)
- **Razorpay SDK Integration**: Alternative SDK-based payment flow
- **Real-time Status Updates**: Payment status polling and webhook handling
- **Clean Architecture**: Domain, Data, and Presentation layers

### Backend (Python Flask)
- **Multi-Gateway Support**: Razorpay, Stripe, PayU, Cashfree
- **RESTful APIs**: Complete payment processing APIs
- **Webhook Handling**: Real-time payment status updates
- **Order Management**: Order creation and tracking
- **Payment Verification**: Signature verification and security

## 🛠️ Setup Instructions

### Prerequisites
- Flutter SDK (3.0+)
- Python 3.9+
- Android Studio / Xcode
- Razorpay Account (Test/Live)

### Frontend Setup
```bash
cd frontend
flutter pub get
flutter run
```

### Backend Setup
```bash
cd backend
pip install -r requirements.txt
python app.py
```

## 📱 Payment Flows

### 1. Custom UI Flow
- User selects payment method
- Enters payment details
- Creates order via backend
- Processes payment with selected gateway
- Handles success/failure

### 2. UPI Deep Link Flow
- User selects UPI app
- App creates Razorpay order
- Launches UPI app with deep link
- User completes payment in UPI app
- Returns to app with status

### 3. Razorpay SDK Flow
- User initiates payment
- App creates order
- Launches Razorpay SDK
- User completes payment in Razorpay UI
- Returns to app with result

## 🔌 API Endpoints

### Order Management
- `POST /api/create-order` - Create payment order
- `GET /api/order-status/{order_id}` - Get order status

### Payment Processing
- `POST /api/create-payment` - Create payment with gateway
- `GET /api/payment-status/{payment_id}` - Get payment status
- `POST /api/capture-payment` - Capture authorized payment

### Webhooks & Callbacks
- `POST /api/webhook` - Receive gateway webhooks
- `GET /api/payment-callback` - Handle payment redirects

### Health & Configuration
- `GET /api/health` - Service health check
- `GET /api/payment-methods` - Available payment methods

## 🔧 Configuration

### Frontend Configuration
Update `lib/config/backend_config.dart`:
```dart
static String get baseUrl => 'https://your-backend-url.com/api';
```

### Backend Configuration
Create `.env` file in backend directory:
```
RAZORPAY_KEY_ID=your_key_id
RAZORPAY_KEY_SECRET=your_key_secret
RAZORPAY_WEBHOOK_SECRET=your_webhook_secret
```

## 📚 Documentation

- [Frontend README](frontend/README.md) - Flutter app documentation
- [Backend README](backend/README.md) - Python backend documentation
- [API Documentation](API_DOCUMENTATION.md) - Complete API reference
- [Setup Guide](SETUP_INSTRUCTIONS.md) - Detailed setup instructions

## 🧪 Testing

### Frontend Testing
```bash
cd frontend
flutter test
```

### Backend Testing
```bash
cd backend
python -m pytest
```

## 🚀 Deployment

### Frontend Deployment
- **Android**: Generate APK/AAB for Play Store
- **iOS**: Build for App Store
- **Web**: Deploy to web hosting

### Backend Deployment
- **Cloud**: Deploy to AWS, GCP, or Azure
- **Docker**: Use provided Dockerfile
- **Local**: Run with ngrok for testing

## 📄 License

This project is licensed under the MIT License - see the LICENSE file for details.

## 🤝 Contributing

1. Fork the repository
2. Create a feature branch
3. Make your changes
4. Add tests
5. Submit a pull request

## 📞 Support

For support and questions:
- Create an issue in the repository
- Check the documentation
- Review the API reference

---

**Note**: This is a demo application. For production use, ensure proper security measures, error handling, and compliance with payment gateway requirements.# payment_gateway_integration
