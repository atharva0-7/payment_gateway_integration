import os
from dotenv import load_dotenv

# Load environment variables
load_dotenv()

class Config:
    # Razorpay Configuration
    RAZORPAY_KEY_ID = os.getenv('RAZORPAY_KEY_ID', 'rzp_test_RKwdA9DaWfsEjQ')
    RAZORPAY_KEY_SECRET = os.getenv('RAZORPAY_KEY_SECRET', 'GKrGyPL3po72FiDGfY8GbcKm')
    RAZORPAY_WEBHOOK_SECRET = os.getenv('RAZORPAY_WEBHOOK_SECRET', 'my_secret_key2025')
    
    # Flask Configuration
    DEBUG = True
    HOST = '0.0.0.0'
    PORT = 5001
    
    # CORS Configuration
    CORS_ORIGINS = ['http://localhost:3000', 'http://127.0.0.1:3000']
