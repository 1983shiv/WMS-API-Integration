# Secure Client Login + Mintsoft API Integration

This application provides a secure client portal with Mintsoft API integration, built with Next.js and Supabase.

## Features

- **Secure Authentication**: Email/password and magic link authentication using Supabase Auth
- **Role-based Access**: Admin and client roles with appropriate permissions  
- **API Key Protection**: Mintsoft API keys stored securely server-side, never exposed to frontend
- **Admin Interface**: Easy client management and API key configuration
- **Responsive Design**: Modern, mobile-friendly UI built with Tailwind CSS

## Architecture

### Frontend
- **Next.js 15** with App Router
- **TypeScript** for type safety
- **Tailwind CSS** for styling
- **React** components with modern hooks

### Backend
- **Next.js API Routes** for serverless functions
- **Supabase** for authentication and database
- **Row Level Security (RLS)** for data protection
- **Middleware** for route protection

### Security
- JWT-based authentication
- API keys encrypted at rest
- Row-level security policies
- Server-side API proxy to protect credentials

## Quick Start

### Prerequisites
- Node.js 18+ 
- A Supabase project
- Mintsoft API credentials

### 1. Clone and Install
```bash
git clone <repository-url>
cd ruff2
npm install
```

### 2. Environment Setup
Copy `.env.example` to `.env.local` and fill in your values:

```env
# Supabase Configuration
NEXT_PUBLIC_SUPABASE_URL=https://your-project-ref.supabase.co
NEXT_PUBLIC_SUPABASE_ANON_KEY=your_supabase_anon_key
SUPABASE_SERVICE_ROLE_KEY=your_supabase_service_role_key

# JWT Secret (generate a random string)
JWT_SECRET=your_jwt_secret_key_here

# App Configuration
NEXTAUTH_URL=http://localhost:3000
NEXTAUTH_SECRET=your_nextauth_secret
```

### 3. Database Setup
1. Go to your Supabase project dashboard
2. Navigate to SQL Editor
3. Run the SQL script from `database/setup.sql`

### 4. Create Admin User
1. Sign up through the application (`/signup`)
2. In Supabase dashboard, go to Authentication > Users
3. Find your user and update the `role` in the `profiles` table to `'admin'`

### 5. Run Development Server
```bash
npm run dev
```

Visit `http://localhost:3000` to see the application.

## Usage Guide

### For Administrators

#### Adding a New Client
1. Log in with admin credentials
2. Navigate to Admin Panel
3. Click "Add Client"
4. Fill in client details:
   - Email address
   - Full name (optional)
   - Role (client/admin)
   - Mintsoft API Key
5. Click "Create Client"

The system will:
- Send an invitation email to the client
- Create their profile with the provided API key
- Set up secure access to their Mintsoft data

#### Managing Existing Clients
- **View**: See all clients and their configuration status
- **Edit**: Update client details or API keys
- **Delete**: Remove client access (removes both profile and auth user)

### For Clients

#### Signing In
1. Go to `/login`
2. Use email/password or magic link
3. Access your dashboard at `/dashboard`

#### Using the Dashboard
- **Order Search**: Search and filter your Mintsoft orders
- **Secure Access**: All API calls go through secure server endpoints
- **Real-time Data**: Live data from your Mintsoft account

## API Endpoints

### Authentication
- `POST /api/auth/login` - Email/password login
- `POST /api/auth/signup` - Create new account
- `POST /api/auth/logout` - Sign out
- `POST /api/auth/magic-link` - Send magic link

### Mintsoft Integration
- `GET /api/mintsoft/orders` - Search orders
- `GET /api/mintsoft/orders/[id]` - Get specific order

### Admin Management
- `GET /api/admin/clients` - List all clients (admin only)
- `POST /api/admin/clients` - Create new client (admin only)
- `GET /api/admin/clients/[id]` - Get client details (admin only)
- `PUT /api/admin/clients/[id]` - Update client (admin only)
- `DELETE /api/admin/clients/[id]` - Delete client (admin only)

## Security Features

### Authentication & Authorization
- Supabase Auth with email verification
- JWT tokens for session management
- Role-based access control (RBAC)
- Magic link authentication option

### Data Protection
- Row Level Security (RLS) in database
- API keys encrypted and server-side only
- HTTPS enforced in production
- CSRF protection via SameSite cookies

### API Security
- Server-side proxy for Mintsoft API calls
- Rate limiting and request logging
- Input validation and sanitization
- Error handling without information leakage

## Deployment

### Vercel (Recommended)
1. Connect your GitHub repository to Vercel
2. Set environment variables in Vercel dashboard
3. Deploy automatically on push to main branch

### Manual Deployment
1. Build the application: `npm run build`
2. Start production server: `npm start`
3. Ensure environment variables are set

## Support

### Common Issues

**Can't access admin panel**
- Ensure your user role is set to 'admin' in the database

**API calls failing**
- Check that Mintsoft API key is correctly configured
- Verify API key has necessary permissions

**Authentication issues** 
- Check Supabase configuration
- Verify email confirmation status

### Getting Help
- Check the troubleshooting section below
- Review server logs for error details
- Contact system administrator

## Development

### Project Structure
```
src/
├── app/                    # Next.js App Router pages
│   ├── api/               # API routes
│   ├── login/             # Login page
│   ├── signup/            # Signup page
│   ├── dashboard/         # Client dashboard
│   └── admin/             # Admin panel
├── components/            # Reusable UI components
├── lib/                   # Utility libraries
│   ├── supabase/         # Supabase configuration
│   ├── auth.ts           # Authentication utilities
│   ├── mintsoft.ts       # Mintsoft API client
│   └── database.types.ts # TypeScript types
└── middleware.ts          # Next.js middleware
```

### Adding New Features
1. Create API routes in `src/app/api/`
2. Add UI components in `src/components/`
3. Update types in `src/lib/database.types.ts`
4. Test thoroughly with both admin and client accounts

## Troubleshooting

### Environment Variables
Make sure all required environment variables are set:
- Check `.env.local` exists and has correct values
- Verify Supabase URL and keys are correct
- Ensure JWT_SECRET is a strong random string

### Database Issues
- Run the setup.sql script if tables are missing
- Check RLS policies are correctly applied
- Verify user roles are set properly

### API Integration
- Test Mintsoft API keys directly first
- Check network connectivity to Mintsoft servers
- Review API logs in the database for error details
