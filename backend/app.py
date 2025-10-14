from flask import Flask
from flask_cors import CORS
from config import Config
from routes.payment_routes import payment_bp

def create_app():
    """Create and configure Flask application"""
    app = Flask(__name__)
    
    # Configure CORS
    CORS(app, origins=Config.CORS_ORIGINS)
    
    # Register blueprints
    app.register_blueprint(payment_bp, url_prefix='/api')
    
    @app.route('/')
    def home():
        return {
            'message': 'Razorpay Payment Backend API',
            'version': '1.0.0',
            'endpoints': {
                'create_payment': 'POST /api/create-payment',
                'capture_payment': 'POST /api/capture-payment',
                'payment_status': 'GET /api/payment-status/<payment_id>',
                'webhook': 'POST /api/webhook',
                'health': 'GET /api/health',
                'validate_vpa': 'POST /api/validate-vpa',
                'upi_collect': 'POST /api/upi-collect',
                'upi_collect_status': 'GET /api/upi-collect-status/<transaction_id>',
                'supported_banks': 'GET /api/supported-banks'
            }
        }
    
    return app

if __name__ == '__main__':
    app = create_app()
    print("🚀 Starting Razorpay Payment Backend...")
    print(f"📍 Server running at: http://{Config.HOST}:{Config.PORT}")
    print(f"🔗 API Base URL: http://{Config.HOST}:{Config.PORT}/api")
    print("📋 Available endpoints:")
    print("   POST /api/create-payment")
    print("   POST /api/capture-payment")
    print("   GET  /api/payment-status/<payment_id>")
    print("   POST /api/webhook")
    print("   GET  /api/health")
    print("   POST /api/validate-vpa")
    print("   POST /api/upi-collect")
    print("   GET  /api/upi-collect-status/<transaction_id>")
    print("   GET  /api/supported-banks")
    print("=" * 50)
    
    app.run(
        host=Config.HOST,
        port=Config.PORT,
        debug=Config.DEBUG
    )
