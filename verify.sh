#!/bin/bash

echo "🔍 Muse Application Verification Script"
echo "======================================="
echo ""

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color

# Function to print status
print_status() {
    if [ $1 -eq 0 ]; then
        echo -e "${GREEN}✓${NC} $2"
    else
        echo -e "${RED}✗${NC} $2"
        exit 1
    fi
}

print_warning() {
    echo -e "${YELLOW}⚠${NC} $1"
}

print_info() {
    echo -e "ℹ️  $1"
}

echo "1. Checking Project Structure..."
echo "--------------------------------"

# Check if main directories exist
[ -d "backend" ] && print_status 0 "Backend directory exists" || print_status 1 "Backend directory missing"
[ -d "frontend/Muse" ] && print_status 0 "Frontend directory exists" || print_status 1 "Frontend directory missing"
[ -d "docs" ] && print_status 0 "Documentation directory exists" || print_status 1 "Documentation directory missing"

# Check that duplicate directories were removed
[ ! -d "muse" ] && print_status 0 "Duplicate muse/ directory removed" || print_status 1 "Duplicate muse/ directory still exists"
[ ! -d "instance" ] && print_status 0 "Duplicate instance/ directory removed" || print_status 1 "Duplicate instance/ directory still exists"

echo ""
echo "2. Checking Backend Dependencies..."
echo "-----------------------------------"

# Check requirements.txt has only necessary dependencies
if [ -f "backend/requirements.txt" ]; then
    print_status 0 "requirements.txt exists"
    
    # Check that unused dependencies were removed
    if ! grep -q "boto3\|Pillow\|python-dotenv\|requests" backend/requirements.txt; then
        print_status 0 "Unused dependencies removed"
    else
        print_status 1 "Unused dependencies still present"
    fi
    
    # Check essential dependencies are present
    grep -q "Flask" backend/requirements.txt && print_status 0 "Flask dependency present" || print_status 1 "Flask dependency missing"
    grep -q "Flask-SQLAlchemy" backend/requirements.txt && print_status 0 "SQLAlchemy dependency present" || print_status 1 "SQLAlchemy dependency missing"
    grep -q "gunicorn" backend/requirements.txt && print_status 0 "Gunicorn dependency present" || print_status 1 "Gunicorn dependency missing"
else
    print_status 1 "requirements.txt missing"
fi

echo ""
echo "3. Checking Backend Code Quality..."
echo "-----------------------------------"

# Check that database path is correctly configured
if grep -q "instance.*heritage.db" backend/app.py; then
    print_status 0 "Database path correctly configured"
else
    print_status 1 "Database path configuration issue"
fi

# Check for improved error handling
if grep -q "try:" backend/app.py && grep -q "except Exception" backend/app.py; then
    print_status 0 "Error handling implemented"
else
    print_status 1 "Error handling missing"
fi

echo ""
echo "4. Checking Frontend Code Quality..."
echo "------------------------------------"

# Check that duplicate Swift files were removed
if [ ! -d "frontend/Muse/muse" ]; then
    print_status 0 "Duplicate Swift files removed"
else
    print_status 1 "Duplicate Swift files still exist"
fi

# Check essential Swift files exist
[ -f "frontend/Muse/Shared/ContentView.swift" ] && print_status 0 "ContentView.swift exists" || print_status 1 "ContentView.swift missing"
[ -f "frontend/Muse/Shared/APIService.swift" ] && print_status 0 "APIService.swift exists" || print_status 1 "APIService.swift missing"
[ -f "frontend/Muse/Shared/Models.swift" ] && print_status 0 "Models.swift exists" || print_status 1 "Models.swift missing"

# Check that placeholder audio code was removed
if ! grep -q "Playing audio for" frontend/Muse/Shared/SiteDetailView.swift; then
    print_status 0 "Placeholder audio code removed"
else
    print_status 1 "Placeholder audio code still present"
fi

echo ""
echo "5. Testing Backend Functionality..."
echo "-----------------------------------"

# Activate virtual environment if it exists
if [ -d "venv" ]; then
    print_info "Virtual environment found, activating..."
    source venv/bin/activate
    print_status 0 "Virtual environment activated"
else
    print_warning "Virtual environment not found, using system Python"
fi

# Check if Flask app can be imported
cd backend
if python -c "from app import app; print('Flask app import successful')" 2>/dev/null; then
    print_status 0 "Flask app imports correctly"
else
    print_status 1 "Flask app import failed"
    exit 1
fi

# Test database setup
if python -c "from app import app, db; app.app_context().push(); db.create_all(); print('Database setup successful')" 2>/dev/null; then
    print_status 0 "Database setup works"
else
    print_status 1 "Database setup failed"
fi

# Test seeding
if python seed.py 2>/dev/null; then
    print_status 0 "Database seeding works"
else
    print_status 1 "Database seeding failed"
fi

cd ..

echo ""
echo "6. Testing API Endpoints..."
echo "---------------------------"

# Start Flask server in background
cd backend
python -c "
from app import app
import threading
import time

def run_app():
    app.run(debug=False, port=5555, use_reloader=False)

# Start server in background thread
server_thread = threading.Thread(target=run_app)
server_thread.daemon = True
server_thread.start()

# Wait for server to start
time.sleep(3)
print('Test server started on port 5555')
" &

SERVER_PID=$!
sleep 4

# Test sites endpoint
if curl -s http://localhost:5555/api/sites | grep -q "id"; then
    print_status 0 "Sites API endpoint working"
else
    print_status 1 "Sites API endpoint failed"
fi

# Clean up server
kill $SERVER_PID 2>/dev/null
cd ..

echo ""
echo "7. Checking Documentation..."
echo "----------------------------"

# Check that documentation was updated
if grep -q "Muse heritage story" docs/INSTALLATION.md; then
    print_status 0 "Installation guide updated"
else
    print_status 1 "Installation guide not updated"
fi

if grep -q "mock endpoint" docs/API.md; then
    print_status 0 "API documentation updated"
else
    print_status 1 "API documentation not updated"
fi

echo ""
echo "8. Checking Project Cleanliness..."
echo "----------------------------------"

# Check for .gitignore
[ -f ".gitignore" ] && print_status 0 ".gitignore exists" || print_status 1 ".gitignore missing"

# Check that cache files were removed
if [ ! -d "backend/__pycache__" ]; then
    print_status 0 "Python cache files removed"
else
    print_status 1 "Python cache files still present"
fi

# Check for .DS_Store files
if ! find . -name ".DS_Store" | grep -q ".DS_Store"; then
    print_status 0 "macOS .DS_Store files removed"
else
    print_status 1 ".DS_Store files still present"
fi

echo ""
echo "✨ Verification Complete!"
echo "========================"
echo ""
print_info "All critical functionality has been verified."
print_info "The codebase has been successfully optimized and cleaned."
echo ""
print_info "Next steps:"
echo "  1. Run 'source venv/bin/activate' to activate virtual environment"
echo "  2. Run 'python backend/seed.py' to seed the database"
echo "  3. Run 'gunicorn backend.app:app' to start the backend server"
echo "  4. Open frontend/Muse in Xcode to build the iOS app"
echo "" 