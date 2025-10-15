#!/usr/bin/env python3
"""
PayU UPI Collect Flow Test Script

This script demonstrates how to use the PayU UPI collect flow endpoints.
Run this after starting the backend server.
"""

import requests
import json
import time

# Backend server configuration
BASE_URL = "http://localhost:5001/api"

def test_payu_validate_vpa():
    """Test PayU VPA validation"""
    print("🔍 Testing PayU VPA validation...")
    
    # Test valid VPAs
    test_vpas = [
        "test@paytm",
        "test@upi", 
        "demo@phonepe",
        "sample@googlepay",
        "user@payu"
    ]
    
    for vpa in test_vpas:
        try:
            response = requests.post(
                f"{BASE_URL}/payu/validate-vpa",
                json={"vpa": vpa},
                headers={"Content-Type": "application/json"}
            )
            
            if response.status_code == 200:
                result = response.json()
                print(f"   ✅ {vpa}: {result['payer_name']} ({'Valid' if result['is_valid'] else 'Invalid'})")
            else:
                print(f"   ❌ {vpa}: HTTP {response.status_code}")
                
        except Exception as e:
            print(f"   ❌ {vpa}: Error - {str(e)}")
    
    print()

def test_payu_create_collect():
    """Test PayU collect request creation"""
    print("💰 Testing PayU collect request creation...")
    
    collect_data = {
        "vpa": "test@paytm",
        "amount": 10000,  # ₹100.00 in paise
        "currency": "INR",
        "description": "Test PayU collect payment",
        "reference_id": f"payu_test_{int(time.time())}",
        "customer_name": "Test User",
        "customer_email": "test@example.com",
        "customer_phone": "9999999999"
    }
    
    try:
        response = requests.post(
            f"{BASE_URL}/payu/create-collect",
            json=collect_data,
            headers={"Content-Type": "application/json"}
        )
        
        if response.status_code == 200:
            result = response.json()
            print(f"   ✅ Collect request created successfully!")
            print(f"   📋 Payment ID: {result['payment_id']}")
            print(f"   📋 Order ID: {result['order_id']}")
            print(f"   📋 Status: {result['status']}")
            print(f"   🔗 Collect URL: {result['data']['collect_url']}")
            print(f"   ⏰ Expires At: {result['data']['expires_at']}")
            
            return result['payment_id']
        else:
            print(f"   ❌ Failed to create collect request: HTTP {response.status_code}")
            print(f"   📄 Response: {response.text}")
            return None
            
    except Exception as e:
        print(f"   ❌ Error creating collect request: {str(e)}")
        return None

def test_payu_collect_status(transaction_id):
    """Test PayU collect status checking"""
    print(f"📊 Testing PayU collect status for {transaction_id}...")
    
    try:
        response = requests.get(f"{BASE_URL}/payu/collect-status/{transaction_id}")
        
        if response.status_code == 200:
            result = response.json()
            print(f"   ✅ Status retrieved successfully!")
            print(f"   📋 Transaction ID: {result['transaction_id']}")
            print(f"   📋 Status: {result['status']}")
            print(f"   💰 Amount: ₹{result['data']['amount'] / 100:.2f}")
            print(f"   💱 Currency: {result['data']['currency']}")
            print(f"   📝 Description: {result['data']['description']}")
            print(f"   👤 Payer: {result['data']['payer_name']} ({result['data']['vpa']})")
        else:
            print(f"   ❌ Failed to get collect status: HTTP {response.status_code}")
            print(f"   📄 Response: {response.text}")
            
    except Exception as e:
        print(f"   ❌ Error getting collect status: {str(e)}")

def test_payu_endpoints():
    """Test all PayU endpoints"""
    print("🚀 Testing PayU UPI Collect Flow Endpoints")
    print("=" * 50)
    
    # Test VPA validation
    test_payu_validate_vpa()
    
    # Test collect request creation
    transaction_id = test_payu_create_collect()
    print()
    
    # Test collect status checking
    if transaction_id:
        test_payu_collect_status(transaction_id)
        print()
    
    print("✅ PayU UPI Collect Flow testing completed!")

def test_generic_flow():
    """Test generic flow that works with both Razorpay and PayU"""
    print("🔄 Testing Generic UPI Collect Flow")
    print("=" * 50)
    
    # Test with PayU
    print("📱 Testing with PayU gateway...")
    
    # Step 1: Validate VPA
    print("   Step 1: Validate VPA")
    vpa_response = requests.post(
        f"{BASE_URL}/payu/validate-vpa",
        json={"vpa": "test@payu"},
        headers={"Content-Type": "application/json"}
    )
    
    if vpa_response.status_code == 200:
        vpa_result = vpa_response.json()
        print(f"   ✅ VPA validation: {vpa_result['payer_name']}")
        
        # Step 2: Create collect request
        print("   Step 2: Create collect request")
        collect_response = requests.post(
            f"{BASE_URL}/payu/create-collect",
            json={
                "vpa": "test@payu",
                "amount": 5000,  # ₹50.00
                "currency": "INR",
                "description": "Generic flow test",
                "reference_id": f"generic_test_{int(time.time())}"
            },
            headers={"Content-Type": "application/json"}
        )
        
        if collect_response.status_code == 200:
            collect_result = collect_response.json()
            print(f"   ✅ Collect request created: {collect_result['payment_id']}")
            
            # Step 3: Check status
            print("   Step 3: Check status")
            status_response = requests.get(
                f"{BASE_URL}/payu/collect-status/{collect_result['payment_id']}"
            )
            
            if status_response.status_code == 200:
                status_result = status_response.json()
                print(f"   ✅ Status checked: {status_result['status']}")
            else:
                print(f"   ❌ Status check failed: HTTP {status_response.status_code}")
        else:
            print(f"   ❌ Collect request failed: HTTP {collect_response.status_code}")
    else:
        print(f"   ❌ VPA validation failed: HTTP {vpa_response.status_code}")
    
    print("\n✅ Generic flow testing completed!")

if __name__ == "__main__":
    print("🧪 PayU UPI Collect Flow Test Suite")
    print("=" * 50)
    print("Make sure the backend server is running on http://localhost:5001")
    print()
    
    try:
        # Test if server is running
        health_response = requests.get(f"{BASE_URL}/health")
        if health_response.status_code == 200:
            print("✅ Backend server is running")
            print()
            
            # Run tests
            test_payu_endpoints()
            print()
            test_generic_flow()
            
        else:
            print("❌ Backend server is not responding")
            print("Please start the server with: python app.py")
            
    except requests.exceptions.ConnectionError:
        print("❌ Cannot connect to backend server")
        print("Please start the server with: python app.py")
    except Exception as e:
        print(f"❌ Error: {str(e)}")
