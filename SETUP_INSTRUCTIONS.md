# Setup Instructions

## Environment Variables Setup

### Backend (.env file)
Create a `.env` file in the `backend/` directory with the following variables:

```
RAZORPAY_KEY_ID=your_razorpay_key_id_here
RAZORPAY_KEY_SECRET=your_razorpay_key_secret_here
RAZORPAY_WEBHOOK_SECRET=your_webhook_secret_here
```

### Flutter App
Update the following files with your actual Razorpay credentials:

1. `lib/services/razorpay_service.dart`:
   - Replace `YOUR_RAZORPAY_KEY_ID` with your actual Razorpay Key ID
   - Replace `YOUR_RAZORPAY_KEY_SECRET` with your actual Razorpay Key Secret

2. `lib/services/razorpay_sdk_processor.dart`:
   - Replace `YOUR_RAZORPAY_KEY_ID` with your actual Razorpay Key ID

## Getting Razorpay Credentials

1. Go to [Razorpay Dashboard](https://dashboard.razorpay.com/)
2. Sign up/Login to your account
3. Go to Settings > API Keys
4. Generate API Keys for Test/Live mode
5. Copy the Key ID and Key Secret

## Running the Application

1. **Backend**: 
   ```bash
   cd backend
   pip install -r requirements.txt
   python app.py
   ```

2. **ngrok** (for webhook testing):
   ```bash
   ngrok http 5001
   ```

3. **Flutter App**:
   ```bash
   flutter run
   ```

## APK Location
The built APK is located at: `build/app/outputs/flutter-apk/app-release.apk`
