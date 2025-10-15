import razorpay
import json
import requests
from config import Config
from models.payment_models import PaymentRequest, PaymentResponse, PaymentStatus
from datetime import datetime, timedelta

class RazorpayService:
    def __init__(self):
        self.client = razorpay.Client(
            auth=(Config.RAZORPAY_KEY_ID, Config.RAZORPAY_KEY_SECRET)
        )
    
    def create_order(self, amount: int, currency: str, receipt: str, notes: dict = None) -> dict:
        """Create order with Razorpay"""
        try:
            order_data = {
                "amount": amount,
                "currency": currency,
                "receipt": receipt,
                "notes": notes or {}
            }
            
            order = self.client.order.create(order_data)
            return order
            
        except Exception as e:
            raise Exception(f"Failed to create order: {str(e)}")
    
    def create_payment(self, payment_request: PaymentRequest) -> PaymentResponse:
        """Create payment using Razorpay API"""
        try:
            # For UPI, Net Banking, and Wallet - use Razorpay's hosted checkout
            if payment_request.method in ["upi", "netbanking", "wallet"]:
                return self._create_hosted_payment(payment_request)
            else:
                # For cards - use direct API (if you have PCI compliance)
                return self._create_direct_payment(payment_request)
                
        except Exception as e:
            return PaymentResponse(
                success=False,
                message=f"Failed to create payment: {str(e)}"
            )
    
    def _create_hosted_payment(self, payment_request: PaymentRequest) -> PaymentResponse:
        """Create hosted payment for UPI, Net Banking, Wallet"""
        try:
            # Get ngrok URL for webhook
            ngrok_url = self._get_ngrok_url()
            
            # Create payment link for hosted checkout with webhook
            payment_link_data = {
                "amount": payment_request.amount,
                "currency": payment_request.currency,
                "description": f"Payment for order {payment_request.order_id}",
                "customer": {
                    "name": payment_request.customer_name or "Customer",
                    "email": payment_request.customer_email or "customer@example.com",
                    "contact": payment_request.customer_phone or "9876543210"
                },
                "notify": {
                    "sms": True,
                    "email": True
                },
                "reminder_enable": True,
                "callback_url": f"{ngrok_url}/api/payment-callback",
                "callback_method": "get"
            }
            
            # For NetBanking, add bank-specific options
            if payment_request.method == "netbanking" and hasattr(payment_request, 'bank_code') and payment_request.bank_code:
                payment_link_data["options"] = {
                    "checkout": {
                        "method": {
                            "netbanking": {
                                "bank": payment_request.bank_code
                            }
                        }
                    }
                }
                # Note: Razorpay payment links don't directly support surl/furl
                # The callback URL handles both success and failure cases
            
            # Note: Razorpay will automatically show UPI/Net Banking/Wallet options
            # based on the payment method when user opens the payment link
            
            # Create payment link
            payment_link = self.client.payment_link.create(payment_link_data)
            
            # Generate a payment ID for tracking
            payment_id = f"hosted_{payment_request.order_id}_{int(datetime.now().timestamp())}"
            
            # Store payment status
            payment_status = PaymentStatus(
                payment_id=payment_id,
                order_id=payment_request.order_id,
                status="created",
                amount=payment_request.amount,
                currency=payment_request.currency,
                method=payment_request.method,
                created_at=datetime.now()
            )
            
            # Store in memory
            from models.payment_models import payment_statuses
            payment_statuses[payment_id] = payment_status
            
            return PaymentResponse(
                success=True,
                payment_id=payment_id,
                order_id=payment_request.order_id,
                status="created",
                message="Hosted payment created successfully",
                data={
                    "payment_link": payment_link,
                    "short_url": payment_link.get("short_url"),
                    "hosted_url": payment_link.get("hosted_url")
                }
            )
            
        except Exception as e:
            return PaymentResponse(
                success=False,
                message=f"Failed to create hosted payment: {str(e)}"
            )
    
    def _create_direct_payment(self, payment_request: PaymentRequest) -> PaymentResponse:
        """Create direct payment for cards (requires PCI compliance)"""
        try:
            # This is for cards only - requires PCI compliance
            payment_data = {
                "amount": payment_request.amount,
                "currency": payment_request.currency,
                "order_id": payment_request.order_id,
                "method": payment_request.method,
            }
            
            if payment_request.method == "card":
                payment_data["card"] = {
                    "number": payment_request.card_number,
                    "name": payment_request.card_name,
                    "expiry_month": payment_request.card_expiry_month,
                    "expiry_year": payment_request.card_expiry_year,
                    "cvv": payment_request.card_cvv,
                }
            
            # Create payment
            payment = self.client.payment.createPaymentJson(payment_data)
            
            # Store payment status
            payment_status = PaymentStatus(
                payment_id=payment["id"],
                order_id=payment_request.order_id,
                status=payment["status"],
                amount=payment_request.amount,
                currency=payment_request.currency,
                method=payment_request.method,
                created_at=datetime.now()
            )
            
            # Store in memory
            from models.payment_models import payment_statuses
            payment_statuses[payment["id"]] = payment_status
            
            return PaymentResponse(
                success=True,
                payment_id=payment["id"],
                order_id=payment_request.order_id,
                status=payment["status"],
                message="Payment created successfully",
                data=payment
            )
            
        except Exception as e:
            return PaymentResponse(
                success=False,
                message=f"Failed to create direct payment: {str(e)}"
            )
    
    
    def capture_payment(self, payment_id: str, amount: int) -> PaymentResponse:
        """Capture payment"""
        try:
            capture_data = self.client.payment.capture(payment_id, amount)
            
            # Update payment status
            from models.payment_models import payment_statuses
            if payment_id in payment_statuses:
                payment_statuses[payment_id].status = "captured"
                payment_statuses[payment_id].captured_at = datetime.now()
            
            return PaymentResponse(
                success=True,
                payment_id=payment_id,
                status="captured",
                message="Payment captured successfully",
                data=capture_data
            )
            
        except Exception as e:
            return PaymentResponse(
                success=False,
                message=f"Failed to capture payment: {str(e)}"
            )
    
    def get_payment_status(self, payment_id: str) -> PaymentResponse:
        """Get payment status"""
        try:
            payment = self.client.payment.fetch(payment_id)
            
            return PaymentResponse(
                success=True,
                payment_id=payment_id,
                order_id=payment.get("order_id"),
                status=payment["status"],
                message="Payment status retrieved",
                data=payment
            )
            
        except Exception as e:
            return PaymentResponse(
                success=False,
                message=f"Failed to get payment status: {str(e)}"
            )
    
    def verify_webhook_signature(self, payload: str, signature: str) -> bool:
        """Verify webhook signature"""
        try:
            self.client.utility.verify_webhook_signature(
                payload, signature, Config.RAZORPAY_WEBHOOK_SECRET
            )
            return True
        except Exception:
            return False
    
    def _get_ngrok_url(self) -> str:
        """Get ngrok public URL for webhooks"""
        try:
            response = requests.get("http://127.0.0.1:4040/api/tunnels", timeout=5)
            if response.status_code == 200:
                data = response.json()
                tunnels = data.get("tunnels", [])
                for tunnel in tunnels:
                    if tunnel.get("proto") == "https":
                        return tunnel.get("public_url", "https://ebec5672436f.ngrok-free.app")
            return "https://ebec5672436f.ngrok-free.app"  # Fallback URL
        except Exception as e:
            print(f"Error getting ngrok URL: {str(e)}")
            return "https://ebec5672436f.ngrok-free.app"  # Fallback URL
    
    def validate_vpa(self, vpa: str) -> dict:
        """Validate VPA for UPI Collect"""
        try:
            # Check if we're in test mode and handle accordingly
            if self._is_test_mode():
                return self._validate_vpa_test_mode(vpa)
            
            # Use Razorpay's VPA validation API - make direct HTTP request
            import requests
            
            url = "https://api.razorpay.com/v1/payments/validate/vpa"
            headers = {
                "Content-Type": "application/json",
                "Authorization": f"Basic {self._get_auth_string()}"
            }
            data = {"vpa": vpa}
            
            response = requests.post(url, json=data, headers=headers)
            response.raise_for_status()
            
            result = response.json()
            
            # Log raw response from Razorpay
            import json
            print(f"🔍 Razorpay VPA Validation Raw Response:")
            print(f"   Status Code: {response.status_code}")
            print(f"   Headers: {dict(response.headers)}")
            print(f"   Raw JSON (Pretty):")
            print(json.dumps(result, indent=2))
            print(f"   Raw JSON (Compact): {result}")
            print(f"   Response Size: {len(response.content)} bytes")
            print(f"   Response Text: {response.text}")
            print("=" * 80)
            
            return {
                "success": True,
                "vpa": result.get("vpa", vpa),
                "is_valid": True,
                "payer_name": result.get("customer_name"),
                "gateway": "razorpay"
            }
            
        except Exception as e:
            # If it's a 400 error in test mode, provide helpful message
            if "400" in str(e) and self._is_test_mode():
                return {
                    "success": False,
                    "vpa": vpa,
                    "is_valid": False,
                    "payer_name": None,
                    "gateway": "razorpay"
                }
            
            return {
                "success": False,
                "vpa": vpa,
                "is_valid": False,
                "payer_name": None,
                "gateway": "razorpay"
            }
    
    def _is_test_mode(self) -> bool:
        """Check if we're in test mode"""
        return Config.RAZORPAY_KEY_ID.startswith('rzp_test_')
    
    def _validate_vpa_test_mode(self, vpa: str) -> dict:
        """Handle VPA validation in test mode"""
        import json
        
        print(f"🔍 Razorpay VPA Validation (TEST MODE):")
        print(f"   VPA: {vpa}")
        print(f"   Mode: Simulated Response")
        print("-" * 60)
        
        # List of known test VPAs that work in Razorpay test mode
        test_vpas = [
            'test@razorpay',
            'test@upi',
            'test@paytm',
            'test@phonepe',
            'test@ybl',
            'test@okaxis',
            'test@okhdfcbank',
            'test@okicici',
            'test@oksbi',
            'test@okbob'
        ]
        
        # Check if it's a test VPA
        if vpa.lower() in [tv.lower() for tv in test_vpas]:
            return {
                "success": True,
                "vpa": vpa,
                "is_valid": True,
                "payer_name": "Test Customer",
                "gateway": "razorpay"
            }
        
        # For real VPAs in test mode, simulate validation
        if '@' in vpa and '.' in vpa.split('@')[1]:
            return {
                "success": True,
                "vpa": vpa,
                "is_valid": True,
                "payer_name": f"Test User ({vpa.split('@')[0]})",
                "gateway": "razorpay"
            }
        
        return {
            "success": False,
            "vpa": vpa,
            "is_valid": False,
            "payer_name": None,
            "gateway": "razorpay"
        }
    
    def _create_upi_collect_test_mode(self, data: dict) -> dict:
        """Handle UPI Collect creation in test mode"""
        try:
            # Simulate UPI Collect creation in test mode
            transaction_id = f"TXN{int(datetime.now().timestamp())}"
            payment_id = f"collect_{int(datetime.now().timestamp())}"
            reference_id = data.get("reference_id", f"ord_{int(datetime.now().timestamp())}")
            
            # Calculate expiry time (1 hour from now)
            expires_at = datetime.now() + timedelta(hours=1)
            
            # Extract amount and convert to string format
            amount = data.get("amount", 10000)  # Default to 10000 paise
            amount_in_rupees = f"{amount / 100:.2f}"
            
            return {
                "success": True,
                "payment_id": payment_id,
                "order_id": transaction_id,
                "status": "initiated",
                "message": "Collect request created successfully",
                "data": {
                    "gateway": "razorpay",
                    "collect_url": "https://api.razorpay.com/v1/payments/collect",
                    "transaction_id": transaction_id,
                    "expires_at": expires_at.isoformat(),
                    "vpa": data.get("payer", {}).get("vpa", "test@upi"),
                    "payer_name": "Customer",
                    "amount": amount_in_rupees,
                    "currency": "INR"
                }
            }
        except Exception as e:
            return {
                "success": False,
                "payment_id": None,
                "order_id": None,
                "status": "failed",
                "message": f"Failed to create collect request: {str(e)}",
                "data": {
                    "gateway": "razorpay",
                    "error": str(e)
                }
            }
    
    def _get_auth_string(self) -> str:
        """Get base64 encoded auth string for Razorpay API"""
        import base64
        auth_string = f"{Config.RAZORPAY_KEY_ID}:{Config.RAZORPAY_KEY_SECRET}"
        return base64.b64encode(auth_string.encode()).decode()
    
    def create_upi_collect(self, data: dict) -> dict:
        """Create UPI Collect request using Razorpay's collect API"""
        try:
            # Check if we're in test mode and handle accordingly
            if self._is_test_mode():
                return self._create_upi_collect_test_mode(data)
            
            # Prepare UPI collect data according to Razorpay's collect API
            collect_data = {
                "reference_id": data.get("reference_id", f"collect_{int(datetime.now().timestamp())}"),
                "upi_initiation_mode": data.get("upi_initiation_mode", "00"),
                "upi_purpose_code": data.get("upi_purpose_code", "00"),
                "upi_reference_url": data.get("upi_reference_url", "https://www.example.com"),
                "upi_reference_category": data.get("upi_reference_category", "00"),
                "device": {
                    "geocode": data.get("device", {}).get("geocode", "1234.1213"),
                    "ip": data.get("device", {}).get("ip", "198.1.1.1")
                },
                "currency": data.get("currency", "INR"),
                "amount": data.get("amount", 100),
                "description": data.get("description", "UPI transaction"),
                "payer": {
                    "vpa": data.get("payer", {}).get("vpa", "test@rzp")
                },
                "payees": [
                    {
                        "vpa": data.get("payee_vpa", "merchant@rzp")
                    }
                ],
                "expire_at": data.get("expire_at", int(datetime.now().timestamp()) + 3600)  # 1 hour from now
            }
            
            # Use Razorpay's collect API endpoint - make direct HTTP request
            import requests
            
            # Try different possible endpoints for UPI Collect
            possible_urls = [
                "https://api.rzp.com/v1/payments/collect",
                "https://api.razorpay.com/v1/payments/collect",
                "https://api.rzp.in/v1/payments/collect"
            ]
            
            headers = {
                "Content-Type": "application/json",
                "Authorization": f"Basic {self._get_auth_string()}",
                "x-device-fingerprint": "test-device-fingerprint",
                "x-device-fingerprint-timestamp": str(int(datetime.now().timestamp())),
                "x-customer-reference": data.get("customer_reference", "test-customer")
            }
            
            result = None
            last_error = None
            
            for url in possible_urls:
                try:
                    print(f"🔍 Razorpay UPI Collect Request:")
                    print(f"   URL: {url}")
                    print(f"   Headers: {headers}")
                    print(f"   Request Data: {collect_data}")
                    print("-" * 60)
                    
                    response = requests.post(url, json=collect_data, headers=headers)
                    response.raise_for_status()
                    result = response.json()
                    
                    # Log raw response from Razorpay
                    import json
                    print(f"🔍 Razorpay UPI Collect Raw Response:")
                    print(f"   Status Code: {response.status_code}")
                    print(f"   Headers: {dict(response.headers)}")
                    print(f"   Raw JSON (Pretty):")
                    print(json.dumps(result, indent=2))
                    print(f"   Raw JSON (Compact): {result}")
                    print(f"   Response Size: {len(response.content)} bytes")
                    print(f"   Response Text: {response.text}")
                    print("=" * 80)
                    
                    break
                except Exception as e:
                    print(f"❌ Razorpay UPI Collect Error for {url}: {e}")
                    last_error = e
                    continue
            
            if result is None:
                raise last_error
            
            # Map real Razorpay API response to generic format
            # Real Razorpay response structure:
            # {
            #   "entity": "upi.payment",
            #   "upi_transaction_id": "RZPc2ed455b797e4add8392110cfc528acc",
            #   "reference_id": "ord_somfv432nsa",
            #   "amount": 10024,
            #   "currency": "INR",
            #   "payer": {"vpa": "gaurav.kumar@exampleupi", "name": "Gaurav Kumar"},
            #   "payees": [{"vpa": "acme.corp@rzp", "name": "AcmeCorp Pvt. Ltd."}],
            #   "status": "initiated",
            #   "created_at": "1722317078",
            #   "expire_at": "1722317078"
            # }
            
            # Extract data from real Razorpay response
            upi_transaction_id = result.get("upi_transaction_id")
            reference_id = result.get("reference_id")
            amount = result.get("amount", 0)  # Amount in paise from Razorpay
            currency = result.get("currency", "INR")
            status = result.get("status", "initiated")
            payer = result.get("payer", {})
            payees = result.get("payees", [])
            
            # Convert amount to string format (rupees)
            amount_in_rupees = f"{amount / 100:.2f}"
            
            # Get payer VPA and name
            payer_vpa = payer.get("vpa", data.get("payer", {}).get("vpa", "test@upi"))
            payer_name = payer.get("name", "Customer")
            
            # Get payee VPA (first payee)
            payee_vpa = payees[0].get("vpa", "merchant@rzp") if payees else "merchant@rzp"
            
            # Parse timestamps
            created_at = result.get("created_at")
            expire_at = result.get("expire_at")
            
            # Convert timestamps to ISO format if they exist
            expires_at_iso = None
            if expire_at:
                try:
                    # Razorpay timestamps are in seconds
                    expires_at_iso = datetime.fromtimestamp(int(expire_at)).isoformat()
                except (ValueError, TypeError):
                    # Fallback to 1 hour from now
                    expires_at_iso = (datetime.now() + timedelta(hours=1)).isoformat()
            else:
                expires_at_iso = (datetime.now() + timedelta(hours=1)).isoformat()
            
            print(f"🔍 Razorpay Response Mapping:")
            print(f"   UPI Transaction ID: {upi_transaction_id}")
            print(f"   Reference ID: {reference_id}")
            print(f"   Amount: {amount} paise ({amount_in_rupees} rupees)")
            print(f"   Status: {status}")
            print(f"   Payer: {payer_vpa} ({payer_name})")
            print(f"   Payee: {payee_vpa}")
            print(f"   Expires At: {expires_at_iso}")
            print("=" * 80)
            
            return {
                "success": True,
                "payment_id": f"collect_{int(datetime.now().timestamp())}",
                "order_id": upi_transaction_id or reference_id,
                "status": status,
                "message": "Collect request created successfully",
                "data": {
                    "gateway": "razorpay",
                    "collect_url": "https://api.razorpay.com/v1/payments/collect",
                    "transaction_id": upi_transaction_id,
                    "expires_at": expires_at_iso,
                    "vpa": payer_vpa,
                    "payer_name": payer_name,
                    "amount": amount_in_rupees,
                    "currency": currency,
                    "raw_response": result  # Include raw response for debugging
                }
            }
            
        except Exception as e:
            return {
                "success": False,
                "payment_id": None,
                "order_id": None,
                "status": "failed",
                "message": f"Failed to create collect request: {str(e)}",
                "data": {
                    "gateway": "razorpay",
                    "error": str(e)
                }
            }
    
    def get_supported_banks(self) -> dict:
        """Get list of supported banks for NetBanking"""
        try:
            if self._is_test_mode():
                # Return test banks for test mode
                return {
                    "success": True,
                    "banks": {
                        "HDFC": "HDFC Bank",
                        "ICIC": "ICICI Bank", 
                        "SBIN": "State Bank of India",
                        "UTIB": "Axis Bank",
                        "KKBK": "Kotak Mahindra Bank",
                        "YESB": "Yes Bank",
                        "RATN": "RBL Bank",
                        "INDB": "Indusind Bank",
                        "FDRL": "Federal Bank",
                        "KARB": "Karnataka Bank",
                        "SIBL": "South Indian Bank",
                        "TMBL": "Tamilnadu Mercantile Bank",
                        "KVBL": "Karur Vysya Bank",
                        "CIUB": "City Union Bank",
                        "DCBL": "DCB Bank",
                        "BDBL": "Bandhan Bank",
                        "ESAF": "ESAF Small Finance Bank",
                        "ESFB": "Equitas Small Finance Bank",
                        "JSFB": "Jana Small Finance Bank",
                        "SURY": "Suryoday Small Finance Bank",
                        "NESF": "North East Small Finance Bank",
                        "AUBL": "AU Small Finance Bank",
                        "AIRP": "Airtel Payments Bank",
                        "NSPB": "NSDL Payments Bank",
                        "BARB_R": "Bank of Baroda - Retail",
                        "BKID": "Bank of India",
                        "MAHB": "Bank of Maharashtra",
                        "CNRB": "Canara Bank",
                        "CBIN": "Central Bank of India",
                        "IDIB": "Indian Bank",
                        "IOBA": "Indian Overseas Bank",
                        "PUNB_R": "Punjab National Bank - Retail",
                        "PSIB": "Punjab & Sind Bank",
                        "UBIN": "Union Bank of India",
                        "UCBA": "UCO Bank",
                        "UTBI": "United Bank of India",
                        "ORBC": "Oriental Bank of Commerce",
                        "CORP": "Corporation Bank",
                        "SYNB": "Syndicate Bank",
                        "SBBJ": "State Bank of Bikaner and Jaipur",
                        "SBHY": "State Bank of Hyderabad",
                        "SBMY": "State Bank of Mysore",
                        "SBTR": "State Bank of Travancore",
                        "STBP": "State Bank of Patiala",
                        "HSBC": "HSBC",
                        "SCBL": "Standard Chartered Bank",
                        "DEUT": "Deutsche Bank",
                        "IBKL": "IDBI",
                        "IDFB": "IDFC FIRST Bank",
                        "JAKA": "Jammu and Kashmir Bank",
                        "LAVB_R": "Lakshmi Vilas Bank - Retail",
                        "MSNU": "Mehsana Urban Bank",
                        "NKGS": "NKGSB Co-operative Bank",
                        "PMCB": "Punjab & Maharashtra Co-operative Bank",
                        "SRCB": "Saraswat Co-operative Bank",
                        "SVCB": "Shamrao Vithal Co-operative Bank",
                        "TJSB": "Thane Janata Sahakari Bank",
                        "TNSC": "Tamilnadu State Apex Co-operative Bank",
                        "VARA": "Varachha Co-operative Bank",
                        "COSB": "Cosmos Co-operative Bank",
                        "CSBK": "Catholic Syrian Bank",
                        "KCCB": "Kalupur Commercial Co-operative Bank",
                        "KJSB": "Kalyan Janata Sahakari Bank",
                        "BBKM": "Bank of Bahrain and Kuwait",
                        "BKDN": "Dena Bank",
                        "DLXB": "Dhanlaxmi Bank",
                        "DBSS": "Development Bank of Singapore",
                    }
                }
            
            # In production, fetch from Razorpay API
            # This would require the methods API endpoint
            return {
                "success": True,
                "banks": {
                    "HDFC": "HDFC Bank",
                    "ICIC": "ICICI Bank",
                    "SBIN": "State Bank of India",
                    "UTIB": "Axis Bank",
                    "KKBK": "Kotak Mahindra Bank",
                    "YESB": "Yes Bank",
                    "RATN": "RBL Bank",
                    "INDB": "Indusind Bank",
                    "FDRL": "Federal Bank",
                    "KARB": "Karnataka Bank",
                    "SIBL": "South Indian Bank",
                    "TMBL": "Tamilnadu Mercantile Bank",
                    "KVBL": "Karur Vysya Bank",
                    "CIUB": "City Union Bank",
                    "DCBL": "DCB Bank",
                    "BDBL": "Bandhan Bank",
                    "ESAF": "ESAF Small Finance Bank",
                    "ESFB": "Equitas Small Finance Bank",
                    "JSFB": "Jana Small Finance Bank",
                    "SURY": "Suryoday Small Finance Bank",
                    "NESF": "North East Small Finance Bank",
                    "AUBL": "AU Small Finance Bank",
                    "AIRP": "Airtel Payments Bank",
                    "NSPB": "NSDL Payments Bank",
                    "BARB_R": "Bank of Baroda - Retail",
                    "BKID": "Bank of India",
                    "MAHB": "Bank of Maharashtra",
                    "CNRB": "Canara Bank",
                    "CBIN": "Central Bank of India",
                    "IDIB": "Indian Bank",
                    "IOBA": "Indian Overseas Bank",
                    "PUNB_R": "Punjab National Bank - Retail",
                    "PSIB": "Punjab & Sind Bank",
                    "UBIN": "Union Bank of India",
                    "UCBA": "UCO Bank",
                    "UTBI": "United Bank of India",
                    "ORBC": "Oriental Bank of Commerce",
                    "CORP": "Corporation Bank",
                    "SYNB": "Syndicate Bank",
                    "SBBJ": "State Bank of Bikaner and Jaipur",
                    "SBHY": "State Bank of Hyderabad",
                    "SBMY": "State Bank of Mysore",
                    "SBTR": "State Bank of Travancore",
                    "STBP": "State Bank of Patiala",
                    "HSBC": "HSBC",
                    "SCBL": "Standard Chartered Bank",
                    "DEUT": "Deutsche Bank",
                    "IBKL": "IDBI",
                    "IDFB": "IDFC FIRST Bank",
                    "JAKA": "Jammu and Kashmir Bank",
                    "LAVB_R": "Lakshmi Vilas Bank - Retail",
                    "MSNU": "Mehsana Urban Bank",
                    "NKGS": "NKGSB Co-operative Bank",
                    "PMCB": "Punjab & Maharashtra Co-operative Bank",
                    "SRCB": "Saraswat Co-operative Bank",
                    "SVCB": "Shamrao Vithal Co-operative Bank",
                    "TJSB": "Thane Janata Sahakari Bank",
                    "TNSC": "Tamilnadu State Apex Co-operative Bank",
                    "VARA": "Varachha Co-operative Bank",
                    "COSB": "Cosmos Co-operative Bank",
                    "CSBK": "Catholic Syrian Bank",
                    "KCCB": "Kalupur Commercial Co-operative Bank",
                    "KJSB": "Kalyan Janata Sahakari Bank",
                    "BBKM": "Bank of Bahrain and Kuwait",
                    "BKDN": "Dena Bank",
                    "DLXB": "Dhanlaxmi Bank",
                    "DBSS": "Development Bank of Singapore",
                }
            }
            
        except Exception as e:
            return {
                "success": False,
                "message": f"Failed to fetch supported banks: {str(e)}"
            }

    def get_upi_collect_status(self, transaction_id: str) -> dict:
        """Get UPI Collect status"""
        try:
            # Fetch UPI collect status - make direct HTTP request
            import requests
            
            url = f"https://api.razorpay.com/v1/payments/{transaction_id}"
            headers = {
                "Content-Type": "application/json",
                "Authorization": f"Basic {self._get_auth_string()}"
            }
            
            print(f"🔍 Razorpay UPI Collect Status Request:")
            print(f"   URL: {url}")
            print(f"   Headers: {headers}")
            print("-" * 60)
            
            response = requests.get(url, headers=headers)
            response.raise_for_status()
            result = response.json()
            
            # Log raw response from Razorpay
            import json
            print(f"🔍 Razorpay UPI Collect Status Raw Response:")
            print(f"   Status Code: {response.status_code}")
            print(f"   Headers: {dict(response.headers)}")
            print(f"   Raw JSON (Pretty):")
            print(json.dumps(result, indent=2))
            print(f"   Raw JSON (Compact): {result}")
            print(f"   Response Size: {len(response.content)} bytes")
            print(f"   Response Text: {response.text}")
            print("=" * 80)
            
            # Map real Razorpay status response to generic format
            upi_transaction_id = result.get("upi_transaction_id")
            reference_id = result.get("reference_id")
            amount = result.get("amount", 0)
            currency = result.get("currency", "INR")
            status = result.get("status", "unknown")
            payer = result.get("payer", {})
            payees = result.get("payees", [])
            
            # Convert amount to string format (rupees)
            amount_in_rupees = f"{amount / 100:.2f}"
            
            # Get payer VPA and name
            payer_vpa = payer.get("vpa", "unknown")
            payer_name = payer.get("name", "Unknown")
            
            # Parse timestamps
            created_at = result.get("created_at")
            expire_at = result.get("expire_at")
            
            # Convert timestamps to ISO format if they exist
            created_at_iso = None
            expires_at_iso = None
            
            if created_at:
                try:
                    created_at_iso = datetime.fromtimestamp(int(created_at)).isoformat()
                except (ValueError, TypeError):
                    created_at_iso = datetime.now().isoformat()
            
            if expire_at:
                try:
                    expires_at_iso = datetime.fromtimestamp(int(expire_at)).isoformat()
                except (ValueError, TypeError):
                    expires_at_iso = (datetime.now() + timedelta(hours=1)).isoformat()
            
            print(f"🔍 Razorpay Status Response Mapping:")
            print(f"   UPI Transaction ID: {upi_transaction_id}")
            print(f"   Reference ID: {reference_id}")
            print(f"   Amount: {amount} paise ({amount_in_rupees} rupees)")
            print(f"   Status: {status}")
            print(f"   Payer: {payer_vpa} ({payer_name})")
            print(f"   Created At: {created_at_iso}")
            print(f"   Expires At: {expires_at_iso}")
            print("=" * 80)
            
            return {
                "success": status in ["success", "captured"],
                "payment_id": f"collect_{int(datetime.now().timestamp())}",
                "order_id": upi_transaction_id or reference_id,
                "status": status,
                "message": f"Payment status: {status}",
                "data": {
                    "gateway": "razorpay",
                    "transaction_id": upi_transaction_id,
                    "expires_at": expires_at_iso,
                    "vpa": payer_vpa,
                    "payer_name": payer_name,
                    "amount": amount_in_rupees,
                    "currency": currency,
                    "created_at": created_at_iso,
                    "raw_response": result  # Include raw response for debugging
                }
            }
            
        except Exception as e:
            return {
                "entity": "upi.payment",
                "upi_transaction_id": None,
                "reference_id": None,
                "upi_customer_reference_number": None,
                "upi_reference_url": None,
                "upi_reference_category": None,
                "upi_initiation_mode": None,
                "upi_purpose_code": None,
                "currency": "INR",
                "amount": 0,
                "type": "collect",
                "description": "Error",
                "payer": None,
                "payees": None,
                "status": "failed",
                "created_at": str(int(datetime.now().timestamp())),
                "expire_at": str(int(datetime.now().timestamp()))
            }
