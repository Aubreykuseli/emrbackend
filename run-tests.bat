@echo off
REM MUST EMR API - QUICK TEST EXECUTION SCRIPT (Windows)
REM Runs all endpoint tests with rate limiting verification

echo.
echo ======================================================================
echo 🏥 MUST EMR API - COMPREHENSIVE TEST EXECUTION
echo ======================================================================
echo.

REM Check if Node.js is installed
where node >nul 2>nul
if errorlevel 1 (
    echo ❌ Node.js is not installed. Please install Node.js first.
    exit /b 1
)

for /f "tokens=*" %%i in ('node --version') do set NODE_VERSION=%%i
echo ✓ Node.js found: %NODE_VERSION%
echo.

REM Check if npm modules are installed
if not exist "node_modules" (
    echo 📦 Installing dependencies...
    call npm install axios dotenv colors
    if errorlevel 1 (
        echo ❌ Failed to install dependencies
        exit /b 1
    )
    echo ✓ Dependencies installed
) else (
    echo ✓ Dependencies already installed
)

echo.
echo ======================================================================
echo TEST CONFIGURATION
echo ======================================================================
echo.

REM Check if .env.test exists, create if not
if not exist ".env.test" (
    echo ⚠ .env.test not found. Creating with defaults...
    (
        echo API_URL=http://localhost:5000/api
        echo REQUEST_TIMEOUT=5000
        echo VERBOSE_LOGGING=true
    ) > .env.test
)

echo API Configuration: .env.test
echo.

REM Check if API is running
echo 🔍 Checking API connectivity...
for /f %%i in ('curl -s -o nul -w "%%{http_code}" http://localhost:5000/health 2^>nul') do set RESPONSE=%%i

if "%RESPONSE%"=="200" (
    echo ✓ API is running and responding
) else (
    echo ⚠ API appears to be offline (Status: %RESPONSE%)
    echo   Make sure the server is running: npm start
    echo   Continuing anyway (tests will fail)...
)

echo.
echo ======================================================================
echo RUNNING TEST SUITE
echo ======================================================================
echo.

REM Run the test script
call node test-all-endpoints.js

REM Capture exit code
set EXIT_CODE=%errorlevel%

echo.
echo ======================================================================
echo TEST EXECUTION COMPLETE
echo ======================================================================

if %EXIT_CODE% equ 0 (
    echo ✓ All tests passed!
    exit /b 0
) else (
    echo ❌ Some tests failed. Review output above.
    exit /b 1
)
