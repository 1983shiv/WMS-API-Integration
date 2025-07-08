# Database Setup Error Resolution

## The Error: `relation "public.profiles" does not exist`

This error typically occurs when:
1. The table creation SQL fails silently
2. You're in the wrong schema/database
3. There are permission issues
4. The SQL script has syntax errors

## Step-by-Step Resolution

### Step 1: Run Diagnostic Script First
Before anything else, run `database/diagnostic.sql` to understand your environment:

1. Open Supabase Dashboard → SQL Editor
2. Paste the contents of `diagnostic.sql`
3. Run it and check the results

**Expected results:**
- `current_schema()` should show `public`
- `auth.users` table should exist
- `can_create_in_public` should be `true`

### Step 2: Try Minimal Setup
If diagnostics look good, try the minimal setup:

1. Run `database/setup_minimal.sql`
2. This creates only the profiles table with basic RLS

**If this fails:**
- Check if you have the correct permissions
- Verify you're in the right Supabase project
- Make sure you're using the project owner account

### Step 3: Full Setup (if minimal worked)
If the minimal setup worked, run `database/setup_safe.sql` for the complete setup.

### Step 4: Common Issues and Solutions

#### Issue: "permission denied for schema public"
**Solution:**
```sql
-- Run this first
GRANT USAGE ON SCHEMA public TO current_user;
GRANT CREATE ON SCHEMA public TO current_user;
```

#### Issue: "must be owner of relation auth.users"
**Solution:** You're trying to create triggers on auth.users without permission.
- Use the minimal setup first
- Create the trigger later if needed

#### Issue: "extension uuid-ossp not available"
**Solution:**
```sql
-- Enable UUID extension if missing
CREATE EXTENSION IF NOT EXISTS "uuid-ossp";
```

### Step 5: Manual Table Creation
If all scripts fail, try manual creation:

```sql
-- Simple manual creation
CREATE TABLE public.profiles (
    id UUID PRIMARY KEY,
    email TEXT UNIQUE NOT NULL,
    full_name TEXT,
    role TEXT DEFAULT 'client',
    mintsoft_api_key TEXT,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- Test it
SELECT 'Table created!' as message;
INSERT INTO public.profiles (id, email) VALUES (gen_random_uuid(), 'test@example.com');
SELECT * FROM public.profiles;
DELETE FROM public.profiles WHERE email = 'test@example.com';
```

### Step 6: Verify with App
After successful table creation:

1. Start your Next.js app: `npm run dev`
2. Visit: `http://localhost:3000/api/debug/database`
3. Should show: `"profilesTableExists": true`

### Step 7: Environment Check
Make sure your `.env.local` has the correct values:

```env
# Get these from your Supabase project settings
NEXT_PUBLIC_SUPABASE_URL=https://your-project.supabase.co
NEXT_PUBLIC_SUPABASE_ANON_KEY=your-anon-key
SUPABASE_SERVICE_ROLE_KEY=your-service-role-key
```

## Quick Test Commands

After running any setup script, test with:

```sql
-- Quick test
SELECT table_name FROM information_schema.tables WHERE table_name = 'profiles';
SELECT COUNT(*) FROM public.profiles;
```

## If Nothing Works

1. **Create a new Supabase project** - sometimes there are permission issues
2. **Use the Supabase CLI** instead of the web interface
3. **Check Supabase logs** for more detailed error messages
4. **Try from a different browser/incognito** - sometimes auth issues occur

## Files to Use (in order)

1. `diagnostic.sql` - Understand your environment
2. `setup_minimal.sql` - Basic table creation
3. `setup_safe.sql` - Complete setup
4. `verify.sql` - Verify everything works

Let me know what the diagnostic script shows and we can proceed from there!
