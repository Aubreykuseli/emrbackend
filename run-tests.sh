#!/bin/bash

# MUST EMR API - QUICK TEST EXECUTION SCRIPT
# Runs all endpoint tests with rate limiting verification

echo "======================================================================"
echo "🏥 MUST EMR API - COMPREHENSIVE TEST EXECUTION"
echo "======================================================================"
echo ""

# Check if Node.js is installed
if ! command -v node &> /dev/null; then
    echo "❌ Node.js is not installed. Please install Node.js first."
    exit 1
fi

echo "✓ Node.js found: $(node --version)"
echo ""

# Check if npm modules are installed
if [ ! -d "node_modules" ]; then
    echo "📦 Installing dependencies..."
    npm install axios dotenv colors
    if [ $? -eq 0 ]; then
        echo "✓ Dependencies installed"
    else
        echo "❌ Failed to install dependencies"
        exit 1
    fi
else
    echo "✓ Dependencies already installed"
fi

echo ""
echo "======================================================================"
echo "TEST CONFIGURATION"
echo "======================================================================"
echo ""

# Check if .env.test exists
if [ ! -f ".env.test" ]; then
    echo "⚠ .env.test not found. Creating with defaults..."
    cat > .env.test << EOF
API_URL=http://localhost:5000/api
REQUEST_TIMEOUT=5000
VERBOSE_LOGGING=true
EOF
fi

# Read configuration
export $(cat .env.test | xargs)

echo "API URL:        $API_URL"
echo "Timeout:        $REQUEST_TIMEOUT ms"
echo "Verbose:        $VERBOSE_LOGGING"
echo ""

# Check if API is running
echo "🔍 Checking API connectivity..."
RESPONSE=$(curl -s -o /dev/null -w "%{http_code}" http://localhost:5000/health 2>/dev/null)
if [ "$RESPONSE" = "200" ]; then
    echo "✓ API is running and responding"
else
    echo "⚠ API appears to be offline (Status: $RESPONSE)"
    echo "  Make sure the server is running: npm start"
    echo "  Continuing anyway (tests will fail)..."
fi

echo ""
echo "======================================================================"
echo "RUNNING TEST SUITE"
echo "======================================================================"
echo ""

# Run the test script
node test-all-endpoints.js

# Capture exit code
EXIT_CODE=$?

echo ""
echo "======================================================================"
echo "TEST EXECUTION COMPLETE"
echo "======================================================================"

if [ $EXIT_CODE -eq 0 ]; then
    echo "✓ All tests passed!"
else
    echo "❌ Some tests failed. Review output above."
fi

exit $EXIT_CODE
