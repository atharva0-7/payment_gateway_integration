#!/bin/bash

# Razorpay Flutter App Setup Script
echo "🚀 Setting up Razorpay Flutter Payment App..."

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color

# Function to print colored output
print_status() {
    echo -e "${GREEN}✅ $1${NC}"
}

print_warning() {
    echo -e "${YELLOW}⚠️  $1${NC}"
}

print_error() {
    echo -e "${RED}❌ $1${NC}"
}

# Check if Flutter is installed
if ! command -v flutter &> /dev/null; then
    print_error "Flutter is not installed. Please install Flutter first."
    exit 1
fi

# Check if Python is installed
if ! command -v python3 &> /dev/null; then
    print_error "Python 3 is not installed. Please install Python 3 first."
    exit 1
fi

print_status "Prerequisites check passed"

# Setup Frontend
echo ""
echo "📱 Setting up Flutter Frontend..."
cd frontend

# Get Flutter dependencies
print_status "Installing Flutter dependencies..."
flutter pub get

if [ $? -eq 0 ]; then
    print_status "Flutter dependencies installed successfully"
else
    print_error "Failed to install Flutter dependencies"
    exit 1
fi

# Check Flutter doctor
print_status "Checking Flutter setup..."
flutter doctor

cd ..

# Setup Backend
echo ""
echo "🐍 Setting up Python Backend..."
cd backend

# Create virtual environment
print_status "Creating Python virtual environment..."
python3 -m venv venv

# Activate virtual environment
print_status "Activating virtual environment..."
source venv/bin/activate

# Install Python dependencies
print_status "Installing Python dependencies..."
pip install -r requirements.txt

if [ $? -eq 0 ]; then
    print_status "Python dependencies installed successfully"
else
    print_error "Failed to install Python dependencies"
    exit 1
fi

# Create .env file if it doesn't exist
if [ ! -f .env ]; then
    print_warning "Creating .env file template..."
    cat > .env << EOL
# Razorpay Configuration
RAZORPAY_KEY_ID=your_razorpay_key_id
RAZORPAY_KEY_SECRET=your_razorpay_key_secret
RAZORPAY_WEBHOOK_SECRET=your_webhook_secret

# Flask Configuration
DEBUG=True
HOST=0.0.0.0
PORT=5001

# CORS Configuration
CORS_ORIGINS=http://localhost:3000,http://127.0.0.1:3000
EOL
    print_warning "Please update .env file with your actual Razorpay credentials"
fi

deactivate
cd ..

# Create run scripts
echo ""
echo "📝 Creating run scripts..."

# Frontend run script
cat > run_frontend.sh << 'EOL'
#!/bin/bash
echo "🚀 Starting Flutter Frontend..."
cd frontend
flutter run
EOL
chmod +x run_frontend.sh

# Backend run script
cat > run_backend.sh << 'EOL'
#!/bin/bash
echo "🐍 Starting Python Backend..."
cd backend
source venv/bin/activate
python app.py
EOL
chmod +x run_backend.sh

# Both run script
cat > run_both.sh << 'EOL'
#!/bin/bash
echo "🚀 Starting both Frontend and Backend..."

# Start backend in background
cd backend
source venv/bin/activate
python app.py &
BACKEND_PID=$!

# Wait a moment for backend to start
sleep 3

# Start frontend
cd ../frontend
flutter run

# Kill backend when frontend exits
kill $BACKEND_PID
EOL
chmod +x run_both.sh

print_status "Run scripts created successfully"

echo ""
echo "🎉 Setup completed successfully!"
echo ""
echo "📋 Next steps:"
echo "1. Update backend/.env with your Razorpay credentials"
echo "2. Update frontend/lib/config/backend_config.dart with your backend URL"
echo "3. Run the app:"
echo "   - Frontend only: ./run_frontend.sh"
echo "   - Backend only: ./run_backend.sh"
echo "   - Both: ./run_both.sh"
echo ""
echo "📚 Documentation:"
echo "   - Main README: README.md"
echo "   - Frontend: frontend/README.md"
echo "   - Backend: backend/README.md"
echo ""
print_status "Happy coding! 🚀"
