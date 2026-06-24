#!/bin/bash

# 🏥 MUST EMR API - Verification Script
# Checks that all required files are in place and properly configured

echo "╔════════════════════════════════════════════════════════════╗"
echo "║       MUST EMR API - Configuration Verification           ║"
echo "╚════════════════════════════════════════════════════════════╝"
echo ""

# Color codes
GREEN='\033[0;32m'
RED='\033[0;31m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color

# Counter
PASSED=0
FAILED=0

# Function to check file
check_file() {
  if [ -f "$1" ]; then
    echo -e "${GREEN}✓${NC} $1"
    ((PASSED++))
  else
    echo -e "${RED}✗${NC} $1 (MISSING)"
    ((FAILED++))
  fi
}

# Function to check directory
check_dir() {
  if [ -d "$1" ]; then
    echo -e "${GREEN}✓${NC} $1/"
    ((PASSED++))
  else
    echo -e "${RED}✗${NC} $1/ (MISSING)"
    ((FAILED++))
  fi
}

echo "📁 Directory Structure:"
echo "─────────────────────────────────────────────────────────────"
check_dir "src"
check_dir "src/config"
check_dir "src/controllers"
check_dir "src/middleware"
check_dir "src/routes"
check_dir "src/services"
check_dir "src/utils"
echo ""

echo "📄 Core Files:"
echo "─────────────────────────────────────────────────────────────"
check_file "src/app.js"
check_file "src/server.js"
check_file "package.json"
check_file ".env"
echo ""

echo "⚙️  Configuration Files:"
echo "─────────────────────────────────────────────────────────────"
check_file "src/config/supabase.js"
echo ""

echo "🔧 Middleware Files:"
echo "─────────────────────────────────────────────────────────────"
check_file "src/middleware/auth.js"
check_file "src/middleware/errorHandler.js"
check_file "src/middleware/auditContext.js"
check_file "src/middleware/rateLimiter.js"
echo ""

echo "🎮 Controller Files:"
echo "─────────────────────────────────────────────────────────────"
check_file "src/controllers/auth.controller.js"
check_file "src/controllers/patients.controller.js"
echo ""

echo "🛣️  Route Files:"
echo "─────────────────────────────────────────────────────────────"
check_file "src/routes/auth.routes.js"
check_file "src/routes/patients.routes.js"
echo ""

echo "⚡ Service Files:"
echo "─────────────────────────────────────────────────────────────"
check_file "src/services/audit.service.js"
echo ""

echo "🛠️  Utility Files:"
echo "─────────────────────────────────────────────────────────────"
check_file "src/utils/errors.js"
check_file "src/utils/validators.js"
check_file "src/utils/jwt.js"
check_file "src/utils/constants.js"
echo ""

echo "📚 Documentation Files:"
echo "─────────────────────────────────────────────────────────────"
check_file "API_DOCUMENTATION.md"
check_file "SETUP.md"
check_file "QUICK_REFERENCE.md"
check_file "IMPLEMENTATION_SUMMARY.md"
echo ""

echo "📋 Environment Configuration:"
echo "─────────────────────────────────────────────────────────────"
check_file ".env.example"
echo ""

# Check .env configuration
echo "🔍 Checking .env Configuration:"
echo "─────────────────────────────────────────────────────────────"

if [ -f ".env" ]; then
  if grep -q "SUPABASE_URL" .env; then
    echo -e "${GREEN}✓${NC} SUPABASE_URL configured"
    ((PASSED++))
  else
    echo -e "${YELLOW}⚠${NC}  SUPABASE_URL not configured"
  fi
  
  if grep -q "JWT_SECRET" .env; then
    echo -e "${GREEN}✓${NC} JWT_SECRET configured"
    ((PASSED++))
  else
    echo -e "${YELLOW}⚠${NC}  JWT_SECRET not configured"
  fi
  
  if grep -q "SUPABASE_SERVICE_ROLE_KEY" .env; then
    echo -e "${GREEN}✓${NC} SUPABASE_SERVICE_ROLE_KEY configured"
    ((PASSED++))
  else
    echo -e "${YELLOW}⚠${NC}  SUPABASE_SERVICE_ROLE_KEY not configured"
  fi
else
  echo -e "${RED}✗${NC} .env file not found"
  ((FAILED++))
fi
echo ""

# Check dependencies
echo "📦 Dependencies:"
echo "─────────────────────────────────────────────────────────────"
if grep -q '"express"' package.json; then
  echo -e "${GREEN}✓${NC} Express installed"
  ((PASSED++))
else
  echo -e "${RED}✗${NC} Express not found"
  ((FAILED++))
fi

if grep -q '"@supabase/supabase-js"' package.json; then
  echo -e "${GREEN}✓${NC} Supabase client installed"
  ((PASSED++))
else
  echo -e "${RED}✗${NC} Supabase client not found"
  ((FAILED++))
fi

if grep -q '"jsonwebtoken"' package.json; then
  echo -e "${GREEN}✓${NC} JWT library installed"
  ((PASSED++))
else
  echo -e "${RED}✗${NC} JWT library not found"
  ((FAILED++))
fi

if grep -q '"zod"' package.json; then
  echo -e "${GREEN}✓${NC} Zod validation library installed"
  ((PASSED++))
else
  echo -e "${RED}✗${NC} Zod validation not found"
  ((FAILED++))
fi

if grep -q '"helmet"' package.json; then
  echo -e "${GREEN}✓${NC} Helmet security installed"
  ((PASSED++))
else
  echo -e "${RED}✗${NC} Helmet security not found"
  ((FAILED++))
fi
echo ""

# Summary
echo "╔════════════════════════════════════════════════════════════╗"
echo "║                    VERIFICATION SUMMARY                    ║"
echo "╚════════════════════════════════════════════════════════════╝"
echo ""
echo -e "${GREEN}✓ Passed:${NC} $PASSED"
echo -e "${RED}✗ Failed:${NC} $FAILED"
echo ""

if [ $FAILED -eq 0 ]; then
  echo -e "${GREEN}✓ All checks passed! Ready to start development.${NC}"
  echo ""
  echo "Next steps:"
  echo "1. Configure .env with Supabase credentials"
  echo "2. Run: npm install"
  echo "3. Run: npm run dev"
  echo "4. Test: curl http://localhost:3000/health"
  exit 0
else
  echo -e "${RED}✗ Some checks failed. Please review the issues above.${NC}"
  exit 1
fi
