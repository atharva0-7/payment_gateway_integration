# Payment Backend API

A Python Flask backend providing payment processing APIs with support for multiple payment gateways.

## 🚀 Features

- **Multi-Gateway Support**: Razorpay, Stripe, PayU, Cashfree
- **RESTful APIs**: Complete payment processing endpoints
- **Webhook Handling**: Real-time payment status updates
- **Order Management**: Order creation and tracking
- **Payment Verification**: Signature verification and security
- **CORS Support**: Cross-origin requests for Flutter app

## 🏗️ Architecture

```
backend/
├── app.py              # Main Flask application
├── config.py           # Configuration settings
├── models/             # Data models
│   └── payment_models.py
├── routes/             # API routes
│   └── payment_routes.py
├── services/           # Business logic
│   └── razorpay_service.py
├── utils/              # Utility functions
├── requirements.txt    # Python dependencies
└── README.md          # This file
```

## 🛠️ Setup

### Prerequisites
- Python 3.9+
- pip (Python package manager)
- Razorpay account

### Installation
```bash
pip install -r requirements.txt
```

### Configuration
Create `.env` file:
```env
RAZORPAY_KEY_ID=your_razorpay_key_id
RAZORPAY_KEY_SECRET=your_razorpay_key_secret
RAZORPAY_WEBHOOK_SECRET=your_webhook_secret
```

### Running the Server
```bash
python app.py
```

Server will start at `http://localhost:5001`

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

## 📝 API Documentation

### Create Order
```http
POST /api/create-order
Content-Type: application/json

{
  "amount": 50000,
  "currency": "INR",
  "receipt": "order_123",
  "notes": {
    "customer_name": "John Doe"
  }
}
```

**Response:**
```json
{
  "success": true,
  "id": "order_ABC123",
  "order_id": "order_ABC123",
  "amount": 50000,
  "currency": "INR",
  "status": "created",
  "receipt": "order_123",
  "created_at": 1759316728,
  "notes": {}
}
```

### Create Payment
```http
POST /api/create-payment
Content-Type: application/json

{
  "order_id": "order_ABC123",
  "amount": 50000,
  "currency": "INR",
  "method": "upi",
  "customer_name": "John Doe",
  "customer_email": "john@example.com",
  "customer_phone": "9876543210",
  "upi_id": "user@paytm"
}
```

**Response:**
```json
{
  "success": true,
  "payment_id": "pay_XYZ789",
  "order_id": "order_ABC123",
  "status": "created",
  "amount": 50000,
  "currency": "INR",
  "method": "upi",
  "message": "Payment created successfully",
  "data": {
    "payment_link": "https://rzp.io/l/xyz123",
    "short_url": "https://rzp.io/l/xyz123",
    "hosted_url": "https://checkout.razorpay.com/v1/checkout.js"
  }
}
```

## 🔧 Configuration

### Environment Variables
```env
# Razorpay Configuration
RAZORPAY_KEY_ID=rzp_test_xxxxx
RAZORPAY_KEY_SECRET=your_secret_key
RAZORPAY_WEBHOOK_SECRET=your_webhook_secret

# Flask Configuration
DEBUG=True
HOST=0.0.0.0
PORT=5001

# CORS Configuration
CORS_ORIGINS=http://localhost:3000,http://127.0.0.1:3000
```

### Gateway Configuration
Update `config.py` to add new payment gateways:
```python
class Config:
    # Razorpay
    RAZORPAY_KEY_ID = os.getenv('RAZORPAY_KEY_ID')
    RAZORPAY_KEY_SECRET = os.getenv('RAZORPAY_KEY_SECRET')
    
    # Stripe
    STRIPE_PUBLISHABLE_KEY = os.getenv('STRIPE_PUBLISHABLE_KEY')
    STRIPE_SECRET_KEY = os.getenv('STRIPE_SECRET_KEY')
```

## 🧪 Testing

### Manual Testing
```bash
# Health check
curl http://localhost:5001/api/health

# Create order
curl -X POST http://localhost:5001/api/create-order \
  -H "Content-Type: application/json" \
  -d '{"amount": 50000, "currency": "INR", "receipt": "test_123"}'
```

### Unit Tests
```bash
python -m pytest tests/
```

## 🔒 Security

### Webhook Verification
All webhooks are verified using HMAC signatures:
```python
def verify_webhook_signature(payload, signature):
    expected_signature = hmac.new(
        webhook_secret.encode(),
        payload.encode(),
        hashlib.sha256
    ).hexdigest()
    return hmac.compare_digest(signature, expected_signature)
```

### CORS Configuration
Configure CORS for Flutter app:
```python
CORS(app, origins=[
    'http://localhost:3000',
    'http://127.0.0.1:3000',
    'https://your-flutter-app.com'
])
```

## 🚀 Deployment

### Local Development
```bash
python app.py
```

### Production Deployment
```bash
# Using Gunicorn
gunicorn -w 4 -b 0.0.0.0:5001 app:app

# Using Docker
docker build -t payment-backend .
docker run -p 5001:5001 payment-backend
```

### Environment Setup
1. Set environment variables
2. Install dependencies
3. Run database migrations (if using database)
4. Start the server

## 📊 Monitoring

### Health Check
```http
GET /api/health
```

### Logging
Logs are written to console and can be configured for file logging:
```python
import logging
logging.basicConfig(level=logging.INFO)
```

## 🐛 Troubleshooting

### Common Issues
1. **Razorpay Keys**: Verify key configuration
2. **CORS Issues**: Check CORS configuration
3. **Webhook Issues**: Verify webhook URL and signature
4. **Port Issues**: Check if port 5001 is available

### Debug Mode
Enable debug mode in `config.py`:
```python
DEBUG = True
```

## 📄 License

This project is licensed under the MIT License.