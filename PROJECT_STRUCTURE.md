# Project Structure Overview

## 📁 Directory Structure

```
razorpay_flutter_app/
├── frontend/                    # Flutter Mobile Application
│   ├── lib/                    # Flutter source code
│   │   ├── config/            # Configuration files
│   │   │   └── backend_config.dart
│   │   ├── data/              # Data layer
│   │   │   ├── datasources/   # Remote and local data sources
│   │   │   ├── repositories/  # Repository implementations
│   │   │   └── models/        # Data models
│   │   ├── domain/            # Domain layer
│   │   │   ├── entities/      # Business entities
│   │   │   ├── repositories/  # Repository interfaces
│   │   │   └── usecases/      # Use cases
│   │   ├── presentation/      # Presentation layer
│   │   │   ├── providers/     # State management
│   │   │   └── screens/       # UI screens
│   │   └── services/          # External services
│   ├── android/               # Android platform files
│   ├── ios/                   # iOS platform files
│   ├── pubspec.yaml           # Flutter dependencies
│   └── README.md              # Frontend documentation
├── backend/                    # Python Flask Backend
│   ├── app.py                 # Main Flask application
│   ├── config.py              # Configuration settings
│   ├── models/                # Data models
│   │   └── payment_models.py
│   ├── routes/                # API routes
│   │   └── payment_routes.py
│   ├── services/              # Business logic
│   │   └── razorpay_service.py
│   ├── utils/                 # Utility functions
│   ├── requirements.txt       # Python dependencies
│   └── README.md              # Backend documentation
├── *.md                       # Project documentation
├── setup.sh                   # Setup script
└── README.md                  # Main project documentation
```

## 🚀 Quick Start

### 1. Run Setup Script
```bash
./setup.sh
```

### 2. Configure Credentials
- Update `backend/.env` with your Razorpay credentials
- Update `frontend/lib/config/backend_config.dart` with your backend URL

### 3. Run the Application
```bash
# Run both frontend and backend
./run_both.sh

# Or run separately
./run_frontend.sh  # Flutter app
./run_backend.sh   # Python backend
```

## 📱 Frontend (Flutter)

### Key Features
- **Custom Payment UI**: Complete payment flow with custom screens
- **Multiple Payment Methods**: UPI, Cards, Net Banking, Wallets
- **UPI Deep Linking**: Direct integration with UPI apps
- **Razorpay SDK Integration**: Alternative SDK-based payment flow
- **Real-time Status Updates**: Payment status polling
- **Clean Architecture**: Domain, Data, and Presentation layers

### Architecture
- **Domain Layer**: Business logic and entities
- **Data Layer**: API calls and local storage
- **Presentation Layer**: UI screens and state management

### Key Files
- `lib/main.dart`: App entry point
- `lib/presentation/screens/home_screen.dart`: Main screen
- `lib/presentation/screens/payment_flow_screen.dart`: Payment flow
- `lib/presentation/screens/upi_app_selection_screen.dart`: UPI app selection
- `lib/config/backend_config.dart`: Backend configuration

## 🐍 Backend (Python Flask)

### Key Features
- **Multi-Gateway Support**: Razorpay, Stripe, PayU, Cashfree
- **RESTful APIs**: Complete payment processing endpoints
- **Webhook Handling**: Real-time payment status updates
- **Order Management**: Order creation and tracking
- **Payment Verification**: Signature verification and security

### Architecture
- **Routes**: API endpoints
- **Services**: Business logic
- **Models**: Data structures
- **Utils**: Helper functions

### Key Files
- `app.py`: Main Flask application
- `config.py`: Configuration settings
- `routes/payment_routes.py`: Payment API endpoints
- `services/razorpay_service.py`: Razorpay integration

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
Update `frontend/lib/config/backend_config.dart`:
```dart
static String get baseUrl => 'https://your-backend-url.com/api';
```

### Backend Configuration
Create `backend/.env`:
```env
RAZORPAY_KEY_ID=your_razorpay_key_id
RAZORPAY_KEY_SECRET=your_razorpay_key_secret
RAZORPAY_WEBHOOK_SECRET=your_webhook_secret
```

## 📚 Documentation

- **Main README**: `README.md` - Project overview
- **Frontend README**: `frontend/README.md` - Flutter app documentation
- **Backend README**: `backend/README.md` - Python backend documentation
- **API Documentation**: `API_DOCUMENTATION.md` - Complete API reference
- **Setup Guide**: `SETUP_INSTRUCTIONS.md` - Detailed setup instructions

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

## 🔒 Security

- All API calls use HTTPS
- Payment data is not stored locally
- Signature verification for webhooks
- Secure key management
- CORS configuration for Flutter app

## 🐛 Troubleshooting

### Common Issues
1. **Backend Connection**: Check backend URL and network
2. **Razorpay Keys**: Verify key configuration
3. **UPI Deep Links**: Check UPI app installation
4. **Build Issues**: Run `flutter clean && flutter pub get`

### Debug Mode
- Frontend: Use `flutter run --debug`
- Backend: Set `DEBUG=True` in `.env`

## 📄 License

This project is licensed under the MIT License.

---

**Note**: This is a demo application. For production use, ensure proper security measures, error handling, and compliance with payment gateway requirements.
