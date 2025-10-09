import razorpay
import json
import requests
from config import Config
from models.payment_models import PaymentRequest, PaymentResponse, PaymentStatus
from datetime import datetime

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
            # For UPI - create direct payment with UPI method
            if payment_request.method == "upi":
                return self._create_upi_payment(payment_request)
            elif payment_request.method in ["netbanking", "wallet"]:
                # For Net Banking and Wallet - use Razorpay's hosted checkout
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
            payment = self.client.payment.create(payment_data)
            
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
    
    def _create_upi_payment(self, payment_request: PaymentRequest) -> PaymentResponse:
        """Create UPI payment for direct UPI deep links"""
        try:
            # Create payment with UPI method
            payment_data = {
                "amount": payment_request.amount,
                "currency": payment_request.currency,
                "order_id": payment_request.order_id,
                "method": "upi",
                "upi": {
                    "vpa": payment_request.upi_id
                }
            }
            
            # Create payment
            payment = self.client.payment.create(payment_data)
            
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
                message="UPI payment created successfully",
                data=payment
            )
            
        except Exception as e:
            return PaymentResponse(
                success=False,
                message=f"Failed to create UPI payment: {str(e)}"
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
