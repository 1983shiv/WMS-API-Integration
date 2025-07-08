@echo off
echo 🔐 Secure Client Portal Setup
echo ==============================

REM Check if Node.js is installed
node --version >nul 2>&1
if %errorlevel% neq 0 (
    echo ❌ Node.js is not installed. Please install Node.js 18+ first.
    exit /b 1
)

for /f "tokens=1 delims=v" %%i in ('node --version') do set NODE_VERSION=%%i
echo ✅ Node.js %NODE_VERSION% detected

REM Install dependencies
echo 📦 Installing dependencies...
npm install
if %errorlevel% neq 0 (
    echo ❌ Failed to install dependencies
    exit /b 1
)
echo ✅ Dependencies installed

REM Check if .env.local exists
if not exist ".env.local" (
    echo ⚠️  .env.local not found. Creating from example...
    copy .env.example .env.local
    echo 📝 Please edit .env.local with your actual values:
    echo    - NEXT_PUBLIC_SUPABASE_URL
    echo    - NEXT_PUBLIC_SUPABASE_ANON_KEY
    echo    - SUPABASE_SERVICE_ROLE_KEY
    echo    - JWT_SECRET (generate a random string)
    echo    - NEXTAUTH_SECRET (generate a random string)
) else (
    echo ✅ .env.local found
)

echo.
echo 📋 Setup Checklist:
echo 1. ✅ Node.js installed
echo 2. ✅ Dependencies installed
echo 3. 📝 Configure .env.local with your Supabase credentials
echo 4. 🗄️  Run database setup script in Supabase SQL Editor
echo 5. 👤 Create admin user and set role to 'admin'
echo 6. 🚀 Run 'npm run dev' to start development server

echo.
echo 📚 Next Steps:
echo    1. Go to https://supabase.com and create a new project
echo    2. Copy the project URL and API keys to .env.local
echo    3. Run the SQL script from database/setup.sql in Supabase
echo    4. Start the development server: npm run dev
echo    5. Visit http://localhost:3000 and create your admin account

echo.
echo 🆘 Need help? Check the README.md file for detailed instructions.

echo.
echo 🎉 Setup complete! Happy coding!

pause
