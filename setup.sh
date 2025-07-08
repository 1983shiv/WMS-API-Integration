#!/bin/bash

# Secure Client Portal Setup Script
# This script helps with initial setup of the application

echo "🔐 Secure Client Portal Setup"
echo "=============================="

# Check if Node.js is installed
if ! command -v node &> /dev/null; then
    echo "❌ Node.js is not installed. Please install Node.js 18+ first."
    exit 1
fi

# Check Node.js version
NODE_VERSION=$(node --version | cut -d'v' -f2)
REQUIRED_VERSION="18.0.0"

if [ "$(printf '%s\n' "$REQUIRED_VERSION" "$NODE_VERSION" | sort -V | head -n1)" != "$REQUIRED_VERSION" ]; then
    echo "❌ Node.js version $NODE_VERSION is too old. Please install Node.js 18+ first."
    exit 1
fi

echo "✅ Node.js $NODE_VERSION detected"

# Install dependencies
echo "📦 Installing dependencies..."
npm install

if [ $? -ne 0 ]; then
    echo "❌ Failed to install dependencies"
    exit 1
fi

echo "✅ Dependencies installed"

# Check if .env.local exists
if [ ! -f ".env.local" ]; then
    echo "⚠️  .env.local not found. Creating from example..."
    cp .env.example .env.local
    echo "📝 Please edit .env.local with your actual values:"
    echo "   - NEXT_PUBLIC_SUPABASE_URL"
    echo "   - NEXT_PUBLIC_SUPABASE_ANON_KEY"
    echo "   - SUPABASE_SERVICE_ROLE_KEY"
    echo "   - JWT_SECRET (generate a random string)"
    echo "   - NEXTAUTH_SECRET (generate a random string)"
else
    echo "✅ .env.local found"
fi

# Generate JWT secrets if they don't exist
if ! grep -q "JWT_SECRET=your_jwt_secret_key_here" .env.local; then
    echo "✅ JWT_SECRET appears to be configured"
else
    echo "⚠️  JWT_SECRET needs to be configured in .env.local"
    JWT_SECRET=$(openssl rand -hex 32 2>/dev/null || echo "please_generate_a_random_32_character_string")
    echo "   Suggested JWT_SECRET: $JWT_SECRET"
fi

if ! grep -q "NEXTAUTH_SECRET=your_nextauth_secret" .env.local; then
    echo "✅ NEXTAUTH_SECRET appears to be configured"
else
    echo "⚠️  NEXTAUTH_SECRET needs to be configured in .env.local"
    NEXTAUTH_SECRET=$(openssl rand -hex 32 2>/dev/null || echo "please_generate_a_random_32_character_string")
    echo "   Suggested NEXTAUTH_SECRET: $NEXTAUTH_SECRET"
fi

echo ""
echo "📋 Setup Checklist:"
echo "1. ✅ Node.js installed ($NODE_VERSION)"
echo "2. ✅ Dependencies installed"
echo "3. 📝 Configure .env.local with your Supabase credentials"
echo "4. 🗄️  Run database setup script in Supabase SQL Editor"
echo "5. 👤 Create admin user and set role to 'admin'"
echo "6. 🚀 Run 'npm run dev' to start development server"

echo ""
echo "📚 Next Steps:"
echo "   1. Go to https://supabase.com and create a new project"
echo "   2. Copy the project URL and API keys to .env.local"
echo "   3. Run the SQL script from database/setup.sql in Supabase"
echo "   4. Start the development server: npm run dev"
echo "   5. Visit http://localhost:3000 and create your admin account"

echo ""
echo "🆘 Need help? Check the README.md file for detailed instructions."

# Check if we can connect to Supabase (basic validation)
if [ -f ".env.local" ]; then
    source .env.local
    if [ ! -z "$NEXT_PUBLIC_SUPABASE_URL" ] && [ "$NEXT_PUBLIC_SUPABASE_URL" != "your_supabase_project_url" ]; then
        echo "✅ Supabase URL configured"
    else
        echo "⚠️  Supabase URL not configured in .env.local"
    fi
fi

echo ""
echo "🎉 Setup complete! Happy coding!"
