#!/usr/bin/env python3
"""
Setup script for Razorpay Payment Backend
Run this script to set up the environment
"""

import os

def create_env_file():
    """Create .env file with default configuration"""
    env_content = """# Razorpay Configuration
RAZORPAY_KEY_ID=rzp_test_RKwdA9DaWfsEjQ
RAZORPAY_KEY_SECRET=GKrGyPL3po72FiDGfY8GbcKm
RAZORPAY_WEBHOOK_SECRET=my_secret_key2025

# Flask Configuration
DEBUG=True
HOST=0.0.0.0
PORT=5000
"""
    
    with open('.env', 'w') as f:
        f.write(env_content)
    
    print("✅ Created .env file with default configuration")

def main():
    print("🚀 Setting up Razorpay Payment Backend...")
    create_env_file()
    print("📋 Next steps:")
    print("1. Install dependencies: pip3 install -r requirements.txt")
    print("2. Update .env file with your Razorpay credentials")
    print("3. Run the server: python3 app.py")
    print("4. Test the API: http://localhost:5000")

if __name__ == "__main__":
    main()
