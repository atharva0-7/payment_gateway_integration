#!/usr/bin/env python3
"""
Example usage of PayU UPI Collect Flow

This script demonstrates how to use the PayU UPI collect flow endpoints
from a client application (like a Flutter app or web frontend).
"""

import requests
import json
import time

# Backend server configuration
BASE_URL = "http://localhost:5001/api"

def example_payu_collect_flow():
    """Complete example of PayU UPI collect flow"""
    print("🚀 PayU UPI Collect Flow Example")
    print("=" * 50)
    
    # Step 1: Validate VPA
    print("Step 1: Validate VPA")
    print("-" * 20)
    
    vpa = "test@paytm"
    vpa_response = requests.post(
        f"{BASE_URL}/payu/validate-vpa",
        json={"vpa": vpa},
        headers={"Content-Type": "application/json"}
    )
    
    if vpa_response.status_code == 200:
        vpa_result = vpa_response.json()
        print(f"✅ VPA validation successful!")
        print(f"   VPA: {vpa_result['vpa']}")
        print(f"   Valid: {vpa_result['is_valid']}")
        print(f"   Payer Name: {vpa_result['payer_name']}")
        print(f"   Gateway: {vpa_result['gateway']}")
        print()
        
        # Step 2: Create collect request
        print("Step 2: Create collect request")
        print("-" * 30)
        
        collect_data = {
            "vpa": vpa,
            "amount": 10000,  # ₹100.00 in paise
            "currency": "INR",
            "description": "Example PayU collect payment",
            "reference_id": f"example_{int(time.time())}",
            "customer_name": vpa_result['payer_name'],
            "customer_email": "test@example.com",
            "customer_phone": "9999999999"
        }
        
        collect_response = requests.post(
            f"{BASE_URL}/payu/create-collect",
            json=collect_data,
            headers={"Content-Type": "application/json"}
        )
        
        if collect_response.status_code == 200:
            collect_result = collect_response.json()
            print(f"✅ Collect request created successfully!")
            print(f"   Payment ID: {collect_result['payment_id']}")
            print(f"   Order ID: {collect_result['order_id']}")
            print(f"   Status: {collect_result['status']}")
            print(f"   Message: {collect_result['message']}")
            print()
            print("📱 Frontend should now:")
            print(f"   1. Open the collect URL: {collect_result['data']['collect_url']}")
            print("   2. Redirect user to PayU payment page")
            print("   3. User completes payment on PayU")
            print("   4. PayU redirects to success/failure callback")
            print()
            
            # Step 3: Check status (simulate after payment)
            print("Step 3: Check payment status")
            print("-" * 30)
            
            transaction_id = collect_result['payment_id']
            status_response = requests.get(
                f"{BASE_URL}/payu/collect-status/{transaction_id}"
            )
            
            if status_response.status_code == 200:
                status_result = status_response.json()
                print(f"✅ Status retrieved successfully!")
                print(f"   Transaction ID: {status_result['transaction_id']}")
                print(f"   Status: {status_result['status']}")
                print(f"   Amount: ₹{status_result['data']['amount'] / 100:.2f}")
                print(f"   Currency: {status_result['data']['currency']}")
                print(f"   Payer: {status_result['data']['payer_name']} ({status_result['data']['vpa']})")
                print()
            else:
                print(f"❌ Failed to get status: HTTP {status_response.status_code}")
                print(f"   Response: {status_response.text}")
        else:
            print(f"❌ Failed to create collect request: HTTP {collect_response.status_code}")
            print(f"   Response: {collect_response.text}")
    else:
        print(f"❌ VPA validation failed: HTTP {vpa_response.status_code}")
        print(f"   Response: {vpa_response.text}")

def example_generic_flow():
    """Example of generic flow that works with both Razorpay and PayU"""
    print("🔄 Generic UPI Collect Flow Example")
    print("=" * 50)
    
    # This demonstrates how a frontend can use the same flow
    # for both Razorpay and PayU by just changing the endpoint
    
    gateways = [
        {"name": "Razorpay", "validate_endpoint": "/validate-vpa", "collect_endpoint": "/upi-collect"},
        {"name": "PayU", "validate_endpoint": "/payu/validate-vpa", "collect_endpoint": "/payu/create-collect"}
    ]
    
    for gateway in gateways:
        print(f"Testing with {gateway['name']}...")
        print("-" * 30)
        
        # Validate VPA
        vpa_response = requests.post(
            f"{BASE_URL}{gateway['validate_endpoint']}",
            json={"vpa": "test@paytm"},
            headers={"Content-Type": "application/json"}
        )
        
        if vpa_response.status_code == 200:
            vpa_result = vpa_response.json()
            print(f"   ✅ VPA validation: {vpa_result.get('payer_name', 'Unknown')}")
            
            # Create collect request
            collect_response = requests.post(
                f"{BASE_URL}{gateway['collect_endpoint']}",
                json={
                    "vpa": "test@paytm",
                    "amount": 5000,  # ₹50.00
                    "currency": "INR",
                    "description": f"Generic flow test with {gateway['name']}",
                    "reference_id": f"generic_{gateway['name'].lower()}_{int(time.time())}"
                },
                headers={"Content-Type": "application/json"}
            )
            
            if collect_response.status_code == 200:
                collect_result = collect_response.json()
                print(f"   ✅ Collect request: {collect_result['payment_id']}")
                print(f"   📱 Collect URL: {collect_result['data']['collect_url'][:50]}...")
            else:
                print(f"   ❌ Collect request failed: HTTP {collect_response.status_code}")
        else:
            print(f"   ❌ VPA validation failed: HTTP {vpa_response.status_code}")
        
        print()

def example_error_handling():
    """Example of error handling in PayU collect flow"""
    print("⚠️  Error Handling Example")
    print("=" * 50)
    
    # Test invalid VPA
    print("Testing invalid VPA...")
    invalid_vpa_response = requests.post(
        f"{BASE_URL}/payu/validate-vpa",
        json={"vpa": "invalid-vpa"},
        headers={"Content-Type": "application/json"}
    )
    
    if invalid_vpa_response.status_code == 200:
        result = invalid_vpa_response.json()
        print(f"   VPA: {result['vpa']}")
        print(f"   Valid: {result['is_valid']}")
        print(f"   Message: {result['message']}")
    else:
        print(f"   HTTP Error: {invalid_vpa_response.status_code}")
    
    print()
    
    # Test missing parameters
    print("Testing missing parameters...")
    missing_params_response = requests.post(
        f"{BASE_URL}/payu/create-collect",
        json={"vpa": "test@paytm"},  # Missing required fields
        headers={"Content-Type": "application/json"}
    )
    
    if missing_params_response.status_code == 200:
        result = missing_params_response.json()
        print(f"   Success: {result['success']}")
        print(f"   Message: {result['message']}")
    else:
        print(f"   HTTP Error: {missing_params_response.status_code}")
        print(f"   Response: {missing_params_response.text}")

if __name__ == "__main__":
    print("🧪 PayU UPI Collect Flow Usage Examples")
    print("=" * 50)
    print("Make sure the backend server is running on http://localhost:5001")
    print()
    
    try:
        # Check if server is running
        health_response = requests.get(f"{BASE_URL}/health")
        if health_response.status_code == 200:
            print("✅ Backend server is running")
            print()
            
            # Run examples
            example_payu_collect_flow()
            print()
            example_generic_flow()
            print()
            example_error_handling()
            
        else:
            print("❌ Backend server is not responding")
            print("Please start the server with: python app.py")
            
    except requests.exceptions.ConnectionError:
        print("❌ Cannot connect to backend server")
        print("Please start the server with: python app.py")
    except Exception as e:
        print(f"❌ Error: {str(e)}")
