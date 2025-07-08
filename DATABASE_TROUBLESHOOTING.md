# Database Setup Troubleshooting Guide

## Current Issue
You're getting the error: `relation "public.profiles" does not exist`

This means the database tables haven't been created successfully.

## Solution Steps

### Step 1: Use the New Setup Script
1. Go to your Supabase project dashboard
2. Navigate to **SQL Editor**
3. Copy and paste the contents of `database/setup_final.sql` (the new version)
4. Run the script

### Step 2: Verify Table Creation
After running the setup script, run the verification script:

1. In the same SQL Editor, copy and paste the contents of `database/verify.sql`
2. Run it to check if tables were created

### Step 3: Check Your Environment
Make sure your `.env.local` file has the correct Supabase credentials:

```env
NEXT_PUBLIC_SUPABASE_URL=your_supabase_url
NEXT_PUBLIC_SUPABASE_ANON_KEY=your_anon_key
SUPABASE_SERVICE_ROLE_KEY=your_service_role_key
```

### Step 4: Test the Database Connection
1. Start your development server: `npm run dev`
2. Visit: `http://localhost:3000/api/debug/database`
3. Check if the response shows `"profilesTableExists": true`

### Step 5: Common Issues and Solutions

#### Issue: Permission Denied
- **Solution**: Make sure you're running the SQL script as the project owner
- **Alternative**: Use the service role key instead of anon key

#### Issue: Table Still Doesn't Exist
- **Solution**: 
  1. Check if you're in the correct project
  2. Verify the database URL in your environment variables
  3. Try refreshing the Supabase dashboard

#### Issue: RLS Policies Block Access
- **Solution**: The new script includes service role policies that bypass RLS

### Step 6: Manual Table Creation (if needed)
If the script still doesn't work, try creating just the profiles table manually:

```sql
-- Manual table creation
create table public.profiles (
  id uuid references auth.users on delete cascade primary key,
  email text unique not null,
  full_name text,
  role text check (role in ('admin', 'client')) not null default 'client',
  mintsoft_api_key text,
  created_at timestamp with time zone default timezone('utc'::text, now()) not null,
  updated_at timestamp with time zone default timezone('utc'::text, now()) not null
);

-- Enable RLS
alter table public.profiles enable row level security;

-- Basic policy
create policy "Enable read access for users to their own profile" on public.profiles
  for select using (auth.uid() = id);
```

### Step 7: Test Profile Creation
After the database is set up:
1. Sign up for a new account at `http://localhost:3000/signup`
2. Check if the profile was created in the database
3. Visit the dashboard at `http://localhost:3000/dashboard`

## Need Help?
If you're still having issues, please:
1. Run the debug endpoint and share the response
2. Check the Supabase logs for any error messages
3. Verify your project settings and permissions

The `setup_final.sql` script should resolve the table creation issues you've been experiencing.
