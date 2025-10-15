from flask import Blueprint, request, jsonify
from models.payment_models import PaymentRequest, PaymentResponse, PaymentStatus, payment_statuses
from utils.razorpay_service import RazorpayService
from services.payu_service import PayuService
import json
from datetime import datetime

payment_bp = Blueprint('payment', __name__)
razorpay_service = RazorpayService()
payu_service = PayuService()

@payment_bp.route('/create-order', methods=['POST'])
def create_order():
    """Create order with Razorpay"""
    try:
        data = request.get_json()
        print(f"📥 Received create-order request: {data}")
        
        # Create order
        order = razorpay_service.create_order(
            amount=data['amount'],
            currency=data['currency'],
            receipt=data.get('receipt', f"receipt_{int(datetime.now().timestamp())}"),
            notes=data.get('notes', {})
        )
        print(f"✅ Order created successfully: {order['id']}")
        
        return jsonify({
            'success': True,
            'id': order['id'],
            'order_id': order['id'],
            'amount': order['amount'],
            'currency': order['currency'],
            'status': order['status'],
            'receipt': order['receipt'],
            'created_at': order['created_at'],
            'notes': order.get('notes', {})
        }), 200
        
    except Exception as e:
        return jsonify({
            'success': False,
            'message': f'Error creating order: {str(e)}'
        }), 500

@payment_bp.route('/create-payment', methods=['POST'])
def create_payment():
    """Create payment with Razorpay"""
    try:
        data = request.get_json()
        
        # Create payment request
        payment_request = PaymentRequest(
            order_id=data['order_id'],
            amount=data['amount'],
            currency=data['currency'],
            method=data['method'],
            card_number=data.get('card_number'),
            card_name=data.get('card_name'),
            card_expiry_month=data.get('card_expiry_month'),
            card_expiry_year=data.get('card_expiry_year'),
            card_cvv=data.get('card_cvv'),
            upi_id=data.get('upi_id'),
            bank_code=data.get('bank_code'),
            wallet=data.get('wallet'),
            customer_name=data.get('customer_name'),
            customer_email=data.get('customer_email'),
            customer_phone=data.get('customer_phone')
        )
        
        # Create payment
        response = razorpay_service.create_payment(payment_request)
        
        return jsonify({
            'success': response.success,
            'payment_id': response.payment_id,
            'order_id': response.order_id,
            'status': response.status,
            'message': response.message,
            'data': response.data
        }), 200 if response.success else 400
        
    except Exception as e:
        return jsonify({
            'success': False,
            'message': f'Error creating payment: {str(e)}'
        }), 500

@payment_bp.route('/capture-payment', methods=['POST'])
def capture_payment():
    """Capture payment"""
    try:
        data = request.get_json()
        payment_id = data['payment_id']
        amount = data['amount']
        
        response = razorpay_service.capture_payment(payment_id, amount)
        
        return jsonify({
            'success': response.success,
            'payment_id': response.payment_id,
            'status': response.status,
            'message': response.message,
            'data': response.data
        }), 200 if response.success else 400
        
    except Exception as e:
        return jsonify({
            'success': False,
            'message': f'Error capturing payment: {str(e)}'
        }), 500

@payment_bp.route('/payment-status/<payment_id>', methods=['GET'])
def get_payment_status(payment_id):
    """Get payment status"""
    try:
        # First check our local storage
        if payment_id in payment_statuses:
            payment_status = payment_statuses[payment_id]
            return jsonify({
                'success': True,
                'payment_id': payment_id,
                'order_id': payment_status.order_id,
                'status': payment_status.status,
                'amount': payment_status.amount,
                'currency': payment_status.currency,
                'method': payment_status.method,
                'created_at': payment_status.created_at.isoformat(),
                'captured_at': payment_status.captured_at.isoformat() if payment_status.captured_at else None,
                'failed_reason': payment_status.failed_reason
            }), 200
        
        # If not in local storage, fetch from Razorpay
        response = razorpay_service.get_payment_status(payment_id)
        
        return jsonify({
            'success': response.success,
            'payment_id': response.payment_id,
            'order_id': response.order_id,
            'status': response.status,
            'message': response.message,
            'data': response.data
        }), 200 if response.success else 400
        
    except Exception as e:
        return jsonify({
            'success': False,
            'message': f'Error getting payment status: {str(e)}'
        }), 500

@payment_bp.route('/webhook', methods=['POST'])
def webhook():
    """Handle Razorpay webhooks"""
    try:
        payload = request.get_data(as_text=True)
        signature = request.headers.get('X-Razorpay-Signature')
        
        print(f"🔔 Webhook received: {request.headers.get('X-Razorpay-Event')}")
        print(f"📦 Payload: {payload[:200]}...")
        
        # Verify webhook signature
        if not razorpay_service.verify_webhook_signature(payload, signature):
            print("❌ Invalid webhook signature")
            return jsonify({'error': 'Invalid signature'}), 400
        
        # Parse webhook data
        webhook_data = json.loads(payload)
        event = webhook_data.get('event')
        payment_data = webhook_data.get('payload', {}).get('payment', {})
        order_data = webhook_data.get('payload', {}).get('order', {})
        
        print(f"🎯 Event: {event}")
        print(f"💳 Payment ID: {payment_data.get('id')}")
        print(f"📋 Order ID: {order_data.get('id')}")
        
        # Handle different webhook events
        if event == 'payment.captured':
            payment_id = payment_data.get('id')
            order_id = payment_data.get('order_id')
            
            print(f"✅ Payment captured: {payment_id}")
            
            # Update payment status
            if payment_id in payment_statuses:
                payment_statuses[payment_id].status = 'captured'
                payment_statuses[payment_id].captured_at = datetime.now()
            else:
                # Create new payment status from webhook data
                payment_statuses[payment_id] = PaymentStatus(
                    payment_id=payment_id,
                    order_id=order_id,
                    status='captured',
                    amount=payment_data.get('amount', 0),
                    currency=payment_data.get('currency', 'INR'),
                    method=payment_data.get('method', 'unknown'),
                    created_at=datetime.fromtimestamp(payment_data.get('created_at', 0)),
                    captured_at=datetime.now()
                )
                
        elif event == 'payment.failed':
            payment_id = payment_data.get('id')
            order_id = payment_data.get('order_id')
            
            print(f"❌ Payment failed: {payment_id}")
            
            # Update payment status
            if payment_id in payment_statuses:
                payment_statuses[payment_id].status = 'failed'
                payment_statuses[payment_id].failed_reason = payment_data.get('error_description', 'Payment failed')
            else:
                # Create new payment status from webhook data
                payment_statuses[payment_id] = PaymentStatus(
                    payment_id=payment_id,
                    order_id=order_id,
                    status='failed',
                    amount=payment_data.get('amount', 0),
                    currency=payment_data.get('currency', 'INR'),
                    method=payment_data.get('method', 'unknown'),
                    created_at=datetime.fromtimestamp(payment_data.get('created_at', 0)),
                    failed_reason=payment_data.get('error_description', 'Payment failed')
                )
        
        print(f"📊 Total payments in memory: {len(payment_statuses)}")
        return jsonify({'status': 'success', 'event': event}), 200
        
    except Exception as e:
        print(f"💥 Webhook error: {str(e)}")
        return jsonify({
            'error': f'Webhook processing failed: {str(e)}'
        }), 500

@payment_bp.route('/payment-callback', methods=['GET'])
def payment_callback():
    """Handle payment callback from Razorpay"""
    try:
        # Get payment details from query parameters
        payment_id = request.args.get('razorpay_payment_id')
        order_id = request.args.get('razorpay_order_id')
        signature = request.args.get('razorpay_signature')
        
        print(f"🔔 Payment Callback received:")
        print(f"   Payment ID: {payment_id}")
        print(f"   Order ID: {order_id}")
        print(f"   Signature: {signature}")
        
        if payment_id and order_id:
            # Update payment status to captured
            if payment_id in payment_statuses:
                payment_statuses[payment_id].status = 'captured'
                payment_statuses[payment_id].captured_at = datetime.now()
                print(f"✅ Payment {payment_id} marked as captured")
            else:
                # Create new payment status
                payment_statuses[payment_id] = PaymentStatus(
                    payment_id=payment_id,
                    order_id=order_id,
                    status='captured',
                    amount=0,  # Will be updated from Razorpay
                    currency='INR',
                    method='upi',
                    created_at=datetime.now(),
                    captured_at=datetime.now()
                )
                print(f"✅ New payment {payment_id} created and marked as captured")
        
        # Return success page
        return """
        <!DOCTYPE html>
        <html>
        <head>
            <title>Payment Success</title>
            <style>
                body { font-family: Arial, sans-serif; text-align: center; padding: 50px; }
                .success { color: green; font-size: 24px; }
                .info { color: #666; margin-top: 20px; }
            </style>
        </head>
        <body>
            <div class="success">✅ Payment Successful!</div>
            <div class="info">You can now close this window and return to the app.</div>
        </body>
        </html>
        """, 200
        
    except Exception as e:
        print(f"💥 Payment callback error: {str(e)}")
        return jsonify({'error': f'Callback processing failed: {str(e)}'}), 500

@payment_bp.route('/payment/webview', methods=['GET'])
def payment_webview():
    """Create a webview payment page"""
    try:
        # Get parameters from query string
        order_id = request.args.get('order_id')
        amount = request.args.get('amount')
        currency = request.args.get('currency', 'INR')
        description = request.args.get('description', 'Payment')
        name = request.args.get('name', 'Customer')
        email = request.args.get('email', 'customer@example.com')
        contact = request.args.get('contact', '')
        
        if not order_id or not amount:
            return jsonify({'error': 'Missing required parameters'}), 400
        
        # Create Razorpay checkout page
        html_content = f"""
        <!DOCTYPE html>
        <html>
        <head>
            <title>Payment Gateway</title>
            <meta name="viewport" content="width=device-width, initial-scale=1.0">
            <script src="https://checkout.razorpay.com/v1/checkout.js"></script>
            <style>
                body {{
                    font-family: Arial, sans-serif;
                    margin: 0;
                    padding: 20px;
                    background-color: #f5f5f5;
                }}
                .container {{
                    max-width: 400px;
                    margin: 0 auto;
                    background: white;
                    padding: 30px;
                    border-radius: 10px;
                    box-shadow: 0 2px 10px rgba(0,0,0,0.1);
                }}
                .logo {{
                    text-align: center;
                    margin-bottom: 20px;
                }}
                .amount {{
                    font-size: 24px;
                    font-weight: bold;
                    color: #333;
                    text-align: center;
                    margin: 20px 0;
                }}
                .details {{
                    background: #f8f9fa;
                    padding: 15px;
                    border-radius: 5px;
                    margin: 20px 0;
                }}
                .btn {{
                    width: 100%;
                    padding: 15px;
                    background: #007bff;
                    color: white;
                    border: none;
                    border-radius: 5px;
                    font-size: 16px;
                    cursor: pointer;
                    margin-top: 20px;
                }}
                .btn:hover {{
                    background: #0056b3;
                }}
                .loading {{
                    display: none;
                    text-align: center;
                    margin-top: 20px;
                }}
            </style>
        </head>
        <body>
            <div class="container">
                <div class="logo">
                    <h2>Payment Gateway</h2>
                </div>
                
                <div class="amount">₹{int(amount) / 100:.2f}</div>
                
                <div class="details">
                    <p><strong>Order ID:</strong> {order_id}</p>
                    <p><strong>Description:</strong> {description}</p>
                    <p><strong>Customer:</strong> {name}</p>
                </div>
                
                <button class="btn" onclick="openRazorpay()">Pay Now</button>
                
                <div class="loading" id="loading">
                    <p>Processing payment...</p>
                </div>
            </div>
            
            <script>
                function openRazorpay() {{
                    document.getElementById('loading').style.display = 'block';
                    
                    var options = {{
                        "key": "rzp_test_RKwdA9DaWfsEjQ",
                        "amount": "{amount}",
                        "currency": "{currency}",
                        "name": "Payment Demo App",
                        "description": "{description}",
                        "order_id": "{order_id}",
                        "prefill": {{
                            "name": "{name}",
                            "email": "{email}",
                            "contact": "{contact}"
                        }},
                        "theme": {{
                            "color": "#007bff"
                        }},
                        "handler": function (response) {{
                            // Payment successful
                            window.location.href = 'payment_success?razorpay_payment_id=' + 
                                response.razorpay_payment_id + 
                                '&razorpay_order_id=' + response.razorpay_order_id + 
                                '&razorpay_signature=' + response.razorpay_signature;
                        }},
                        "modal": {{
                            "ondismiss": function() {{
                                // Payment cancelled
                                document.getElementById('loading').style.display = 'none';
                                window.location.href = 'payment_cancelled?error=Payment cancelled by user';
                            }}
                        }}
                    }};
                    
                    var rzp = new Razorpay(options);
                    rzp.open();
                }}
            </script>
        </body>
        </html>
        """
        
        return html_content, 200, {'Content-Type': 'text/html'}
        
    except Exception as e:
        return jsonify({'error': f'Error creating webview: {str(e)}'}), 500

@payment_bp.route('/validate-vpa', methods=['POST'])
def validate_vpa():
    """Validate VPA for UPI Collect"""
    try:
        data = request.get_json()
        vpa = data.get('vpa')
        
        if not vpa:
            return jsonify({
                'success': False,
                'message': 'VPA is required'
            }), 400
        
        print(f"📥 Received VPA validation request: {vpa}")
        
        # Validate VPA with Razorpay
        result = razorpay_service.validate_vpa(vpa)
        print(f"✅ VPA validation result: {result}")
        
        return jsonify(result), 200
        
    except Exception as e:
        print(f"❌ VPA validation error: {str(e)}")
        return jsonify({
            'success': False,
            'message': f'VPA validation failed: {str(e)}'
        }), 500

@payment_bp.route('/upi-collect', methods=['POST'])
def upi_collect():
    """Create UPI Collect request"""
    try:
        data = request.get_json()
        print(f"📥 Received UPI collect request: {data}")
        
        # Create UPI collect request
        result = razorpay_service.create_upi_collect(data)
        print(f"✅ UPI collect created: {result.get('upi_transaction_id', 'N/A')}")
        
        return jsonify(result), 200
        
    except Exception as e:
        print(f"❌ UPI collect error: {str(e)}")
        return jsonify({
            'success': False,
            'message': f'UPI collect failed: {str(e)}'
        }), 500

@payment_bp.route('/upi-collect-status/<transaction_id>', methods=['GET'])
def upi_collect_status(transaction_id):
    """Get UPI Collect status"""
    try:
        print(f"📥 Received UPI collect status request: {transaction_id}")

        # Get UPI collect status
        result = razorpay_service.get_upi_collect_status(transaction_id)
        print(f"✅ UPI collect status: {result.get('status', 'N/A')}")

        return jsonify(result), 200

    except Exception as e:
        print(f"❌ UPI collect status error: {str(e)}")
        return jsonify({
            'success': False,
            'message': f'Failed to get UPI collect status: {str(e)}'
        }), 500

@payment_bp.route('/supported-banks', methods=['GET'])
def get_supported_banks():
    """Get list of supported banks for NetBanking"""
    try:
        print(f"📥 Received supported banks request")

        # Get supported banks
        result = razorpay_service.get_supported_banks()
        print(f"✅ Supported banks: {len(result.get('banks', {}))} banks")

        return jsonify(result), 200

    except Exception as e:
        print(f"❌ Supported banks error: {str(e)}")
        return jsonify({
            'success': False,
            'message': f'Failed to get supported banks: {str(e)}'
        }), 500

@payment_bp.route('/payment_success', methods=['GET'])
def payment_success():
    """Handle successful payment redirect"""
    try:
        payment_id = request.args.get('razorpay_payment_id')
        order_id = request.args.get('razorpay_order_id')
        signature = request.args.get('razorpay_signature')
        
        print(f"✅ Payment Success Redirect:")
        print(f"   Payment ID: {payment_id}")
        print(f"   Order ID: {order_id}")
        print(f"   Signature: {signature}")
        
        if payment_id and order_id:
            # Update payment status to captured
            if payment_id in payment_statuses:
                payment_statuses[payment_id].status = 'captured'
                payment_statuses[payment_id].captured_at = datetime.now()
                print(f"✅ Payment {payment_id} marked as captured")
            else:
                # Create new payment status
                payment_statuses[payment_id] = PaymentStatus(
                    payment_id=payment_id,
                    order_id=order_id,
                    status='captured',
                    amount=0,  # Will be updated from Razorpay
                    currency='INR',
                    method='upi',
                    created_at=datetime.now(),
                    captured_at=datetime.now()
                )
                print(f"✅ New payment {payment_id} created and marked as captured")
        
        # Return success page with app redirect
        return """
        <!DOCTYPE html>
        <html>
        <head>
            <title>Payment Success</title>
            <meta name="viewport" content="width=device-width, initial-scale=1.0">
            <style>
                body { 
                    font-family: Arial, sans-serif; 
                    text-align: center; 
                    padding: 50px; 
                    background: linear-gradient(135deg, #667eea 0%, #764ba2 100%);
                    color: white;
                    margin: 0;
                    height: 100vh;
                    display: flex;
                    align-items: center;
                    justify-content: center;
                }
                .container {
                    background: rgba(255,255,255,0.1);
                    padding: 40px;
                    border-radius: 20px;
                    backdrop-filter: blur(10px);
                    box-shadow: 0 8px 32px rgba(0,0,0,0.3);
                }
                .success { 
                    color: #4CAF50; 
                    font-size: 48px; 
                    margin-bottom: 20px;
                }
                .info { 
                    color: rgba(255,255,255,0.9); 
                    margin: 20px 0; 
                    font-size: 18px;
                }
                .payment-details {
                    background: rgba(255,255,255,0.1);
                    padding: 20px;
                    border-radius: 10px;
                    margin: 20px 0;
                    text-align: left;
                }
                .btn {
                    background: #4CAF50;
                    color: white;
                    padding: 15px 30px;
                    border: none;
                    border-radius: 25px;
                    font-size: 16px;
                    cursor: pointer;
                    margin: 10px;
                    transition: all 0.3s;
                }
                .btn:hover {
                    background: #45a049;
                    transform: translateY(-2px);
                }
                .loading {
                    display: none;
                    margin-top: 20px;
                }
            </style>
        </head>
        <body>
            <div class="container">
                <div class="success">✅</div>
                <h1>Payment Successful!</h1>
                <div class="info">Your payment has been processed successfully.</div>
                
                <div class="payment-details">
                    <p><strong>Payment ID:</strong> """ + (payment_id or 'N/A') + """</p>
                    <p><strong>Order ID:</strong> """ + (order_id or 'N/A') + """</p>
                </div>
                
                <div class="info">You can now close this window and return to the app.</div>
                
                <button class="btn" onclick="closeWindow()">Close Window</button>
                <button class="btn" onclick="redirectToApp()">Return to App</button>
                
                <div class="loading" id="loading">
                    <p>Redirecting to app...</p>
                </div>
            </div>
            
            <script>
                function closeWindow() {
                    window.close();
                }
                
                function redirectToApp() {
                    document.getElementById('loading').style.display = 'block';
                    // Try to redirect to app using custom URL scheme
                    window.location.href = 'razorpayapp://payment_success?payment_id=""" + (payment_id or '') + """&order_id=""" + (order_id or '') + """';
                    
                    // Fallback: close window after delay
                    setTimeout(() => {
                        window.close();
                    }, 2000);
                }
                
                // Auto-close after 5 seconds
                setTimeout(() => {
                    closeWindow();
                }, 5000);
            </script>
        </body>
        </html>
        """, 200
        
    except Exception as e:
        print(f"💥 Payment success redirect error: {str(e)}")
        return jsonify({'error': f'Success redirect failed: {str(e)}'}), 500

@payment_bp.route('/payment_cancelled', methods=['GET'])
def payment_cancelled():
    """Handle cancelled payment redirect"""
    try:
        error = request.args.get('error', 'Payment was cancelled')
        
        print(f"❌ Payment Cancelled: {error}")
        
        # Return cancellation page
        return """
        <!DOCTYPE html>
        <html>
        <head>
            <title>Payment Cancelled</title>
            <meta name="viewport" content="width=device-width, initial-scale=1.0">
            <style>
                body { 
                    font-family: Arial, sans-serif; 
                    text-align: center; 
                    padding: 50px; 
                    background: linear-gradient(135deg, #ff6b6b 0%, #ee5a24 100%);
                    color: white;
                    margin: 0;
                    height: 100vh;
                    display: flex;
                    align-items: center;
                    justify-content: center;
                }
                .container {
                    background: rgba(255,255,255,0.1);
                    padding: 40px;
                    border-radius: 20px;
                    backdrop-filter: blur(10px);
                    box-shadow: 0 8px 32px rgba(0,0,0,0.3);
                }
                .cancelled { 
                    color: #ff6b6b; 
                    font-size: 48px; 
                    margin-bottom: 20px;
                }
                .info { 
                    color: rgba(255,255,255,0.9); 
                    margin: 20px 0; 
                    font-size: 18px;
                }
                .btn {
                    background: #ff6b6b;
                    color: white;
                    padding: 15px 30px;
                    border: none;
                    border-radius: 25px;
                    font-size: 16px;
                    cursor: pointer;
                    margin: 10px;
                    transition: all 0.3s;
                }
                .btn:hover {
                    background: #ff5252;
                    transform: translateY(-2px);
                }
            </style>
        </head>
        <body>
            <div class="container">
                <div class="cancelled">❌</div>
                <h1>Payment Cancelled</h1>
                <div class="info">""" + error + """</div>
                <div class="info">You can try again or return to the app.</div>
                
                <button class="btn" onclick="closeWindow()">Close Window</button>
                <button class="btn" onclick="redirectToApp()">Return to App</button>
            </div>
            
            <script>
                function closeWindow() {
                    window.close();
                }
                
                function redirectToApp() {
                    // Try to redirect to app using custom URL scheme
                    window.location.href = 'razorpayapp://payment_cancelled?error=""" + error + """';
                    
                    // Fallback: close window after delay
                    setTimeout(() => {
                        window.close();
                    }, 2000);
                }
            </script>
        </body>
        </html>
        """, 200
        
    except Exception as e:
        print(f"💥 Payment cancelled redirect error: {str(e)}")
        return jsonify({'error': f'Cancelled redirect failed: {str(e)}'}), 500

# PayU UPI Collect Endpoints

@payment_bp.route('/payu/validate-vpa', methods=['POST'])
def payu_validate_vpa():
    """Validate VPA using PayU"""
    try:
        data = request.get_json()
        vpa = data.get('vpa')
        
        if not vpa:
            return jsonify({
                'success': False,
                'message': 'VPA is required'
            }), 400
        
        print(f"📥 PayU VPA validation request: {vpa}")
        
        # Validate VPA with PayU
        result = payu_service.validate_vpa(vpa)
        print(f"✅ PayU VPA validation result: {result}")
        
        return jsonify(result), 200
        
    except Exception as e:
        print(f"❌ PayU VPA validation error: {str(e)}")
        return jsonify({
            'success': False,
            'message': f'PayU VPA validation failed: {str(e)}'
        }), 500

@payment_bp.route('/payu/create-collect', methods=['POST'])
def payu_create_collect():
    """Create UPI collect request with PayU"""
    try:
        data = request.get_json()
        print(f"📥 PayU collect request: {data}")
        
        # Create UPI collect request with PayU
        result = payu_service.create_collect_request(data)
        print(f"✅ PayU collect created: {result.get('payment_id', 'N/A')}")
        
        return jsonify(result), 200
        
    except Exception as e:
        print(f"❌ PayU collect error: {str(e)}")
        return jsonify({
            'success': False,
            'message': f'PayU collect failed: {str(e)}'
        }), 500

@payment_bp.route('/payu/collect-status/<transaction_id>', methods=['GET'])
def payu_collect_status(transaction_id):
    """Get PayU collect status"""
    try:
        print(f"📥 PayU collect status request: {transaction_id}")

        # Get PayU collect status
        result = payu_service.get_collect_status(transaction_id)
        print(f"✅ PayU collect status: {result.get('status', 'N/A')}")

        return jsonify(result), 200

    except Exception as e:
        print(f"❌ PayU collect status error: {str(e)}")
        return jsonify({
            'success': False,
            'message': f'Failed to get PayU collect status: {str(e)}'
        }), 500

@payment_bp.route('/payu/success', methods=['POST', 'GET'])
def payu_success():
    """Handle PayU success callback"""
    try:
        if request.method == 'POST':
            # Handle POST callback from PayU
            response_data = request.form.to_dict()
        else:
            # Handle GET redirect from PayU
            response_data = request.args.to_dict()
        
        print(f"✅ PayU success callback: {response_data}")
        
        # Handle success callback
        result = payu_service.handle_success_callback(response_data)
        
        if result['success']:
            # Store payment status
            payment_id = result['payment_id']
            order_id = result['order_id']
            
            if payment_id:
                payment_statuses[payment_id] = PaymentStatus(
                    payment_id=payment_id,
                    order_id=order_id,
                    status='captured',
                    amount=int(response_data.get('amount', 0)),
                    currency=response_data.get('udf4', 'INR'),
                    method='upi',
                    created_at=datetime.now(),
                    captured_at=datetime.now()
                )
                print(f"✅ PayU payment {payment_id} stored as captured")
        
        # Return success page
        return """
        <!DOCTYPE html>
        <html>
        <head>
            <title>Payment Success - PayU</title>
            <meta name="viewport" content="width=device-width, initial-scale=1.0">
            <style>
                body { 
                    font-family: Arial, sans-serif; 
                    text-align: center; 
                    padding: 50px; 
                    background: linear-gradient(135deg, #4CAF50 0%, #45a049 100%);
                    color: white;
                    margin: 0;
                    height: 100vh;
                    display: flex;
                    align-items: center;
                    justify-content: center;
                }
                .container {
                    background: rgba(255,255,255,0.1);
                    padding: 40px;
                    border-radius: 20px;
                    backdrop-filter: blur(10px);
                    box-shadow: 0 8px 32px rgba(0,0,0,0.3);
                }
                .success { 
                    color: #4CAF50; 
                    font-size: 48px; 
                    margin-bottom: 20px;
                }
                .info { 
                    color: rgba(255,255,255,0.9); 
                    margin: 20px 0; 
                    font-size: 18px;
                }
                .payment-details {
                    background: rgba(255,255,255,0.1);
                    padding: 20px;
                    border-radius: 10px;
                    margin: 20px 0;
                    text-align: left;
                }
                .btn {
                    background: #4CAF50;
                    color: white;
                    padding: 15px 30px;
                    border: none;
                    border-radius: 25px;
                    font-size: 16px;
                    cursor: pointer;
                    margin: 10px;
                    transition: all 0.3s;
                }
                .btn:hover {
                    background: #45a049;
                    transform: translateY(-2px);
                }
            </style>
        </head>
        <body>
            <div class="container">
                <div class="success">✅</div>
                <h1>Payment Successful!</h1>
                <div class="info">Your PayU payment has been processed successfully.</div>
                
                <div class="payment-details">
                    <p><strong>Transaction ID:</strong> """ + (response_data.get('txnid', 'N/A')) + """</p>
                    <p><strong>Amount:</strong> ₹""" + (response_data.get('amount', '0')) + """</p>
                    <p><strong>Status:</strong> """ + (response_data.get('status', 'Success')) + """</p>
                </div>
                
                <div class="info">You can now close this window and return to the app.</div>
                
                <button class="btn" onclick="closeWindow()">Close Window</button>
                <button class="btn" onclick="redirectToApp()">Return to App</button>
            </div>
            
            <script>
                function closeWindow() {
                    window.close();
                }
                
                function redirectToApp() {
                    // Try to redirect to app using custom URL scheme
                    window.location.href = 'razorpayapp://payment_success?payment_id=""" + (response_data.get('txnid', '')) + """&order_id=""" + (response_data.get('udf3', '')) + """';
                    
                    // Fallback: close window after delay
                    setTimeout(() => {
                        window.close();
                    }, 2000);
                }
                
                // Auto-close after 5 seconds
                setTimeout(() => {
                    closeWindow();
                }, 5000);
            </script>
        </body>
        </html>
        """, 200
        
    except Exception as e:
        print(f"❌ PayU success callback error: {str(e)}")
        return jsonify({'error': f'PayU success callback failed: {str(e)}'}), 500

@payment_bp.route('/payu/verify-payment/<transaction_id>', methods=['GET'])
def payu_verify_payment(transaction_id):
    """Verify PayU payment using transaction ID"""
    try:
        print(f"📥 PayU verify payment request: {transaction_id}")

        # Verify payment with PayU
        result = payu_service.verify_payment(transaction_id)
        print(f"✅ PayU payment verification: {result.get('verified', False)}")

        return jsonify(result), 200

    except Exception as e:
        print(f"❌ PayU payment verification error: {str(e)}")
        return jsonify({
            'success': False,
            'message': f'PayU payment verification failed: {str(e)}'
        }), 500

@payment_bp.route('/payu/failure', methods=['POST', 'GET'])
def payu_failure():
    """Handle PayU failure callback"""
    try:
        if request.method == 'POST':
            # Handle POST callback from PayU
            response_data = request.form.to_dict()
        else:
            # Handle GET redirect from PayU
            response_data = request.args.to_dict()
        
        print(f"❌ PayU failure callback: {response_data}")
        
        # Handle failure callback
        result = payu_service.handle_failure_callback(response_data)
        
        # Return failure page
        return """
        <!DOCTYPE html>
        <html>
        <head>
            <title>Payment Failed - PayU</title>
            <meta name="viewport" content="width=device-width, initial-scale=1.0">
            <style>
                body { 
                    font-family: Arial, sans-serif; 
                    text-align: center; 
                    padding: 50px; 
                    background: linear-gradient(135deg, #ff6b6b 0%, #ee5a24 100%);
                    color: white;
                    margin: 0;
                    height: 100vh;
                    display: flex;
                    align-items: center;
                    justify-content: center;
                }
                .container {
                    background: rgba(255,255,255,0.1);
                    padding: 40px;
                    border-radius: 20px;
                    backdrop-filter: blur(10px);
                    box-shadow: 0 8px 32px rgba(0,0,0,0.3);
                }
                .failed { 
                    color: #ff6b6b; 
                    font-size: 48px; 
                    margin-bottom: 20px;
                }
                .info { 
                    color: rgba(255,255,255,0.9); 
                    margin: 20px 0; 
                    font-size: 18px;
                }
                .payment-details {
                    background: rgba(255,255,255,0.1);
                    padding: 20px;
                    border-radius: 10px;
                    margin: 20px 0;
                    text-align: left;
                }
                .btn {
                    background: #ff6b6b;
                    color: white;
                    padding: 15px 30px;
                    border: none;
                    border-radius: 25px;
                    font-size: 16px;
                    cursor: pointer;
                    margin: 10px;
                    transition: all 0.3s;
                }
                .btn:hover {
                    background: #ff5252;
                    transform: translateY(-2px);
                }
            </style>
        </head>
        <body>
            <div class="container">
                <div class="failed">❌</div>
                <h1>Payment Failed</h1>
                <div class="info">Your PayU payment could not be processed.</div>
                
                <div class="payment-details">
                    <p><strong>Transaction ID:</strong> """ + (response_data.get('txnid', 'N/A')) + """</p>
                    <p><strong>Error:</strong> """ + (response_data.get('error', 'Payment failed')) + """</p>
                    <p><strong>Status:</strong> """ + (response_data.get('status', 'Failed')) + """</p>
                </div>
                
                <div class="info">Please try again or contact support.</div>
                
                <button class="btn" onclick="closeWindow()">Close Window</button>
                <button class="btn" onclick="redirectToApp()">Return to App</button>
            </div>
            
            <script>
                function closeWindow() {
                    window.close();
                }
                
                function redirectToApp() {
                    // Try to redirect to app using custom URL scheme
                    window.location.href = 'razorpayapp://payment_failed?error=""" + (response_data.get('error', 'Payment failed')) + """';
                    
                    // Fallback: close window after delay
                    setTimeout(() => {
                        window.close();
                    }, 2000);
                }
            </script>
        </body>
        </html>
        """, 200
        
    except Exception as e:
        print(f"❌ PayU failure callback error: {str(e)}")
        return jsonify({'error': f'PayU failure callback failed: {str(e)}'}), 500

@payment_bp.route('/health', methods=['GET'])
def health_check():
    """Health check endpoint"""
    return jsonify({
        'status': 'healthy',
        'message': 'Payment service is running'
    }), 200
